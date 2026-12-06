# Ported-bugs interlude: the branch's start (Task 1, Steps 1 and 2)

Plan `traces/llm/plans/2026-12-06-ported-bugs-interlude.md`, spec
`traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md`. Everything here was run on 2026-12-06; the
raw files named are in `pb-base-raw/` (copies of what the runs left in `.superpowers/pb/base/` and
`.superpowers/pb/builds/`, which are not committed).

## 1. Branch and builds

Branch `zig-ported-bugs`, made from `zig-hash-engine` at `ba905bb5ab9356e1763416c35f585f281a9021c4`
(`moar --version`: `2026.11-448-gba905bb5a`, built with JIT support). Zig 0.17.1. nqp checkout `0a9a097f8`,
Rakudo checkout `96e42c25eb`, roast `8a08413a1609a4a54a1d6e3998d2ae02cde96fc1` (detached; it is what
`git ls-remote origin refs/heads/master` names on 2026-12-06).

Three prefixes under `.superpowers/pb/`, built one at a time by `pb-base-raw/build.sh`
(`rm -f src/gen/config.h src/gen/config.c src/gen/config.o`, then
`systemd-run --user --scope -q -p MemoryMax=10G zig build install --prefix <prefix> <options>`):

| prefix | options | REPRs in Zig | finished | seconds | load before | libmoar.so bytes | `.text` bytes | sha256 of libmoar.so |
|---|---|---|---|---|---|---|---|---|
| `pb0-c4` | `-Dzig-reprs=false` | none (P6int, P6num, P6str, VMArray in C) | 15:12:34 | 46 | 0.24 | 11,367,768 | 2,368,917 | `d0787148615401a5b7dcce08d76d4dc845d1e5f85a86070282db174f5c086ddf` |
| `pb0-c3` | `-Dzig-reprs=VMArray` | VMArray (the three box REPRs in C) | 15:13:11 | 37 | 1.36 | 11,359,192 | 2,360,533 | `e13489e3ff6a9f872b73da2e7fe082754f31f89c9d53e0993946bbc0672c4fa5` |
| `pb0-zz` | (default) | all four | 15:13:49 | 38 | 1.24 | 11,359,768 | 2,360,853 | `aab2a803a012d3bae2c88b21cdab4a216b496991b275d75aa800f7a0e0941cb8` |

Raw: `builds.tsv`, `exports/prefixes.tsv`, `exports/text-sizes.tsv`.

Exports: each libmoar exports 3037 dynamic symbols; the three lists are byte-identical (`cmp` exit 0 for
`pb0-zz` against each of the other two; `exports/exports-cmp.txt`, the list in `exports/exports-pb0-zz.txt`).
Each prefix runs nqp through the runner (`/tmp/claude-1000/tune-zig-prefix/bin/nqp-m` with
`LD_LIBRARY_PATH=<prefix>/lib`) and reports its own prefix (`exports/boot.txt`).

## 2. Base readings

One job at a time, driven by `pb-base-raw/master.sh` (stages in `master.log`, every stage exit 0; the
1-minute load was under 2.0 before every stage, build, test run and measurement, and is recorded per run in
the files named below).

### 2.1 Differential programs

`tools/bench/repr/diff.sh`, three runs a side, both settings (specialiser on, `MVM_SPESH_DISABLE=1`), all
nine programs, the serialization cross-reads and the specialiser census.

| comparison | start | end | exit | result |
|---|---|---|---|---|
| `pb0-c4` (base) against `pb0-zz` (head) | 15:15:39 | 15:24:02 | 0 after 503 s | identical |
| `pb0-c3` (base) against `pb0-zz` (head) | 15:24:02 | 15:31:26 | 0 after 444 s | identical |

Lines per program, the same in both comparisons and both settings: diff-nqp 11,106; diff-raku 2,497; serial
196; devirt 10; p6int 2,541; p6num 528; p6str 195; p6-raku 956; p6-serial 106. Cross-reads identical. Census
identical (lines: p6int 1,519; p6num 178; p6str 133; p6-raku 490). The two settings print the same lines.
Load before the runs: 0.46 to 1.71 (first comparison, 116 runs), 1.13 to 1.76 (second, 116 runs).
Raw: `diff/diff-c4.log`, `diff/diff-c3.log`, `diff/*-load.log`, `diff/*-libmoar.log` (which libmoar each
side mapped). The outputs of the five programs the expected-differences lists are written from are in
`pb-expected/base-lines/`.

### 2.2 Unit tests

`zig build test` in the three settings, and `zig fmt --check`:

| setting | exit | seconds | load before | result |
|---|---|---|---|---|
| default | 0 | 62 | 1.32 | 107/107 steps; 297/309 tests passed, 12 skipped; repr-test 119 pass, shim-test 13 pass |
| `-Dzig-reprs=VMArray` | 0 | 62 | 1.98 | the same |
| `-Dzig-reprs=false` | 0 | 62 | 1.10 | the same |

`zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0. Raw: `unit/`.

### 2.3 nqp and Rakudo `make test` (on `pb0-zz`)

`pb-maketest-driver.sh`; the runner maps `pb0-zz`'s libmoar (`suites/*.probe`).

| suite | exit | seconds | load before | result |
|---|---|---|---|---|
| nqp | 0 | 17 | 0.88 | Files=150, Tests=13746, PASS |
| Rakudo | 2 | 143 | 0.90 | Files=600, Tests=11182, FAIL in one file: `t/04-nativecall/02-simple-args.t`, subtests 17 and 18 (Wstat 512) |

The Rakudo failure is the one every earlier campaign's records have under every prefix (`p6-suites.md`,
`cfix-baseline.md`, `ngc-suites.md`): it is this machine's, not the branch's. The file lists
(`suites/nqp-pb0-zz.list`, `suites/rakudo-pb0-zz.list`) are the base for the later comparisons: the only
`notok` line is that file.

### 2.4 Spectest (on `pb0-zz`)

`pb-spectest-driver.sh`: `make -o spectest_update spectest` under `MemoryMax=24G`, `TEST_JOBS=24`, roast
`8a08413a1609a4a54a1d6e3998d2ae02cde96fc1`, the modified `packages/RT128156/lib/RT128156/Needed.rakumod`
left as it is. Start 15:41:12 (load 1.59), end 15:47:08, exit 0:
`Files=1365, Tests=138712, 348 wallclock secs (36.08 usr 10.26 sys + 4047.44 cusr 2336.36 csys = 6430.14 CPU)`,
`Result: PASS`; the list has 1365 files and no `notok`. Wall 5:55.91, maximum resident set size of the
`make` process tree's largest process 782,392 kB. Raw: `spectest/pb0-zz.list`, `spectest/pb0-zz.time`,
`spectest/runs.log`.

### 2.5 Instruction counts (on `pb0-zz`)

`pb-bench-instructions.sh` (the P6 family's kinds, `perf stat -e instructions:u`), three runs per kind and
setting (the plan asks for the reading, not a number of runs; three give a spread), 15:50:08 to 15:56:12,
load before each run 0.99 to 1.82 (186 runs). The table is `instructions/instructions.tsv` (setting, kind,
prefix, median, min, max, runs): 31 kinds a setting. The largest spread (max - min over the median) of any
row is 0.10 % (nospesh `startup`); the kinds of the P6 family's gate, as medians:

| kind | specialiser on | off |
|---|---|---|
| startup | 155,119,999 | 116,370,836 |
| box_i | 22,551,238,091 | 29,732,336,981 |
| box_u | 21,583,853,026 | 28,983,447,329 |
| box_n | 20,312,346,676 | 33,338,833,782 |
| box_s | 17,751,390,909 | 34,337,950,384 |
| unbox_i | 21,443,777,163 | 25,365,018,080 |
| unbox_u | 21,445,407,776 | 29,271,711,090 |
| unbox_n | 8,129,174,743 | 24,988,533,557 |
| unbox_s | 8,544,452,069 | 25,851,695,278 |
| attr_i8_bind | 20,013,883,416 | 35,066,345,259 |
| attr_i8_read | 19,322,827,643 | 33,165,481,187 |
| attr_i64_bind | 23,910,390,579 | 32,926,922,840 |
| attr_i64_read | 23,486,497,594 | 31,792,507,867 |

These are the numbers a change of `allocate` (decision 1's flag) and of P6opaque's attribute room (area E)
are compared with.

## 3. Reproductions (Step 6)

One program per area in `ob-repro/` (`PB-A-*` to `PB-H-*`), each printing per check what the build does,
what the fixed behaviour is by the spec's definition, and `BUG` or `as fixed`; `ob-repro/PB-run.sh` runs them
on a list of prefixes in both settings and keeps every output (`ob-repro/pb-out/`: 57 files,
`verdicts.tsv`, `load.log`). Run on the three builds, 16:16:06 to 16:16:20, load 1.26, 1.24, 1.38 before
each prefix; every run exit 0. The outputs are byte-identical between the three builds and between the two
settings (the older OB30 probe prints its known difference between the settings).

| area | program | on `pb0-c4`, `pb0-c3`, `pb0-zz`, both settings |
|---|---|---|
| A | `PB-A-compose-width.nqp` (24 checks: widths narrowed to 16 bits, the type after a compose that throws, `unsigned`, crafted REPR data in a serialized blob) | BUG in 20 of 24 (4 controls) |
| B | `PB-B-p6num-deserialize-widths.nqp` (crafted widths 64, 32, 16, 8, 4, 2, 1, 3, 0, 128) | BUG in 8 of 10 (2 controls) |
| C | `PB-C-deserialize-leak.nqp` through `PB-C-run.py` (100,000 failing loads, the allocator's own statistics; specialiser off only) | BUG in 2 of 2: 15.7 bytes kept per load, P6int and P6num |
| D | `PB-D-recompose.nqp` (15 checks and one line "open": an attribute of a never-composed type) | BUG in 11 of 15 (4 controls) |
| E | `PB-E-subbyte-layout.nqp` (4 checks; no Zig side) | BUG in 4 of 4 |
| F | `PB-F-p6str-describe-refs.nqp` and `PB-F-heap-snapshot-refs.py` (a heap snapshot's references of 40 P6str boxes) | BUG: 40 references of kind unknown |
| G | `PB-G-vmarray-compose.nqp` (OB11: 5 checks; 2 controls; row 31b: 2 checks) | BUG in 5 of 9: the five of OB11. **Row 31b's two checks print the fixed behaviour already** (`MVMArray: Type ... is already composed with another element kind`) |
| H | `PB-H-vmarray-copy.nqp` (11 checks) | BUG in 3 of 11: a hash and a one-dimensional MultiDimArray as the source (refused with `Can only splice from a VMArray, got a ...`, where the spec's definition asks the source for its elements) and string into object (spliced). **No null is dereferenced, and the five other cross-class pairs already throw** |
| E, A | the first probes `OB28-subbyte-attribute.nqp`, `OB30-attribute-width-spec-against-repr-data.nqp` | as in their register entries |

### 3.1 Restated on 2026-12-06 (Task 2 Step 0, after the spec's amendments)

The table above is Task 1's and is kept. What the amendments change in its reading:

- **PB-A, checks 6f and 6g** (`unsigned` 2 and 256 in crafted REPR data) took their "fixed" text from
  decision 3 applied to the deserializer, which the spec said of compose only. That is settled now: the
  deserializer reads any non-zero `unsigned` as 1. The two checks stand as written, and PB-A's verdict
  (BUG in 20 of 24) with them.
- **PB-D** had a line "open" outside its count (an attribute of a never-composed type). The amendments
  settle it: P6opaque marks a type as used when it lays a slot out from it, and a type read from a file
  counts as composed and as used. The line became check 6a, with 6b to 6d beside it, and checks 7a to 7c
  (a type read from a blob) were added; `PB-D-fast-emission.nqp` is new (the mark at the specialiser's
  emission sites: a box in a branch never taken, so that nothing but the emission uses the type). Run
  again on the three start builds on 2026-12-06 (23:37, load 0.29 to 0.85), before any fix:
  **PB-D: BUG in 16 of 22** (the 11 of before, 6a to 6c, 7a and 7b; six controls), both settings, the three
  builds alike; **PB-D-fast-emission: BUG in 3 of 3 with the specialiser** (the first compose is accepted
  although specialised code holds a fast box of the type) and "fixed (3 checks)" without it (three
  controls: nothing has used the type). The other programs' outputs of this run are byte-identical to
  Task 1's (`git diff` of `pb-out/` shows the PB-D files, `load.log` and `verdicts.tsv` only).
- **PB-H** (BUG in 3 of 11) measured the start builds against the draft's definition of area H, which the
  owner dropped: the refusal of a source that is not a VMArray and the copy of a string array into an
  object array are the ruled behaviour. So PB-H shows **no bug** by the amended spec; its three marks are
  the draft's. The program's expectations are Task 4's to bring in line (the plan keeps its cases as tests
  that the behaviour stays).
- **PB-G**: row 31b's two checks were already "as fixed"; area G is OB11 alone (the five BUG marks).

## 4. What rests on what

Everything in this file is a run. The comparison "identical" is `diff.sh`'s own verdict (exit 0), not a
reading of the outputs.
