# Fixing the bugs the Zig REPRs reproduce: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Take out of the port, in the C and in the Zig alike, every bug the owner ruled a bug among the behaviours the P6 family and VMArray ports reproduce; show each fix by itself; keep the C-REPR build and the Zig-REPR build identical in behaviour.

**Spec:** `traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md` (areas A to G, the five rulings, and the section "Amendments after task 1", which overrides the rest where they differ: the flag is a byte of `MVMSTable`, a type read from a file counts as composed and used, area H is dropped, area G is OB11 alone). Executors read it in full before their task, with `traces/llm/bench/p6-differences.md`, the entries OB11, OB28, OB30 and OB36 of `cfix-open-bugs.md`, and rows 22c and 31b of `va-kind-differences.md`.

**Tech stack:** Zig 0.17.1; nqp and rakudo in the checkouts above MoarVM; `tools/bench/repr/diff.sh`; the P6 family's drivers and records in `traces/llm/bench/p6-*` as templates (`p6-prefixes.md` for the build recipe and the runner, `p6-suites.md`, `p6-spectest.txt`, `p6-cleanup.md`).

## Global Constraints

- Branch `zig-ported-bugs` from `zig-hash-engine` at d5d1e811f or later (the pointer commit for this plan), in the main checkout `/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM`. **No git worktrees.** Address every repository with `git -C <absolute path>`. Records go in the `traces/` submodule under `llm/bench/pb-*`; commit there first, then the pointer commit in MoarVM. Never add `.superpowers/` or `tools/lib/MAST/Ops.rakumod`. No `git stash`, `reset --hard`, `checkout --` or `clean`. Nothing is pushed; nothing is merged.
- **Models (the owner, 2026-12-06):** implementers Fable, every reviewer Opus.
- **The owner's rule:** "no detected bug should ever by ported to Zig intentionally." A defect met on the way that is not in the spec's areas is entered in `cfix-open-bugs.md`, is not reproduced in new Zig code, and is reported; it is fixed here only if it lies in the lines an area rewrites. Whether something is a bug or behaviour callers rely on is not the implementer's call when it is unclear: report it.
- **C first, then Zig.** One C commit per root cause, self-contained, with a message that says what was wrong, what the code does now, and what text or behaviour changes; then the Zig commit. The C files changed are the ones an area names. `src/zig/6model/repr.zig` is not expected to change.
- **What may change in C headers:** `MVMSTable` in `src/6model/6model.h` gains one byte in its tail padding (the "in use" flag; the struct's size does not change, and a comptime assert pins that), and the REPR data structs of P6int and P6num gain the "composed" marker. Every other layout is unchanged. The serialization format is unchanged; a fix that seems to need a format change stops the task.
- **Outside the REPR files** only what the spec names: `src/6model/6model.h` (the flag), `P6opaque.c` (area E, and setting the flag where a slot is laid out from a type), `src/spesh/args.c` (the flag where the slurpy array's fast allocation is emitted).
- **Evidence before code.** For each area the reproduction program and the expected-differences list exist (Task 1) before the fix is written. A line of a differential program that changes and is not on a list is a finding, reported, not added to the list silently.
- **Names:** explicit variable names in snake_case in new and touched code.
- **Builds:** `rm -f src/gen/config.h src/gen/config.c src/gen/config.o` before every `zig build`; 1-minute load under 2.0 before every build, test run or benchmark round; everything that can grow under `systemd-run --user --scope -q -p MemoryMax=10G <cmd>` (the spectest under 24G); one job at a time; kill by PID only, never `pkill -f`/`pgrep -f`; no foreground `sleep`.
- **Prefixes** under `<MoarVM>/.superpowers/pb/`, equal-length names:

  | Name | Commit | Options |
  |---|---|---|
  | `pb0-c4`, `pb0-c3`, `pb0-zz` | the branch's start | `-Dzig-reprs=false`; `-Dzig-reprs=VMArray`; default |
  | `pb1-c4`, `pb1-c3`, `pb1-zz` | the tip (Task 5) | the same three |
  | `pb1-sf` | the tip | default with `-Doptimize=safe -Dstrip=false` |
  | `pb1-cs`, `pb1-zs` | the tip | `-Dzig-reprs=false` and default, each with `-Dgc-debug=1 -Dnursery-size=524288` |
  | `pbt-*` | a task's own commits | scratch, removed at the end of the task |

  The runner is the P6 family's (`.superpowers/p6/runner`, reached through the symlink `/tmp/claude-1000/tune-zig-prefix`; `p6-prefixes.md`). If a fix makes the runner's precompiled files unreadable, that is a finding: stop and report.
- **Spectest:** latest upstream roast (`git -C <rakudo>/t/spec fetch origin`, `checkout --detach origin/master`, the commit recorded), the same commit for both sides, `make -o spectest_update spectest`.
- **Hygiene:** `zig fmt --check src/zig build.zig build/zig tools/zig` clean; `sh -n` on touched shell; exports compared with `nm -D --defined-only`.
- **Commit messages:** imperative subject, a body with the reasoning, then the attribution lines exactly as the dispatching session gives them.

## Review Focus

1. **A fix on one side only.** Expected: for every area that has a Zig side, the C and the Zig do the same after it; `diff.sh` between the builds exits 0.
2. **A compose that throws.** Expected after area A: the type is exactly as before the call (width, signedness, storage spec), whichever read or check threw, in compose and in the deserializer.
3. **A refusal that fires where it should not.** Areas D and G refuse composes. Expected: no refusal anywhere in the nqp build, the Rakudo build, the suites or the spectest; a type read from a precompiled file behaves as the mechanism note says.
4. **The flag and the paths around the REPR.** Expected: after an object of a type exists by any path (the REPR's `allocate`, a specialised allocation, a fast box, deoptimisation), a compose that would change the type is refused.
5. **Sizes.** Expected after area E: a class with 1-, 2- or 4-bit integer attributes has one byte for each, at compose and after deserialization alike; no other class changes size.
6. **Lists written from the definition.** Expected: each expected-differences list predates its fix's diff (commit order shows it), and the final comparison matches the lists exactly.

---

### Task 1: Branch, controls, base readings, surveys, reproductions

**Files:** new records `traces/llm/bench/pb-base.md`, `pb-survey.md`, `pb-mechanism.md`, `pb-expected/<area>.tsv`, `ob-repro/PB-<area>-*.nqp` (or `.raku`); no library change is committed.

- [ ] **Step 1: Branch and builds.** Create `zig-ported-bugs`. Build `pb0-c4`, `pb0-c3`, `pb0-zz`. Record commit, options, export counts and library checksums in `pb-base.md`.
- [ ] **Step 2: Base readings on the start.** `diff.sh --programs=all` for `pb0-c4` against `pb0-zz` and `pb0-c3` against `pb0-zz` (exit 0 expected); `zig build test` in the three selections; nqp's suite and Rakudo's `make test` under `pb0-zz` (per-file verdict lists kept); one spectest run under `pb0-zz` at the latest roast (commit recorded; per-file list kept); the boxing benchmark's instruction counts per kind under `pb0-zz` (`perf stat`, one process per kind, both settings).
- [ ] **Step 3: Survey of allocation paths (ruling 1).** Every way an object whose REPR is P6int, P6num or VMArray comes to exist: the REPR's `allocate`, callers of `MVM_gc_allocate_object` that do not go through it, `sp_fastcreate` and the fast box instructions and where the specialiser emits them, deoptimisation's materialisation, serialization, cloning. For each: file and line, and whether a flag set in `allocate` plus one set where the specialiser emits the fast form covers it. `pb-survey.md`.
- [ ] **Step 4: Survey of composes (areas D and G).** By reading: every caller of `composetype` (and the C entry points behind it) in MoarVM's tests, nqp, Rakudo and roast that can reach one of the three REPRs. By a run: a scratch build (working tree only, not committed, removed afterwards) that logs each compose of such a type with whether the type was composed before and whether an instance existed; run it through the nqp build, the Rakudo build and Rakudo's `make test`. Report every second compose and every compose after instantiation with its call site.
- [ ] **Step 5: The mechanism note** (`pb-mechanism.md`): the proposed marker for "composed" and flag for "instantiated" for the three REPRs: which field, where set, what a type read from a precompiled file counts as and why, which files are touched (with the exact place in the specialiser), and what it costs on the allocation path. No code.
- [ ] **Step 6: Reproductions.** One program per area A to H that prints the bug. Run each on the three start builds; keep the outputs. Where an area has no Zig side (E), on `pb0-c4` and `pb0-zz` all the same.
- [ ] **Step 7: Expected-differences lists.** Per area, the whole lines of the differential programs' outputs that the fix will change, old and new, written from the spec's definition; and the new cases the differential programs should gain so that the fixed behaviour is compared between the builds from then on.
- [ ] **Step 8: Commit** records (traces, then pointer). Report.

**Stop and report:** a base `diff.sh` that does not exit 0; a compose in Step 4 that areas D or G would refuse; an allocation path in Step 3 the flag cannot cover in the proposed way.

**Controller, after Task 1's review:** rules on the mechanism note (and takes it to the owner if a path is not covered or a real caller would be refused) before Task 2 is dispatched.

### Task 2: P6int and P6num (areas A, B, C, D)

**Files:** `src/6model/6model.h` (the flag); `src/6model/reprs/P6int.c`, `P6int.h`, `P6num.c`, `P6num.h`; `src/6model/reprs/P6opaque.c` (only the lines that set the flag where a slot is laid out); `src/zig/6model/reprs/p6/int.zig`, `num.zig`, `shared.zig`, `P6int.zig`, `P6num.zig`; `src/zig/6model/test/p6int_test.zig`, `p6num_test.zig`, `repr_ops_test.zig`, `layout_probe.c`; `traces/llm/bench/cfix-open-bugs.md` (the entry for the race); `tools/bench/repr/p6int-diff.nqp`, `p6num-diff.nqp`, `p6-serial.nqp`, `p6-diff.raku`.

- [ ] **Step 0:** the minors of Task 1's review, and the records brought in line with the amendments: `pb-survey.md` (the native-call rows are CStruct and its kin, not boxes; test code does compare the `allocate` slot; U3's label), `pb-mechanism.md` (a dated note: the flag is in `MVMSTable`), `pb-expected/` (H's list emptied with the reason; `generate.py`'s unlisted assumption; the verdicts of PB-A 6f/6g and PB-H restated).
- [ ] **Step 1: Tests first.** Unit tests for the fixed behaviour of each area (a throwing compose leaves the type untouched, for each place it can throw; widths outside 16 bits refused with the value in the message; `unsigned` normalised; the deserializer's accepted widths and its order of read, check, allocate; the refusals of area D, including a first compose after an instance made by each path of the survey). Tests that pinned a bug are changed and listed in the record. They fail before the fix.
- [ ] **Step 2: Area A,** C commit then Zig commit. **Step 3: Area B.** **Step 4: Area C** (may share area A's deserializer commit; say so). **Step 5: Area D** with the marker and the flag as amended: the flag's commit first (the field, the three setters that concern P6int and P6num: their `allocate`, their emission sites, their `deserialize_repr_data`; and P6opaque's layout), then the refusal. The race is entered in the register.
- [ ] **Step 6: Differential programs.** Change the cases the lists name; add the new cases; remove nothing else.
- [ ] **Step 7: Verify** on a scratch pair (`-Dzig-reprs=VMArray` and default): each reproduction prints the fixed behaviour on both; `diff.sh --programs=p6` exits 0; the comparison with `pb0-zz` differs in the listed lines and no others; unit tests in three selections; exports; nqp's suite and Rakudo's `make test` with the verdict lists equal to the base's. Dead arms (area A's last bullet): removed only with the argument written down.
- [ ] **Step 8: Records and commit.** `pb-p6.md`; `p6-differences.md` gains a dated line per entry (fixed, with the commit); `cfix-open-bugs.md` OB30 and OB36. Report.

**Stop and report:** any refusal met in the nqp build, the Rakudo build or a suite; a need to change the serialization format; a changed line that is on no list.

### Task 3: P6str's `describe_refs` and P6opaque's sub-byte layout (areas F, E)

**Files:** `src/6model/reprs/P6str.c`; `src/zig/6model/reprs/p6/str.zig`, `P6str.zig`; `src/zig/6model/test/p6str_test.zig`, `p6str_vtable_c.tsv`; `src/6model/reprs/P6opaque.c`; `tools/bench/repr/p6int-diff.nqp`, `p6-diff.raku`.

- [ ] **Step 0:** the minors of Task 2's review.
- [ ] **Step 1: Area F.** Test first (the table has the slot; a heap snapshot of a program with P6str boxes shows the reference, on both builds); C commit; Zig commit; the pinned dump regenerated from the C table.
- [ ] **Step 2: Area E.** The three computations become one function (a commit that changes nothing, shown by `diff.sh` and the unit tests); then the fix in that function. Check what else reads an attribute's room or offset for a sub-byte integer (the hook, `deserialize_stable_size`, `MVM_p6opaque_attr_offset*`, the JIT's users of the offsets) and say for each why it needs no change or what changed.
- [ ] **Step 3: Verify** as Task 2 Step 7, with the sizes of Review Focus 5 printed by a differential case (a class with 1-, 2- and 4-bit attributes beside 8-bit neighbours: the neighbours keep their values; the object's size before and after), and a round trip through a precompiled file.
- [ ] **Step 4: Records and commit.** `pb-layout.md`; OB28's entry; the `CStruct.c` and `nativecall.c` divisions entered as open for the next campaign. Report.

### Task 4: VMArray (area G: OB11)

**Files:** `src/6model/reprs/VMArray.c`, `VMArray.h`; `src/zig/6model/reprs/vmarray/serial.zig`, `elements.zig`, `storage.zig`, `VMArray.zig`; `src/spesh/args.c` (the array's flag); `src/zig/6model/test/vmarray_*_test.zig`; `tools/bench/repr/vmarray-diff.nqp`, `vmarray-diff.raku`, `vmarray-serial.nqp`.

- [ ] **Step 0:** the minors of Task 3's review.
- [ ] **Step 1: Tests first** for OB11: a first compose after an instance made by each path (the slot, a stub STable's allocation, the REPR's fast allocation, the slurpy array's, a type read from a file); a first compose of an unused type still passes; a compose to an object array passes.
- [ ] **Step 2: Area G,** C then Zig: the array's `allocate`, its emission site, `src/spesh/args.c`, its `deserialize_repr_data`, then the refusal with the spec's message, after the sub-byte refusal. **Step 3:** rows 22c and 31b get reproductions kept as tests that they stay fixed (the existing PB-G and PB-H cases), nothing else.
- [ ] **Step 4: Verify** with the control `-Dzig-reprs=false`: reproductions, `diff.sh --programs=vmarray` exit 0 with an empty undefined-lines list, the comparison with `pb0-zz` against the lists, unit tests, exports, both suites.
- [ ] **Step 5: Records and commit.** `pb-vmarray.md`; `va-kind-differences.md` gets a dated note for rows 22c and 31b (fixed before this branch, with the commits); OB11's entry; `docs/zig-build.md`, "Fidelity to the C array". Report.

**Stop and report:** a refusal met in a build or a suite.

### Task 5: Evidence at the tip, records, docs

- [ ] **Step 0:** the minors of Task 4's review.
- [ ] **Step 1: Builds** `pb1-c4`, `pb1-c3`, `pb1-zz`, `pb1-sf`, `pb1-cs`, `pb1-zs` at one commit.
- [ ] **Step 2: Agreement.** `diff.sh --programs=all` `pb1-c4` against `pb1-zz` and `pb1-c3` against `pb1-zz`: exit 0, both settings. Exports equal between the builds; the change of the export list against the start explained.
- [ ] **Step 3: Start against tip.** The differential outputs of `pb0-zz` and `pb1-zz` differ in exactly the union of the lists. Every reproduction: bug on the three start builds, fixed on the three tip builds.
- [ ] **Step 4: Tests and suites.** `zig build test` in three selections; `unit-test` on the safe build; nqp's suite under `pb1-c4`, `pb1-zz`, `pb1-sf`; Rakudo's `make test` under `pb1-c4` and `pb1-zz`: verdict lists equal to the base's.
- [ ] **Step 5: Spectest,** one run under `pb1-zz` at the roast commit of Task 1 if it is still the latest, otherwise both sides again at the latest. Files and verdicts equal to the base's; a file that differs is run three more times a side. Wall and RSS recorded, no bar.
- [ ] **Step 6: Full cleanup.** `cleanup.sh --runs=20` on `pb1-c4` and `pb1-zz`; `--stress --runs=100` on `pb1-cs` and `pb1-zs`. A crash with OB13's signature is counted, with its core's two thread traces, against the control's.
- [ ] **Step 7: Instruction counts** of the boxing benchmark per kind, `pb0-zz` against `pb1-zz`, both settings; a kind that rises is explained by the lines a fix added.
- [ ] **Step 8: Records, docs, Outcome.** `pb-evidence.md` (index); the register and the two difference records complete per entry (fixed with commit, kept by ruling with date, moved to the next campaign); `docs/zig-build.md`; this plan's Outcome table; the list of C commits that are upstream candidates, with the PR each would be. Commit. Report.

**Stop and report:** any gate that does not hold.

### Task 6: Final whole-branch review and hand-back (controller)

- [ ] **Step 1: Whole-branch review** (Opus) of `zig-hash-engine..zig-ported-bugs` and the traces range against the spec and the Review Focus.
- [ ] **Step 2: Fix wave** for Critical and Important findings; scoped re-review.
- [ ] **Step 3: Preserve** the ledger and the reviews as `traces/llm/bench/pb-ledger.md` and `pb-final-review.md`; report to the owner with the Outcome table. No merge, no push.

## Outcome

(Filled in at Task 5 Step 8, 2026-12-07, before the final review of Task 6. Six prefixes `pb1-*` built at
MoarVM `2b8dab957`, the tip of `zig-ported-bugs` for code; start builds `pb0-*` at the branch's start.
Control is the build with the C REPRs (`-c4`, and `-c3` with only the box REPRs in C), head the default
build (`-zz`). Roast `9d4a9873ce59181809ab05b9b60995bbcb9d1430` (origin/master when fetched on 2026-12-07;
it had moved by one commit since the base, so both sides of the spectest were run again). The index of
every gate, with its raw files and the task's departures, is `traces/llm/bench/pb-evidence.md`; the section
numbers below are its sections. **No gate misses.** One full-cleanup run crashed, on the head, with OB13's
signature: counted, as the acceptance line has it.)

| # | goal or acceptance line | result | the numbers | record |
|---|---|---|---|---|
| G1 | Every entry ruled a bug is fixed in C and in Zig | **PASS** | areas A, B, C, D, E, F, G fixed in ten C commits; the eight in P6int, P6num, P6str and VMArray each have a Zig twin, the two in P6opaque (area E) are in C alone, which both builds share; area H dropped by the owner's ruling (amendment 3); every reproduction says "fixed" on the C builds and on the Zig build | `pb-p6.md`, `pb-layout.md`, `pb-vmarray.md`; section 4 |
| G2 | The two builds still agree | **PASS** | `diff.sh --programs=all` exit 0, both settings, for both pairs | section 2 |
| G3 | Each fix shown by itself; the start and the end differ in exactly the lists' lines | **PASS** | 376 listed lines, 376 changed, 0 findings; new cases 0 problems; 25 reproduction rows a build | sections 3, 4 |
| G4 | Each C fix one commit per root cause, fit for an upstream PR | **PASS** (by reading, and a textual apply check on upstream's tree; nothing was built against upstream) | ten C commits in five proposed PRs; two of the five depend on another (the refusals on the width checks; the array's on the STable byte and on #2081) | `pb-upstream-candidates.md`, `pb-evidence-raw/upstream/` |
| G5 | The register and the two difference records say, per entry: fixed, kept by ruling, or open for the next campaign | **PASS** | OB1 to OB45 one row each; C1 to C9 and D1 to D15; the three rows of the array's record | `cfix-open-bugs.md` ("State of every entry..."), `p6-differences.md`, `va-kind-differences.md` |
| A1 | `diff.sh --programs=all`, C REPRs against default, and `-Dzig-reprs=VMArray` against default: exit 0, both settings | **PASS** | exit 0 after 444 s and 446 s; "identical", cross-read and census included; no line undefined in C | section 2 |
| A2 | Start's default build against the tip's: exactly the expected-differences lists | **PASS** | p6int 256, p6num 77, p6-serial 29, p6-serial-read 14 lines changed, all listed and to the listed text; 0 removed; added lines all named | section 3 |
| A3 | Every reproduction: the bug at the start, fixed at the tip | **PASS** | PB-A to PB-G with both PB-D and both PB-G, PB-E-object-sizes, OB28, OB30: the bug on `pb0-c4`, `pb0-c3`, `pb0-zz`, fixed on `pb1-c4`, `pb1-c3`, `pb1-zz`; PB-H (dropped area) fixed on all six; OB44 (open) rows as at the start | sections 4, 5 |
| A4 | Unit tests in the three selections and in the safety-checked build; exports equal | **PASS** | 308 of 320 passed, 12 skipped, four times; repr-test 130 of 130; no panic; 3037 exports in each of the four plain builds and 3039 in the two gc-debug builds (corrected 2026-12-07 after the final review), the list unchanged against the start (nothing a fix adds is exported) | sections 6, 1 |
| A5 | nqp's suite and Rakudo's `make test`: names and verdicts as at the start | **PASS** | nqp 150 files, 13,746 tests, PASS under `pb1-c4`, `pb1-zz`, `pb1-sf`; Rakudo 600 files, the base's one failing file (OB15a) under `pb1-c4`, `pb1-zz`; five lists `cmp` equal to the base's | section 7 |
| A6 | Spectest, latest roast, one run a side: the same files and verdicts | **PASS** | 1,365 files, the two verdict lists byte-identical; both sides fail `S03-sequence/misc.t`, whose new test (the one roast commit since the base) needs a newer Rakudo; wall 1.009, RSS 0.995 | section 9 |
| A7 | Full cleanup as in the P6 family; OB13's signature counted against the control | **PASS** | plain 60 of 60 a side; `--stress` control 300 of 300, head 299 of 300: `blocked.nqp` run 93, OB13's signature (both thread traces in the record); a second round 300 and 300; no other crash | section 10 |
| A8 | Instruction counts per kind, start against tip, recorded; no bar | **recorded** | `box_i`, `box_u`, `box_n` +0.26 % to +0.36 % in both settings: one instruction per call of the box REPRs' new `allocate`; the other 26 benchmark kinds within 0.01 %, `startup` +0.068 % without the specialiser and -0.036 % with it, ranges overlapping (corrected 2026-12-07 after the final review) | section 11 |
| - | The stop rule of areas D and G: no caller is refused | **PASS** | no refusal text in the full logs of the nqp build, the Rakudo build, the suites and the spectest | section 8 |
| - | Step 0, the minors of Task 4's review | done | comments commit `2b8dab957`, output unchanged (70 files `cmp` equal); three record notes; the builds' logs kept in full | section 12 |

Not run: nothing the plan asks for. Not done here: Task 6 (the whole-branch review); any push, merge or
upstream PR.

**Task 6, 2026-12-07.** The whole-branch review (Opus; `traces/llm/bench/pb-final-review.md`) found the
branch ready for the owner: no Critical, no Important, nine Minor. It recomputed the comparisons from the
kept files and re-ran one differential pair, the reproductions on three builds and one unit-test selection;
all as recorded. No fix wave was owed. The minors were dealt with as the review file's table says: record
corrections (rows A4 and A8 above among them), a new register entry OB46 for a gap older than the branch,
and MoarVM `ed7e354f4`, which renames short variables in new and touched code and changes no generated
code and no output (`pb-evidence.md` section 15). The ledger is `traces/llm/bench/pb-ledger.md`. Nothing is
merged and nothing is pushed.

**Task 7, 2026-12-07 (after the hand-back).** By the owner's amendment of the spec ("Amendment after the
hand-back (2026-12-07)") the refused composes have new texts for a type that is in use and was never
composed: P6int and P6num say `... is already in use and cannot be composed with another width or
signedness` (P6num: `... another width`) and keep `... is already composed with ...` for a composed type;
the array's first-compose refusal says `... is already in use and cannot be composed with another element
kind` where it said "already has instances" (the owner the same day: "align the array's texts too");
#2081's text is not touched. Nothing else changes: which composes are refused, the order inside compose,
what a refused compose leaves. In the task's order: the lists `pb-expected/D2.tsv` (22 rows) and `G2.tsv`
(17) before any library change (traces `2da5426`); tests first (`97f2bdb75`, `f9ea970d2`: 5 of 320 unit
tests fail in each selection, by the rows the lists name); C `cb2293623` (P6int, P6num) and `ef863ae07`
(the array), then Zig `0d5e680cc` and `c0110e231`; docs `e866e80ad`. Verified on three builds at
`e866e80ad` (`pb2-c4`, `pb2-c3`, `pb2-zz`; `pb-evidence.md` section 16): both `diff.sh --programs=all`
exit 0, identical; the campaign's tip against the new tip differs in exactly the two lists (39 rows, 0
findings); the branch's start against the new tip holds with Task 5's checkers (0 findings, 0 problems);
every reproduction "fixed" on the three builds; unit tests 308 of 320 passed, 12 skipped, in the three
selections; exports 3037 and equal; nqp's suite and Rakudo's `make test` with verdict lists equal to the
base's; none of the old or new texts in a build or suite log. One thing outside the lists was looked at
and explained: the specialiser's census of `p6int-diff.nqp` differs between the two tips because the
program gained two cases, not because of the library (section 16.6). Not asked for and not run: spectest,
full cleanup, stress builds, the safe build, instruction counts. Nothing is merged and nothing is pushed.

**Task 7's review, 2026-12-07** (Opus; `pb-final-review.md`, report 2): ready to merge; no Critical, no
Important, four Minor, dealt with as that report's table says. It settled the census difference of
`p6int-diff.nqp` by a run: one helper call of the program's mainline is no longer inlined, and its body
allocates no P6int or P6num (`pb-evidence.md` 16.6). Then merged into `zig-hash-engine` and pushed, on the
owner's word of the same day.
