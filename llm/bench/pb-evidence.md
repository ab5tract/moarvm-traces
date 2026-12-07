# Ported-bugs interlude: the evidence at the tip (Task 5)

Plan `traces/llm/plans/2026-12-06-ported-bugs-interlude.md` (Task 5; its Outcome table is filled in from this
file), spec `traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md` (Goals, Acceptance, "Amendments
after task 1"). Everything here was run on 2026-12-07 between 03:57 and 05:18 CET. The raw files named
are in `pb-evidence-raw/` (copies of what the runs left in `.superpowers/pb/task5/` and
`.superpowers/pb/builds/`, which are not committed), in `ob-repro/pb-out-task5/` and in
`ob-repro/OB44-mixin-stub-layout/out-tip-task5/`. The driver is `pb-evidence-raw/master.sh`; its stages,
with start, end and exit status, are in `master.log`.

Note 2026-12-07: section 16 is Task 7's, made after the hand-back (the texts of the refused composes; its
own builds `pb2-*`, its raw files in `pb-evidence-raw/task7/`). The refusal texts quoted in sections 0 to
15 are those of the campaign's tip, `2b8dab957`.

This file is the index: one section per gate, with its result and its raw file. What each fix is and why is
in the task records `pb-p6.md` (areas A to D), `pb-layout.md` (areas F and E) and `pb-vmarray.md` (area G).

## 0. Summary

| gate | result | section |
|---|---|---|
| The six builds at one commit | built, `2b8dab957` | 1 |
| Exports equal between the builds and to the start's | **PASS**: 3037, three `cmp` exit 0 between the tip's builds, three against the start's lists; no symbol added or removed | 1 |
| `diff.sh --programs=all`, `pb1-c4` against `pb1-zz`, both settings | **PASS**: exit 0, identical | 2 |
| `diff.sh --programs=all`, `pb1-c3` against `pb1-zz`, both settings | **PASS**: exit 0, identical | 2 |
| Start against tip: the differences are exactly the lists | **PASS**: 0 findings; 376 listed lines, 376 changed | 3 |
| The new cases as their lists say | **PASS**: 0 problems (array), 0 problems (P6) | 3 |
| Every reproduction: the bug on the three start builds, fixed on the three tip builds | **PASS**: 25 program-and-setting rows a build | 4 |
| OB44 (open): rows equal to the start's | as at the start: 72 and 20 rows equal | 5 |
| Unit tests, three selections | **PASS**: 308 of 320 passed, 12 skipped, in each | 6 |
| Unit tests on the safe build | **PASS**: 308 of 320, no panic | 6 |
| nqp's suite under `pb1-c4`, `pb1-zz`, `pb1-sf` | **PASS**: verdict lists equal to the base's | 7 |
| Rakudo's `make test` under `pb1-c4`, `pb1-zz` | **PASS**: verdict lists equal to the base's (the base's one failing file) | 7 |
| The nqp build and the Rakudo build under `pb1-zz`'s library | exit 0 and 0; full logs kept | 8 |
| No refusal text in the builds, the suites or the spectest | **PASS**: no file has any of the five texts | 8 |
| Spectest, latest roast, start against tip | **PASS**: the two verdict lists are byte-identical (1,365 files); both sides fail the one file the new roast commit changed | 9 |
| Full cleanup | plain 120 of 120; `--stress` control 300 of 300, head 299 of 300: **one crash, with OB13's signature**, counted; a second round 300 and 300 | 10 |
| Instruction counts, start against tip | recorded, no bar: `box_i`, `box_u`, `box_n` rise by 0.26 % to 0.36 % (one instruction per call of the new `allocate`); the other 26 benchmark kinds within 0.01 %; `startup`, the 27th, +0.068 % without the specialiser and -0.036 % with it, its ranges overlapping (corrected 2026-12-07 after the final review: this cell said "the other 27 kinds within 0.01 %") | 11 |

## 1. The builds, and the exports

MoarVM branch `zig-ported-bugs` at `2b8dab957` (`moar --version`: `2026.11-489-g2b8dab957`, built with JIT
support). That commit is Step 0's (comments only, section 12); it is the last commit of the branch that
changes anything under `src/`, `build/` or `tools/`: what follows it is this record's pointer commit and
`docs/zig-build.md`. Zig 0.17.1; nqp checkout `0a9a097f8`, Rakudo checkout `96e42c25eb`.

Six prefixes under `.superpowers/pb/`, built one at a time by `pb-base-raw/build.sh` (as the start's:
`rm -f src/gen/config.h src/gen/config.c src/gen/config.o`, then `systemd-run --user --scope -q -p
MemoryMax=10G zig build install --prefix <prefix> <options>`):

| prefix | options | finished | seconds | load before | libmoar.so bytes | `.text` bytes | exports |
|---|---|---|---|---|---|---|---|
| `pb1-c4` | `-Dzig-reprs=false` | 03:58:08 | 46 | 0.33 | 11,368,856 | 2,369,573 | 3037 |
| `pb1-c3` | `-Dzig-reprs=VMArray` | 03:58:46 | 38 | 1.60 | 11,360,600 | 2,361,461 | 3037 |
| `pb1-zz` | (default) | 03:59:23 | 37 | 1.36 | 11,360,856 | 2,361,669 | 3037 |
| `pb1-sf` | `-Doptimize=safe -Dstrip=false` | 04:00:30 | 67 | 1.32 | 38,473,784 | 2,706,351 | 3037 |
| `pb1-cs` | `-Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288` | 04:01:17 | 47 | 1.78 | 11,452,648 | 2,450,805 | 3039 |
| `pb1-zs` | `-Dgc-debug=1 -Dnursery-size=524288` | 04:02:57 | 40 | 0.91 | 11,444,184 | 2,442,389 | 3039 |

Raw: `builds.tsv` (the six rows of `.superpowers/pb/builds/builds.tsv`), `exports/prefixes.tsv` (version,
sha256, sizes and the number of exports of the three start builds and the six tip builds), `exports/boot.txt`
(each tip library runs nqp through the runner and reports its own prefix).

Against the start (`pb-base.md` section 1): the code grew by 656 bytes in the C selection (`pb0-c4`
2,368,917), by 928 with the box REPRs in C (`pb0-c3` 2,360,533) and by 816 in the default build (`pb0-zz`
2,360,853).

**Exports** (`nm -D --defined-only`, the names sorted; `exports/exports-cmp.txt`, eight `cmp`, all exit 0):

- `pb1-zz` against `pb1-c4`, against `pb1-c3` and against `pb1-sf`: byte-identical lists, 3037 symbols.
- `pb1-zz` against `pb0-zz`, `pb1-c4` against `pb0-c4`, `pb1-c3` against `pb0-c3`: byte-identical. `pb0-zz`'s
  list made today equals the one kept in `pb-base-raw/exports/exports-pb0-zz.txt`.
- **So the export list did not change between the start and the tip, and there is nothing to explain:** every
  function the fixes add is static in C (`allocate` of P6int, P6num and VMArray, `width_is_supported`,
  `attribute_storage_bytes`, P6str's `describe_refs`) or a static inline of a header
  (`MVM_6model_note_type_used`), and the Zig twins are not exported.
- `pb1-zs` against `pb1-cs`: byte-identical, 3039 symbols: the 3037 and `MVM_gc_debug_find_region` and
  `MVM_gc_debug_log_collection`, which `-Dgc-debug=1` adds (`exports/gc-debug-exports.txt`), as in every
  gc-debug build of the earlier campaigns.
- The safe build is not stripped. Its symbol table has the Zig REPRs (`6model.reprs.p6.int.*` 12,
  `num.*` 9, `str.*` 10, `shared.*` 12, `6model.reprs.vmarray.*` 42) and none of the C tables
  `P6int_this_repr`, `P6num_this_repr`, `P6str_this_repr`, `VMArray_this_repr`
  (`exports/zig-symbols-in-safe-head.txt`).

## 2. Agreement of the builds (spec, acceptance line 1; goal 2)

`tools/bench/repr/diff.sh --programs=all`, three runs a side, both settings (specialiser on with
`MVM_SPESH_BLOCKING=1`; `MVM_SPESH_DISABLE=1`), all nine programs, the two serialization cross-reads and
the specialiser census:

| comparison | start | end | exit | result | load before its 116 runs |
|---|---|---|---|---|---|
| `pb1-c4` (base) against `pb1-zz` (head) | 04:03:30 | 04:10:54 | **0** after 444 s | identical | 0.58 to 1.41 |
| `pb1-c3` (base) against `pb1-zz` (head) | 04:10:54 | 04:18:20 | **0** after 446 s | identical | 1.09 to 1.82 |

Each run's last line: `diff.sh: identical (3 runs a side; ...; cross-read identical; spesh census
identical, ...; the two settings print the same lines)`. Lines per program, the same in both comparisons and
both settings: diff-nqp 11,128; diff-raku 2,497; serial 205; devirt 10; p6int 2,640; p6num 541; p6str 195;
p6-raku 956; p6-serial 175. Census lines: p6int 1,816; p6num 178; p6str 133; p6-raku 490.

**Lines undefined in C: none.** `tools/bench/repr/undefined-lines.txt` lists no line (comments only), an
exit of 0 means no line differed at all (a difference in listed lines only would be exit 3), and neither
output directory has an `undefined-*.txt` or a `model-*.txt` file.

Each side's runners mapped the library of their prefix (`diff/diff-c4-libmoar.log`, `diff-c3-libmoar.log`).
Raw: `diff/diff-c4.log`, `diff/diff-c3.log`, `diff/*-load.log`.

## 3. The start against the tip (acceptance line 2; goal 3)

`pb-vmarray-raw/compare.py` (all eleven outputs, both settings) reads the default build's lines at the
start (`pb-expected/base-lines/` where it has the program, and otherwise the files of the start's own
comparison, `.superpowers/pb/base/diff-c4/`, whose sha256 it prints) and the head's lines of each of the
two comparisons of section 2, and holds every changed line to the lists `pb-expected/A.tsv` to `H.tsv`.
**0 findings**, for both (`compare-diff-c4.txt`, `compare-diff-c3.txt`; the two outputs are byte-identical):

| program | lines at the start | now | changed | added | removed | on a list |
|---|---|---|---|---|---|---|
| diff-nqp | 11,106 | 11,128 | 0 | 22 | 0 | 0 |
| diff-raku | 2,497 | 2,497 | 0 | 0 | 0 | 0 |
| serial | 196 | 205 | 0 | 9 | 0 | 0 |
| serial-read | 66 | 69 | 0 (and the count of cases read, 65 to 68) | 3 | 0 | 0 |
| devirt | 10 | 10 | 0 | 0 | 0 | 0 |
| p6int | 2,541 | 2,640 | 256 | 99 | 0 | 256 |
| p6num | 528 | 541 | 77 | 13 | 0 | 77 |
| p6str | 195 | 195 | 0 | 0 | 0 | 0 |
| p6-raku | 956 | 956 | 0 | 0 | 0 | 0 |
| p6-serial | 106 | 175 | 29 | 69 | 0 | 29 |
| p6-serial-read | 36 | 59 | 14 (and the count, 35 to 58) | 23 | 0 | 14 |

The same numbers in both settings. The union of the lists is 376 rows: `A.tsv` 301 (p6int 186, p6num 72,
p6-serial 29, p6-serial-read 14), `D.tsv` 62 (p6int 57, p6num 5), `E.tsv` 13 (p6int); `B.tsv`, `C.tsv`,
`F.tsv`, `G.tsv` and `H.tsv` have no row (their fixes change no older line: B's and G's are shown by new
cases, C's by the allocator's statistics, F's by a heap snapshot; H was dropped). 256 + 77 + 29 + 14 = 376
lines changed, each listed, each to the list's text; no listed line stayed; no line was removed.

**The new cases** are held to their own lists, written before the fixes:

- the array's (`pb-vmarray-raw/new-cases-check.py` against `pb-expected/G-new-lines.tsv`): 22 + 3 + 3 lines
  per setting as the list says, every added line of the array programs named by a row (the six blob and
  string-heap lines of the three serialization cases apart): **0 problems** (`new-cases-array-diff-c4.txt`,
  `-diff-c3.txt`);
- the P6 programs' (`pb-layout-raw/new-cases-check.py`: the rules of `new-cases.tsv` and
  `E-new-lines.tsv`): 99 added lines of p6int, 13 of p6num and 23 of p6-serial checked (its other 46 are blob
  and string-heap lines), 13 census routines: **0 problems** (`new-cases-p6-diff-c4.txt`, `-diff-c3.txt`).

**Step 0's commit and the output.** The head's 70 output and census files of the first comparison are
byte-identical to those of Task 4's verified pair (`.superpowers/pb/task4/diff-tip/`, the default build at
`129f3fae1`; `cmp` of each, `step0-against-task4.txt`): the two comments-only commits after it (`0bc5e4655`,
`2b8dab957`) change no line any program prints. The library's size and `.text` size are also those of
Task 4's pair (11,360,856 and 2,361,669; `pb-vmarray.md` 7.3).

## 4. The reproductions (acceptance line 3; goal 3)

`ob-repro/PB-run.sh pb-out-task5 pb0-c4 pb0-c3 pb0-zz pb1-c4 pb1-c3 pb1-zz`, 04:18:21 to 04:19:01, load
1.42 to 1.74 before each prefix (`pb-out-task5/load.log`, `verdicts.tsv`, 150 output files); every run exit
0. All six builds were run in one pass with the programs as they are now, so that the before and the after
come from the same text of each program. The three start builds print the same verdict for every program
and setting, and so do the three tip builds:

| program | `pb0-c4`, `pb0-c3`, `pb0-zz` | `pb1-c4`, `pb1-c3`, `pb1-zz` |
|---|---|---|
| `PB-A-compose-width.nqp`, both settings | BUG in 20 of 24 checks | fixed (24 checks) |
| `PB-B-p6num-deserialize-widths.nqp`, both | BUG in 8 of 10 checks | fixed (10 checks) |
| `PB-C-deserialize-leak.nqp` (`PB-C-run.py`; specialiser off) | BUG in 2 of 2 checks | fixed (2 checks) |
| `PB-D-recompose.nqp`, both | BUG in 16 of 22 checks | fixed (22 checks) |
| `PB-D-fast-emission.nqp`, with the specialiser | BUG in 3 of 3 checks | fixed (3 checks) |
| `PB-D-fast-emission.nqp`, without (three controls) | fixed (3 checks) | fixed (3 checks) |
| `PB-E-subbyte-layout.nqp`, both | BUG in 4 of 4 checks | fixed (4 checks) |
| `PB-E-object-sizes.nqp` with `PB-E-heap-snapshot-sizes.py`, both | BUG in 14 of 24 checks | fixed (24 checks) |
| `PB-F-p6str-describe-refs.nqp` with `PB-F-heap-snapshot-refs.py`, both | BUG (40 references of kind unknown) | fixed (every reference is described) |
| `PB-G-vmarray-compose.nqp`, both | BUG in 5 of 9 checks | fixed (9 checks) |
| `PB-G-fast-emission.nqp`, with the specialiser | BUG in 3 of 3 checks | fixed (3 checks) |
| `PB-G-fast-emission.nqp`, without | BUG in 1 of 3 checks | fixed (3 checks) |
| `PB-H-vmarray-copy.nqp`, both (area H was dropped: a check that it stays) | fixed (11 checks) | fixed (11 checks) |
| `OB28-subbyte-attribute.nqp`, both (no verdict line) | `byte reads 7 (85 expected)`; the neighbour `0, after it 1` | `byte reads 85 (85 expected)`; `0, after it 0` |
| `OB30-attribute-width-spec-against-repr-data.nqp`, with the specialiser | `first call 120, after 200000 calls 305419896`, `DIFFERENT` | `first call 305419896, after 200000 calls 305419896`, `same` |
| the same, without | `first call 120, after 200000 calls 120` (the wrong value at both) | `305419896` at both |

For the two probes without a verdict line the three builds of a side print the same bytes (compared with
`cmp`).

**Against the kept start verdicts.** The 50 rows of `pb0-c4` and `pb0-zz` are those of Task 4's run
(`pb-out-task4/verdicts.tsv`), row for row. For `pb0-c3` the kept rows are Task 1's and Task 2's
(`pb-out/verdicts.tsv`, 21 rows): 19 are equal; the two of `PB-H-vmarray-copy` said "BUG in 3 of 11
checks" there and say "fixed (11 checks)" now, because Task 4 brought the program's three draft
expectations in line with the ruling that dropped area H (`pb-vmarray.md` section 5; the behaviour is the
same). `PB-E-object-sizes` (Task 3) and `PB-G-fast-emission` (Task 4) had no row for `pb0-c3` before today.

`PB-G-fast-emission`'s check 2 depends on when the specialiser runs (its header, and `pb-vmarray.md` 4.2):
on these six runs it met its window (BUG at the start, fixed at the tip).

## 5. OB44, which stays open

`ob-repro/OB44-mixin-stub-layout/run.sh out-tip-task5 pb1-c4 pb1-zz` and `run-rakudo.sh` the same, 04:19:01
to 04:19:24, load 1.69 to 1.89 before the prefixes (`out-tip-task5/load.log`). Every row of `summary.tsv`
(36 a build: 26 exit 0, 10 exit 139) and of `rakudo-summary.tsv` (10 a build: 6 exit 0, 4 exit 139) is the
start build's row of `out-start/`, the prefix's name apart (compared with `cmp` after the name is
replaced). The segfault is as it was: nothing in the interlude touches it, and it is open in the register.

## 6. Unit tests (acceptance line 4)

`zig build test --summary all` in the three selections, and `zig build unit-test --summary all
-Doptimize=safe -Dstrip=false` as the P6 family campaign ran it (`p6-safe.md` section 1), each after `rm -f
src/gen/config.h src/gen/config.c src/gen/config.o` and under `MemoryMax=10G` (`unit/unit.tsv` and the
four logs):

| selection | exit | seconds | load before | result |
|---|---|---|---|---|
| default | 0 | 63 | 1.75 | 107/107 steps; 308/320 tests passed, 12 skipped; repr-test 130 of 130, shim-test 13 of 13 |
| `-Dzig-reprs=VMArray` | 0 | 61 | 0.85 | the same |
| `-Dzig-reprs=false` | 0 | 62 | 1.71 | the same |
| default, `-Doptimize=safe -Dstrip=false` (`unit-test`) | 0 | 76 | 0.78 | 93/93 steps; 308/320 passed, 12 skipped; repr-test 130 of 130, shim-test 13 of 13 |

The start had 297 of 309 and repr-test 119 (`pb-base.md` 2.2): the eleven more are the interlude's tests
(`pb-p6.md` section 4, `pb-layout.md` section 5, `pb-vmarray.md` section 6). The 12 skipped are the start's
(hash-str-test 7, gc-test 5). The safe log has no "panic", no "unreachable", no sanitizer line (`grep -ci`:
0); its repr-test ran (1 s, not served from the cache). `zig fmt --check src/zig build.zig build/zig
tools/zig`: exit 0 (`unit/fmt.txt`).

The tests were run from the working tree at `2b8dab957` with the records and `docs/zig-build.md` edited but
not committed; neither is an input of the build (the version string comes from `git describe`, which does
not look at the working tree).

## 7. The suites (acceptance line 5)

`pb-maketest-driver.sh`; each run's probe shows the process mapped the library of its prefix
(`suites/*.probe`):

| suite | build | exit | summary | load before | verdict list against the base's (`pb-base-raw/suites/`, `pb0-zz`) |
|---|---|---|---|---|---|
| nqp (CI's `prove` command) | `pb1-c4` | 0 | Files=150, Tests=13746, PASS (17 s) | 1.79 | `cmp` exit 0 |
| nqp | `pb1-zz` | 0 | Files=150, Tests=13746, PASS (17 s) | 1.69 | `cmp` exit 0 |
| nqp | `pb1-sf` | 0 | Files=150, Tests=13746, PASS (17 s) | 1.59 | `cmp` exit 0 |
| Rakudo `make test` | `pb1-c4` | 2 | Files=600, Tests=11182, FAIL (161 s) | 1.40 | `cmp` exit 0 |
| Rakudo `make test` | `pb1-zz` | 2 | Files=600, Tests=11182, FAIL (162 s) | 1.27 | `cmp` exit 0 |

Rakudo's one failing file is the base's on both builds, `t/04-nativecall/02-simple-args.t` (tests 17 and
18; OB15a, this machine's clang and dyncall failure under every prefix of every campaign). The base has
lists for the default build only; the C selection and the safe build are held to the same lists. On the
safe build `grep -i panic` finds only the name of `t/nqp/114-pod-panic.t`.

Raw: `suites/summary.tsv`, `lists-cmp.txt`, the five lists, probes and full outputs.

## 8. The nqp build and the Rakudo build under the tip's library; the stop rule of areas D and G

`pb-survey-raw/run-survey.sh <pb1-zz>/lib <work dir> nqp-build rakudo-build`, in copies of the checkouts
outside every repository (`builds-under-pb1-zz/stages.log`):

| stage | start | end | exit | load before | the runner maps |
|---|---|---|---|---|---|
| nqp build (`make clean`, `make`) | 04:36:00 | 04:36:18 | 0 | 1.24 | `pb1-zz`'s library |
| Rakudo build | 04:36:19 | 04:40:04 | 0 | 1.31 | `pb1-zz`'s library |

**The full logs are kept** (Task 4's review found that task's were empty files): `builds-under-pb1-zz/
nqp-build.configure.out` (6 lines), `nqp-build.out` (48 lines, 1,994 bytes), `rakudo-build.configure.out`
(12 lines), `rakudo-build.out` (137 lines, 4,179 bytes): the whole output of `make`, standard error
included.

**No refusal text** (`refusals.txt`: the files searched with their sizes, then per text the number of files
that have it): `grep -l` for each of

- `already composed with another width` (P6int's `... another width or signedness` and P6num's `... another
  width`),
- `already has instances and cannot be composed` (the array's first compose of a type in use),
- `already composed with another element kind` (the array's older refusal, #2081),
- `Unsupported int size`, `Unsupported num size`

over the four build outputs, the five suite outputs of section 7 and the two spectest logs of
section 9: **0 files for every text.** So no caller in the nqp build, the Rakudo build, nqp's suite, Rakudo's
`make test` or the spectest is refused a compose and lets the refusal out. (A refusal that a caller caught
and dropped would leave no text; Task 1's survey with an instrumented build, `pb-survey.md` section 2, is
what says that no caller composes a type of these REPRs a second time or after using it.)

## 9. Spectest (acceptance line 6)

**Roast moved, so both sides were run again.** `git fetch origin` in `<rakudo>/t/spec`: `origin/master` is
`9d4a9873ce59181809ab05b9b60995bbcb9d1430`, one commit after the base's
`8a08413a1609a4a54a1d6e3998d2ae02cde96fc1` ("Add test for https://github.com/rakudo/rakudo/issues/6972":
one file, `S03-sequence/misc.t`, plan 32 to 33 and one new test). `git checkout --detach origin/master`;
both runs record `9d4a9873c` (`spectest/runs.log`).

`pb-spectest-driver.sh <out> pb0-zz pb1-zz`: per side `make -o spectest_update spectest` with
`TEST_JOBS=24` under `MemoryMax=24G`, the `.precomp` directories removed first, a probe that `./rakudo-m`
maps the side's library, no `raku` or `moar` process before either run:

| side | start | load before | exit | harness summary | wall | peak RSS |
|---|---|---|---|---|---|---|
| `pb0-zz` (start) | 04:40:20 | 1.23 | 2 | Files=1365, Tests=138712, FAIL | 5:42.16 | 797,096 kB |
| `pb1-zz` (tip) | 04:48:03 | 1.99 | 2 | Files=1365, Tests=138712, FAIL | 5:45.29 | 793,464 kB |

- **Files and verdicts: equal.** The two verdict lists (1,365 lines each: file, then ok, skipped or notok)
  are byte-identical (`cmp` exit 0; `spectest/pb0-zz.list`, `pb1-zz.list`). No file differs between the
  sides, so none was run three more times.
- **Both sides fail one file, the same one:** `t/spec/S03-sequence/misc.t` ("Bad plan. You planned 33 tests
  but ran 32"). It is the file the roast commit changed: its new test (`"foo".comb.rotate(0).join`) dies
  under the Rakudo checkout the port carries (`96e42c25eb`, which predates the fix of the issue the test is
  for) with "The iterator of this Seq is already in use/consumed by another Seq" at line 140. Run alone on
  each side it prints the same (`spectest/S03-sequence-misc.txt`). Against the base's list of the earlier
  roast commit (`pb-base-raw/spectest/pb0-zz.list`) that file's line is the only one that differs, on both
  sides. It is Rakudo's against a newer roast, not the virtual machine's, and not this branch's.
- Wall 1.009 of the start's, peak RSS 0.995; no bar. (The base's reading at the earlier roast: 5:55.91 and
  782,392 kB.)
- The harness output of both runs was searched for the refusal texts (section 8).

Roast is left detached at `9d4a9873c`; `packages/RT128156/lib/RT128156/Needed.rakumod` shows as modified,
as after every run, and was left.

## 10. Full cleanup (acceptance line 7)

`tools/bench/gc/cleanup.sh`, as the P6 family ran it (`p6-cleanup.md`): each run is `moar --full-cleanup`
of nqp on one of three programs under `MemoryMax=8G` and `timeout 60`; a run passes when it exits 0 and its
last line is `main returning`. Control: the C REPRs (`pb1-c4`, `pb1-cs`); head: the default (`pb1-zz`,
`pb1-zs`).

| prefix | programs | running.nqp | blocked.nqp | three.nqp | total | exit | load before |
|---|---|---:|---:|---:|---:|---:|---|
| `pb1-c4` (control) | plain, 20 runs | 20/20 | 20/20 | 20/20 | 60/60 | 0 | 1.55 |
| `pb1-zz` (head) | plain, 20 runs | 20/20 | 20/20 | 20/20 | 60/60 | 0 | 1.46 |
| `pb1-cs` (control) | `--stress`, 100 runs | 100/100 | 100/100 | 100/100 | 300/300 | 0 | 1.36 |
| `pb1-zs` (head) | `--stress`, 100 runs | 100/100 | **99/100** (run 93) | 100/100 | 299/300 | 1 | 1.30 |
| `pb1-cs` (control), a second round | `--stress`, 100 runs | 100/100 | 100/100 | 100/100 | 300/300 | 0 | 0.85 |
| `pb1-zs` (head), a second round | `--stress`, 100 runs | 100/100 | 100/100 | 100/100 | 300/300 | 0 | 0.99 |

04:56:01 to 04:59:28; the second round 04:59:57 to 05:02:47. The second round is not in the plan: it was
added after the one failure, to give the comparison with the control more runs.

**The one crash: `blocked.nqp --stress`, run 93, on the head (`pb1-zs`). It has OB13's signature and is
counted, not chased.** The run printed its last line, `main returning`, and then died of SIGSEGV in
`--full-cleanup` (exit 139; `cleanup/failing-pb1-zs-blocked-93.out` is `main returning` followed by
`timeout: the monitored command dumped core`). The core (`cleanup/coredump-782652.txt`, PID 782652,
04:58:56; `coredumpctl list` since the stage's start shows this core and no other) has two threads:

```
Stack trace of thread 782654:                          (not the main thread; the one that faulted)
#0  0x00007f2836643093 n/a (n/a + 0x0)                 (an address in no module)
#1  0x00007f28387fdc90 MVM_interp_run (libmoar.so + 0x7fdc90)
#2  0x00007f28388127bc n/a (libmoar.so + 0x8127bc)
#3  0x00007f2837c98042 n/a (libc.so.6 + 0x98042)
#4  0x00007f2837d2072c n/a (libc.so.6 + 0x12072c)

Stack trace of thread 782652:                          (the main thread)
#0  0x00007f2837d1cd6b __munmap (libc.so.6 + 0x11cd6b)
#1  0x00007f283897193c MVM_jit_code_destroy (libmoar.so + 0x97193c)
#2  0x00007f28388fccf7 n/a (libmoar.so + 0x8fccf7)
#3  0x00007f28387a884e n/a (libmoar.so + 0x7a884e)
#4  0x00007f28387b3e5d MVM_gc_global_destruction (libmoar.so + 0x7b3e5d)
#5  0x00007f2838964fb7 MVM_vm_destroy_instance (libmoar.so + 0x964fb7)
#6  0x0000000001002ce2 n/a (moar + 0x2ce2)
#7  0x00007f2837c27781 n/a (libc.so.6 + 0x27781)
#8  0x00007f2837c278b9 __libc_start_main (libc.so.6 + 0x278b9)
#9  0x00000000010028a5 n/a (moar + 0x28a5)
```

That is the signature the task names: after `main returning`, a thread that is not the main one faults
under `MVM_interp_run` while the main thread is in global destruction. Here the main thread is unmapping
JIT code (`MVM_jit_code_destroy`) and the other thread is at an address outside every module, called from
the interpreter. The P6 family's one case had the same crashing frame and the main thread in
`MVM_disp_program_destroy` under the same `MVM_gc_global_destruction` (`p6-cleanup.md`).

**Against the control's count:** head 1 of 300 and control 0 of 300 in the plan's round; 1 of 600 and 0 of
600 with the second round (for `blocked.nqp` alone: 1 of 200 and 0 of 200). The P6 family's evidence had it
the other way round, control 1 of 300 and head 0 of 300; the register has 1 in 600 on 2026-12-04 and 3 in
6,752 on upstream's C built without Zig (`cfix-open-bugs.md`, OB13). One event against none at these counts
does not tell the sides apart. Nothing the interlude changed is on either trace. No other crash; the 120
plain runs all pass.

The master's stage exits 1 because of that one run (`master.log`, "stages that exited non-zero: cleanup");
it is the only stage of the task that does.

Raw: `cleanup/` (the four `.out` tables, `.err`, `runs.tsv`, `coredumpctl-list.txt`, the core's
information, the failing run's output), `cleanup-round-2/`.

## 11. Instruction counts (acceptance line 8; no bar)

`pb-bench-instructions.sh <out> 3 pb0-zz pb1-zz` (the base's driver: `perf stat -e instructions:u` of
`tools/bench/repr/p6-box-bench.nqp <kind>`, pinned to one CPU, three runs per kind, setting and build, the
median taken), 05:02:52 to 05:14:57, load before each of the 372 runs 1.04 to 1.63; nothing else was run
meanwhile. `instructions/instructions.tsv` (median, minimum, maximum), `load.log`, `settings.log` (the two
libraries' sha256). "Per iteration" is the difference of the medians over the kind's iteration count;
"ranges" says whether the three runs of the start and the three of the tip overlap.

| kind | iterations | with the specialiser: start | tip | ratio | per iteration | ranges | without: start | tip | ratio | per iteration | ranges |
|---|---:|---:|---:|---:|---:|---|---:|---:|---:|---:|---|
| `startup` | - | 155,129,404 | 155,073,876 | 0.99964 | - | overlap | 116,301,050 | 116,379,997 | 1.00068 | - | overlap |
| `box_i` | 25,000,000 | 22,551,273,938 | 22,629,694,754 | 1.00348 | +3.137 | apart | 29,732,363,980 | 29,832,533,787 | 1.00337 | +4.007 | apart |
| `unbox_i` | 50,000,000 | 21,443,947,992 | 21,444,165,588 | 1.00001 | +0.004 | apart | 25,365,490,312 | 25,365,207,511 | 0.99999 | -0.006 | overlap |
| `box_u` | 25,000,000 | 21,583,817,742 | 21,662,140,933 | 1.00363 | +3.133 | apart | 28,983,602,547 | 29,083,607,724 | 1.00345 | +4.000 | apart |
| `unbox_u` | 50,000,000 | 21,445,520,945 | 21,445,693,794 | 1.00001 | +0.003 | overlap | 29,268,969,227 | 29,271,942,483 | 1.00010 | +0.059 | overlap |
| `box_n` | 50,000,000 | 20,312,753,183 | 20,365,947,220 | 1.00262 | +1.064 | apart | 33,338,544,725 | 33,439,048,287 | 1.00301 | +2.010 | apart |
| `unbox_n` | 80,000,000 | 8,129,044,559 | 8,129,439,031 | 1.00005 | +0.005 | overlap | 24,988,493,338 | 24,988,728,443 | 1.00001 | +0.003 | overlap |
| `box_s` | 50,000,000 | 17,751,033,469 | 17,750,911,250 | 0.99999 | -0.002 | overlap | 34,338,002,786 | 34,338,035,933 | 1.00000 | +0.001 | overlap |
| `unbox_s` | 75,000,000 | 8,544,438,755 | 8,544,529,632 | 1.00001 | +0.001 | overlap | 25,852,067,400 | 25,851,761,224 | 0.99999 | -0.004 | overlap |
| `attr_i8_bind` | 75,000,000 | 20,013,824,664 | 20,013,798,265 | 1.00000 | -0.000 | overlap | 35,069,280,248 | 35,066,607,042 | 0.99992 | -0.036 | overlap |
| `attr_i8_read` | 75,000,000 | 19,322,574,525 | 19,323,020,901 | 1.00002 | +0.006 | overlap | 33,165,490,743 | 33,165,606,507 | 1.00000 | +0.002 | overlap |
| `attr_i16_bind` | 62,000,000 | 18,811,283,335 | 18,811,366,996 | 1.00000 | +0.001 | overlap | 31,248,476,617 | 31,248,519,836 | 1.00000 | +0.001 | overlap |
| `attr_i16_read` | 62,000,000 | 18,235,728,333 | 18,236,032,277 | 1.00002 | +0.005 | overlap | 29,679,444,309 | 29,679,469,355 | 1.00000 | +0.000 | overlap |
| `attr_i32_bind` | 58,000,000 | 24,024,947,730 | 24,025,145,091 | 1.00001 | +0.003 | overlap | 35,659,899,836 | 35,657,324,897 | 0.99993 | -0.044 | overlap |
| `attr_i32_read` | 58,000,000 | 23,485,168,021 | 23,485,313,369 | 1.00001 | +0.003 | overlap | 34,190,340,963 | 34,190,156,829 | 0.99999 | -0.003 | overlap |
| `attr_i64_bind` | 45,000,000 | 23,910,341,029 | 23,910,634,358 | 1.00001 | +0.007 | overlap | 32,927,147,436 | 32,930,005,572 | 1.00009 | +0.064 | overlap |
| `attr_i64_read` | 45,000,000 | 23,486,207,481 | 23,486,243,647 | 1.00000 | +0.001 | overlap | 31,792,107,183 | 31,792,374,871 | 1.00001 | +0.006 | overlap |
| `attr_u8_bind` | 50,000,000 | 23,436,292,492 | 23,436,317,042 | 1.00000 | +0.000 | overlap | 34,109,522,004 | 34,109,550,238 | 1.00000 | +0.001 | overlap |
| `attr_u8_read` | 50,000,000 | 23,118,733,902 | 23,119,205,074 | 1.00002 | +0.009 | overlap | 34,153,778,027 | 34,151,169,046 | 0.99992 | -0.052 | overlap |
| `attr_u16_bind` | 40,000,000 | 26,035,237,146 | 26,035,312,785 | 1.00000 | +0.002 | overlap | 34,566,109,309 | 34,569,012,787 | 1.00008 | +0.073 | apart |
| `attr_u16_read` | 40,000,000 | 25,776,359,616 | 25,776,552,857 | 1.00001 | +0.005 | overlap | 34,605,773,468 | 34,605,964,532 | 1.00001 | +0.005 | overlap |
| `attr_u32_bind` | 33,000,000 | 25,361,327,168 | 25,361,865,499 | 1.00002 | +0.016 | apart | 32,393,005,404 | 32,392,817,878 | 0.99999 | -0.006 | overlap |
| `attr_u32_read` | 33,000,000 | 25,143,855,960 | 25,144,052,083 | 1.00001 | +0.006 | overlap | 32,426,371,208 | 32,426,773,891 | 1.00001 | +0.012 | overlap |
| `attr_u64_bind` | 32,000,000 | 28,130,348,652 | 28,130,130,702 | 0.99999 | -0.007 | overlap | 34,947,514,307 | 34,950,482,546 | 1.00008 | +0.093 | overlap |
| `attr_u64_read` | 32,000,000 | 27,918,749,071 | 27,918,792,079 | 1.00000 | +0.001 | overlap | 34,980,702,804 | 34,983,870,983 | 1.00009 | +0.099 | overlap |
| `attr_n32_bind` | 29,000,000 | 28,140,078,236 | 28,140,000,831 | 1.00000 | -0.003 | overlap | 34,314,397,992 | 34,314,622,662 | 1.00001 | +0.008 | overlap |
| `attr_n32_read` | 29,000,000 | 27,828,415,330 | 27,828,431,236 | 1.00000 | +0.001 | overlap | 33,181,843,137 | 33,182,193,348 | 1.00001 | +0.012 | apart |
| `attr_n64_bind` | 28,000,000 | 30,193,997,985 | 30,193,738,535 | 0.99999 | -0.009 | overlap | 36,153,767,899 | 36,154,441,230 | 1.00002 | +0.024 | overlap |
| `attr_n64_read` | 28,000,000 | 29,892,168,222 | 29,892,209,175 | 1.00000 | +0.001 | overlap | 35,061,421,903 | 35,061,424,350 | 1.00000 | +0.000 | overlap |
| `attr_s_bind` | 50,000,000 | 28,335,682,544 | 28,335,640,214 | 1.00000 | -0.001 | overlap | 36,555,751,641 | 36,555,571,592 | 1.00000 | -0.004 | overlap |
| `attr_s_read` | 50,000,000 | 28,367,558,195 | 28,367,472,823 | 1.00000 | -0.002 | overlap | 37,846,581,099 | 37,846,620,376 | 1.00000 | +0.001 | overlap |

`pb0-zz`'s medians today are within 0.06 % of the base's reading of the same build (`pb-base-raw/
instructions/`; the largest is `startup`).

**Six rows rise, by 0.26 % to 0.36 %: `box_i`, `box_u` and `box_n`, in both settings. One added instruction
per call of the type's `allocate` accounts for all six.**

- **The lines.** At the start the `allocate` slot of P6int and P6num was the collector's function itself;
  since `43a7c6fa0` (C: `allocate` in `P6int.c` 49 to 52 and `P6num.c` 41 to 44, with
  `MVM_6model_note_type_used`, `6model.h` 715) and `1bbb6e31e` (Zig: `allocate` and `noteTypeUsed` in
  `src/zig/6model/reprs/p6/shared.zig`, 217 and 192) it is a function of the REPR that tests the type's
  "used" byte, stores it if it is clear, and goes on to the collector. This is the cost the spec's amendment
  1 names ("the byte is tested before it is stored").
- **The instruction** (`instructions-allocate-disassembly.txt`, from the two stripped libraries measured):
  in `pb0-zz` a call through the slot lands on `MVM_gc_allocate_object`, which is one `jmp` to the
  collector's `allocateObject`; in `pb1-zz` it lands on `cmpb $0x0,0xa2(%rsi)`, `jne <allocateObject>`:
  two instructions where there was one, once the byte is set.
- **The counts.** Without the specialiser every box calls `allocate`: an iteration makes four integer boxes
  (8, 16, 32 and 64 bits) and the count rises by 4.007 (`box_i`) and 4.000 (`box_u`); it makes two num boxes
  and `box_n` rises by 2.010. With the specialiser the 64-bit box is rewritten to `sp_fastbox_*`, which does
  not call `allocate` (`P6int.c` 258 and 287, `P6num.c` 197: only a width of 64 is rewritten), so three of
  the four integer boxes and one of the two num boxes still call it: 3.137, 3.133 and 1.064. The remainders
  above 3 and 1 are 0.137 x 25 M = 3.4 M and 0.064 x 50 M = 3.2 M more calls: about 3.3 million iterations
  in which the fourth (second) box also went through `allocate`, before the specialised code was in use.
  That last sentence is arithmetic on the counts, not something observed.
- `box_s` does not rise (1.00000 and 0.99999): P6str's slot is still the collector's function.

**Everything else is unchanged to within a tenth of an instruction per iteration** (ratios 0.99992 to
1.00010): no unbox kind and no attribute kind calls `allocate` in its loop, and area E's change to the
layout runs at compose, not at an access (the benchmark's attributes are all 8 bits or wider). Four of
those rows have ranges that do not overlap: `unbox_i` and `attr_u32_bind` with the specialiser (+0.004 and
+0.016 of an instruction per iteration), `attr_n32_read` and `attr_u16_bind` without (+0.012 and +0.073).
No added line can cost a fraction of an instruction per operation, rows of the same size inside their
ranges go both ways (-0.052 to +0.099), and three runs do not span the noise of a row (the spread of three
runs is up to 0.03 % in other rows). They are not attributed to anything.

## 12. Step 0: from Task 4's review

1. **The two doc comments** (`2b8dab957`, before the builds): the comment on `type_has_been_used` in
   `src/6model/6model.h` and the doc comment of `noteTypeUsed` in `src/zig/6model/reprs/p6/shared.zig` now
   name every setter of the byte: P6int's and P6num's `allocate`, box rewrites and `deserialize_repr_data`;
   the array's `allocate`, the `create` arm of its `spesh` and its `deserialize_repr_data`;
   `src/spesh/args.c`; the element type's mark (when the array type takes its kind from it); P6opaque's
   inline attributes. Every changed line is a comment line (`git show 2b8dab957`); that the default build
   prints what it printed before is section 3's last paragraph.
2. **Records.** `pb-vmarray.md` 6.1 has a correction: the refusal's unit test stopped at row 0, on the
   element type's mark, in every log of a source without the mark, so its refusal rows never ran failing;
   the differential's before list and PB-G stand for that. `pb-vmarray.md` 4.2 and the header of
   `ob-repro/PB-G-fast-emission.nqp` say that check 2 depends on when the specialiser runs, and what a
   "BUG" of it would mean first. `cfix-open-bugs.md` OB37 has a second dated note: for the array a compose
   between the emission of `sp_fastcreate` and the store of the byte lays nothing out wrongly (the
   instruction has nothing of the element kind built in); the racing first `allocate` is the memory-safety
   window.
3. **The builds' logs** are kept in full and searched: section 8.

## 13. Departures from the plan, and slips

- **The reproductions were run on the three start builds again**, with the tip's, instead of taking the
  start's verdicts from the kept files only: `pb0-c3` had no row for the two programs added in Tasks 3 and
  4, and one pass over six builds compares like with like. The kept rows are compared too (section 4).
- **The comparison of the start with the tip was made for both comparisons' heads** (the same build,
  `pb1-zz`, run twice): two samples of the same lines.
- **`compare.py` and the two `new-cases-check.py` are Task 4's and Task 3's, unchanged.**
- **The spectest's refusal search** uses the logs of both sides of section 9; the stage was run a second
  time after the spectest (`refusals.txt` is the second run's).
- **An applicability check of the C commits against upstream's tree** was added for
  `pb-upstream-candidates.md` (`pb-evidence-raw/upstream/`): `git apply --cached --check` in a temporary
  index. It touched no working tree and no ref, and made no request to GitHub.
- **Slips against "one job at a time":** while the first differential ran, that applicability check (some
  twenty `git diff` and `git apply --check` calls, under a second each) and several `git log` and `grep`
  reads of records were run by hand. The differential compares lines, not times, and exited 0. While the
  later stages of the first group and the spectest ran, the finished stages' result files were read and
  tabulated by hand (`grep`, `cmp`, a few lines of Python; the 70-file `cmp` of section 3 among them) and
  records were edited: light, but not nothing, and the spectest's wall time (no bar) was taken with that
  going on. Nothing was run by hand while the instruction counts were taken.
- **Roast had moved**, so the spectest was run on both sides at the new commit, as the plan says for that
  case; the base's list is of the older commit and is compared for information only (section 9).
- **A second round of the stress full-cleanup runs** (100 a side) was added after the one crash (section
  10).
- **A scratch build with `-Dstrip=false`** of the same commit was made after the measurements, to put names
  to the instructions of section 11 (it has a row in `builds.tsv`, `pb1-zz-unstripped`; the prefix was in
  the scratch directory and is removed). Its code is not byte-identical to `pb1-zz`'s, so the instructions
  quoted are those of the stripped libraries themselves, found by their shape.
- **The copies under `pb-evidence-raw/`** have `<home>` for the home directory, and the core's information
  is without the machine's identifiers, as in the earlier campaigns' records. The verdict lists and tables
  are otherwise byte for byte what the runs left.
- **No MoarVM commit was made between the builds and the end of the runs**, so that `git describe`, and with
  it the version string of anything rebuilt by `zig build test`, stayed the builds'.

## 14. What rests on a run and what on reading

On a run: every result in sections 1 to 11.

On reading:

- that the functions the fixes add are static or not exported (section 1); the equal export lists are a
  run;
- that the lists `B.tsv`, `C.tsv`, `F.tsv`, `G.tsv` and `H.tsv` are rightly empty (the task records say
  why; the comparison only shows that no line outside the lists changed);
- section 8's remark that a caught refusal leaves no text, and the reliance on Task 1's survey for it;
- section 9's cause of the one failing roast file (the test is newer than the Rakudo checkout): from the
  file's output on both sides and the roast commit's text; that Rakudo's later fix makes it pass was not
  run;
- section 10's classification of the crash: from the two thread traces against the signature in the
  register; the cause of OB13 is not known and was not looked for;
- section 11's account of which boxes the specialiser rewrites (the 64-bit ones), by reading `P6int.c` and
  `P6num.c`; the disassembly and the counts are runs, the 3.3 million iterations are arithmetic;
- the notes of Step 0 item 2 (the array's two windows; the conditions of check 2's window), by reading
  `VMArray.c`, `args.c` and `src/spesh/log.h`; not run.

## 15. After the final review (2026-12-07)

The review of the whole branch (`pb-final-review.md`) found nothing Critical and nothing Important. What it
changed in this record and after it:

- **Section 0 and the plan's Outcome rows A4 and A8** were corrected: `startup` is outside the 0.01 %
  (section 11's table had it right), and the two gc-debug builds export 3039 symbols, not 3037 (section 1
  had it right).
- **The lists and their dates (plan, Review Focus 6).** `pb-expected/A.tsv` to `G.tsv` were last changed in
  traces `7ed5a92` (Task 1), before every fix; `H.tsv` was only emptied afterwards (`474e09d`). One set of
  rows is younger than its fix: `opaque.subbyte.inherited.*` in `E-new-lines.tsv` (traces `301eb33`), added
  after area E's fix `3431d45ce` for cases Task 3's review asked for. They are lines of new cases, written
  from `generate-new-E.py`'s model before a build ran them, as their commit says; they are not lines of a
  changed-line list.
- **The stop rule and the array's mark on its element type (section 8; `pb-vmarray.md` 7.2).** A search for
  the refusal texts cannot see a refusal that a caller caught. That no caller composes a native type after
  an array type was laid out from it rests on Task 1's instrumented run instead: its flag 8 ("spec asked")
  is set by every such layout, because an array's compose and its deserializer ask the element type's spec,
  and the run saw two composes after flag 8 in 19,829, both to what the type already was
  (`pb-survey.md` section 2).
- **A gap older than the branch, now OB46:** the specialiser folds `objprimspec` of a type that can still
  be composed. Run on the start and the tip builds (`ob-repro/OB46-objprimspec-fold/`).
- **Names.** MoarVM `ed7e354f4` renames the short variables of area G's new cases in
  `tools/bench/repr/vmarray-diff.nqp` and the local `t` of the Zig array's `deserializeReprData`. It is the
  only commit after the builds of section 1 that touches `src/` or `tools/`. Checked: a default build at
  `ed7e354f4` has the same 615,746 instructions as `pb1-zz` once the displacements of instruction-pointer
  relative operands are blanked (`objdump -d` of `.text`; the bytes differ in 3,799 places because the
  version string and the prefix's path, which sort differently in the read-only data, move what the code
  points at); `diff.sh --programs=vmarray --runs=1` with `pb1-c4` as base and that build as head: exit 0,
  identical, and its eight first outputs byte-identical to section 2's. The scratch build is removed.

## 16. Task 7: the texts of the refused composes (2026-12-07, after the hand-back)

The spec's "Amendment after the hand-back (2026-12-07)", both paragraphs. P6int and P6num now have two
refusal texts: a type that is composed (by a compose with its key, or read from a file) keeps `... is
already composed with another width or signedness` (P6num: `... another width`), whether or not it has
also been used; a type that was never composed and is in use prints `... is already in use and cannot be
composed with another width or signedness` (P6num: `... another width`). By the owner's word of the same
day the array's text for a first compose of a type in use follows: `MVMArray: Type %s is already in use and
cannot be composed with another element kind`, where it said "already has instances"; #2081's text for a
second compose is not touched. Which composes are refused, the order inside each compose and what a refused
compose leaves are unchanged, in C and in Zig.

Everything here was run on 2026-12-07 between 11:15 and 12:10 CET. Raw files: `pb-evidence-raw/task7/`
(copies of `.superpowers/pb/task7/`, with `<home>` for the home directory) and `ob-repro/pb-out-task7/`.
The driver is `pb-evidence-raw/task7/master.sh` (stages and exit statuses in `master.log`); the unit tests
were run by `unit.sh`.

### 16.1 The commits

| MoarVM | what |
|---|---|
| `97f2bdb75` | tests first, P6int and P6num: unit-test rows and differential cases; no library change |
| `f9ea970d2` | test first, the array: the unit test expects the new text |
| `cb2293623` | **C**, `P6int.c` and `P6num.c`: the second text (candidate for PR 4 of `pb-upstream-candidates.md`) |
| `ef863ae07` | **C**, `VMArray.c`: the array's text, one string (candidate for PR 5) |
| `0d5e680cc` | Zig, `p6/int.zig` and `p6/num.zig` |
| `c0110e231` | Zig, `vmarray/serial.zig` |
| `e866e80ad` | `docs/zig-build.md`: the texts in the P6 section and in the array's |

Traces: `2da5426` (the spec's second paragraph, the lists `pb-expected/D2.tsv` and `G2.tsv` with their
generator, `compare-tips.py`, the `--on-top` argument of the two new-cases checkers) is older than every
library commit above; `3a11993` (the reproductions expect the new texts) is older than the C commits.

### 16.2 The lists, written before the fix

`pb-expected/generate-D2-G2.py` writes both lists from the definition; its header gives the decision for
each of the 55 lines of the campaign's tip that print a P6int or P6num refusal (39 keep their text: every
type made by `int_type()` or `num_type()`, which compose, and `int.recomposed.after.read`; 16 change) and
for the 17 that print the array's (all change). No case was unclear.

| list | rows | by output |
|---|---|---|
| `D2.tsv` | 22: 16 changed lines, 6 lines of new cases | p6int 9 (7 + 2), p6num 4 (2 + 2), p6-serial 2 (1 + 1), p6-serial-read 2 (1 + 1), diff-nqp 3, serial 1, serial-read 1 |
| `G2.tsv` | 17, all changed lines | diff-nqp 12 in both settings and 1 with the specialiser only (`i8.late.emitted`), serial 2, serial-read 2 |

The rows of `D2.tsv` in the array's programs are element types: a P6int or P6num type an array type took
its kind from, never composed, then composed to another width. The new cases: a type without a debug name
(`compose.instance.first.anon.8`, `.anon.32`); one type through both texts
(`compose.instance.first.then`, P6int and P6num: refused twice as "in use", then composed to what it is,
then refused as "composed"); and P6num's twin of `int.recomposed.after.read` (`num.recomposed.after.read`:
a type read from a blob counts as composed and keeps the old text).

Before any library change the lists were held against the campaign's tip
(`pb-evidence-raw/task7/lists-before-fix/`): every `old` text is what the tip prints (0 `OLD` findings),
and every row is reported as not yet met.

### 16.3 The tests first

Unit tests, `zig build test` in the three selections, three times (`unit-1-tests-only/`, `unit-2-after-c/`,
`unit-3-tip/`: `unit.tsv`, the three logs, `failing-rows.txt`, `commit.txt`). A row has two sides: `z`, the
Zig function called directly, and `L`, the linked library (the C REPR where the selection links it).

| run | result in each selection | rows that fail |
|---|---|---|
| tests alone, library unchanged (`506960d3c` and the tests in the working tree) | 303 of 320 passed, 12 skipped, 5 failed | P6int rows 13 to 16, P6num rows 9 to 12, array rows 5 to 8 and 12, both sides, in every selection; and the two tests "the Zig table's allocate slot marks the type" |
| after the two C commits (`ef863ae07`) | 303 of 320, 5 failed | default: as above, both sides. `-Dzig-reprs=VMArray`: P6int 13z to 16z and P6num 9z to 12z (the library side passes), the array's rows on both sides. `-Dzig-reprs=false`: the Zig sides only (P6int 13z to 16z, P6num 9z to 12z, array 5z to 8z and 12z) |
| at the tip (`e866e80ad`) | **308 of 320 passed, 12 skipped**, 107 of 107 steps, in each selection | none |

The rows: P6int 13 to 16 and P6num 9 to 12 are a first compose of a type that has a box (without and with
a debug name), an allocated object, a clone. P6int 20 to 23 and P6num 16 to 19 are new and expect the old
text: a type that is composed and used, in either order, without and with a debug name; they pass in all
three runs. The array's rows 5 to 8 and 12 are the refused first composes of the test (four kinds, and the
type without a debug name). The count stays 308 because rows were added to existing tests. `zig fmt
--check src/zig build.zig build/zig tools/zig`: exit 0 in each run (`fmt.txt`).

The differential cases added by `97f2bdb75` were run once on `pb1-zz` before the fix
(`pre-fix-new-cases.txt`): every refusal in them has the old text there, so the four lines whose text the
lists expect to be new (`compose.instance.first.anon.*` and `.then`, P6int and P6num) are not yet as their
rows, and `num.recomposed.after.read` already is.

### 16.4 The builds and the exports

`pb2-c4` (`-Dzig-reprs=false`), `pb2-c3` (`-Dzig-reprs=VMArray`), `pb2-zz` (default), built one at a time
with `pb-base-raw/build.sh` at `e866e80ad` (`2026.11-502-ge866e80ad`), exit 0, 36 s each (`builds.tsv`).
No MoarVM commit was made between the builds and the end of the runs. Exports: 3037 symbols in each;
`pb2-zz`'s list is byte-identical to `pb2-c4`'s, `pb2-c3`'s and `pb1-zz`'s (`exports/exports-cmp.txt`,
four `cmp` exit 0; `exports/prefixes.tsv` has checksums and sizes). The kept builds `pb0-*` and `pb1-*`
were not rebuilt.

### 16.5 C against Zig

| run | result | raw |
|---|---|---|
| `diff.sh --programs=all`, base `pb2-c4`, head `pb2-zz` | **exit 0, identical**, both settings, 3 runs a side, cross-read identical, spesh census identical, 454 s | `diff/diff-c4.log` |
| `diff.sh --programs=all`, base `pb2-c3`, head `pb2-zz` | **exit 0, identical**, the same, 459 s | `diff/diff-c3.log` |

Lines: diff-nqp 11,128, diff-raku 2,497, serial 205, devirt 10, p6int 2,642 (2,640 before), p6num 543
(541), p6str 195, p6-raku 956, p6-serial 178 (175).

### 16.6 The campaign's tip against Task 7's tip

`pb-expected/compare-tips.py` with Task 5's kept outputs of `pb1-zz` (`.superpowers/pb/task5/diff-c4/`)
as the old side, the head of each of the two comparisons above as the new side, and `D2.tsv` and `G2.tsv`:
**39 rows read, 0 findings**, twice, the two outputs byte-identical (`compare-tips-diff-c4.txt`,
`compare-tips-diff-c3.txt`). Per output, in both settings unless said:

| output | changed | added | rows that apply |
|---|---|---|---|
| diff-nqp | 16 with the specialiser, 15 without | 0 | 16, 15 (3 of `D2.tsv`, 12 or 13 of `G2.tsv`) |
| serial | 3 | 0 | 3 (1 + 2) |
| serial-read | 3 | 0 | 3 (1 + 2) |
| p6int | 7 | 2 | 9 |
| p6num | 2 | 2 | 4 |
| p6-serial | 1 | 3 (the new case's `.roundtrip`, `.blob`, `.strings`) | 2 |
| p6-serial-read | 1, and the count `done: 58` to 59 | 1 | 2 |
| diff-raku, devirt, p6str, p6-raku | 0 | 0 | 0 |

No line was removed. So the two tips differ in exactly the two lists.

**The specialiser's census** (not a line of a program's output; the lists do not cover it). The censuses
of p6num, p6str and p6-raku are byte-identical between the tips (`census-cmp-diff-c4.txt`, `-c3.txt`: nine
`cmp` exit 0 each). p6int's is not, which made the driver's stage `compare` exit 1: 1,816 lines at the
campaign's tip, 1,813 now. The difference is the program's, not the library's (`census-check.sh`,
`census-check/result.txt`): `pb1-zz` (the old library) running the program as it is now gives a census
byte-identical to `pb2-zz`'s, and `pb2-zz` running the program as it was gives one byte-identical to Task
5's of `pb1-zz`. What differs (`census-difference.py`, `census-difference.txt`): the order of some lines;
the id the log prints after an inlined routine's name, higher by six for the thirteen
`census_subbyte_*` loops, which follow the two new cases in the program; and three lines of the program's
mainline that are no longer there (`sp_fastcreate` twice, one of them a `box_s` into a `BOOTStr`, and an
`sp_bind_s_nowb`): the mainline is one frame, the new cases are in it, and its one specialisation came out
differently. Why exactly those three was not looked into further by the task. Its review did (2026-12-07,
`pb-final-review.md`, report 2; run): the three lines are the inlined body of one call of the program's
helper `attribute()` (p6int-diff.nqp 497-498), the call `attribute('$!tail', str)` of the Subbyte class
(line 663), which was the mainline's last inline (the 63rd, 98 bytes) and now stays a call. That body makes
a `BOOTHash` and boxes a string into a `BOOTStr`; it allocates no P6int and no P6num, so no case stopped
testing a fast allocation and the REPRs' hooks emit what they did. The likely reason the inline is no
longer made is the inliner's limit on a frame's locals (`src/spesh/inline.c` 92-99), which the new cases'
own locals bring closer; that is a reading, the log gives no reason for an inline that was not tried.
Between C and Zig the census is identical
(16.5), and all twelve census files of p6int of the two comparisons are one file.

### 16.7 The branch's start against Task 7's tip

Task 5's checkers on the head of each comparison, the two outputs of each byte-identical:
`pb-vmarray-raw/compare.py` with the lists A to H: **0 findings**, 376 listed lines and 376 changed, as in
section 3 (`compare-start-diff-c4.txt`, `-c3.txt`). The new-cases checkers with `--on-top=D2.tsv
--on-top=G2.tsv`: the array's **0 problems** (43 rows counted per setting, each first equal to what
`G-new-lines.tsv` expects in its `old` and then held to its `new`), P6's **0 problems** (17 rows, 6 of them
new cases; the census rule of area E, 13 routines, still holds) (`new-cases-array-diff-c4.txt`,
`new-cases-p6-diff-c4.txt`, and `-c3`). Without the argument both checkers print on Task 5's kept outputs
what Task 5 kept (compared with `cmp` when the argument was added).

### 16.8 The reproductions

`ob-repro/PB-run.sh` on `pb1-c4`, `pb1-c3`, `pb1-zz` and on `pb2-c4`, `pb2-c3`, `pb2-zz` in one pass, 25
program-and-setting rows a build (`repro.txt`; outputs in `ob-repro/pb-out-task7/`).

- **`pb2-*`: every reproduction "fixed"**, in both settings, on all three builds (PB-D-recompose 22 checks,
  PB-D-fast-emission 3, PB-G-vmarray-compose 9, PB-G-fast-emission 3, and the others as in section 4).
- `pb1-*`, the campaign's tip, with the reproductions as they are now: the rows are section 4's except
  those that go by the text: PB-D-recompose "BUG in 6 of 22" (checks 5a to 5c, 6a to 6c: the old text
  where the new is expected), PB-D-fast-emission "BUG in 3 of 3" with the specialiser, PB-G-fast-emission
  "BUG in 3 of 3" with it and "1 of 3" without. In each the compose is refused as before; only the text is
  the old one.

What was changed in the reproductions (traces `3a11993`): PB-D-recompose's checks 5 and 6 and
PB-D-fast-emission's three expect the new P6 text; PB-G-fast-emission's `refused()` goes by the array's new
text; PB-G-vmarray-compose does not go by the text and has a dated note only. Checks 7a and 7b of
PB-D-recompose (a never-composed type read from a blob) keep the old text: a type read from a file counts
as composed.

### 16.9 The suites, the builds under the library, the refusal texts

| run | result | raw |
|---|---|---|
| nqp's suite under `pb2-zz` | exit 0, 150 files, 13,746 tests, PASS; verdict list byte-identical to the base's (`pb0-zz`) | `suites/` (`summary.tsv`, `lists-cmp.txt`) |
| Rakudo's `make test` under `pb2-zz` | exit 2, 600 files, 11,182 tests; verdict list byte-identical to the base's: the one known failing file, `t/04-nativecall/02-simple-args.t` | the same |
| the nqp build and the Rakudo build with `pb2-zz`'s library | exit 0 and 0 | `builds-under-pb2-zz/` |
| search of those six outputs for the texts | **0 files** for each of eight: the old and new P6 texts, the array's old and new, #2081's, "already in use and cannot be composed", "Unsupported int size", "Unsupported num size" | `refusals.txt` |

### 16.10 The C commits against upstream's tree

`apply-check.sh` (`apply-check.txt`), in a temporary index, nothing fetched: on `origin/main` `fcbdd7ab7`,
`cb2293623` applies after PR 1 and PR 4 (`06da51ea0`, `d9d291a3b`, `43a7c6fa0`, `58f1ce770`), and
`ef863ae07` after #2081's two commits and PR 5 (`74d00ce0b`, `d437a4618`, `de0fa8faa`). Neither applies
without the refusal it rewords (`58f1ce770`, `d437a4618`).

### 16.11 Not run, and what rests on what

Not asked for and not run: the spectest, the full-cleanup runs, the stress builds, the safe build, the
instruction counts. On runs: everything in 16.3 to 16.10. On reading: that the order of the reads and
checks inside each compose and what a refused compose leaves are unchanged (the diffs change the throw's
text only: in C an `if`/`else` on `repr_data->composed` inside the refusing branch, in Zig a constant
chosen by the same byte; for the array one string); that a caught refusal would not show in 16.9's search
(as section 15 says of the stop rule).
