# p6 cost: what the second, third and fourth REPR cost beside the first

```
p6 cost record (P6 family plan, Task 5 Step 11; spec 5.6)
Counted at:    MoarVM eed2b308b (zig-p6-family; the last commit that changes code), branch base 41a4d2b3d
Beside:        the VMArray campaign, a16434ac3..dd9489d5f (post-rebase hashes of zig-vmarray; va-ledger.md,
               the VMArray plan's Outcome)
Raw:           p6-cost-raw/ (categories.py and categories.tsv, diffstat-per-task.txt, diffstat-vmarray.txt,
               commit-times.txt); the ledger of this campaign is .superpowers/sdd/2026-12-04-zig-p6-family/
               progress.md in the checkout (the controller's; it becomes p6-ledger.md at Task 6)
```

How each figure was taken:

- **Lines** are `git diff --numstat` between the commits that bound a task, everything outside `traces/`,
  sorted into five kinds of file by `p6-cost-raw/categories.py` (its header names the paths of each kind).
  Comments and blank lines count; in this code a third to a half of a file is doc comment, by the comptime
  rule. Current sizes are `wc -l` at eed2b308b.
- **Subagent runs and review rounds** are read from the two ledgers. Not measured: tokens and model time; the
  ledgers do not hold them.
- **Elapsed time** is the difference between commit timestamps (`commit-times.txt`), from the last commit of
  the task before to the task's own last commit. It therefore holds the review of the task before, the
  task's Step 0 (the fixes of that review) and every measurement the task ran, and it is clock time of a
  machine that ran one job at a time. It is an upper bound on the work, not a measure of it.

## 1. The campaign, task by task

| Task | Implementer runs | Review rounds | REPR code +/− | Tests +/− | Tools +/− | Build +/− | Elapsed (commit to commit) |
|---|---:|---:|---:|---:|---:|---:|---|
| 1 Branch, base gates, the switch's three forms | 1 | 1 (approved, minors) | 0 | 0 | 0 | 319 / 58 | 1 h 48 min (20:54 to 22:42), of which the base gates ran 1 h 18 min |
| 2 The C REPRs' records: differential programs, table dumps, benchmark | 2 (one fix round) | 2 (changes required; then approved, minors) | 0 | 212 / 0 | 3,969 / 43 | 118 / 9 (Step 0) | 5 h 28 min (22:42 to 04:10): 3 h 34 min to the first commit, 1 h 54 min for the review, the fix round and the base spectest's re-run |
| 3 **P6int** | 1 | 1 (approved, minors) | 1,007 / 0 | 860 / 24, and 113 / 3 in Step 0 | 101 / 21 (Step 0) | 2 / 0 | 1 h 27 min (04:10 to 05:37); 1 h 00 min from the Step 0 commit |
| 4 **P6num and P6str** | 1 | 1 (approved, minors) | 914 / 56, and 107 / 106 in Step 0 | 1,669 / 75, and 128 / 64 in Step 0 | 0 | 4 / 0 | 1 h 58 min (05:37 to 07:35); 1 h 23 min from the Step 0 record's commit |
| 5 Evidence, gate, cost, docs | 1 | (after this record) | 30 / 10 (comments) | 46 / 20 | 0 | 0 | see section 6 |
| whole branch to eed2b308b | 6 | 5 | 1,906 / 20 | 2,882 / 40 | 4,049 / 43 | 439 / 63 | 11 h 07 min (20:54 to 08:01) |
| The hunt for the benchmark's miss (ruling R16): no code | 1 (Task 5's agent, resumed) | 1, of Task 5's records and of the hunt together (records approved, minors; the hunt supported with qualifications) | 0 | 0 | 0 | 0 | 13:50 to 18:54 for the runs (`p6-bench-hunt.md`) |
| The many-layouts experiment and the fix wave (rulings R18 to R20) | 1 (the same agent, resumed again) | 2 before it: the whole-branch review (ready, minors) and the comprehension check | 125 / 67: comments, one `pub`, two named constants (`repr.zig` 23 / 15 of it, comments only) | 98 / 115 | 0 | 0; `docs/zig-build.md` 15 / 4 | 19:12 to 21:25 (commit 6b2324fce); the experiment's runs 19:14 to 21:14 (`p6-bench-layouts.md`) |
| whole branch to 6b2324fce | 8 | 8 | 2,031 / 87 | 2,980 / 155 | 4,049 / 43 | 439 / 63 | |
| The scoped re-review of the fix wave and of the experiment's record (ruling R22), and the controller's corrections after it: comment lines only | 0 (the controller) | 1 (code and docs approved with minors; the experiment's record approved with one important finding, the bound, and minors; the hunt's corrections approved with minors) | 7 / 6 (comments) | 11 / 9 (comments) | 0 | 0; `docs/zig-build.md` 7 / 6 | 21:29 to 21:43 (commits b4ba68e09, 90dbf8897) |
| whole branch to 90dbf8897 | 8 | 9 | 2,038 / 93 | 2,991 / 164 | 4,049 / 43 | 439 / 63 | |

"Other" files: 52 lines added to `src/zig/moar.zig` in Task 4's Step 0 (the mirror of `MVMOpInfo`'s head moved
there from the test), counted in the branch total of `categories.tsv` (9,328 added, 166 removed in all, to
eed2b308b).

**The counts of runs and reviews, in order.** Implementer runs, eight: Task 1; Task 2; Task 2's fix round;
Task 3; Task 4; Task 5; the hunt (Task 5's agent, resumed); the many-layouts experiment with the fix wave
(the same agent, resumed again); the last two are resumptions of Task 5's agent, not new dispatches.
Review rounds, eight: Task 1; Task 2; Task 2's re-review; Task 3; Task 4; Task 5's records together with
the hunt; the whole-branch review; the comprehension check. The first six rows of the table and every
figure of sections 2 to 5 stop at the end of Task 5's code (6 runs, 5 review rounds), which is where this
record was first written; the last three rows were added in the fix wave, from `git diff --numstat
8f9d8db3d 6b2324fce` and the controller's list of runs and reviews. `categories.tsv` was not made again.

**"REPR code", 1,906 lines to eed2b308b:** 1,902 are the family's own seven files (`P6int.zig` 69,
`P6num.zig` 64, `P6str.zig` 40, `p6/int.zig` 600, `p6/num.zig` 446, `p6/str.zig` 233, `p6/shared.zig` 450);
the other 4 are lines added to the array's `vmarray/kinds.zig` (3) and `vmarray/spesh.zig` (1), which lost
20 lines in the same commits. Wherever this record says "1,906 lines of REPR code" it is that sum; where it
says 1,902 it is the seven files.

## 2. P6int alone, and the batch of two

| | P6int (Task 3) | P6num and P6str (Task 4) |
|---|---|---|
| C replaced | `P6int.c` 355 lines | `P6num.c` 248 + `P6str.c` 164 = 412 lines |
| Zig written by the task | 1,007: `P6int.zig` 113, `p6/int.zig` 540, `p6/shared.zig` 354 | 914 added, 56 removed: `P6num.zig` 64, `p6/num.zig` 435, `P6str.zig` 40, `p6/str.zig` 227, and 122 more lines of `shared.zig`; `int.zig` and `P6int.zig` lost 30 lines to the shared file |
| of that, written for one REPR | 653 (`P6int.zig`, `int.zig`) | P6num 499, P6str 267 |
| Tests written | 15 tests at the task's end, one of them from its Step 0 (`p6int_test.zig` 910 lines; a sixteenth came in Task 4's Step 0); 860 lines added by the task, with the probes in `layout_probe.c` | 27 tests (14 and 13), 1,669 lines added: `p6num_test.zig` 819, `p6str_test.zig` 730, `p6_support.zig` 83 (helpers moved out of P6int's file) |
| Tools written | none: Task 2 wrote them for all three (3,969 lines, and 101 more in the fixes of its re-review) | none |
| Implementer runs, review rounds | 1, 1 | 1, 1 |
| Review findings | no behavioural difference from the C; 4 minors | no input on which the Zig differs from the C; 5 minors |
| Elapsed | 1 h 27 min | 1 h 58 min for two REPRs |
| `repr.zig` | unchanged by the task | unchanged by the task |

The files at eed2b308b: P6int 669 lines (`P6int.zig` 69, `p6/int.zig` 600), P6num 510 (64, 446), P6str 273
(40, 233), shared 450; 1,902 lines of Zig in place of 767 lines of C, with the three headers (80 lines) kept
as they are. Tests: 43 tests in 2,567 lines (`p6int_test.zig` 919, `p6num_test.zig` 835, `p6str_test.zig`
730, `p6_support.zig` 83).

Per REPR the batch was cheaper than the first by every count except tests: 499 and 267 lines against 653 of
own code, one implementer run for two REPRs, and a little under an hour of clock time each against an hour
and a half. The tests did not get cheaper (835 and 730 lines against 919): each REPR's boundary values, its
bytes around a value and, for P6str, the collector cases are its own.

## 3. What the three share

`src/zig/6model/reprs/p6/shared.zig`, 450 lines, 24 percent of the family's 1,902. Lines are of the file at
9f4ea3b2c, each piece with its doc comment (`p6-num-str.md` section 4, where the table was made; the file
has grown by two comment lines since).

| Piece | Lines | P6int | P6num | P6str |
|---|---:|---|---|---|
| the eight pointer aliases | 8 | yes | yes | yes |
| `valueOffset` | 8 | yes | yes | yes |
| `typeObjectFor` | 51 | yes | yes | yes, with `null` (no REPR data) |
| `deserializeStableSize` | 12 | yes | yes | yes |
| `ReprDataStore` | 32 | yes | yes | |
| `storageSpecGetter` | 22 | yes | yes | (one spec for every type) |
| `byWidth` | 35 | four rows, four arms | two rows, four arms | (no width) |
| `bitsOfCTypeCode` | 23 | eight codes | three codes | |
| `integer_widths`, `isOneOf` | 15 | yes | yes (C4) | |
| `boxDeserializer`, `boxSerializer` | 31 | yes | yes | (stores through the barrier itself) |
| `lowerToDirectRead` | 29 | four instructions | `sp_get_n` | `sp_get_s` |
| `valueAt` | 10 | yes | yes | yes |
| `reprDataOf` | 7 | yes | yes | |
| `boxIntoNewObject` | 55 | (its box is one `sp_fastbox_*` instruction) | `sp_bind_n` | `sp_bind_s_nowb` |
| `exportSymbols` | 36 | four symbols | one | three |

P6int uses fourteen of the fifteen rows, P6num all fifteen, P6str eight. P6num took 266 lines Task 3 had
written and 108 that Task 4 added; P6str took 108 and 101. Nothing shared changes what a REPR does: each
piece is the text two or three of the C files have in common up to a type or a constant, and where they
differ each REPR kept its own code (`p6-differences.md`, 24 entries; the reviews of Tasks 3 and 4 found no
input on which the Zig differs from the C).

## 4. Beside VMArray

| | VMArray (campaign 8) | The P6 family (this campaign, to the end of Task 5's code) |
|---|---|---|
| REPRs ported | 1 | 3 |
| C replaced | `VMArray.c` 1,908 lines | 767 lines in three files |
| Tasks | 8 and the final review | 5 and the final review |
| Implementer runs | 14: 8 tasks, 5 fix rounds (Tasks 2, 3, 8 one each, Task 6 two), the final fix wave | 6 to the end of Task 5's code: 5 tasks, 1 fix round (Task 2). With the hunt and the fix wave: 8 |
| Review runs | 16: 8 first reviews, 5 re-reviews, the comprehension check, the final review and its re-review | 5 to the end of Task 5's code: 4 first reviews, 1 re-review. With the review of Task 5's records and the hunt, the whole-branch review and the comprehension check: 8 |
| Tasks whose first review asked for changes | 4 of 8 (2, 3, 6, 8) | 1 of 4 reviewed so far (2) |
| REPR code added | 2,807 lines: `repr.zig` (the builder, 393 at eed2b308b) and the array (`VMArray.zig` 158, `vmarray/` 2,429 then) | 1,906 lines (1,902 in the family's seven files, 4 in two of the array's); the builder reused with no code change |
| Tests added | 2,840 lines (64 tests in the three `vmarray_*` files now, and the builder's in `repr_ops_test.zig`) | 2,882 lines (43 tests, three table dumps, the layout probes) |
| Tools added | 3,338 lines (`diff.sh`, four programs, the memmove model) | 4,049 lines (five programs, the spesh census, the benchmark, `diff.sh` extended) |
| Build added | 139 / 21 (the boolean switch) | 439 / 63 (the selection by name and its checks) |
| All, outside traces | 9,470 added, 21 removed, 32 files | 9,328 added, 166 removed |
| Clock time, plan commit to last record | 30 h 17 min (2026-11-16 10:38 to 11-17 16:55), with one gap of 22 h 11 min between two commits (11-16 13:13 to 11-17 11:24) | 11 h 07 min to the last code commit (2026-12-04 20:54 to 12-05 08:01), then Task 5's runs (section 6) |
| Entries added to `cfix-open-bugs.md` | (not counted for this table) | nine, OB28 to OB36 |

What the comparison says, and what it does not:

- **The mechanism was reused with no code change.** `git diff 41a4d2b3d eed2b308b -- src/zig/6model/repr.zig`
  is empty: three more REPRs, one of them with a mark and write barriers, two with box functions on a body
  inside another object, and `repr.Ops` needed nothing. After that, in the fix wave, three of its doc
  comments were corrected (commit 913927693: 38 changed lines, every one a comment line;
  `p6-fixwave-raw/repr-zig-comment-only.txt`); the comprehension check had found them wrong or incomplete. No header and no C file of the library changed either (the
  same command over `src/6model`, `src/gc`, `src/core` and every `*.h` is empty).
- **The REPR code is the small part.** Of the 9,328 lines the campaign added, 1,906 are the three REPRs. The
  tests are half as much again, and the differential tooling is more than twice the REPR code. The tooling
  did not shrink from the first campaign to the second (3,338 lines to 4,049): each REPR needs its own
  program that reaches every function and every switch arm of its C file, and writing those programs and
  showing them repeatable was the longest task of the campaign (Task 2, 5 h 28 min with its review) and the
  only one a review sent back.
- **Review rounds fell** from 4 tasks of 8 sent back to 1 of 4, and no port task (3, 4) was sent back. The
  two reviews of the ports found comments and tests to tighten and no behaviour to fix.
- **Lines of Zig per line of C rose**, from 1.36 (2,587 for 1,908) to 2.48 (1,902 for 767). The three C
  files are short and repeat one another; the Zig states the widths once but documents every comptime
  construct with its expansion, and three small files carry three sets of headers, layout checks and
  declarations. Counted without `shared.zig`'s doc comments the ratio would be lower; it was not counted.
- **Not comparable:** the clock times. VMArray's has a night in it; this campaign ran through one. Neither
  ledger records how long an agent worked.

## 5. A price for the next REPR

The spec asked what the mechanism costs to use again. From the two ports of this campaign, for a REPR of
the size and kind of these three (a few hundred lines of C, no element storage of its own):

- one implementer run and one review round for the port itself, if the C REPR's records exist first;
- 250 to 650 lines of Zig for the REPR, 700 to 900 lines of unit tests;
- before that, its differential program (500 to 900 lines here) with a repeatable control, its table dump
  and its entry in the list of kept differences: here one task for three REPRs, and the one that took
  longest and needed the fix round;
- no change to the builder, the build (two lines: `sources.list` and `root.zig`) or the headers.

MVMCode, the next stage, is not of this kind (its body is read by the interpreter and the specialiser
directly), and these figures do not carry over to it.

## 6. Task 5's own time

The evidence task writes no REPR code; its time is the machine's, one job at a time
(`p6-evidence-raw/master.log` for the stages; the commit times for the first row).

| What | Clock, 2026-12-05 CET |
|---|---|
| Step 0 and the rewording of seven comments, from Task 4's last commit to eed2b308b | 07:35 to 08:01 |
| The seven builds | 08:01 to 08:07 (44, 37, 47, 39, 47, 39 and 66 s) |
| The evidence run, twelve stages | 08:08:01 to 12:19:14, 4 h 11 min: the benchmark 2 h 00 min, the spectest 47 min, the crc-getter 18 min, the oracle 16 min, the suites 16 min, the instruction counts 12 min, the differential 7 min, the unit tests 5 min, cleanup 3 min 29 s, the safe build's differential 2 min 27 s, the whole-system check 55 s, and 4 min of waiting for the load |
| The benchmark's one re-run | 12:19:39 to 13:34:25, 1 h 15 min |
| The counters for eight kinds | 13:34:37 to 13:37:59 |
| The records, the docs, the Outcome | written while the runs ran and after them, up to the commit of this record |

So the gates cost about five and a half hours of machine time for three REPRs, and 3 h 15 min of that is
the boxing benchmark with its re-run: the one gate whose bar the plan itself calls weak, and the one that
missed. One implementer run; its review came after this record, in one round with the hunt's (section 1).

## 7. What the ports cost at run time: instructions executed

The plan asks for an explanation of any kind of the boxing benchmark whose user-space instruction count
rises by more than 2 percent from control to head. **None does.** The counts are of the whole process, one
process per kind, three runs a side, medians (`p6-bench-raw/instructions/counts.tsv`, made by `counts.py`
there from the `perf stat` files of `p6-bench-instructions.sh`; the run is in `p6-bench.md` section 5):

| | Without the specialiser | With it |
|---|---|---|
| head / control, the 30 kinds | 0.99988 to 1.00292 | 0.99998 to 1.00178 |
| the largest spread of a side's three runs | 0.028 percent | 0.005 percent |
| kinds outside 1 ± 0.0001 | `unbox_i` 0.99988, `attr_s_bind` 1.00145, `box_s` 1.00292 | `attr_s_bind` 1.00178, `box_s` 1.00038 |
| `nqp-m -e ''` (the start alone) | 1.00018 (116.3 million instructions; spread 0.13 percent) | 1.00024 (155.1 million; spread 0.15 percent) |

The two kinds that rise are one function, and the rise is one instruction a call:

- `box_s` without the specialiser: 100,012,673 more instructions for 100,000,000 boxes (50,000,000
  iterations of two boxes). `attr_s_bind`: 52,771,919 more for 50,000,000 binds without the specialiser,
  50,389,574 more with it. Each box and each bind of a `str` attribute is one call of `MVMP6str_set_str`.
- `MVMP6str_set_str` in the two libraries (`p6-bench-raw/shape/p6-c-base-p6str.txt` and
  `p6-n-base-p6str.txt`, `objdump -d` of the stripped builds, made by `shape.sh` there): the write barrier's
  first test, "the object is in the old generation and the value is not null", is seven instructions up to
  its branch in the C's (`movzbl`, `test`, `sete`, `test`, `sete`, `or`, `jne`) and eight in the Zig's
  (`movzbl`, `mov`, `shr`, `test`, `setne`, `and`, `cmp`, `jne`). Every instruction after that branch is the
  same in both, on every path, and so is the store. The source is the same macro in both languages
  (`MVM_ASSIGN_REF`; `moar.assignRef` in `src/zig/moar.zig` calls the header's `MVM_gc_write_barrier`); the
  one instruction is how the compiler laid out that condition in this build.
- The other box functions are instruction for instruction the same in both libraries: `MVMP6str_get_str`
  (two instructions); P6num's `set_num` and `get_num`, found through its table (`shape/*-p6num.txt`,
  `*-p6num-table.txt`); P6int's `set_int`, `get_int`, `set_uint` and `get_uint` (`shape/*-p6int.txt`),
  where the Zig library has one address for `set_int` and `set_uint` (the two are the same code in the C
  as well, at two addresses). P6int's 20 kinds are within 0.012 percent in both settings.

So by the count of instructions the three ports do the work the C does: at most 0.3 percent more, in one
function, and nothing measurable anywhere else.

That is not the whole of the run-time cost. Four kinds (`attr_n32_bind`, `attr_n64_bind`, `attr_s_bind`,
`attr_s_read`) are slower on the wall by more than the bar, in the run and in the re-run, while executing
the same number of instructions: the same instructions take more cycles in the head's library. What was
measured about that and what was not is in `p6-bench.md` sections 3 and 6. It is the one gate reading of
the task that misses, and it is not explained.
