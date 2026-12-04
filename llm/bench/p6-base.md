# p6 base gates: the rebased port against the C collector and C REPRs at 41a4d2b3d: oracle 8 of 8, crc-getter 0.996 / 0.994 and 0.992 / 1.001, spectest wall 1.003 / RSS 0.997, the same two failing files on both sides

```
p6 base record (Task 1, Step 4; spec 8.1: the gates the rebase of 2026-12-02 left unrun)
Date:          2026-12-04 21:05:27-22:23:45 CET, one stage at a time (p6-base-raw/master.sh, master.log)
MoarVM:        branch zig-p6-family at 41a4d2b3d (= zig-hash-engine; no campaign code yet), tree clean
Sides:         control b-cc-base / b-cc-orcl: -Dzig-gc=false (C collector; the REPR switch then defaults to off, so the C
               array as well; the [zig] section, i.e. hash engine, intcache and time, stays Zig)
               head    b-zz-base / b-zz-orcl: the defaults (Zig collector, Zig array)
               -orcl adds -Dgc-debug=1. All four built at 41a4d2b3d (p6-prefixes.md); LTO, ReleaseFast, x86-64-v3,
               nursery 16 MiB; 3,037 exports (3,039 with gc-debug), the same list within each pair; prefix paths of
               equal length within each pair
Runner:        <rakudo>/rakudo-m (execs /tmp/claude-1000/tune-zig-prefix/bin/moar, a link to .superpowers/p6/runner;
               libmoar from LD_LIBRARY_PATH); nqp 0a9a097f8, rakudo 96e42c25eb, roast fb1d87214 (p6-prefixes.md)
CPU:           AMD Ryzen 9 5900X (24 threads), 32 GB, no swap. No raku or moar process before any stage
Raw:           p6-base-raw/ (master.sh, master.log, oracle/, crc-ab/, spectest/, solo/)
```

## Verdict

| Gate | Reading | Result |
|---|---|---|
| Oracle, group a | 8 of 8 cells exit 0, raw logs byte-identical | pass |
| crc-getter, plain | wall 0.996 (inside the control's range), RSS 0.994 (below the control's range) | pass |
| crc-getter, `--bad-packages` | wall 0.992 (inside), RSS 1.001 (inside) | pass |
| Spectest, wall and peak RSS | wall 1.003 (inside the control's range), RSS 0.997 (inside) | pass |
| Spectest, failures | the same two files fail in all six runs, three a side; nothing fails on one side only | pass by the rule; **a finding** (below) |

Nothing here stops the campaign: no cell differs, no ratio is outside the control's spread and above 1 percent,
and no failure is on one side only. No re-run was needed or taken.

**The finding: the spectest is no longer clean on this stack, on either build.** `t/spec/S02-types/WHICH.t` and
`t/spec/S32-num/int.t` fail in every run of both sides. Both are the pinned roast (fb1d87214, 2026-11-01) being
older than the rebased Rakudo (96e42c25eb, on upstream 152a229a04 of 2026-12-02), not the VM; see "Failures".
The campaign's rule "zero new failures" still has a meaning (the same two files, the same two tests, on both
sides), but "the spectest passes" is not true any more, and Task 5's reading has to say so.

## 1. The collector oracle

```
Environment:   MVM_SPESH_DISABLE=1 RAKUDO_NO_PRECOMPILATION=1 MVM_GC_LOG; tier 2 adds MVM_GC_DEBUG_RSS=104857600;
               each cell under systemd-run --user --scope -q -p MemoryMax=10G
Commands:      first tools/bench/gc/oracle.sh --base=b-cc-orcl --head=b-cc-orcl --volume=10000 (the toolchain repeats),
               then sh traces/llm/bench/p6-oracle-driver.sh <root>/oracle b-cc-orcl b-zz-orcl; per cell
               tools/bench/gc/oracle.sh --base=B --head=H --volume=V [--bad-packages] --tier=T --out=... (three logged
               runs of crc-sequential.raku per side; each side repeatable, then base-1 against head-1)
Load:          1-minute load before each cell 0.93-1.13 (matrix column 7)
Raw:           p6-base-raw/oracle/matrix.tsv (group volume set tier exit seconds load lines raw_cmp),
               <cell>-{base,head}.log (base-1.log and head-1.log of each cell), oracle-driver.out, oracle-self.log
```

Self-check, 21:05:27-21:06:03: exit 0, "identical (tier 1, 55 lines)", three runs a side.

| group | volume | set | tier | exit | seconds | load before | log lines | raw cmp base-1/head-1 |
|---|---:|---|---:|---:|---:|---:|---:|---|
| a | 10000 | plain | 1 | 0 | 36 | 0.93 | 55 | same |
| a | 10000 | plain | 2 | 0 | 36 | 1.04 | 55 | same |
| a | 10000 | bad | 1 | 0 | 36 | 1.02 | 55 | same |
| a | 10000 | bad | 2 | 0 | 36 | 1.13 | 55 | same |
| a | 100000 | plain | 1 | 0 | 198 | 1.07 | 361 | same |
| a | 100000 | plain | 2 | 0 | 200 | 1.02 | 361 | same |
| a | 100000 | bad | 1 | 0 | 198 | 1.06 | 362 | same |
| a | 100000 | bad | 2 | 0 | 199 | 1.10 | 362 | same |

**8 of 8.** Every cell: `oracle.sh` exit 0, each side repeatable over its three runs, and the raw per-collection
logs of base run 1 and head run 1 byte-identical (`cmp`), the tier-2 fields included. The driver exited 0. After
the rebase the Zig collector and the Zig array still make the collections the C ones make: the same counts, the
same promoted bytes, the same frees. (The `--bad-packages` cells at volume 100,000 have 362 lines where the
VMArray campaign's had 361; both sides have them, and the nqp and Rakudo under them are newer.)

## 2. crc-getter A/B

```
Program:       tools/bench/gc/crc-getter.raku, spesh and precompilation on
Command:       sh traces/llm/bench/p6-crc-ab-driver.sh <root>/crc-ab b-cc-base b-zz-base; per setting
               systemd-run --user --scope -q -p MemoryMax=10G sh tools/bench/gc/ab.sh --base=<b-cc-base>/lib
                   --head=<b-zz-base>/lib --rounds=7 --runs=5 --volume=100000 [--bad-packages] --out=...
               one untimed warm-up per side; side order rotated per round; load < 2.0 before every run
When:          plain 21:21:42-21:30:17, --bad-packages 21:30:17-21:39:14
Load:          1-minute load before each timed run (load.log): plain 1.01-1.47, --bad-packages 1.03-1.48
Raw:           p6-base-raw/crc-ab/{plain,bad}/ (<side>-r<round>-<run>.time, .out, load.log, summary.md),
               {plain,bad}.stderr, runs.log (ab.sh's exit: 0, 0). All 140 timed runs exit 0 and print "RUN 5"
```

Cells: median of the 7 round medians [min-max of the round medians]; each round median over 5 runs. Spread =
(max - min of the round medians) / their median. "Within the spread" is read as in `va-crc-ab.md` and
`ngc-crc-ab.md`: the head's median of round medians lies inside the control's min-max of round medians.

| setting | side | wall s | peak RSS kB |
|---|---|---:|---:|
| plain | C b-cc-base | 7.28 [7.24-7.37] | 303744 [302072-305372] |
| plain | Zig b-zz-base | 7.25 [7.20-7.32] | 302020 [301740-303864] |
| --bad-packages | C b-cc-base | 7.66 [7.59-7.71] | 304328 [304104-307936] |
| --bad-packages | Zig b-zz-base | 7.60 [7.57-7.65] | 304728 [304200-306156] |

| setting | Zig/C wall | C wall spread | in range | Zig/C RSS | C RSS spread | in range |
|---|---:|---:|---|---:|---:|---|
| plain | 0.996 | 0.0179 | yes | 0.994 | 0.0109 | below it: 302020 under the C's lowest round, 302072 |
| --bad-packages | 0.992 | 0.0157 | yes | 1.001 | 0.0126 | yes |

- Wall: 0.996 and 0.992, the head's median inside the control's range both times. **Pass.**
- RSS, `--bad-packages`: 1.001, inside. **Pass.**
- RSS, plain: 0.994. The head's median lies 52 kB below the control's lowest round median, so it is outside the
  control's range on the low side and not above 1 percent. **Pass** by the stop rule (outside the spread *and*
  above 1 percent); no re-run was taken for a reading on the favourable side.

Nothing is claimed inside the spreads. For reference only (spec 8.1), the collector campaign's acceptance read
1.003 wall and 1.000 RSS on its spectest and had the crc-getter's `--bad-packages` wall at 1.010; here the port
is at or below the C control on the crc-getter in both settings.

## 3. Spectest A/B

```
Command:       sh traces/llm/bench/p6-spectest-driver.sh <root>/spectest b-cc-base b-zz-base: six runs in the order
               base head head base base head, one at a time; per run, in the rakudo checkout,
               LD_LIBRARY_PATH=<side>/lib TEST_JOBS=24 systemd-run --user --scope -q -p MemoryMax=24G
                   python3 tools/bench/timev.py <out>.time make -o spectest_update spectest
               (24G, not the 10G of the other stages: 24 test jobs together need more, as in the va and ngc drivers);
               roast fb1d87214 verified and .precomp under t/spec removed before each run; the caller's MVM_*,
               RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and RAKULIB removed; before each run a probe through
               ./rakudo-m showed it mapped the side's libmoar.so ("maps" in runs.log)
When:          21:39:15-22:23:45
Raw:           p6-base-raw/spectest/ (runs.log, run<N>-<side>.time, run<N>-<side>.log, analysis.txt from analyze.py,
               the VMArray campaign's script, run as `analyze.py <raw> va-spectest-raw`), p6-base-raw/solo/
```

Load before each run (1-, 5-, 15-minute; the driver waited for a 1-minute load under 2.0; no moar or raku
process before any run). The 5- and 15-minute loads are the preceding 24-job run's.

```
run 1 base start 21:39:15 load 1.03 1.10 1.06
run 2 head start 21:47:46 load 0.82 9.26 7.11
run 3 head start 21:55:50 load 1.15 11.25 10.74
run 4 base start 22:03:53 load 1.12 11.28 12.67
run 5 base start 22:11:55 load 0.87 11.50 14.00
run 6 head start 22:18:49 load 1.91 13.03 15.11
```

Per run (every run: Files=1365, Tests=137065, `make` exit 2, Result: FAIL, the two files below):

| run | side | wall s | peak RSS kB | user CPU s | harness line: cusr / csys |
|---:|---|---:|---:|---:|---|
| 1 | base | 331.13 | 784084 | 4084.53 | 4044.52 / 2057.55 |
| 2 | head | 303.66 | 815060 | 4376.12 | 4334.55 / 1060.76 |
| 3 | head | 302.67 | 829864 | 4370.68 | 4329.66 / 1030.83 |
| 4 | base | 301.87 | 831964 | 4379.76 | 4339.27 / 998.23 |
| 5 | base | 294.03 | 836860 | 4289.18 | 4248.88 / 1097.31 |
| 6 | head | 295.29 | 833880 | 4242.72 | 4202.09 / 1209.26 |

| | base b-cc-base | head b-zz-base | head/base |
|---|---|---|---:|
| wall s, median [range] (spread) | 301.87 [294.03-331.13] (0.1229) | 302.67 [295.29-303.66] (0.0277) | 1.003 |
| peak RSS kB, median [range] (spread) | 831964 [784084-836860] (0.0634) | 829864 [815060-833880] (0.0227) | 0.997 |
| user CPU s, median | 4289.18 | 4370.68 | 1.019 |

Gate ("a spectest wall or RSS ratio outside the control's spread and above 1 percent" stops the campaign):

- Wall 1.003: the head median (302.67 s) is inside the control's range (294.03-331.13 s) and under 1 percent.
  **Pass.**
- RSS 0.997: the head median (829,864 kB) is inside the control's range (784,084-836,860 kB). **Pass.**

How much the pass rests on run 1. The control's range is wide because of its first run: 331 s, with twice the
system time of every other run (2,058 s against 998-1,209 s) and the lowest peak RSS. It was the first 24-job
run after a quiet period, on either side; what made it slow was not looked into. Without it the control's two
runs are 301.87 and 294.03 s, and the head median, 302.67 s, lies 0.8 s above the higher one: outside that
narrower range, by 0.3 percent, so still not "outside and above 1 percent". The runs next to each other in time
say the same: run 4 (base) 301.87 s against runs 2 and 3 (head) 303.66 and 302.67 s, +0.6 and +0.3 percent;
run 5 (base) 294.03 s against run 6 (head) 295.29 s, +0.4 percent. So the port reads about 0.3 to 0.6 percent
slower in wall time on the spectest in every adjacent pair, which is the 1.003 the collector campaign accepted
for the Zig collector against the C one (ngc: 1.003 wall, 1.000 RSS). Three runs a side cannot say more.
The user-CPU ratio of medians, 1.019, is an effect of the order: the last two runs (5 base, 6 head) used about
2 to 3 percent less CPU than runs 2 to 4, and the median picks run 5 on the base side and run 3 on the head
side. Pairwise, user CPU is -0.1 to -0.2 percent (runs 2, 3 against 4) and -1.1 percent (run 6 against 5).

Against the VMArray campaign's spectest (va-spectest.txt, 2026-11-17, before the rebase): about 288 s then, about
300 s now, and the harness's child system time went from about 400 s to about 1,000 s, on both sides. The stack
under the VM changed (upstream's 26 MoarVM commits with mimalloc 3.7.0, newer nqp and Rakudo), so this is not a
same-commit comparison and nothing is concluded from it; it is noted for whoever compares the two records.

### Failures

All six runs list the same two files in the Test Summary Report, with the same failing tests:

| file | harness | alone (`./rakudo-m -Ilib <file>`), both sides, output byte-identical between the sides |
|---|---|---|
| `t/spec/S02-types/WHICH.t` | Tests: 7 Failed: 1 (test 7), exit 1, "planned 1657 tests but ran 7" | `not ok 7 - AST.raku returns self`: expected 'AST', got a Failure, then dies "No such symbol 'AST'" at line 445 |
| `t/spec/S32-num/int.t` | Tests: 165 Failed: 1 (test 108), exit 1 | `not ok 108 - UInt is a subset`: expected 'Perl6::Metamodel::SubsetHOW', got 'Metamodel::SubsetHOW' (line 152); the other 164 pass |

Classification: **neither is the VM's.** Both test names that the Rakudo source changed: upstream Rakudo
428aace216 ("Remove the legacy backend (#6953)", 2026-11-30) is among the 68 commits the rebase of
`zig-build-spec` picked up, and it removed the `AST` symbol and the `Perl6::` prefix of the metamodel classes.
The roast commit the campaigns pin (fb1d87214, 2026-11-01) predates that and still tests the old names. The two
files fail identically on the C collector with C REPRs and on the port, in the harness (three runs a side) and
alone (one run a side, `p6-base-raw/solo/`, the two sides' output equal under `cmp`). No file failed on one side
only, so no 20-run classification was needed. Tests=137065 is the earlier campaigns' 138,715 less the 1,650
tests `WHICH.t` no longer reaches.

TODO-passed: all six runs list the same 30 files and tests. That is the 29 of the earlier campaigns
(va-spectest-raw/run1-base.log) plus `t/spec/S32-io/io-path-unix.rakudo.moar` test 23, on both sides.

**Zero failures on one side only; two files fail on both sides because the pinned roast is older than the
rebased Rakudo.**

## What this record does not cover

- The control keeps the `[zig]` section (hash engine, intcache, time) in Zig; a `-Dzig-impl=false` build was
  not part of this gate.
- The stress and gc-debug level 2/3 builds, Rakudo's `make test`, nqp's suite and the Perl build were not run
  here (Task 5 runs the suites for the family).
- The first spectest run's slowness (above) was not investigated.
