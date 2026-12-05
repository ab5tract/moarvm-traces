# p6 evidence: the index of Task 5, with its Step 0

```
p6 evidence record (P6 family plan, Task 5: evidence, gate, cost record and docs)
MoarVM:   branch zig-p6-family; Step 0 is 6af1bf7e1, on 65b902292 (the tip after Task 4)
Raw:      p6-evidence-raw/ (step0/ here; the other records of the task keep their own raw directories)
```

This file holds Step 0 of the task (five minor findings of Task 4's review, closed before anything was
measured) and, once the task is done, the list of its records, its departures from the plan and what it
removed from disk.

## 1. Step 0: five minor findings of Task 4's review

Code and comments only; no function of a REPR does anything else than before.

### Item 1. The usage example in `shared.typeObjectFor`'s doc comment

`src/zig/6model/reprs/p6/shared.zig` 113-118 (the doc comment of `typeObjectFor`). The example read `pub const type_object_for =
Hooks.typeObjectFor(&table);`, a wrapper of `int.zig` that Task 4 removed. It now gives the call the three
declarations make: `shared.typeObjectFor(&table, Instance, Hooks.newReprData)` in P6int's and P6num's
(`p6/int.zig` 473, `p6/num.zig` 422), and the same with `null` as the last argument in P6str's (`p6/str.zig`
212).

### Item 2. The callers of P6str's `gc_mark`, and the sentence about alignment

Every call through a `gc_mark` slot, by `grep -rnE '(->|\.)gc_mark\b' src` (14 lines in 8 files), read at
each site:

| Site | What it passes | Reaches a P6str |
|---|---|---|
| `src/zig/gc/collect.zig` 632-633 | `moar.objectBody(obj)` of an object the collector has just copied or is scanning | yes: **the caller in the default build** |
| `src/gc/collect.c` 411-412 | `OBJECT_BODY(new_addr_obj)` | yes, with `-Dzig-gc=false` |
| `src/profiler/heapsnapshot.c` 476-477 | `OBJECT_BODY(obj)`, for a REPR without `describe_refs` | yes: P6str has none (p6-differences.md C9) |
| `src/6model/reprs/P6opaque.c` 126 | `(char *)data + offset` of a flattened attribute | yes, a `str` attribute |
| `src/6model/reprs/P6opaque.c` 873, 1275 | nothing: they test whether the slot is set | |
| `src/6model/reprs/MVMAsyncTask.c` 36-37, `MVMOSHandle.c` 40-41 | `ops->gc_mark` of the async-task and I/O tables, another struct | no |
| `src/zig/6model/test/p6str_test.zig` 154, `vmarray_elements_test.zig` 739 | unit tests reading or setting the slot | |

`p6-num-str.md` named `collect.c` 412 and `P6opaque.c` 126 only. Section 9 there now lists the four, the
"Read, not run" paragraph of its section 1 says the list was two and is four, and the "Pointers" paragraph of
`p6/str.zig` names the four with their lines. Three of the four pass an object's body and one a flattened
attribute; all are aligned, as before.

The sentence of section 10 that called the cast in `gcMark` "the one place where the Zig asserts an alignment
in a safe build" is removed, with a note of what was wrong: `moar.worklistAdd` (`src/zig/moar.zig` 176-177)
casts the slot's address with `@alignCast` itself, and `shared.reprDataOf` (`p6/shared.zig` 69-70),
`gcFreeReprData` (182) and `storageSpecGetter` (202) do so on `st->REPR_data` (line numbers at the commit of
this step). What is true, and is what
`str.zig` now says, is that `gcMark` is the one P6 function that takes its `data` pointer as aligned.

### Item 3. D4, D5 and D6 in `p6/num.zig`

`p6-differences.md` D4 (what a throw in the middle of compose leaves), D5 (compose can be repeated and
existing boxes are read through the new width) and D6 (the C type codes) apply to P6num and were not named
in its code. The doc comment of `c_type_codes` now names D6 (the three codes, and that any other negative
value goes to the width check and is in the message with its sign); the doc comment of `compose` has two
more items, D4 (P6num has one key, so a throw while it is read comes before anything is stored) and D5.

### Item 4. OB35: `_Alignof` on 32-bit x86, and `offsetof`

The review of Task 4 said, from memory, that `_Alignof(long long)` on i386 gave 8 in GCC before version 8
(GCC bug 52023). Looked up on 2026-12-05, read-only:

| Source | What it says |
|---|---|
| GCC's `gcc/c/ChangeLog` (the mirror's master; the entry is `step0/gcc-c-ChangeLog-pr52023.txt`) | 2013-12-04, Joseph Myers, `PR c/52023`: `c_parser_alignof_expression` uses `c_sizeof_or_alignof_type` "with min_alignof parameter depending on alignof spelling used" |
| gcc.gnu.org/releases.html | GCC 4.8.0 2013-03-22, 4.8.2 2013-10-16, 4.9.0 2014-04-22, 8.1 2018-05-02 |
| gcc.gnu.org/gcc-8/changes.html, C++ | "The value of the C++11 alignof operator has been corrected to match C _Alignof (minimum alignment) rather than GNU __alignof__ (preferred alignment); on ia32 targets this means that alignof(double) is now 4 rather than 8." |
| A gcc-bugs message of 2014-01-14 | the bug's title: "[C11] _Alignof (double) yields wrong value on x86" |

So the bug number is right and the version is not: for **C's `_Alignof`** the fix went in on 2013-12-04 and
GCC 4.9.0 is the first major release after that date; **version 8** is when C++'s `alignof` followed. Not
confirmed: that `long long` behaved as `double` did (the sources name `double`; the i386 ABI gives the two
the same pair of alignments, 4 in a struct and 8 preferred, so it is expected), and whether a 4.8 point
release has the fix. The bug's own page could not be read (the tracker refused the request, twice). No old
GCC was run. Both records (`cfix-open-bugs.md` OB35, `p6-int.md` section 9) now say this, and say that
`offsetof` is the form that holds on every compiler.

### Item 5. Hand-written expectations for the spec in P6num's compose test

`src/zig/6model/test/p6num_test.zig`, "compose leaves the REPR data the library's compose leaves". The test
compared the Zig compose with the linked library's, which in the default build is the same Zig function, and
pinned by hand only `bits`, and that only on some rows. Now every step of every row states the `bits` it
must leave (`expected_bits` is no longer optional; two rows that had none were given 32), and after each step
the six fields of the storage spec are compared with values written in the test: `inlineable`
`MVM_STORAGE_SPEC_INLINED`, `bits` 32 or 64, `align` 4 for 32 and 8 for 64, `boxed_primitive`
`MVM_STORAGE_SPEC_BP_NUM`, `can_box` `MVM_STORAGE_SPEC_CAN_BOX_NUM`, `is_unsigned` 0. No test was added, so
the counts do not move.

That the new expectations can fail: with the table's alignment for 32 bits changed to 8, by hand, the test
fails at its first step, "expected 8, found 4" (`step0/unit-planted-expectation.log`: repr-test 118 pass, 1
fail). The change was put back before the commit; the two runs below are of the committed text.

### The runs

Each after `rm -f src/gen/config.h src/gen/config.c src/gen/config.o`, under `systemd-run --user --scope -q -p
MemoryMax=10G` (`step0/loads.txt`):

| Command | Result | Time | Load before |
|---|---|---|---|
| `zig build unit-test --summary all` | exit 0, 93 of 93 steps, 297 of 309 tests passed, 12 skipped; repr-test 119 pass, shim-test 13 pass (`step0/unit-default.log`) | 62 s | 0.30 |
| `zig build unit-test --summary all -Dzig-reprs=VMArray` | exit 0, the same counts (`step0/unit-vmarray.log`); here the library's P6num is the C file, so the hand-written spec values hold for the C compose as well | 62 s | 1.58 |
| the planted table (above) | exit 1, 118 of 119 in repr-test | | 1.56 |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | exit 0, run before the unit tests and again after the planted change was put back | | |

Not run for Step 0: the safe build's unit tests, the differentials, nqp's suite. Step 1 of the task rebuilds
every prefix at the commit of Step 0 and the later steps run all of them there.

## 2. The records of the task

Every prefix was built at eed2b308b (Step 0's 6af1bf7e1 and the rewording of seven comments), and every run
below is of those builds. The runs were made by one script, one stage at a time, in this order
(`p6-evidence-raw/master.sh`; `p6-evidence-raw/master.log` has each stage's start, end, exit status and the
load; `p6-evidence-raw/start.txt` the commit and the tree's state when it began):

| Stage | When (2026-12-05 CET) | Exit | Record | Raw |
|---|---|---|---|---|
| the seven builds (Step 1) | 08:01-08:07 | 0 | `p6-prefixes.md`, "Task 5, Step 1" | `p6-prefixes-raw/task5/` |
| exports | 08:08 | 0 | the same | the same |
| diff-all (Step 2) | 08:08-08:15 | 0 | `p6-oracle.md` section 1 | `p6-oracle-raw/` |
| oracle (Step 2) | 08:15-08:31 | 0 | `p6-oracle.md` section 2 | `p6-oracle-raw/oracle/` |
| unit (Steps 4, 5) | 08:31-08:36 | 0 | `p6-suites.md` section 1; `p6-safe.md` section 1 | `p6-suites-raw/unit/`, `p6-safe-raw/` |
| suites (Steps 4, 5) | 08:36-08:53 | 0 | `p6-suites.md` sections 2, 3; `p6-safe.md` section 2 | `p6-suites-raw/`, `p6-safe-raw/` |
| diff-safe (Step 5) | 08:55-08:57 | 0 | `p6-safe.md` section 3 | `p6-safe-raw/` |
| whole-system (Step 3) | 08:57-08:58 | 0 | `p6-whole-system.md` | `p6-whole-system-raw/` |
| spectest (Step 6) | 08:58-09:45 | 0 | `p6-spectest.txt` | `p6-spectest-raw/` |
| crc-ab (Step 7) | 09:47-10:04 | 0 | `p6-crc-ab.md` | `p6-crc-ab-raw/` |
| bench (Step 8) | 10:04-12:04 | 0 | `p6-bench.md` | `p6-bench-raw/p6-c-base-p6-n-base/` |
| instructions (Step 8, the ruling's addition) | 12:04-12:16 | 0 | `p6-bench.md` section 5; `p6-cost.md` section 7 | `p6-bench-raw/instructions/` |
| cleanup (Step 10) | 12:16-12:19 | 1 | `p6-cleanup.md` | `p6-cleanup-raw/` |

`p6-evidence-raw/done` reads `failed: cleanup`: the stage's exit is 1 because one of the control's 300
stress runs died in global destruction (OB13's signature, on the side with the C REPRs; `p6-cleanup.md`).
Every other stage exits 0. A stage's exit 0 says that its script found nothing; the benchmark's verdict is
not in its exit status but in the bar.

After the script, by hand:

| What | When | Record | Raw |
|---|---|---|---|
| the benchmark's one re-run, the setting without the specialiser | 12:19:39-13:34:25 | `p6-bench.md` sections 1, 3, 4 | `p6-bench-raw/p6-c-base-p6-n-base-rerun/` |
| seven hardware counters for eight kinds | 13:34:37-13:37:59 | `p6-bench.md` section 6 | `p6-bench-raw/counters/` |
| the box functions' machine code in the two libraries (read) | | `p6-bench.md` section 6; `p6-cost.md` section 7 | `p6-bench-raw/shape/` |

After the task, on the controller's rulings:

| What | When | Record | Raw |
|---|---|---|---|
| the hunt for the benchmark's miss (R16): the two builds of record under counters and a profiler, three layout-only builds | 13:50-18:54 | `p6-bench-hunt.md` (corrected after its review, its section 9) | `p6-bench-hunt-raw/` |
| the many-layouts experiment (R19): eight random layouts of each code, eight kinds, both settings | 19:14-21:14 | `p6-bench-layouts.md` | `p6-bench-layouts-raw/` |
| the fix wave (R18 to R20): comments, tests, docs; unit tests, the sections of a scratch build, its differential | 21:15-21:28 | section 6 below | `p6-fixwave-raw/` |

Written without a run of their own: `p6-cost.md` (raw `p6-cost-raw/`), the spec's section 14 "Errata", the
plan's "Outcome", and in the MoarVM repository `docs/zig-build.md` (the switch's three forms and its errors,
"The P6 family", "Adding the next REPR") and `tools/bench/repr/README.md`. The ten configure errors the
docs quote were produced once each (`p6-evidence-raw/switch-errors.txt`).

## 3. The gates

The plan's "Outcome" has the table: every gate, its number, pass or miss, the record. In one line: every
gate passes except the boxing benchmark's per-kind bar, which four kinds miss in the run and in the re-run
with the same instruction counts on both sides. By Step 9 and the controller's ruling the task stopped
there for a report: no REPR code was changed, no per-REPR build was made, and `p6-i-base` was kept.

## 4. Departures from the plan

1. **The comments were reworded before Step 1,** in a commit of their own (eed2b308b, comments only), so
   that every prefix is built at the commit the branch ends on. The plan lists them under Step 12.
2. **One script ran Steps 2 to 8 and 10** (`master.sh`), in the order of the table above, not the plan's
   step order, and it does not stop at a failing stage: one run shows everything. Nothing in a later stage
   depends on an earlier one's result.
3. **Step 4:** `zig build test` and `zig build unit-test` were both run for each of the three selections;
   `test` runs `unit-test`'s 93 steps among its 107, so the second is served from the cache
   (`p6-suites.md`). Step 5's run of nqp's suite under `p6-s-base` was made in the suites stage, with
   Step 4's.
4. **Step 3:** the method is `va-whole-system.md`'s, with the work directory an argument of the build
   script; the three nqp copies were built in the session's scratch directory (outside every repository),
   and the raw record writes that path as `<work>`.
5. **Step 8:** the instruction counts have a driver of their own (`p6-bench-instructions.sh`), three runs a
   side per kind; the ruling fixed no number of runs. The re-run repeated the whole setting without the
   specialiser, not only the kinds outside the bar, so that each process runs the 30 kinds as in the run.
6. **After the miss, two things beyond the plan,** both on the two builds of record and neither a build:
   `counters.sh` (80 runs, three and a half minutes) and `shape.sh` (the box functions' listings from the
   two stripped libraries). Step 9 names a comparison of call shapes on unstripped per-REPR builds as part
   of the hunt that waits for a ruling; this is not that, and it was done to be able to say what kind of
   difference the miss is. It did not find the cause.
7. **Step 9 is where the task stopped.** Steps 10 to 13 do not depend on the missed gate and were done.
8. **Scripts written that the plan does not name:** `p6-evidence-raw/master.sh`, `p6-bench-instructions.sh`,
   `p6-whole-system-raw/build-nqp.sh` and `compare.sh`, `p6-spectest-raw/analyze.py`,
   `p6-cost-raw/categories.py`, and in `p6-bench-raw/`: `bar.py`, `table.py`, `rounds.py`, `counters.sh`,
   `instructions/counts.py`, `shape/shape.sh`. Each makes a table of a record from raw files.
9. **Checks made that the plan does not ask for:** the oracle's raw logs compared pair by pair for all
   three runs of each side, 24 pairs (`p6-oracle.md`; 16 of those logs are kept, one of each side per cell); a per-file verdict list per spectest run, compared across the six (`p6-spectest.txt`);
   the safe head's symbols listed to show which code was under the safety checks (`p6-safe.md`); the day's
   core dumps listed, which is how the six of the spectest (a test's own child, meant to die of SIGSEGV)
   came to be classified.
10. **The spectest ran under `MemoryMax=24G`,** not the 10G of every other stage: 24 test jobs together need
    more (`p6-spectest-driver.sh`, as the va and ngc drivers; `p6-spectest.txt` names it). Ruled at Task 1
    for the base spectest and kept here; it is a departure from this task's own rule of 10G for every
    process, and was not listed in the first version of this section.

## 5. Removed from disk, and what is left

Removed from `.superpowers/p6/` on 2026-12-05, after looking inside each (362 MB; 895 MB before, 533 after):

- the differential output directories of Task 2's fix round and Task 3's Step 0: `fix-diff-p6-2`,
  `fix-diff-vmarray`, `step0-diff-p6` (per-run outputs of the programs; 8 to 30 MB each);
- the mutants' output directories: `mut-copy-to`, `mut-deserialize`, `mut-gc-mark`, `mut-set-str`, the four
  `mut-small-*`, and `mut-hand-deserialize`, `mut-hand-gc-mark`, `mut-hand-gc-mark-collected`,
  `mut-hand-set-str` (0.1 to 66 MB each);
- the planted checks' two directories, `planted` and `planted-2` (50 MB each);
- the files beside them: `fix-diff-p6-2.log`, `fix-diff-vmarray.log`, `fix-unit.log`,
  `fix-unit-planted.log`, `fix-unit.load`, the eight `mut-*.log`, `mutant-run.sh`, `planted.sh`,
  `planted-2.txt`, `step0-diff-p6.log`, `by-hand-all.sh`, `by-hand-all.log`, `small-nursery.sh`,
  `small-nursery.log`.

Of these, eight had a byte-identical copy in `p6-differential-raw/` already (`fix-diff-vmarray.log` as
`diff-vmarray.log`, `fix-unit.log` as `unit-final.log`, `fix-unit-planted.log` as
`unit-allocate-planted.log`, `fix-unit.load` as `unit-final.load`, `planted.sh` as `planted-checks.sh`, and
the three scripts in `mutation/`). The thirteen logs that had none, and the 21 per-case logs inside the two planted
directories, were copied to `p6-differential-raw/scratch-logs/` first (its `README.txt` says what each is).
The per-run program outputs inside the directories were not kept: the committed scripts make them again.

No scratch prefix was made by this task. The session's scratch directory held the whole-system check's
three nqp copies and working files of the records; it was removed too.

Left under `.superpowers/p6/`:

| Name | What it is |
|---|---|
| `runner` | the nqp and rakudo that run every comparison (`/tmp/claude-1000/tune-zig-prefix` links to it) |
| `p6-c-base`, `p6-c-orcl`, `p6-c-strs` | the control at eed2b308b (`-Dzig-reprs=VMArray`) |
| `p6-n-base`, `p6-n-orcl`, `p6-n-strs` | the head at eed2b308b (the defaults) |
| `p6-s-base` | the safety-checked head at eed2b308b |
| `p6-i-base` | Task 3's head, `-Dzig-reprs=VMArray,P6int`, at Task 3's commit; **kept because the benchmark's gate missed** and a per-REPR comparison may be ruled |
| `b-cc-base`, `b-cc-orcl`, `b-zz-base`, `b-zz-orcl`, `base-evidence` | the base gate's prefixes and outputs (Task 1) |
| `builds`, `switch` | the build logs of every prefix; Task 1's runs of the switch's three forms |
| `t3` | Task 3's run outputs: the build and boot logs, the differential directories and logs (`diff-p6`, `diff-vmarray`, `diff-control-at-commit`, `diff-safe-head`), export lists, nqp's suite under the control and `p6-i-base`, the step tables |
| `t4` | Task 4's: its Step 0 and Step 4 directories and driver logs, the mutation and planted-check runs of that task, the unit-test tries, three `.keep` copies of source files, the smoke differential |
| `t5` | this task's: `run/` (every stage's full output, 60 MB, of which the raw directories hold the parts the records cite), the re-run, the counters, Step 0's logs |

## 6. After the reviews: the fix wave (rulings R18 to R20), and the builds of record

2026-12-05, after the many-layouts experiment (`p6-bench-layouts.md`). Three MoarVM commits on
`zig-p6-family`, raw files in `p6-fixwave-raw/`:

| commit | what |
|---|---|
| 913927693 | `repr.zig`: three doc comments corrected. 38 changed lines, every one a comment line (`repr-zig-comment-only.txt`) |
| 7253358e0 | the family's four files in `p6/`: comments corrected against the code; `num.zig`'s two throw formats in named constants (the same bytes); `Width.directReadOp` made `pub`. Tests: `OneBuffer` and `GrowBuffer` once, in `test/serialization_support.zig`; the comments that said "Review Focus N" name the property |
| 6b2324fce | `docs/zig-build.md`: three corrections to the `-Dzig-reprs` section |

**Checks.**

- `zig fmt --check src/zig build build.zig`: exit 0.
- `zig build unit-test --summary all` with the default options and with `-Dzig-reprs=VMArray`
  (`unit-tests.sh`; `unit-test-default.log`, `unit-test-VMArray.log`): each exit 0, 93 of 93 steps, 297 of
  309 tests passed and 12 skipped, `repr-test` 119; loads before 0.27 and 1.53.
- The two claims the corrections make about the compiler, run on Zig 0.17.1: a plain `for` over a tuple of
  entries of different types compiles inside a `comptime` block and not at run time (`tuple_for.zig`,
  `tuple_for_runtime.zig`, `tuple-for.txt`); with a syntax error planted in `P6num.zig` a build with
  `-Dzig-reprs=false` stops (`planted-syntax-error-zig-reprs-false.out`), with a type error planted there
  the same build exits 0 and the default build stops (`planted-type-error-*.out`). `P6num.zig` was put back
  after each (`git status` empty for it).

**What is compiled into the library did not change.** Two scratch builds of the default options at MoarVM
8f9d8db3d, both removed afterwards (`builds.txt`): `p6-x-base` with the fix wave's edits in the tree, and
`p6-y-base` with the five library files as committed (restored for the build, the edits put back after it;
the working tree's diff was the same before and after).

- `p6-y-base` against `p6-x-base`, the edits alone (`sections-p6-y-base-p6-x-base.txt`): `.text` is
  byte-identical (sha256 `a6a6b2d9...`), and so is every other loaded section but `.rodata`, where 5 bytes
  differ: the one letter of the prefix's name in five path strings (`rodata-p6-y-base-p6-x-base.txt`).
- `p6-n-base`, the head of record, against `p6-y-base`, an unedited build two commits later
  (`sections-p6-n-base-p6-y-base.txt`): `.text` differs in 297 bytes and `.rodata` in 8,069, every other
  loaded section is identical. All of it is the version string, which names the commit: `2026.11-437-geed2b308b`
  in the head of record, `2026.11-439-g8f9d8db3d` here. The linker keeps the strings in one merged table;
  the new string lands 8,453 bytes before the old one's place, and the strings between the two places move
  by its 23 bytes (`rodata-p6-n-base-p6-y-base.txt`, `rodata-words-p6-n-base-p6-y-base.txt`: 8,039 of the
  bytes are in that one run of 8,474; 4 are the prefix's letter in four more places; the other 26 are in 21
  aligned 32-bit words whose values are each 23 higher, offsets into the moved strings). In `.text` the disassemblies are 621,587
  lines each and differ in 274, each of them in the displacement of a rip-relative operand and nowhere else
  (`text-cmp-p6-n-base-p6-y-base.txt`; with the displacements replaced by a placeholder no line differs).
  The sources of the library are the same at eed2b308b and 8f9d8db3d (`git diff --stat eed2b308b 8f9d8db3d`:
  `docs/zig-build.md`, `tools/bench/repr/README.md`, the traces pointer).
- So a build of the new tip cannot have the section hashes of `p6-n-base`: its version string names another
  commit. What can be shown, and is: the edits change no byte of any loaded section beyond the prefix's
  letter, and what separates the head of record from any later build of the same code is the version
  string and the references to the strings it displaces.
- `diff.sh --programs=p6 --base=p6-c-base --head=p6-x-base`: exit 0, `identical`, 3 runs a side, 226 s
  (`diff-p6-c-base-p6-x-base.log`). The three libraries export the same 3,037 names and types (`builds.txt`).

**The builds of record stay the seven prefixes at eed2b308b.** The commits after it change comments, tests,
documentation and records only: eed2b308b to 8f9d8db3d is documentation and the traces pointer; 913927693,
7253358e0 and 6b2324fce are the three above, of which only 7253358e0 touches a line that is not a comment
or a test (two named constants and one `pub`), and the comparison above shows that the library built from it
is the library built without it.

## 7. After the scoped re-review (ruling R22)

2026-12-05. An Opus reviewer re-read the fix wave (MoarVM 8f9d8db3d..6b2324fce), the many-layouts record and
the hunt record's corrections; its report is the fourth part of `p6-final-review.md`. It confirmed that
913927693 changes comment lines only, that the two message constants are the C's bytes, that DF1 to DF12 are
correct against the code, that the experiment's method and scripts were committed before the first build,
and it reproduced every number of the experiment's sections 3 and 4 with its own script. What followed, by
the controller:

| what | where |
|---|---|
| the bound of the experiment is given by a wider interval, post hoc (a t interval on log layout values; an exact permutation test beside it); four more corrections to that record | `p6-bench-layouts.md` 4 and 5, `p6-bench-layouts-raw/posthoc.py`, `posthoc.tsv` |
| four wordings of the hunt record | `p6-bench-hunt.md` 1, 4.4, 9 |
| comment lines in two of the family's files and five test files | MoarVM b4ba68e09 |
| two corrections to the `-Dzig-reprs` section of the docs | MoarVM 90dbf8897 |

Checks: the diff of b4ba68e09 under `src/zig` has no line that is not a comment line; `zig fmt --check src/zig
build.zig build/zig` exit 0; `zig build unit-test --summary all` exit 0, 93 of 93 steps. The docs' new claim
was run on Zig 0.17.1 with two scratch files: an unused local constant in a file imported under a false
comptime condition stops the build, a type error there does not. That the build's messages are printed after
`error: ` rests on reading (`std.process.fatal` in `build.zig`, `build/zig/options.zig`, `sources.zig`,
`zigimpl.zig`). No build of the library was made: the builds of record stay the seven at eed2b308b.
