# p6 safe build at eed2b308b: the unit tests, nqp's suite and every differential program on the safety-checked head, no panic, the control's output

```
p6 safe-build record (P6 family plan, Task 5 Step 5; spec 7 item 7: an evidence item, not a performance profile)
Date:          2026-12-05, between 08:30:54 and 08:57:01 CET, in three stages of p6-evidence-raw/master.sh (unit,
               suites, diff-safe; master.log)
MoarVM:        zig-p6-family at eed2b308b
Head:          p6-s-base: the defaults (the array and the three P6 REPRs in Zig) with -Doptimize=safe -Dstrip=false,
               built at eed2b308b in 66 s (p6-prefixes.md, "Task 5, Step 1"); libmoar.so 38,465,072 bytes, .text
               2,705,647 (the default head: 11,359,768 and 2,360,853); 3,037 exports, the control's list
Control:       p6-c-base: -Dzig-reprs=VMArray, the default optimisation
Raw:           p6-safe-raw/ (unit-safe-default.log, unit-safe.tsv; nqp-p6-s-base.out, .list, .probe, nqp-summary.tsv;
               diff-safe.log, diff-safe-load.log, diff-safe-libmoar.log, diff-safe-sha256.txt, diff-safe-stderr.txt;
               zig-symbols-in-safe-head.txt)
```

## Verdict

| Item | Reading | Result |
|---|---|---|
| Unit tests, `zig build unit-test -Doptimize=safe -Dstrip=false` | exit 0, 93 of 93 steps, 297 of 309 tests passed (12 skipped), repr-test 119 of 119 | pass, no panic |
| nqp's suite on `p6-s-base` | exit 0, 150 files, 13,746 tests, PASS; the per-file list is the control's | pass, no panic |
| `diff.sh --programs=all --runs=1`, base `p6-c-base`, head `p6-s-base` | exit 0, `identical`: all nine programs in both settings, the cross-read, the spesh census | pass, no panic |

**No panic was met in this task**, so there is nothing to sort. The one trap the campaign met in a safe build
is Task 3's (below).

## 1. The unit tests

`rm -f src/gen/config.h src/gen/config.c src/gen/config.o`, then `systemd-run --user --scope -q -p MemoryMax=10G
zig build unit-test --summary all -Doptimize=safe -Dstrip=false`: exit 0 in 74 s, load before 1.71
(`unit-safe.tsv`). "93/93 steps succeeded; 297/309 tests passed (12 skipped)"; `repr-test` 119 pass of 119,
`shim-test` 13 of 13 (`unit-safe-default.log`). The run was not served from the cache (the three runs before
it in the stage had other options). The log has no "panic", no "unreachable" and no sanitizer line.

In this configuration the test roots and the library they link are both built with the safety checks: every
P6int, P6num and P6str test (43 tests: the box functions at the boundary values on a box and inside a buffer,
`copy_to`, the storage specs, compose, the REPR data under the testing allocator, P6str's barrier and mark
through collections) runs with integer-overflow, bounds, null and alignment checks on.

## 2. nqp's suite

The command of `p6-suites.md` section 2 with `LD_LIBRARY_PATH=<p6-s-base>/lib`: exit 0 in 17 s, load before
1.22; "Files=150, Tests=13746", "Result: PASS". The probe names `p6-s-base`'s library. The per-file list equals
the control's and the default head's (`cmp` exit 0; 147 `ok`, 3 `skipped`). `grep -i panic` finds only the
name of `t/nqp/114-pod-panic.t`.

## 3. The differentials

`sh tools/bench/repr/diff.sh --programs=all --runs=1 --base=<p6-c-base> --head=<p6-s-base> --out=<root>/diff-safe`:
08:54:34-08:57:01, 147 s, **exit 0**, loads 0.91 to 1.04 before the 44 runs. Its last line:

    diff.sh: identical (1 runs a side; lines: diff-nqp/spesh 11106 diff-nqp/nospesh 11106 diff-raku/spesh 2497
    diff-raku/nospesh 2497 serial/spesh 196 serial/nospesh 196 devirt/spesh 10 devirt/nospesh 10 p6int/spesh 2541
    p6int/nospesh 2541 p6num/spesh 528 p6num/nospesh 528 p6str/spesh 195 p6str/nospesh 195 p6-raku/spesh 956
    p6-raku/nospesh 956 p6-serial/spesh 106 p6-serial/nospesh 106; cross-read identical; spesh census identical,
    lines: p6int 1519 p6num 178 p6str 133 p6-raku 490; the two settings print the same lines)

- The 44 standard-error files are empty and no spesh log is left (`diff-safe-stderr.txt`). A Zig panic prints
  to standard error and ends the process, so an empty standard error on every run of every program is the
  statement that none happened.
- The head's runners mapped `p6-s-base`'s library (`diff-safe-libmoar.log`).
- By file name, every checksum of this run (`diff-safe-sha256.txt`, 60 files in 30 groups) equals the checksum
  of the same file in the default head's run (`p6-oracle-raw/diff-all-sha256.txt`): the safe head prints what
  the default head and the control print, in each program and setting, and the specialiser is given the same
  instructions.
- With one run a side the control is not shown repeatable inside this run; it is in `p6-oracle.md` (three
  runs of the same build, 50 minutes earlier).
- The library holds the Zig REPRs: its symbol table has `6model.reprs.p6.int.*`, `num.*`, `str.*` and
  `shared.*` symbols (12, 9, 9 and 12) and none of the C tables `P6int_this_repr`, `P6num_this_repr`,
  `P6str_this_repr`, `VMArray_this_repr` (`zig-symbols-in-safe-head.txt`).

So items 2 and 4 of spec 7 (the P6 programs, the Raku half and the array's programs) and the serialization
cross-read hold on the safe head: the checked casts, the checked arithmetic and the bounds checks of the
three REPRs and the three spesh hooks never fire on anything the programs do, the throwing paths included.

## 4. Every panic or trap of the campaign in a safe build, and how each was sorted

| Where | What | Sorted as (spec 7 item 7) |
|---|---|---|
| Task 3, the working tree before its commit (`p6-int.md` section 7) | the new test-only probe in `layout_probe.c` used `moar.h`'s `ALIGNOF`, which is arithmetic on a null pointer; the sanitizer of a safe test build trapped in the probe | undefined behaviour in the C: recorded as OB35, the probe measures with `offsetof`; nothing in the library changed. No panic in Zig code |
| Task 4 (`p6-num-str.md` section 7) | none: the safe unit tests in three selections and the P6 differential on a safe installed head | |
| Task 5 (this record) | none | |

What a safe build would trap on, by reading and not by a run (`p6-num-str.md` section 7): an unaligned `data`
pointer given to P6str's `gc_mark`. No caller passes one (`p6-evidence.md` section 1, item 2: the four
callers), and the collector's worklist cannot hold an unaligned slot in C either.

## 5. What was not run

Rakudo's suite and the spectest were not run on the safe head; the spec asks for the unit tests, nqp's suite
and the differentials. The safe unit tests of the other selections (`-Dzig-reprs=VMArray`, `false`, a single
REPR) were run at Tasks 3 and 4 and not again.
