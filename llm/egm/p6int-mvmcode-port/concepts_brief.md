# Next step for the port: harden first (OB14, OB13, gates), then P6int and MVMCode

* **Author:** ab5tract
* **Date:** 2026-12-04

## Status

2026-12-04, after the review: the author said "take the reviewers' staging". Stages A to E under "Key
Decisions & Staging for Next Steps" are the plan of record; the concept's own steps 1-4 and the P6int +
MVMCode pairing are dropped. The nine decisions listed there stay open until the author takes them; each
is needed only at the stage it belongs to (Stage A needs none). Results of the stages are recorded in
`traces/llm/bench/`, starting with `stage-a-2026-12-04.md`.

State on 2026-12-04, end of day:

- **Stage A done** (`stage-a-2026-12-04.md`): the safe-build abort located; the port's C exit-time fix
  equals upstream's.
- **Stage B done** on branch `zig-safe-build`, not merged (`stage-b-2026-12-04.md`). The author accepted
  the sorting rule, a cap of 10 panic sites and the exit condition. Two sites were found and fixed; the
  safe build passes the unit tests, nqp's and Rakudo's suites and the array differential. Decision 1 is
  thereby taken; decision 7 (a standing safe profile) is still open.
- **Stage C done** by its stop rule (`stage-c-2026-12-04.md`): 300 runs per program per cell; the Zig
  collector was clean, the port's C collector crashed once. The Zig collector is not needed for OB13, and
  OB13 is not shown to be port-only. It stays open and gates nothing.
- **Stage D (P6int alone) and Stage E (MVMCode) not started.**

## Overview

The concept under review answers "propose the best next step forward for the port". It does not port MVMCode alone. Instead it proposes four steps: (1) fix OB14, the null-pointer cast that crashes ReleaseSafe unit tests, and run the suites on a ReleaseSafe build; (2) make a bounded attempt at OB13, the 2 % exit-time segfault; (3) re-run the gates the 2026-12-02 rebase skipped; (4) one small campaign that ports P6int and MVMCode together behind a per-REPR build switch. Steps 1-3 are the entry condition for step 4.

Seven reviewers read the concept in BRAINSTORM mode with Read/Grep/Glob access to the tree. None of them ran a build or a test, so every runtime statement below is a reading of the code unless marked otherwise. All seven completed.

| Reviewer | Status |
| --- | --- |
| egm-design | completed |
| egm-codebase-details | completed |
| egm-zoom-out | completed |
| egm-comprehension | completed |
| egm-implementation-readiness | completed |
| egm-structural | completed |
| egm-inventive-catalyst | completed |

Summary of the reviewers' view:

- **What held up.** The broad direction (put Zig's runtime checks on a booted VM before porting more REPRs) met no objection.
- **Steps 1-3 as written.**
  - They have no exit rules, so "steps 1-3 are the entry condition" gates nothing.
  - Step 2 relies on a tool (ReleaseSafe) that cannot detect the kind of fault OB13 is thought to be.
  - Step 3 has no comparator.
- **Step 4 as written.**
  - It joins two REPRs that share no code path.
  - It assumes a differential oracle that does not exist for either REPR.
  - It leaves open the scope and ownership questions that decide MVMCode's file list.
- **Majority recommendation.** Five of seven lenses independently recommend P6int alone as the next REPR, with MVMCode later.

## Analysis

Findings are numbered, ordered by severity, and tagged with the lenses that raised them. "Checked" means a reviewer, or the synthesizer, read the cited lines. It does not mean anyone ran the code.

### Blockers

**1. Step 2 uses the wrong instrument for OB13 and has no stop rule or control (blocker).**
Lenses: design, codebase-details, zoom-out, comprehension, implementation-readiness, structural, inventive-catalyst (all seven).

- **Why ReleaseSafe will not catch it.**
  - The record reads OB13 as a background thread still running interpreted code while global destruction frees what it uses (`traces/llm/bench/cfix-open-bugs.md:713-715`, checked). That is a use-after-free.
  - Zig's safety checks cover null unwraps, bounds, overflow, casts and `unreachable`. They do not catch dangling `[*c]` accesses.
  - ReleaseSafe also changes timing, which matters for a race at about 2 %. A clean ReleaseSafe run proves nothing, and a crash under it would probably look the same as today's.
- **"A fixed number of runs" names no number.** Four reviewers did the arithmetic independently:
  - About 150 runs per cell give roughly a 95 % chance of seeing at least one crash if the true rate is 2 % (0.98^150 ≈ 0.05).
  - The pooled 5/240 only places the true rate somewhere between about 0.7 % and 4.8 %. At 0.7 %, about 430 runs are needed.
  - Showing that a control is clean at a quarter of the port's rate takes about 600 runs.
  - The upstream experiment in `prt-record.md` used 300 per cell.
- **No control cell.** The concept itself notes that `-Dzig-gc=false` was never run, but step 2 does not include it.
  - `-Dzig-gc=false` forces `-Dzig-reprs=false` (`build/zig/options.zig:80-84`, checked by four lenses). That is harmless because OB13 also appears with C REPRs.
  - The `-Dzig-gc=false` build has itself not been made since the rebase (`rebase-2026-12-02.md:48-49, 98-99`).
- **A free check comes first.** Diff the port's exit-time fix against upstream #2073/#2074 before any runs; it takes no runs.
  - Codebase-details found that the tree's `MVM_gc_global_destruction` (`src/gc/orchestrate.c:807-898`) has the shape of #2073+#2074, and that the Zig mirror (`src/zig/gc/orchestrate.zig:1075`, exported at `:1212`) cites it line by line.
  - Byte equality needs `git diff`, which no reviewer could run. **Not verified.**
- **Telemetry gap (codebase-details).** Both the C and the Zig global destruction wait at most 2000 × 1 ms for threads to park, then carry on silently "on a best-effort basis" (`orchestrate.c:827-885`, `orchestrate.zig:1092-1096`). A crashing run does not record whether this wait timed out. Add a debug-only log line or counter before collecting runs.
- **Program coverage (codebase-details).** Upstream's results depend on the program: #2073 alone is clean on `blocked.nqp` but fails `running` and `three` (`prt-record.md:199-212`). The port's OB13 data covers `blocked.nqp` only.
- **The upstream comparison does not isolate the collector.** The upstream runs used `Configure.pl --cc=gcc --debug=3` (`prt-record.md:152`). The port builds with zig cc (clang), LTO and x86-64-v3. Only `-Dzig-gc=false` on the port isolates the collector.
- **Tooling gap (implementation-readiness).** `tools/bench/gc/cleanup.sh:50` always runs all three programs, keeps only the failing logs, and captures no core dumps.

**2. "Steps 1-3 are the entry condition" is not a condition (blocker).**
Lenses: structural, implementation-readiness, comprehension, design.

- **Step 2 cannot fail.** It may end with OB13 open, so it is a time-box, not a gate.
- **Step 1 has no exit rule.** There is no panic budget, and nothing says what happens if the checks find a real collector bug; that would turn step 1 into a collector campaign. The VMArray plan's gates are numeric "stop and report" conditions (`traces/llm/plans/2026-11-16-zig-vmarray-repr.md`, lines 24 and 230-235, per structural).
- **No rule for sorting panics.** Several reviewers proposed the same rule:
  - a port bug: fix it;
  - the C's behaviour is defined (for example under `-fwrapv`, or a platform NULL fault) and was translated wrongly: use `+%` or an optional plus `moar.nullDeref`, citing the C line, with no behaviour change;
  - the C has undefined behaviour at the site: record it as an upstream bug.
- **Needed in its place:**
  - a cap ("more than N distinct panic sites: stop and re-plan");
  - an outcome class for step 2;
  - an explicit statement that OB13 being open does not block step 4.
- **The cleanup gate also needs restating (structural).** In VMArray Task 8 Step 7 it already missed on `--stress` on both sides (plan Outcome, line 268). The next campaign will miss it the same way unless its rule is "same as the same-commit control".

**3. No differential oracle exists for P6int or MVMCode, and `diff.sh` cannot serve as one as it stands (blocker for step 4).**
Lenses: implementation-readiness (blocker), codebase-details, structural, design, comprehension, zoom-out, inventive-catalyst (major).

- **Array-specific parts of `tools/bench/repr/diff.sh`:**
  - the program list (`:131`, `:256-263`);
  - the serialization cross-read through `vmarray-serial.nqp` (`:317-333`);
  - `undefined-lines.txt` and `memmove-model.py` (`:127-130`).
- **Reusable as is:** the environment scrub, the libmoar probe, the load wait, the repeatability check and the equal-length-prefix rule.
- `tools/bench/repr/` holds only VMArray files.
- **The table-shape test is not a behaviour oracle.** `src/zig/6model/test/repr_ops_test.zig:446-465` compares slot classes only (own, default or null).
- **MVMCode's functions barely show in program output.** A wrong `gc_mark`, for example a missed `state_vars` slot, shows only through `tools/bench/gc/oracle.sh` and the stress builds. OB13 currently puts a 2 % crash background on exactly those runs (zoom-out, structural).
- **The oracle workload may not reach `state_vars`.** Nobody verified whether `oracle.sh`'s workload (crc-sequential) uses `state` variables or clones closures. Without such a program, the `state_vars` branch of `gc_mark` (`MVMCode.c:39-52`, checked by the synthesizer) is never reached.
- **Coverage a P6int oracle needs (codebase-details, implementation-readiness):**
  - every bit width (1/2/4/8/16/32/64), signed and unsigned;
  - box and unbox at boundary values;
  - the `compose` error paths;
  - a serialization cross-read (precompiled `.moarvm` files carry these bytes);
  - runs with spesh on and with spesh off.

**4. The open scope questions decide step 4's file list, and the concept treats them as details (blocker for step 4).**
Lenses: comprehension (blocker), structural, design, implementation-readiness, codebase-details.

- **Whole files are replaced.** `build/sources.list` (grammar at line 203, entry pattern at 234) and `build/zig/sources.zig:157-168` swap out entire C files.
- **`MVMCode.c` holds more than the REPR.** It also defines `MVM_code_location`, which is `MVM_PUBLIC` (`MVMCode.c:116`, called from `interp.c:4473`), and `MVM_code_location_out` (called from `serialization.c:562` and `profiler/configuration.c:962`). Porting "only the REPR" therefore means one of two things:
  - porting these helpers too; they call annotation lookup, BOOTHash and boxing;
  - splitting the C file, which diverges from upstream and costs effort at every rebase.
- **The allocator rule collides (structural).** `frame.c:379` allocates `state_vars` with `MVM_calloc`, and MVMCode's `gc_free` frees it (`MVMCode.c:56-59`, checked). The VMArray constraints forbid `MVM_free` and its family under `src/zig/6model/reprs/**` (plan line 19; spec goal 4), and forbid changing C files a task does not name (plan line 17). The MVMCode spec must therefore choose one of:
  - an explicit exception to the rule;
  - a change to `frame.c`;
  - taking the closure and state-variable code into the port.
- **The remaining open questions block the step-4 spec.** Hand-written or derived `gc_mark`, how C bugs are handled, and which models run the campaign. "Steps 1-3 done" does not settle any of them.

### Majors

**5. The OB14 cast is probably locatable on paper, and it is one case of a recurring pattern (major).**
Lenses: design (site), codebase-details and implementation-readiness (pattern). The synthesizer checked the site.

- **The likely site.**
  - `src/zig/gc/allocation.zig:166-167`: `allocateStableExport(..., how: [*c]c.MVMObject)` passes `how` to `allocateStable(tc, repr, how: Object)` at line 102.
  - `Object` is the non-optional `*c.MVMObject` (`src/zig/gc/view.zig:37`, per design).
  - The C boot passes NULL: `src/6model/bootstrap.c:291` (`type_object_for(tc, NULL)`) and `:298` (`MVM_gc_allocate_stable(tc, REPR, NULL)`). Both read by the synthesizer.
  - Further NULL callers: `MVMDLLSym.c:46` and `serialization.c:2215` (per design).
  - In a safety-checked build, coercing a null `[*c]` pointer to `*T` panics with "cast causes pointer to be null". That fits "every test that boots a VM dies".
  - **Not verified by running.**
- **Teardown as an alternative (codebase-details).**
  - Every VM-booting test also runs `MVM_vm_destroy_instance` in a `defer` (e.g. `src/zig/gc/test/collect_test.zig:29-30`, `repr_ops_test.zig:331-332`).
  - That runs the Zig `MVM_gc_global_destruction`.
  - So the pattern "boots a VM: crashes" also fits a cast at teardown. If the cast is at teardown, OB14 and OB13 share code.
  - Step 1 should first record whether the panic happens in create, in the test body, or in destroy.
- **The pattern.**
  - The view types `Tc`, `Object`, `STable`, `Frame` and `Col` are all non-optional (`view.zig:31-39`), and `view.asCol` and its siblings return non-optional pointers from any input (`view.zig:167-194`).
  - The non-test Zig has about 170 `callconv(.c)` entry points (design's count).
  - Many of the conversions are implicit, so grepping for `@ptrCast` does not find them. Examples: `intcache.zig:10, 45`; `roots.zig:212, 380-381, 571`; `finalize.zig:141, 158`; `orchestrate.zig:732`.
  - Only 13 `nullDeref` calls exist, all in VMArray and `moar.zig` (implementation-readiness).
- **Consequence.**
  - Treat step 1 as a mechanical audit of export-parameter nullability against the C callers, not one panic at a time.
  - Catalyst adds that a NULL reaching a non-optional parameter is also undefined behaviour the optimiser may exploit in the shipped ReleaseFast build. That makes OB14 a fidelity question for the default build, not only a test nuisance.

**6. "Get a stack trace" is a build flag, not an investigation; and one discriminating run is missing (major).**
Lenses: all seven; the discriminating run is from zoom-out.

- **The defaults strip the code.** Outside debug, the Zig object and the C modules default to `strip = opts.strip orelse (optimize != .debug)` and `omit_frame_pointer = optimize != .debug` (`build/zig/zigimpl.zig:80-81`, `build/zig/thirdparty.zig:50-51`). LTO is on outside debug (`build/zig/options.zig:153`).
- **First commands to try:**
  - `-Doptimize=safe -Dstrip=false`, which exists (`options.zig:122`); add `-Dlto=false` if needed;
  - or `-Doptimize=debug`, which has the same safety checks, no strip, no LTO and frame pointers kept.
- **Not verified that either prints a trace.**
- **The discriminating run (zoom-out).**
  - If Debug reproduces the panic, the trace comes for free.
  - If Debug passes, the fault depends on LTO or ReleaseSafe, and "make the pointer optional" is the wrong hypothesis.
  - No record shows `zig build unit-test -Doptimize=debug` was ever run.
- **A second split (implementation-readiness).** `-Dzig-gc=false` drops gc-test (`build.zig:161`) but keeps shim-test and hash-str-test, so it separates the collector from the hash engine and intcache.

**7. ReleaseSafe checks only Zig code; the concept overstates what a pass proves and mis-sizes the "flood" risk (major).**
Lenses: design, codebase-details, zoom-out, comprehension, implementation-readiness, structural, inventive-catalyst.

- **The C is unchecked.**
  - `sanitize_c = .off` for every C module (`build/zig/thirdparty.zig:39-48`, the JIT tools at `jit.zig:22`).
  - The C gets `-DNDEBUG` outside debug (`build/zig/moar.zig:21-24, 90`).
  - So counter-argument 3 ("panics in code translated from C") applies to Zig code only. "First run with runtime checks on a booted VM" is true of the Zig half alone, and it does not replace the missing ASan build (OB15c).
- **Two caveats that keep part of the risk alive (implementation-readiness, inventive-catalyst):**
  - translate-c's module is built at `opts.optimize` (`zigimpl.zig:40-45`), so every `MVM_STATIC_INLINE` header function called through `c.` runs as Zig with safety on (e.g. `MVM_gc_write_barrier`, `src/gc/wb.h:9`);
  - the C is built with `-fwrapv` (`thirdparty.zig:13`). If translate-c emits checked arithmetic for signed C operations, a safe build can panic on behaviour the C defines. **Not verified** for 0.17.1.
- **Exposure.** Reviewers counted:
  - 290-300 `@ptrCast`/`@alignCast` across about 41 files;
  - about 435 `@ptrCast`/`@alignCast`/`@intCast`/`@ptrFromInt`;
  - 120 explicit wrapping operators in non-test code. The 120 suggest the translators marked the deliberate wraps; overflow panics would come from unmarked spots.
- **Precedent.** `ngc-final-review.md:77-89` records a safe-mode-only NULL `[*c]` slice panic in `finalize.zig`, fixed with `view.list`. Similar `ptr[0..len]` slices remain at `gen2.zig:116, 286, 289`, `roots.zig:605, 624` and `collect.zig:259`, guards not checked.

**8. Step 1's follow-on runs name no builds, bases or pass rules (major).**
Lenses: comprehension, implementation-readiness, zoom-out.

- **What each gate needs but the concept leaves unnamed:**
  - **diff.sh against a safe head:**
    - a base of equal prefix length (`diff.sh:122-124`). Should the base be the fast build at the same commit, which isolates the safety checks, or the C-REPR build?
    - a runner nqp. The default, `/tmp/claude-1000/tune-zig-prefix/bin/nqp-m` (`diff.sh:93`), may be gone after the rebase or a reboot (**not verified**).
    - a 900 s timeout per run (`:208`), which a slower safe build may approach.
  - **The nqp and Rakudo suites:** they need nqp and Rakudo built or linked against the safe libmoar. That means a full prefix under the 10 GB cap, and whether a safe LTO link fits is unknown.
  - **The stress runs:** they need a third configuration, safe plus `-Dgc-debug=1 -Dnursery-size=524288`.
- **Pass rules to add:**
  - diff.sh exits 0;
  - the suites match the fast build, with OB15a the only allowed failure;
  - stress runs either have zero crashes or crash at the OB13 rate.
- **Suggested trim (zoom-out):** unit tests, nqp `make test`, diff.sh and one cleanup batch first. Rakudo only if those are clean.
- **Also missing:** the gc-test "1 fail" in the 2026-12-04 counts is not a cast panic and is not addressed (comprehension).

**9. Step 3 has no comparator and is partly redundant (major).**
Lenses: structural, zoom-out, comprehension, implementation-readiness.

- **No usable comparator.** Pre-rebase numbers also contain upstream's changes (mimalloc 3.7.0, ffc.h; `rebase-2026-12-02.md:18-21`), so a difference cannot be attributed.
- **The REPR campaign already has its control.** It builds same-commit controls anyway (VMArray plan Task 1 Step 6), and those are what its gates use.
- **Two possible readings:**
  - Step 3 is redundant as an entry condition.
  - Or it answers "did the rebase regress the port?", which needs a same-commit `-Dzig-gc=false` / `-Dzig-reprs=false` comparison, not a re-run.
- **Order.** Anything step 1 or step 2 changes invalidates numbers taken earlier, so baselines must be pinned to the commit step 4 branches from.
- **Incomplete list.** The step lists three gates where the rebase record lists six not run (`rebase-2026-12-02.md:98-99`): the stress builds, `-Dzig-gc=false` and the Perl build (OB15b) are missing.
- **Benchmarks unnamed.** The tools are `tools/bench/gc/ab.sh`, `zig build hash-bench`/`uni-bench` and `vmarray-push-bench.nqp`. A safe build is no performance baseline.

**10. Pairing P6int with MVMCode buys little and costs attribution; the rationale for P6int is partly contradicted (major).**
Lenses: structural, zoom-out, design, implementation-readiness, inventive-catalyst.

- **No shared code path.**
  - P6int has no `gc_mark` and no `gc_free` (`P6int.c:345`).
  - MVMCode has no box functions, no serialization and no spesh hook (`MVMCode.c:86-114`).
- **The "exercises more of the function table" rationale (implementation-readiness).** `VMArray.zig:75-113` already declares serialize, deserialize, the repr_data functions, `gc_mark`, `gc_free`, compose, spesh, `unmanaged_size` and `describe_refs`, plus a JIT export. Of P6int's listed features, only `box_funcs` is a new slot class. MVMCode's new element is memory allocated outside the REPR (finding 4), not reference marking.
- **Coupling to VMArray (design).**
  - Zig VMArray calls the element type's `get_storage_spec` (`vmarray/serial.zig:192`), which is P6int's for native int arrays.
  - The VMArray tests build P6int element types (`vmarray_elements_test.zig:133, 1932-2019`).
  - A Zig P6int therefore turns the VMArray differential into a 2x2 matrix.
  - Both P6int (BOOTInt, `bootstrap.c:649`) and MVMCode are on the boot path, so any leftover boot-path safety issue hits both at once.
- **Families (zoom-out).** P6int has near-clones in P6num (248 lines) and P6str (164). A P6int-first sequence followed by those two as a batch would measure what a batch port costs; a mixed pair does not.

**11. The fixed ABI and layout surface of both REPRs is not listed, and is larger than the concept states (major).**
Lenses: codebase-details, design, implementation-readiness, structural, comprehension, inventive-catalyst.

- **MVMCode, JIT.** The concept names only `emit.dasc` (`:1997`, `:2013`, which write `is_static`/`is_compiler_stub` as words, so these stay `MVMuint16`, `MVMCode.h:9-10`). The expression-JIT templates also read the body: `src/jit/core_templates.expr:1759, 1783, 1795, 3015-3021` (`name`, `is_static`, `is_compiler_stub`, `sf`, `outer`).
- **MVMCode, other C.** Reviewers counted 27-38 files outside the REPR that use `MVMCode`/`MVMCodeBody` (interp.c 28 matches, serialization.c 19, frame.c 17). That is more than the concept's "about 25"; the counts depend on the method.
- **P6int, exported functions:**
  - `MVMP6int_set_int`, called by `serialization.c:1934`;
  - `MVMP6int_is_unsigned`, called by `nativecall.c:136`;
  - `MVMP6int_get_int`, declared at `P6int.h:40`.
- **P6int, layout read elsewhere:**
  - `MVMP6intREPRData`, read directly at `P6opaque.c:2346` and `nativecall.c:873-874`;
  - P6opaque and CStruct flatten P6int (e.g. `P6opaque.c:1706, 1733`; `CStruct.c:1000, 1039`), so P6int's box functions run on body pointers inside another object. VMArray never faced that.
- **P6int, spesh and JIT:**
  - the spesh hook bakes `offsetof(MVMP6int, body.value)` into `sp_fastbox_*`/`sp_get_*` operands (`P6int.c:229, 255, 283, 306`);
  - the JIT and optimiser check its REPR id (`core_templates.expr:1657`, `emit.dasc:1757`, `optimize.c:257`, `interp.c:2554`);
  - the comment at `P6int.c:319` says `serialization.c` relies on `allocate` being `MVM_gc_allocate_object`.
- **Test impact (comprehension).** `repr_ops_test.zig:334, 460, 464` compares Zig tables against `c.MVMP6int_initialize` and `c.MVMCode_initialize`. Once those are Zig, the test compares Zig with Zig unless a recorded C dump replaces it, as was done for VMArray.
- **Where to assert layouts (implementation-readiness).** The layout probe `src/zig/test/layout_probe.c`.

**12. A compile-time-derived `gc_mark` does not fit MVMCode (major).**
Lenses: design, inventive-catalyst, zoom-out, implementation-readiness, structural.

- **Order.** The C marks `outer, code_object, sf, name` (`MVMCode.c:35-38`, checked). The struct declares `sf, outer, code_object, name` (`MVMCode.h:4-7`). A derivation in field order pushes a different worklist order, which changes the nursery copy order and survivor addresses. Whether any oracle or output would show this is **not verified**, but under the "identical behaviour" bar it needs arguing away.
- **Non-collectable field.** `state_vars` is an `MVMRegister *` and must not be marked as a reference.
- **Data from another object.** The loop reads the static frame's `static_env_flags`, `lexical_types` and `num_lexicals` (`MVMCode.c:39-51`, checked), so field types cannot express it.
- **Net effect.** A derivation covers four trivial lines; the hard part stays hand-written.
- **No `describe_refs`.** MVMCode's is NULL (`MVMCode.c:113`), so a derivation that also produced `describe_refs` would add behaviour the C lacks.
- **Alternative (catalyst).** A declared, ordered mark list (`mark_fields = .{ "outer", "code_object", "sf", "name" }`) plus an optional extra hook, checked at compile time so that every collectable field is either listed or explicitly excluded. A forgotten field becomes a compile error, and the order is the C's.
- **Better spike candidates (design).** REPRs whose mark is a pure field list, e.g. `MVMException.c:26-31` and `KnowHOWAttributeREPR.c:44-48`. Zoom-out found 34 REPR files calling `MVM_gc_worklist_add`, but did not check which calls are unconditional.

**13. The per-REPR switch costs more than an option, and its shape is undecided (major).**
Lenses: codebase-details, structural, implementation-readiness, comprehension, design, zoom-out, inventive-catalyst.

- **Touch points:**
  - `options.zig:20, 74-84, 134, 176-184`;
  - `sources.zig:42-53, 61-92, 150-188`, where `applyZig` drops the whole section, plus tests at `:337-390`;
  - `zigimpl.zig:72, 105-111`;
  - `src/zig/root.zig:27-29`;
  - `build.zig:33-35`;
  - `docs/zig-build.md:728-745`;
  - `Configure.pl:1139-1168`, which folds `[zig-reprs]` into `[zig]` with no control at all. The Perl path is OB15b and was never built.
- **Test churn is small.** No test code reads the flag: repr-test is given `stats_options` (`build.zig:158`). Comments in `vmarray_elements_test.zig:4, 1565, 1668, 2039, 2319`, `vmarray_serial_test.zig:301-304` and `kinds.zig:38` describe `-Dzig-reprs=false` as "the C control" and would need rewording.
- **The coupling rule may not hold for P6int.** `options.zig:74` says "zig-reprs needs zig-gc, because the REPRs call the Zig collector", but P6int has no mark function. Decide whether the coupling becomes per REPR.
- **The build matrix grows.** Each REPR's control becomes "head with only this REPR in C", a full LTO build each, under the 10 GB cap.
- **Proposed shape.** A list option (`-Dzig-reprs=all|none|VMArray,P6int`), keyed by name on each `[zig-reprs]` line.
- **Can both implementations coexist? The reviewers disagree on whether it is worth doing.**
  - Codebase-details: C and Zig cannot coexist for one REPR in a single libmoar, because both export `MVM<Name>_initialize`.
  - Catalyst: they can, if the Zig side exports a different name and `register_core_repr` (`src/6model/reprs.c:228-233`) chooses at boot from an environment variable. One build would then serve every comparison. The catch: exported non-table symbols (`MVMP6int_set_int`, `MVM_code_location`, VMArray's JIT entries) can exist only once, so a "C" run is not purely C. It is also a C change that would not go upstream.
- **Defer the switch (zoom-out).** Not needed if only one REPR is ported per campaign; add it when a third REPR must be toggled independently.

**14. The per-object pass bar and its measurement are missing; the nursery claim is now confirmed (major).**
Lenses: codebase-details, design, implementation-readiness, structural, zoom-out, comprehension, inventive-catalyst.

- **Confirmed by five lenses.** `gc_free` runs for every dead nursery object whose REPR has one:
  - C: `src/gc/collect.c:593-599`, in `MVM_gc_collect_free_nursery_uncopied`, and in gen2 at `:735-741, 777-780`;
  - Zig: `src/zig/gc/collect.zig:708-716`, gen2 at `:842-851, 883-888`.
  - So MVMCode pays an indirect call plus `MVM_free(NULL)` for most dead code objects, and `gc_mark` for every live one. P6int's `gc_free` is NULL.
- **P6int is hot by another route.** Unspecialised `box_i`/`unbox_i` go through its `box_funcs`, while spesh replaces them with direct memory reads. Its performance therefore matters mainly without spesh, and `ab.sh` runs with spesh on only (`ab.sh:11`).
- **Missing:**
  - a closure-churn workload with a small nursery;
  - a native-int boxing microbenchmark (`tools/bench/repr/` has only `vmarray-push-bench.nqp`);
  - the bar stated as a ratio and a confidence;
  - or a recorded decision that whole-program parity suffices.
- **Not checked.** Whether crc-getter creates enough code objects to measure this.

**15. Steps 1-3 put machine time ahead of attended work without saying why (major).**
Lenses: inventive-catalyst, zoom-out, design.

- **What is machine time.** The OB13 runs, the spectest, the oracle and the benchmarks are long unattended jobs.
- **What can run alongside.** Writing a REPR and its unit tests does not depend on them, so steps 2 and 3 can run in the background while step 4's first REPR is written. Only the REPR's measurement gate must wait.
- **Real limits:**
  - `diff.sh` waits for the load average to fall below 2.0 (`:133, 178-188`);
  - benchmarks need a quiet machine;
  - the 10 GB cap and no swap may not allow a background stress build alongside a foreground build.
- **Corollary (zoom-out, structural).** Step 2 does not depend on step 1 (finding 1) and can run in parallel with it.

**16. Campaign economics for the remaining 44 REPRs are not addressed (major).**
Lenses: design, inventive-catalyst, zoom-out, implementation-readiness, structural.

- **The cost of one port.** VMArray took 9 tasks, a bespoke harness and tests over 2,300 lines (`vmarray_elements_test.zig`). At that rate, one REPR per campaign is a long road.
- **A reusable kit, as proposed:**
  - a list-valued switch;
  - a manifest-driven `diff.sh`;
  - a generic in-process lockstep test that calls the C and the Zig table on the same bytes (catalyst; it walks `@typeInfo(c.MVMREPROps)` as `dumpOps` does);
  - a per-REPR list of exported and layout-fixed symbols;
  - a written port template.
- **The kit conflicts with a recorded decision (structural).** The VMArray spec's non-goal at line 36 ("A general framework for all 47 REPRs") rules it out, so choosing it would reverse that decision.
- **The honest trade-off (catalyst).** The kit is infrastructure, not VM learning. It pays only if many REPRs follow.

**17. Records are stale and the proposal has no records step (major).**
Lenses: structural, codebase-details, design, zoom-out, implementation-readiness.

- **OB13 entry.** `cfix-open-bugs.md:51, 718-721, 732` still says OB13 was "never run on upstream". `prt-record.md:147-208` contradicts that.
- **OB14 entry.** `cfix-open-bugs.md:739-765` carries 2026-11-24 counts (repr-test 1 crash) and "Location unknown". The 2026-12-04 ReleaseSafe counts quoted in the concept appear in no record any reviewer found.
- **No records step.** Steps 1-3 name no record. The precedent is the open-bugs campaign (`specs/2026-11-20-open-bugs-port-fixes-design.md`, `plans/2026-11-23-open-bugs-port-fixes.md`), with an Outcome table and OB status updates.
- **The recorded queue is dropped without saying so (structural).** That queue was collector, then P6int, then `pea.c`, plus a nursery-lifetime allocator spike (VMArray spec line 34, plan Outcome item 5). The proposal drops both items without comment.

### Nits

**18. Decide OB15a before the gates (nit).** Lenses: zoom-out, structural.
Until it is decided, the Rakudo suite gate in step 1 needs `02-simple-args.t` tests 17-18 named as expected failures.

**19. "ReleaseSafe" is the deprecated spelling (nit).** Lenses: comprehension, implementation-readiness.
`docs/zig-build.md:680-682` (and `:17`) give the modes as `debug|safe|fast|small`, and the ledgers use both spellings. Whether 0.17.1 still accepts `ReleaseSafe` is **not verified**.

**20. "Handle NULL as the C does" needs the C counterpart named (nit).** Lenses: comprehension, design.
For the likely site in finding 5, the C (`allocation.c:53-68`) roots and stores a NULL HOW, so the Zig parameter has to become `?*` all the way into the root and `assignRef` calls (`allocation.zig:104-115`). Whether `moar.assignRef` accepts a null value was not checked.

**21. MVMCode fidelity traps to state in the spec (nit).** Lenses: design, codebase-details.

- `copy_to` deliberately does not copy `code_object`, `state_vars`, `is_static` or `is_compiler_stub` (`MVMCode.c:21-30`).
- MVMCode has no `unmanaged_size` and no `describe_refs` (`:112-113`), so `state_vars` stays invisible to the heap profiler.
- A faithful port keeps both, and the spec should say so, so that neither is "fixed" silently.

**22. "Find the cast" assumes one site (nit).** Lenses: comprehension, codebase-details.
The 140 aborts span four test roots, including shim-test. Finding 5's pattern suggests that fixing the first site may expose the next.

**23. Upstream compiler difference in the OB13 control (nit).** Lens: codebase-details.
Clang appears only in the default-build cells of the upstream experiment (`prt-record.md:184-194`), so "upstream #2074 is clean" is weakest for clang stress builds, which is the port's configuration.

## Goals vs. Non-Goals

Goals the concept states:

- Before the next REPR port, run the Zig code (collector, hash engine, VMArray) with Zig's runtime safety checks on a booted VM.
- Make an attempt at OB13 within a stated bound.
- Get a baseline on the rebased tip before the next campaign.
- Port P6int and MVMCode, attributable per REPR through a per-REPR build switch.
- Keep the standing bar: identical behaviour to the C, not slower, not more memory.

Non-goals the concept states or implies:

- Diagnosing OB13 at any cost; it may stay open.
- Changing the struct layouts of `MVMCodeBody` or `MVMP6int`.

Not settled by the author, and so neither a goal nor a non-goal yet:

- what a REPR port should teach beyond VMArray;
- whether MVMCode's port includes `frame.c`'s closure and state-variable code and the `getcodelocation` helpers;
- the per-object pass bar;
- a hand-written or derived `gc_mark`;
- C-bug handling for this campaign;
- models;
- the OB15a choice;
- whether ReleaseSafe becomes a standing gate profile.

The reviewers' findings imply further non-goals the concept should state:

- A clean ReleaseSafe run is not evidence about the C half or about use-after-free (finding 7).
- ReleaseSafe builds do not serve wall-time or RSS gates.

## Alternatives Weighed

| Alternative | Raised by | For | Against |
| --- | --- | --- | --- |
| As proposed: 1, 2, 3, then P6int + MVMCode with a per-REPR switch | concept | Hardening before new code; one campaign for two REPRs | Findings 1-4, 9, 10, 13: the entry gates have no exits, step 2 uses the wrong tool, the pair shares nothing, no oracle, the switch is extra work |
| MVMCode alone, as first asked | concept history | Small; it is what the author asked for | Scope and ownership undecided (finding 4); its oracle is the stress gate OB13 makes noisy (finding 3); the derivation does not fit it (finding 12) |
| P6int alone next, MVMCode later | zoom-out, structural, design, implementation-readiness, inventive-catalyst (as minimal variant) | Its scope questions are answered; its box functions are new; independent of OB13; P6num and P6str follow as a batch | Teaches less about collector interaction; couples to VMArray tests (finding 10) |
| Family batches: P6int, then P6num + P6str | zoom-out | Measures what a batch port costs directly | Delays MVMCode and the collector-facing REPRs |
| Derived/declared `gc_mark` as its own spike on fixed-list REPRs | design, inventive-catalyst, structural | Tests the construct where it fits; a declared ordered list keeps the C order | Infrastructure; MVMCode would not use most of it |
| REPR "kit" first (list switch, manifest-driven diff.sh, lockstep in-process test, symbol list, template), proven on one REPR | design, inventive-catalyst, implementation-readiness | Makes the 44 remaining ports cheaper and attributable | Reverses VMArray spec non-goal line 36; pays only if many REPRs follow |
| Registration-time runtime selector instead of build switches | inventive-catalyst | One build serves every C/Zig comparison; no equal-length prefix issue | Exported non-table symbols can exist once only, so "C" runs are not pure; a C change that would not go upstream; codebase-details says single-libmoar coexistence is impossible without renaming |
| ReleaseSafe as a standing second profile of every gate, not a one-time step | inventive-catalyst | Every future port gets checks for free | A `*-safe` prefix family to maintain; doubles diff.sh time |
| OB14 as task 0 of the REPR campaign instead of an entry gate | inventive-catalyst | Removes the "detour" objection | Couples a possibly unbounded sweep to the port |
| Steps 2-3 in the background while the REPR is written | inventive-catalyst, zoom-out, design | Machine time and attention do not compete | Load gate and memory cap limit concurrency (finding 15) |
| Fold step 3 into the campaign's own Task 1 base side | zoom-out, structural | Removes a step with no comparator | Leaves "did the rebase regress?" unanswered unless asked separately |

## Key Decisions & Staging for Next Steps

None of the decisions below is attributed to the author; they are open.

Decisions the author needs to make before any plan:

1. **Step 1's exit.**
   - The triage rule (port bug / defined C behaviour translated wrongly / C undefined behaviour) and a panic cap.
   - Whether the gc-test "1 fail" is in scope.
2. **Step 2's design.**
   - Cells: Zig collector stress; `-Dzig-gc=false` stress; optionally the port with #2074 swapped in.
   - Runs per cell: reviewers proposed between 150 and 600, most often 300.
   - Programs: `blocked`, `running` and `three`.
   - Telemetry on the 2-second wait.
   - Outcome classes.
   - Whether step 2 gates step 4 at all; four lenses say it should not.
3. **What step 3 compares against**, or whether it is folded into the next campaign's base side, and which of the six skipped items it covers.
4. **Pairing or not.** P6int alone was recommended by five lenses.
5. **For MVMCode, whenever it comes:**
   - the scope boundary (the `getcodelocation` helpers in the same file; `frame.c`);
   - the `state_vars` ownership exception to the allocator rule;
   - a hand-written or declared `gc_mark`.
6. **Switch form.** A list option, a runtime selector, or none until a third REPR. Also the Configure.pl behaviour.
7. **Whether ReleaseSafe becomes a standing gate profile.**
8. **OB15a's resolution.**
9. **Whether the REPR kit is wanted**, given the VMArray non-goal.

Staging the reviewers converged on (offered as reviewer proposals, not decisions):

- **Stage A: cheap reads and one build flag, no new code.**
  - Diff the port's exit-time fix against #2073/#2074 with git.
  - Run `zig build unit-test -Doptimize=debug` and `-Doptimize=safe -Dstrip=false` to locate the cast and learn whether it depends on LTO.
  - Check `allocation.zig:166-167` against the trace.
  - Update the OB13 and OB14 entries in `cfix-open-bugs.md`.
- **Stage B: OB14 as a time-boxed audit.**
  - Make every export parameter's nullability match its C callers.
  - Exit with zero safe-mode panics in the four unit-test roots, or every remaining panic classified, within a cap.
  - Then a safe `moar` and nqp `make test`.
- **Stage C: OB13 as an investigation that gates nothing.**
  - Uses Decision 2's cells, counts and stop rule.
  - Can run in parallel with B, memory permitting.
- **Stage D: the next REPR campaign.**
  - Its Task 1 builds same-commit controls and runs the skipped spectest, oracle and benchmarks once, as its base side.
  - Its REPR (reviewers favour P6int) comes with the fixed-symbol and layout list, a P6int program set for a generalised `diff.sh`, and a boxing benchmark with spesh off.
- **Stage E: MVMCode, after its scope and ownership decisions are recorded and the stress gate is clean enough to see a mark error.**

Claims in the concept that could not be verified with the tools available:

- the 2026-12-04 unit-test counts;
- whether the port's exit-time fixes equal #2073/#2074;
- whether `-Dstrip=false` or Debug restores the trace;
- whether `/tmp/claude-1000/tune-zig-prefix` still exists;
- whether the oracle workload exercises `state_vars`.
