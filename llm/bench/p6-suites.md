# p6 suites at eed2b308b: the unit tests pass in three selections, nqp's suite passes and Rakudo's fails only OB15a, with the same per-file verdicts on the control and the head, at 16 MiB and at 512 KiB of nursery

```
p6 suites record (P6 family plan, Task 5 Step 4; spec 7 items 1 and 6, the spectest excepted: p6-spectest.txt)
Date:          2026-12-05 08:30:54-08:52:34 CET (p6-evidence-raw/master.sh, stages unit and suites; master.log)
MoarVM:        zig-p6-family at eed2b308b; every prefix built there (p6-prefixes.md, "Task 5, Step 1")
Sides:         control p6-c-base / p6-c-strs: -Dzig-reprs=VMArray (P6int, P6num, P6str in C)
               head    p6-n-base / p6-n-strs: the defaults (all four REPRs in Zig)
               -strs adds -Dgc-debug=1 -Dnursery-size=524288 (a 512 KiB nursery)
nqp, Rakudo:   the checkouts, nqp 0a9a097f8 and rakudo 96e42c25eb, through ./nqp-m and ./rakudo-m (the runner's
               moar; a side is its libmoar.so through LD_LIBRARY_PATH; each run's probe names the library mapped)
Raw:           p6-suites-raw/ (unit/: unit.tsv, one log per run, fmt.txt; summary.tsv; <project>-<prefix>.out, .list
               (sorted per-file verdicts) and .probe; suites-driver.out)
```

## Verdict

| Suite | Reading | Result |
|---|---|---|
| MoarVM's unit tests, `zig build test` and `zig build unit-test` | default, `-Dzig-reprs=VMArray`, `-Dzig-reprs=false`: exit 0 each; 297 of 309 tests passed, 12 skipped, the same 12 as before the campaign | pass |
| nqp's suite | control and head: 150 files, 13,746 tests, PASS; the two per-file lists are one file | pass |
| Rakudo's `make test`, 16 MiB nursery | control and head: 600 files, 11,182 tests; one file fails on both, `t/04-nativecall/02-simple-args.t` tests 17-18 (OB15a); the two per-file lists are one file | pass (the one known failure, on both sides) |
| Rakudo's `make test`, 512 KiB nursery | the same on `p6-c-strs` and `p6-n-strs`; the two lists equal each other and the 16 MiB lists | pass |

No failure is outside the known list and none is on one side only. Nothing here stops the campaign.

## 1. MoarVM's unit tests

Each run after `rm -f src/gen/config.h src/gen/config.c src/gen/config.o`, under `systemd-run --user --scope -q
-p MemoryMax=10G`, with `--summary all`, the 1-minute load under 2.0 before it (`unit/unit.tsv`):

| Command | Selection | Exit | Build summary | repr-test | shim-test | Time | Load before |
|---|---|---|---|---|---|---|---|
| `zig build test` | default (all four in Zig) | 0 | 107/107 steps; 297/309 tests passed (12 skipped) | 119 pass (119 total) | 13 pass | 60 s | 1.08 |
| `zig build unit-test` | default | 0 | 93/93 steps | cached | cached | 1 s | 1.85 |
| `zig build test` | `-Dzig-reprs=VMArray` | 0 | 107/107 steps; 297/309 (12 skipped) | 119 pass | 13 pass | 60 s | 1.85 |
| `zig build unit-test` | `-Dzig-reprs=VMArray` | 0 | 93/93 steps | cached | cached | 0 s | 0.90 |
| `zig build test` | `-Dzig-reprs=false` | 0 | 107/107 steps; 297/309 (12 skipped) | 119 pass | 13 pass | 63 s | 0.90 |
| `zig build unit-test` | `-Dzig-reprs=false` | 0 | 93/93 steps | cached | cached | 0 s | 1.71 |

- `zig build test` builds and installs the library in the selection, runs `moar --version` and the nqp
  stage0 smoke test on it, and depends on the `unit-test` step (`build.zig` 174): 107 steps, 93 of them
  `unit-test`'s. Run
  right after it with the same options, `unit-test` finds every test step in the cache and runs nothing: its
  three rows show that the step exists and succeeds, and the counts are those of the `test` row above each.
  The unit tests were run as `unit-test` alone, uncached, in the default selection and with
  `-Dzig-reprs=VMArray` at 6af1bf7e1 (`p6-evidence.md` section 1: 297 of 309, 12 skipped, both) and in the
  safe build here (`p6-safe.md`).
- The 12 skipped tests are 7 of `hash-str-test` and 5 of `gc-test` (`unit/test-default.log`), as in every
  record of the campaign; none is a REPR test.
- With `-Dzig-reprs=VMArray` and `-Dzig-reprs=false` the library the tests link has the C P6int, P6num and
  P6str, and the Zig functions under test are the ones the test root compiles beside it; the tests that
  compare a Zig function with the library's then compare Zig with C.
- `zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0 (`unit/fmt.txt`).

## 2. nqp's suite

`prove -j0 -r -e ./nqp-m t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization t/nativecall
t/concurrency` in the nqp checkout (the command of nqp's CI), `LD_LIBRARY_PATH=<prefix>/lib`, under MemoryMax=10G
(`p6-maketest-driver.sh`):

| Prefix | Exit | Files | Tests | Result | Time | Load before |
|---|---|---:|---:|---|---|---|
| `p6-c-base` | 0 | 150 | 13,746 | PASS | 17 s | 1.77 |
| `p6-n-base` | 0 | 150 | 13,746 | PASS | 17 s | 1.52 |
| `p6-s-base` (the safe head; `p6-safe.md`) | 0 | 150 | 13,746 | PASS | 17 s | 1.22 |

The three per-file lists are the same file (`cmp` exit 0): 147 files `ok` and three `skipped`
(`t/hll/02-modules.t`, `03-exports.t`, `04-import.t`), on every prefix.

## 3. Rakudo's suite

`make test` in the rakudo checkout, the same way:

| Prefix | Exit | Files | Tests | Result | Failing | Time | Load before |
|---|---|---:|---:|---|---|---|---|
| `p6-c-base` | 2 | 600 | 11,182 | FAIL | `t/04-nativecall/02-simple-args.t` 17-18 | 145 s | 1.16 |
| `p6-n-base` | 2 | 600 | 11,182 | FAIL | the same | 124 s | 1.43 |
| `p6-c-strs` | 2 | 600 | 11,182 | FAIL | the same | 149 s | 0.93 |
| `p6-n-strs` | 2 | 600 | 11,182 | FAIL | the same | 153 s | 1.34 |

- The four per-file lists are the same file (`cmp` exit 0, each against `p6-c-base`'s): 599 files `ok`, one
  `notok`. The one is `t/04-nativecall/02-simple-args.t`, "Failed tests: 17-18", "Non-zero exit status: 2",
  in all four runs: OB15a (`cfix-open-bugs.md`: the known clang and dyncall failure, rakudo#2124; the test's
  skip looks for "clang" in the compiler's name and the port reports `zig cc`). It is the campaign's one known
  failure and it is on every build, the control included.
- No output has a panic, a segmentation fault or an oops line (`grep -i` over the seven `.out` files finds
  only the name of nqp's `t/nqp/114-pod-panic.t`), and no TODO test passed unexpectedly.
- Every run's probe names the library of its own prefix (`*.probe`).
- The times are not a measurement: one run a side, under a parallel harness.

`t/04-nativecall` is where NativeCall's arguments and return values of every native integer, num and string
type are passed (spec 7 item 2 rests on it): its other files pass on all four builds.

## 4. What was not run

The spectest is `p6-spectest.txt`. The unit tests of a single-REPR selection (`-Dzig-reprs=VMArray,P6int` and
so on) were run at Tasks 3 and 4 and not again here.
