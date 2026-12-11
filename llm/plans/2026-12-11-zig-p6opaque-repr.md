# P6opaque in Zig, after a C fix interlude: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix in C every detected bug P6opaque's port would copy or depend on; record the fixed C's behaviour; then implement P6opaque in Zig (the specialiser hook last, the dump under `-Ddebug-helpers`) behind the same C symbols and layouts, selectable against its C file, shown to differ from the fixed C on none of the gate's checks; and record what it costs.

**Architecture:** A C interlude (records, an author-approved amendment, one fix commit per root cause, three new specialiser-only ops) produces the C reference. The baseline (vtable dump, `--programs=p6opaque` differential set, census, layout probes) is recorded there. The port is a root `src/zig/6model/reprs/P6opaque.zig` over `src/zig/6model/reprs/p6opaque/`, tested against the linked C table in one process (the P6 family's twin tests) before it boots. Its `[zig-reprs]` line stays uncommitted in the working tree until the gate passes (R11). Control and head are the same tree, `-Dzig-reprs=VMArray,P6int,P6num,P6str` against `...,P6opaque`.

**Tech Stack:** Zig 0.17.1 (`/usr/bin/zig`), the `translate_c` package; nqp (branch `zig-hash-strategies`) and rakudo (branch `zig-build-spec`) in the checkouts above MoarVM, commits recorded in Task 1; `tools/bench/repr/diff.sh`, `spesh-census.py`; `tools/bench/gc/oracle.sh`, `cleanup.sh`; `tools/bench/timev.py`; `tools/update_ops.raku`; the earlier campaigns' drivers in `traces/llm/bench/` as templates (`pb-base-raw/build.sh`, `kb-final-fixes-raw/unit.sh`, `ob-repro/maketest-driver.sh`, `p6-oracle-driver.sh`, `p6-spectest-driver.sh`, `p6-bench-layouts-raw/build-all.sh`).

**Spec:** `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md` (section numbers and R1-R13 below refer to it). Executors read it in full before their task, and `src/6model/reprs/P6opaque.c` and `P6opaque.h`. Reviews: `traces/llm/egm/p6opaque-port/review/`.

## Global Constraints

- Branch `zig-p6opaque` from `zig-hash-engine` at `0db6c385c`, in the main checkout `/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM`. **No git worktrees.** Address every repository with `git -C <absolute path>`. Records go in the `traces/` submodule under `llm/bench/po-*` (raw output under `llm/bench/po-raw/`); commit there first, then the pointer commit in MoarVM. Commit by naming paths; never add `.superpowers/`, `tools/lib/MAST/Ops.rakumod`, or the held-back `build/sources.list` line before Task 7 Step 6. No `git stash`, `reset --hard`, `checkout --` or `clean`. Nothing is pushed; nothing is merged.
- **Models (the user, 2026-12-08):** implementers Fable (Opus until the Fable limit resets, 2026-12-13 08:00 Europe/Amsterdam); every reviewer Opus; every task that is shell monitoring (builds, suites, evidence runs, tool recipes) Opus.
- **The standing rule.** No detected bug is ported to Zig on purpose. A defect found in the C during the port is recorded in `traces/llm/bench/cfix-open-bugs.md`, reported, and fixed in the C and the Zig alike once the author rules it a bug; the port does not reproduce it meanwhile.
- **Layouts are defined once, in C.** The body, `MVMP6opaqueREPRData` and `MVMP6opaqueNameMap` keep their definitions and conventions (spec 3.4). In port commits (Tasks 4-6) no C file of the library changes, except `Configure.pl` in Task 6; interlude commits change C where the fix lives.
- **No behaviour change from the fixed C.** Error messages byte-identical; the serialization format; exported names and signatures (spec 3.6); the specialised instructions, their operands and the hook's comment text (spec section 2, "The census").
- **`src/zig/6model/repr.zig` is not expected to change.** A change it needs is reported to the controller before it is made.
- **Allocator rule (spec 3.5).** Under `src/zig/6model/reprs/` no direct `MVM_malloc`/`MVM_calloc`/`MVM_realloc`/`MVM_free` call: `moar.mvm_allocator`, `moar.allocZeroed`, `moar.freeAtSafepoint`.
- **NULL REPR data (R7, spec 3.7):** a check where the interlude added one; elsewhere an unwrap with the panic message `P6opaque <function>: no REPR data`.
- **Comptime documentation rule:** every comptime construct carries a doc comment saying what it generates. No line-by-line translation where the C repeats itself (the five layout loops share one step, spec 3.2).
- **Names:** explicit variable names in snake_case in new and touched code.
- **Builds:** `traces/llm/bench/po-raw/build.sh "<name> <options>" ...` (Task 1 Step 3; it removes `src/gen/config.*`, waits for the 1-minute load under 2.0 or `PB_BUILD_MAX_LOAD`, builds from the working tree under `MemoryMax=10G`, one row per build in `po-raw/builds.tsv`). `PB_BUILD_MAX_LOAD=12` only for development builds, never for one whose timing is measured. One heavy job at a time; before a long run check `pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg`. Kill by PID only, never `pkill -f`/`pgrep -f`; no foreground `sleep`. `ulimit -c 0` in every script. Valgrind only in podman.
- **Prefixes** under `<MoarVM>/.superpowers/pb/`, equal-length names within a comparison, each rebuilt at the tree being compared:

  | Name | Options | Used by |
  |---|---|---|
  | `po-r-base` | default (before Task 4 the default is VMArray, P6int, P6num, P6str in Zig, P6opaque in C) | Tasks 1-3: the C build, each fix and its parent |
  | `po-r-asan`, `po-r-dbug` | `-Dasan=true`; `-Doptimize=debug` | Task 1 probes |
  | `po-f-base` | `-Dzig-reprs=false` | the mirror rule's pair (spec 1.4), unit runs |
  | `po-c-base`, `po-c-orcl`, `po-c-asan` | `-Dzig-reprs=VMArray,P6int,P6num,P6str`; with `-Dgc-debug=1`; with `-Dasan=true` | the control (Tasks 4-7) |
  | `po-o-base`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque`; with `-Dgc-debug=1`; with `-Doptimize=safe -Dstrip=false`; with `-Ddebug-helpers=true` | the head (Tasks 4-7) |

  Scripts reach a side through `LD_LIBRARY_PATH=<P>/lib`. The runner is the P6 family's (`.superpowers/p6/runner`, through the symlink `/tmp/claude-1000/tune-zig-prefix`), checked in Task 1. If a fix makes the runner's precompiled files unreadable, that is a finding: stop and report.
- **The held-back line (R11, spec 3.1).** From Task 4 Step 3 to Task 7 Step 6 the line `src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c` in `[zig-reprs]` of `build/sources.list` is in the working tree and nowhere else. Every build record of that span names "`<commit>` + the held-back line"; the ledger records the line's state at every hand-back. `git -C <MoarVM> diff --stat` shows exactly that one line before every commit and every evidence build of the span.
- **Measurement:** interleaved rounds, rotated side order, medians of five runs per round, spread as the min and max of round medians, load recorded before every run, nothing judged from one run. Spectest recipe: `TEST_JOBS=24 python3 tools/bench/timev.py <out>.time make -o spectest_update spectest` in the rakudo checkout, roast fetched and detached at `origin/master` before a comparison (the same commit for all its runs, recorded), `.precomp` removed before each run, order base head head base base head.
- **Hygiene:** `zig fmt --check src/zig build.zig build/zig tools/zig` clean; `sh -n` on touched shell; `python3 -m py_compile` on touched Python; test output pristine. Exports: `nm -D --defined-only <P>/lib/libmoar.so | awk '{print $3}' | sort`.
- **Commit messages:** imperative subject, a body with the reasoning, then the attribution lines exactly as the dispatching session gives them.

## Review Focus

1. **A crafted precompiled file.** A row with a NULL class key, a NULL name, a box slot holding a REPR compose would not put there, a non-inlined flattened slot, a 0-byte flattened slot on a read-aside. Expected: refused in the reader's first pass with the message the amendment gives, nothing allocated left behind (ASan clean). Tasks 2 and 4.
2. **Unsigned values at the edge.** `0`, `2**31 - 1`, `2**31`, `2**63 - 1`, `2**63`, `2**64 - 1` through `box_u` and `unbox_u`/`decont_u`, and `-1`, `-2**31`, `-2**63`, `-2**64` into uint, specialised and not. Expected: the same value or the same exception on every setting (R13, X12). Tasks 2, 3 and 5.
3. **A replaced body.** `does` many times on one object, a collection between each (the replaced body freed at a safepoint), then reads of every attribute kind, with and without the specialiser; a repossessed STable over a stub that already has objects. Expected: the values read back; OB81's refusal. Tasks 2-5.
4. **REPR data as compose and the reader build it.** The same types built by compose and by deserialization, compared field by field between C and Zig, NULL exactly where the C has it (R8). Task 4 (twin tests).
5. **The hook's arms.** Each arm reached by a census program, its instructions and comments identical to the C's. Task 5.

---

### Task 1: Branch, the tools, and the interlude's records

**Files:**
- Create: `traces/llm/bench/po-raw/build.sh` (a copy of `pb-base-raw/build.sh` with `builds.tsv` and `builds.log` under `po-raw/`), `traces/llm/bench/po-prefixes.md`
- Create: `traces/llm/bench/ob-repro/P6O-<item>/` (one per candidate of spec 1.1: `P6O-OB79`, `P6O-OB80`, `P6O-OB116`, `P6O-X1` ... `P6O-X10`, `P6O-X11-<function>` per site, `P6O-X12`, `P6O-L`, `P6O-OB67`, `P6O-OB81`, `P6O-M10`, `P6O-dump-leak`), each with its program, a `run.sh` and the outputs
- Modify: `traces/llm/bench/cfix-open-bugs.md`
- Create: `traces/llm/bench/po-interlude.md`; Modify: this plan (the amendment, Step 7)

**Interfaces:**
- Produces: the prefixes `po-r-base`, `po-r-asan`, `po-r-dbug`, `po-f-base`; a register entry per item; the amendment.

- [ ] **Step 1: Branch.** `git -C <MoarVM> checkout -b zig-p6opaque zig-hash-engine`; `git -C <MoarVM> rev-parse --short HEAD` is `0db6c385c`.
- [ ] **Step 2: The runner.** Record the commits of nqp and rakudo (`git -C <nqp> rev-parse --short HEAD`, `git -C <rakudo> rev-parse --short HEAD`) and of roast; `/tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)'` and `<rakudo>/rakudo-m -e 'say 42'` print 42. Otherwise rebuild as `p6-prefixes.md` describes and record it. Into `po-prefixes.md`.
- [ ] **Step 3: The build script.** Copy `pb-base-raw/build.sh` to `po-raw/build.sh` and change only the record destination; `sh -n` clean. Build `po-r-base`, `po-r-asan`, `po-r-dbug`, `po-f-base`; record each row and the export count of `po-r-base`.
- [ ] **Step 4: Read `P6opaque.c` end to end** at `0db6c385c` with the candidate table of spec 1.1 beside it. A candidate whose site or description is wrong is corrected in `po-interlude.md`; a new candidate found while reading is added to the table there and given a probe.
- [ ] **Step 5: One probe per candidate.** Each probe's `run.sh` runs its program on `po-r-base`, `po-r-asan` and `po-r-dbug` (and, where the specialiser matters, with `MVM_SPESH_BLOCKING=1` and with `MVM_SPESH_DISABLE=1`), writing one output file per build and setting; a crafted precompiled file is built by the probe from a real one, with the edit described in its header. The M10 probe runs after OB81's fix (Task 2), not here; here it records whether a non-mixin object with a replaced body can be built at all.
- [ ] **Step 6: Register.** One entry per item in `cfix-open-bugs.md` (new OB numbers continue the register; OB67, OB79-OB81, OB116 get state rows), each with the probe's path and what it showed: reproduced (with the output) or not. Use the register's lookup-before-`setstate` pattern (rows with fewer than six `|` parts are state rows).
- [ ] **Step 7: The amendment.** Append to this plan, under Task 2, a table with one row per fix: item, root cause, the files changed, the unit row (file, test name, input, the exact message or value expected), and the expected differences of its before/after comparison. Candidates that did not reproduce, that a Rakudo or NQP test relies on, or whose fix has more than one defensible shape are listed separately with the evidence. **Stop: the amendment goes to the author through the controller; Task 2 starts only with it approved.**
- [ ] **Step 8: Commit** (traces: probes, register, `po-interlude.md`, `po-prefixes.md`, `po-raw/`, this plan; then the MoarVM pointer).

### Task 2: The interlude's fixes

**Files** (the amendment's rows decide which; this is the bound):
- Modify: `src/6model/reprs/P6opaque.c`, `src/6model/reprs/P6bigint.c`, `src/6model/containers.c`, `src/6model/serialization.c`
- Modify: `src/core/oplist`; regenerated and committed: `src/core/ops.h`, `src/core/ops.c`, `src/core/oplabels.h`, `lib/MAST/Ops.nqp` (`tools/lib/MAST/Ops.rakumod` regenerated, never added)
- Modify: `src/core/interp.c`, `src/spesh/facts.c`, `src/jit/graph.c`, `src/jit/x64/emit.dasc` (and `src/spesh/optimize.c` only under an M10 ruling)
- Modify (the mirror rule, only as the amendment lists): `src/zig/6model/reprs/P6int.zig`, `P6num.zig`, `P6str.zig`, `VMArray.zig`, files in `src/zig/6model/reprs/p6/` and `vmarray/`
- Modify: `src/zig/6model/test/p6opaque_test.zig`, `src/zig/6model/test/serialization_demand_test.zig`, `src/zig/6model/test/serialization_unwind_test.zig`
- Modify: `traces/llm/bench/cfix-open-bugs.md`, `traces/llm/bench/po-interlude.md`

**Interfaces:**
- Produces: the ops `sp_fastbox_bu .s w(obj) uint16 sslot uint16 r(uint64) :pure`, `sp_fastbox_bu_ic .s w(obj) uint16 sslot uint16 r(uint64) int16 :pure`, `sp_p6oget_bu .s w(int64) r(obj) uint16 :pure` (operand forms of `sp_fastbox_u[_ic]` and `sp_p6oget_bi`), appended after the last line of `src/core/oplist`. `sp_fastbox_bu` stores a value up to `2**31 - 1` as a small integer, a larger one as an `mp_int` from the uint64 (`MVM_p6bigint_store_as_mp_int`'s unsigned sibling, added to P6bigint.c if none exists). `sp_p6oget_bu` throws "Cannot unbox negative bigint into native unsigned integer" for a negative value and returns the uint64 otherwise.
- Produces: the C reference commit (Step 6).

- [ ] **Step 1: Per fix, in the amendment's order** (OB79/OB80, X5 and L, X10 in the reader; X12; OB116; X4; X1-X3, X6-X9 and the X11 sites as reproduced; the dump's leak; OB67; OB81): write the unit row; run `zig build unit-test` on the parent; it fails as the amendment says.
- [ ] **Step 2: Fix.** One commit per root cause. For the new ops: edit `oplist`, run `raku tools/update_ops.raku` in `<MoarVM>`, check that `git -C <MoarVM> diff --stat` shows only the expected generated files and that no existing `MVM_OP_*` number changed (`git diff src/core/ops.h | grep '^-#define MVM_OP_'` is empty); then interp.c, facts.c, graph.c and emit.dasc as for the `_bi` forms. Mirror any shared Zig in the same commit.
- [ ] **Step 3: Verify per fix.** The row passes; `zig build unit-test` passes in the selections default and `false`; the fix commit against its parent on `po-r-base` (rebuilt at each): `diff.sh --programs=all` and the KB2/KB3 rows (`traces/llm/bench/ob-repro/KB2-repossession/`, `KB3-p6opaque/`) differ exactly as the amendment's expected-differences list says. After a new op: nqp `make test` passes under `po-r-base` (the regenerated `lib/MAST/Ops.nqp`).
- [ ] **Step 4: M10.** After OB81's commit, run `P6O-M10` on `po-r-base`. No route to a non-mixin replaced body: register M10 closed by OB81. A route: stop and report the fix shapes (spec 1.2) to the author.
- [ ] **Step 5: Record** each fix in `po-interlude.md` (commit, row, comparison, the register's state row).
- [ ] **Step 6: The C reference.** At the last fix: rebuild `po-r-base`, `po-f-base`; KB2/KB3 rows; nqp and Rakudo `make test` through `ob-repro/maketest-driver.sh` re-pointed at `po-r-base`; the spectest (two runs, latest roast); record the commit as the C reference in `po-interlude.md`. Any new failure against `0db6c385c` (built as `po-r-base` at that commit for this comparison) stops the task for a report.
- [ ] **Step 7: Commit** (traces, then the MoarVM pointer).

### Task 3: The C baseline

**Files:**
- Create: `tools/bench/repr/p6opaque-attrs.nqp`, `p6opaque-autoviv.nqp`, `p6opaque-box.nqp`, `p6opaque-mixin.raku`, `p6opaque-serial.nqp`, `p6opaque-errors.nqp`
- Modify: `tools/bench/repr/diff.sh`, `tools/bench/repr/README.md`, `tools/bench/repr/spesh-census.py`
- Create: `src/zig/6model/test/p6opaque_vtable_c.tsv`, `src/zig/6model/test/p6opaque_vtable_intended.tsv`
- Modify: `src/zig/test/layout_probe.c`
- Create: `traces/llm/bench/po-base.md`, `po-raw/base/`

**Interfaces:**
- Produces: `diff.sh --programs=p6opaque [--settings="<list>"]`; `--settings` values `spesh`, `nospesh`, `spesh-async`, `nojit` (spec section 2), default `spesh nospesh`; the existing exit codes. With the default settings and `--programs=vmarray|p6|all`, the output files are byte-identical to today's (checked in Step 4).
- Produces: `spesh-census.py SPESH_LOG PROGRAM_FILE [--ops=p6opaque]`; without `--ops`, byte-identical output to today's.
- Produces: layout probes `p6opaque_body_size`, and one `p6opaque_<struct>_<field>_offset` per field of `MVMP6opaqueBody`, `MVMP6opaqueREPRData`, `MVMP6opaqueNameMap`, plus each struct's size, in the naming of the existing probes.

- [ ] **Step 1: The programs,** as spec section 2 lists them. Every output line is `<case name>: <result>`; a caught exception prints `<case name>: DIED <message>`; each program exits 0 with nothing on stderr; nothing printed varies from run to run (the atomics case prints only the final total). Each specialised case runs in a loop of at least 100,000 iterations whose result is a checksum. Review Focus 2 and 3 values. `p6opaque-errors.nqp` reaches every `MVM_exception_throw_adhoc` site of `P6opaque.c` that a program can reach; the record lists the unreachable ones and why.
- [ ] **Step 2: `diff.sh`:** the `p6opaque` set (its program list, `serial_programs="p6opaque-serial"`, the census list = every p6opaque program but the serial one, the same-setting list = the same), the `command_of`, `serial_source_of`, `census_source_of` arms, and `--settings`. `--programs=all` is unchanged. `README.md` describes both. `sh -n` clean.
- [ ] **Step 3: `spesh-census.py --ops=p6opaque`** adds `const_i64`, `const_n64`, `const_s` to the kept instructions.
- [ ] **Step 4: Unchanged for the old sets.** On `po-r-base` against itself, `diff.sh --programs=all` before and after Steps 2-3 (the scripts at the parent commit, from `git show`, against the new ones): every output file identical.
- [ ] **Step 5: Repeatability on the C reference.** `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit" --base=po-r-base --head=po-r-base` exits 0, run twice.
- [ ] **Step 6: The vtable dump** with `dumpOps` from `po-r-base` (P6opaque is C), as `p6int_vtable_c.tsv` was recorded; `p6opaque_vtable_intended.tsv` holds the one row `spesh null` for Task 4, in the same format.
- [ ] **Step 7: The layout probes** in `layout_probe.c`; `zig build unit-test` passes (the probes compile; their test comes in Task 4).
- [ ] **Step 8: Record** in `po-base.md` (the nqp and Rakudo used, every repeat, the coverage list of hook arms and error sites each program reaches). **Step 9: Commit.**

### Task 4: P6opaque in Zig, everything but the hook

**Files:**
- Create: `src/zig/6model/reprs/P6opaque.zig`; `src/zig/6model/reprs/p6opaque/layout.zig`, `compose.zig`, `serial.zig`, `body.zig`, `attrs.zig`, `box.zig`, `delegate.zig`
- Modify: `src/zig/moar.zig` (`allocZeroed`), `src/zig/root.zig` (the import), `src/zig/6model/repr_test.zig` (header 3-5), `src/zig/6model/test/p6opaque_test.zig`
- Working tree only: `build/sources.list` (the held-back line)
- Create: `traces/llm/bench/po-port.md`, `traces/llm/bench/po-raw/unit.sh`

**Interfaces:**
- Consumes: `repr.Ops`, `p6/shared.zig` (`exportSymbols`, 551), `moar.mvm_allocator`, `moar.freeAtSafepoint`, `moar.worklistAdd`, `moar.assignRef`; the C reference's records.
- Produces: `pub fn allocZeroed(byte_count: usize) [*]u8` in `src/zig/moar.zig` (over `c.MVM_calloc(1, byte_count)`; a doc comment says it is for REPR data the C allocates with `MVM_calloc`).
- Produces: exports `MVMP6opaque_initialize` and the six functions of `P6opaque.h` 137-144, checked at comptime against translate-c's externs, as `VMArray.zig` checks its own. The `spesh` slot NULL. `test_table` for the twin tests.
- Produces: `po-raw/unit.sh <output dir> [<extra options>]`: `zig build unit-test --summary all` per selection `false`, `VMArray,P6int,P6num,P6str`, `VMArray,P6int,P6num,P6str,P6opaque`, `P6opaque`, from `kb-final-fixes-raw/unit.sh` (one log per selection, `unit.tsv`).

- [ ] **Step 1: Failing tests** in `p6opaque_test.zig`: header rewritten (P6opaque is C or Zig by selection); the twin tests (spec 3.8) for compose (one type per attribute kind, with single and multiple inheritance, box targets of each primitive, positional and associative delegates, and each of compose's refusals in a child), the REPR-data reader (each type of the compose cases serialized and read back, and the crafted rows of Review Focus 1 in a child), the attribute, box and delegate functions on those types, `copy_to`, `change_type`; REPR data compared field by field, NULL where the C has it; the vtable test (`p6opaque_vtable_c.tsv` with `p6opaque_vtable_intended.tsv` applied, then exact); the layout-probe test (each probe against translate-c's `@offsetOf`/`@sizeOf`, as `p6int_test.zig` 210-229). Run `po-raw/unit.sh`: fails to compile.
- [ ] **Step 2: Implement** spec 3.2-3.7. The NULL table (per field, per path: compose, the reader, the exchange) is written from the C into `P6opaque.zig`'s header comment first, then followed.
- [ ] **Step 3: The held-back line.** Add it to `build/sources.list` in the working tree (not committed); add the import to `src/zig/root.zig` (committed). Build `po-c-base` and `po-o-base`. `LD_LIBRARY_PATH=<po-o-base>/lib <runner nqp-m> -e 'say(42)'` prints 42 before anything else is run; on a crash, a `-Doptimize=debug` build gives the trace.
- [ ] **Step 4: Verify.** `po-raw/unit.sh` passes in its four selections, and with `-Doptimize=safe -Dstrip=false` (no panic; a panic is fixed or reported). The twin tests pass in the control selection. Exports of `po-o-base` equal `po-c-base`'s. nqp `make test` under `po-o-base` passes. `diff.sh --settings=nospesh --base=po-c-base --head=po-o-base` exits 0 for `--programs=all` and `--programs=p6opaque`. `zig fmt --check` clean.
- [ ] **Step 5: Record** in `po-port.md` ("`<commit>` + the held-back line", the results, lines of Zig and of tests, anything `repr.zig` needed, anything built differently from the spec). **Step 6: Commit** by path (`git diff --stat` afterwards shows only the held-back line).

### Task 5: The hook

**Files:**
- Create: `src/zig/6model/reprs/p6opaque/spesh.zig`
- Modify: `src/zig/6model/reprs/P6opaque.zig` (the `spesh` slot), `src/zig/6model/test/p6opaque_vtable_intended.tsv` (emptied), `src/zig/6model/test/p6opaque_test.zig`
- Create: `traces/llm/bench/po-spesh.md`

**Interfaces:**
- Consumes: the Zig name lookup (`attrs.zig`), `moar.OpInfoHead`, the pattern of `vmarray/spesh.zig`; the fixed C hook (with R13's arms).

- [ ] **Step 1: Failing tests:** the vtable test with the intended list empty fails (`spesh` is NULL).
- [ ] **Step 2: Implement** from the fixed C, arm by arm, each comment string byte for byte (spec section 2).
- [ ] **Step 3: Verify.** Rebuild `po-c-base`, `po-o-base`. `diff.sh --programs=all` and `--programs=p6opaque` with `--settings="spesh nospesh spesh-async nojit"` exit 0 (the census equal, line for line). `po-raw/unit.sh` passes. Review Focus 2 and 5 cases reached (the census lists each arm).
- [ ] **Step 4: Record** in `po-spesh.md`. **Step 5: Commit.**

### Task 6: The dump, `-Ddebug-helpers` and the Perl pass-through

**Files:**
- Create: `src/zig/6model/reprs/p6opaque/dump.zig`
- Modify: `build/zig/options.zig` (the option, help text, test), `build/zig/zigimpl.zig` (the `zig_options` field, 67-76), `build.zig` (the repr-test root's options, 127-133 and 165), `src/zig/root.zig` (`if (zig_options.debug_helpers) _ = @import("6model/reprs/p6opaque/dump.zig");`), `src/zig/6model/test/p6opaque_test.zig` (the dump test, compiled only with the option), `Configure.pl` (`-Ddebug-helpers=true` in `zig_build_flags` with `--debug`, 869-874)
- Modify: `traces/llm/bench/po-spesh.md`

**Interfaces:**
- Produces: `-Ddebug-helpers=<bool>`, default false; `MVM_dump_p6opaque(tc, obj)` exported only with it.

- [ ] **Step 1: Failing test:** the dump on a mixed-in object with one attribute of every kind and a nested object (and a cycle), captured from stderr in a child; expected: the text the C's `dump_p6opaque` (2850-2969) prints for that object, written into the test from the C's format strings and confirmed once by `call MVM_dump_p6opaque(tc, obj)` under gdb on a scratch Perl `Configure.pl --debug` build (C P6opaque, `DEBUG_HELPERS` defined; recorded in `po-spesh.md`, the scratch prefix removed), byte for byte.
- [ ] **Step 2: Implement.** The dump's leak is not ported (the C was fixed in Task 2).
- [ ] **Step 3: Verify.** Build `po-o-dbgh`; `zig build unit-test -Ddebug-helpers=true -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` passes; `nm -D --defined-only` of `po-o-dbgh` is `po-o-base`'s plus `MVM_dump_p6opaque`. A Perl `perl Configure.pl --debug --zig=/usr/bin/zig --prefix=<scratch>` build of the tree exports `MVM_dump_p6opaque`; the scratch prefix is removed afterwards.
- [ ] **Step 4: Record. Step 5: Commit.**

### Task 7: The gate

**Files:**
- Create: `traces/llm/bench/po-evidence.md`, `po-raw/evidence/`, the drivers `po-raw/oracle-driver.sh`, `po-raw/spectest-driver.sh`, `po-raw/maketest-driver.sh` (from the P6 and ob-repro ones)
- Modify: `build/sources.list` (Step 6 only)

**Interfaces:**
- Consumes: every prefix of the control and head rows, rebuilt at one tree (the tip + the held-back line), recorded in `po-prefixes.md`.

- [ ] **Step 1: Rebuild** `po-c-base`, `po-c-orcl`, `po-c-asan`, `po-o-base`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base` at the tree.
- [ ] **Step 2: Run each row of spec 4.1** with its tool and write its result and pass condition into `po-evidence.md` as it completes: differential and census; exports; `po-raw/unit.sh` (and on `-Doptimize=safe`); the dump test; `oracle.sh` (group a, 8 cells, as `p6-oracle-driver.sh`); nqp and Rakudo `make test`; the spectest (six runs); `cleanup.sh --runs=20` and `--stress --runs=20` on `po-c-base` and `po-o-base`; the Perl `--zig` build and its nqp `make test`; ASan on `po-c-asan` over the p6opaque programs and nqp `make test`; valgrind in podman on `po-o-safe` over the p6opaque programs; the cost row (instructions per kind under `perf stat`, spesh off and on; then wall and RSS over eight layouts a side by `p6-bench-layouts-raw/build-all.sh`'s method).
- [ ] **Step 3: On a failing row:** a hunt (spec 4.2): each hypothesis written in `po-evidence.md` before its build or probe, with the result. Three refuted: stop, report as 4.2 says, and hand the per-slot table question to the author (4.3). A placed cause is fixed (in the C and the Zig alike if it is a C bug, under the standing rule) and the affected rows re-run.
- [ ] **Step 4: The gate passes** when every row with a condition passes; the cost row is recorded.
- [ ] **Step 5: Record** the outcome table in `po-evidence.md`.
- [ ] **Step 6: Commit the held-back line** (`build/sources.list`) as its own commit, then `git -C <MoarVM> diff --stat` is empty; a default build of that commit equals `po-o-base`'s exports. Commit the records.

### Task 8: Docs and the whole-branch review (controller)

**Files:**
- Modify: `docs/zig-build.md` (P6opaque in the REPR list and the selection examples; `-Ddebug-helpers`; the line at 1207; "Adding the next REPR", 1318, with what this campaign found), `tools/bench/repr/README.md`
- Modify: the spec (an `Errata` section), this plan (`Outcome`)
- Create: `traces/llm/bench/po-final-review.md`, `traces/llm/bench/po-ledger.md`

- [ ] **Step 1: Docs** as listed.
- [ ] **Step 2: Whole-branch review** (Opus) of `zig-hash-engine..zig-p6opaque` and the traces range against the spec: the constraints above, the standing rule, the NULL table against the C, every record's arithmetic.
- [ ] **Step 3: The comprehension check** (Opus, a fresh agent given only `src/zig/6model/reprs/P6opaque.zig` and `src/zig/6model/reprs/p6opaque/`): for each comptime construct, what it produces; a wrong or missing answer is a documentation finding.
- [ ] **Step 4: Fix wave** for every Critical and Important finding and the documentation findings; a scoped re-review. The task ends when every finding is fixed or ruled on by the author.
- [ ] **Step 5: Preserve** the ledger and the review as `po-ledger.md` and `po-final-review.md`; report to the user with the Outcome table and the cost record. No merge, no push.
