# The boxing benchmark: the control against itself

```
Date:      2026-12-04 and 2026-12-05 (the run of record: 2026-12-05 00:13 to 02:12 CET)
Campaign:  P6 family in Zig, Task 2 Step 8 (plan traces/llm/plans/2026-12-04-zig-p6-family-reprs.md;
           spec traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md, section 8.2)
Program:   tools/bench/repr/p6-box-bench.nqp
Driver:    traces/llm/bench/p6-bench-driver.sh BASE HEAD ROUNDS
Control:   .superpowers/p6/p6-c-base (-Dzig-reprs=VMArray, built at MoarVM 5d2d09091), on both sides
Runner:    .superpowers/p6/runner (nqp-m)
Machine:   AMD Ryzen 9 5900X, 12 cores, 24 logical CPUs, scaling driver amd-pstate-epp, governor performance
Raw:       traces/llm/bench/p6-bench-raw/
```

**Result.** The plan's condition for this step, a spread of at most 2 percent per kind without the
specialiser, is **not met**: after the loops were sized, the first run was stopped when its spread was
plain, the cause was looked for, and one re-run with every run pinned to one CPU has a spread above 2
percent for 26 of 30 kinds without the specialiser (1.73 to 7.24 percent) and for 25 of 30 with it (0.33 to
16.08 percent). The numbers are in section 5. What to use as the bar of Task 5 wants a ruling; section 7
lists what the data offers.

## 1. What was measured, what was read, what was not done

Measured (files under `p6-bench-raw/`):

- `p6-c-base-p6-c-base/`: the run of record, `P6_ALLOW_SAME_SIDE=1 p6-bench-driver.sh p6-c-base p6-c-base 7`
  with the defaults (5 runs a side per round, both settings, pinned to CPU 1): 140 runs, every one exit 0
  with 30 lines, load before the runs 0.27 to 1.29 (`load.log`), exit 0. `summary.tsv` is the driver's
  table; `group-spread.tsv` and `range.tsv` are made from the same run files by `group-spread.py` and
  `run-range.py`.
- `p6-c-base-p6-c-base-unpinned-stopped/`: the first run, same command with the driver as it was then
  (no pin). Stopped by hand (the driver and its running program killed by PID) after 22 complete runs:
  rounds 1 and 2 of the setting without the specialiser, and three runs of round 3, the last of them
  incomplete (29 lines). `round-medians.tsv`, `range.tsv` and `group-spread.tsv` are made from its files
  (`round-medians.py`, `run-range.py`, `group-spread.py`).
- `pin-try/`: three short trials on four kinds without the specialiser (`pin-try.sh`, `range.tsv`), one
  with two kinds given four times (`repeat-*.out`; the program runs a kind once however often it is
  named, so this shows nothing more than six further pinned runs), and one with `perf stat`
  (`perf-*.txt`, `perf-*.out`).

Read only: the cores' ranking (`/sys/devices/system/cpu/cpu*/cpufreq/amd_pstate_prefcore_ranking`: 216 for
CPUs 1 and 2, down to 166 for CPU 10), read once on 2026-12-05 and not kept in a file.

Not done:

- No head exists; this is the control against itself and compares nothing.
- No second full re-run, no run with more than 5 runs per round, no run with address randomisation off
  beyond the 8-run trial.
- The benchmark was not run with the JIT off.

## 2. The benchmark

`p6-box-bench.nqp` prints one line per kind, `<kind> <seconds>`, the wall time of that kind's loops. 30
kinds: `box_i`, `unbox_i`, `box_u`, `unbox_u` (one operation per iteration on a type of each width 8, 16,
32, 64), `box_n`, `unbox_n` (32, 64), `box_s`, `unbox_s`, and `attr_<t>_bind`, `attr_<t>_read` for an
attribute of each of `i8 i16 i32 i64 u8 u16 u32 u64 n32 n64 s` in one P6opaque object. Every kind checks
a sum or the last value written and dies when it is wrong.

A kind's iterations run in a routine that is called once per 1,000 iterations with the types, boxes or
object as arguments, so that with the specialiser the routine is specialised on its argument types and
the operations in it are the specialised ones; the first shape, one long loop per kind, ran the general
operations under the specialiser (a loop entered once is replaced on the stack and loses the argument
types). The boxes that are unboxed are made outside the routine that unboxes them (OB29).

Sizes: the iteration counts (25 to 80 million per kind) make each kind last 1.80 to 2.43 seconds without
the specialiser (the medians of the run of record), 63.7 seconds a run; with the specialiser 0.42 to 1.51
seconds, 37.3 seconds a run. The plan asks for 1 to 3 seconds without the specialiser.

## 3. The method

`p6-bench-driver.sh BASE HEAD ROUNDS`, as the base gates of this campaign (`p6-base.md`): two settings,
`nospesh` (`MVM_SPESH_DISABLE=1`) and `spesh` (`MVM_SPESH_BLOCKING=1`); in each, `ROUNDS` rounds; a round
is `RUNS` runs a side (default 5), the sides alternating run by run and the side that goes first
alternating round by round; before every run the 1-minute load is under 2.0; every run under
`systemd-run --user --scope -q -p MemoryMax=10G`. A round's value for a side and kind is the median of its
runs. **Spread** = (maximum - minimum of a side's round values) / their median. `summary.tsv` has it per
setting, kind and side, and the ratio of the two sides' medians. With the control on both sides the two
"sides" are two samples of the same thing; the tables below give both and the larger.

Since the re-run the driver pins every run to one logical CPU (`PIN_CPU`, default 1; `none` for no pin)
and writes `settings.log` (arguments, pin, the checksums of the two libraries). `BASE` equal to `HEAD`
needs `P6_ALLOW_SAME_SIDE=1`.

## 4. The first run, and where its noise came from

The first run (no pin) was stopped after two complete rounds without the specialiser, because the outcome
was already decided: over the four round values that existed per kind (two rounds, two sides)
`round-medians.tsv` has a spread of 1.21 percent (`attr_u64_bind`) to 12.13 percent (`attr_n32_bind`), and
**27 of 30 kinds above 2 percent**; further rounds can only widen a maximum minus a minimum. Single runs
of a kind ranged over 6.75 percent (`box_s`) to 24.16 percent (`attr_u64_bind`) of their median across the
22 complete runs, and one run of `unbox_u` took 7.27 seconds against a median of 2.31 (`range.tsv`). The
sum of a run's 30 kinds was steadier: over the two complete rounds its round values differ by 0.62 percent
on one side and 1.92 on the other (`group-spread.tsv`, the line `all`). Within a run a slow kind stood
beside a fast one: the noise is per kind and per run, not a slow or a fast process.

Three trials on four kinds without the specialiser, 8 runs each, range = (maximum - minimum) / median
over the runs (`pin-try/range.tsv`):

| Kind | no pin | pinned to CPU 1 | pinned, address randomisation off (`setarch -R`) |
|---|---|---|---|
| `unbox_i` | 12.20% | 9.09% | 6.31% |
| `box_s` | 26.41% | 9.90% | 5.60% |
| `attr_i16_bind` | 18.65% | 6.74% | 6.17% |
| `attr_n32_bind` | 10.41% | 4.83% | 5.31% |

Pinning removes a good part: the cores of this machine do not have the same top speed, and an unpinned
process is moved between them. What is left with the pin is still 5 to 10 percent from run to run, and
turning address randomisation off does not remove it. `perf stat` on two kinds, 5 runs each, pinned
(`pin-try/perf-*`): the user-space instruction count of a run is the same to 0.02 percent (for
`attr_i8_read` without the specialiser 33,164,590,993 to 33,170,588,608; with it 19,322,110,589 to
19,323,480,012), while the cycles of the same runs differ by 7 percent (10,566,766,781 to 11,358,067,671
without the specialiser). The program does the same work every run; how fast the processor does it varies
from process to process. Why was not found (not looked for further).

Address randomisation was left on for the run of record: with it off both sides of a later comparison
would each get one fixed layout, and a difference between two fixed layouts is not a difference between
two builds.

## 5. The run of record: pinned to CPU 1, 7 rounds of 5 runs a side

From `p6-c-base-p6-c-base/summary.tsv`. Medians are the first side's (seconds); the two spread columns are
the two sides (both the control); "larger" is the larger of the two; the ratio is second side over first.

| Kind | nospesh median (s) | nospesh spread, first side | second side | larger | spesh median (s) | spesh spread, first side | second side | larger | ratio nospesh | ratio spesh |
|---|---|---|---|---|---|---|---|---|---|---|
| box_i | 1.9738 | 3.90% | 3.91% | 3.91% | 1.3070 | 0.70% | 1.12% | 1.12% | 1.0052 | 1.0031 |
| unbox_i | 1.9432 | 3.31% | 2.07% | 3.31% | 1.4436 | 3.89% | 4.25% | 4.25% | 0.9973 | 1.0014 |
| box_u | 1.7993 | 3.86% | 3.19% | 3.86% | 1.3965 | 1.20% | 1.99% | 1.99% | 0.9959 | 0.9872 |
| unbox_u | 2.3133 | 2.98% | 3.44% | 3.44% | 1.4973 | 1.57% | 2.34% | 2.34% | 0.9932 | 0.9839 |
| box_n | 2.1872 | 3.69% | 2.79% | 3.69% | 1.1804 | 0.77% | 0.75% | 0.77% | 1.0046 | 1.0008 |
| unbox_n | 1.8562 | 5.50% | 7.24% | 7.24% | 0.4241 | 0.28% | 0.33% | 0.33% | 1.0168 | 1.0005 |
| box_s | 2.2392 | 2.14% | 2.34% | 2.34% | 1.0498 | 0.62% | 4.02% | 4.02% | 1.0006 | 0.9992 |
| unbox_s | 2.0563 | 5.67% | 1.37% | 5.67% | 0.4233 | 0.28% | 0.78% | 0.78% | 1.0002 | 1.0002 |
| attr_i8_bind | 2.3734 | 3.01% | 2.44% | 3.01% | 0.9636 | 4.29% | 1.06% | 4.29% | 1.0062 | 1.0011 |
| attr_i8_read | 2.1684 | 4.40% | 5.52% | 5.52% | 0.9692 | 6.74% | 9.86% | 9.86% | 1.0176 | 1.0696 |
| attr_i16_bind | 2.1068 | 1.41% | 3.44% | 3.44% | 0.9971 | 8.68% | 6.35% | 8.68% | 1.0040 | 0.9996 |
| attr_i16_read | 1.9560 | 4.31% | 3.30% | 4.31% | 0.9574 | 7.96% | 8.25% | 8.25% | 1.0019 | 1.0281 |
| attr_i32_bind | 2.3355 | 2.47% | 2.96% | 2.96% | 1.3237 | 3.88% | 5.24% | 5.24% | 1.0056 | 1.0009 |
| attr_i32_read | 2.1771 | 4.52% | 2.16% | 4.52% | 1.2408 | 4.03% | 6.73% | 6.73% | 1.0128 | 1.0106 |
| attr_i64_bind | 2.1160 | 0.88% | 1.84% | 1.84% | 1.3062 | 8.51% | 5.16% | 8.51% | 1.0038 | 1.0225 |
| attr_i64_read | 1.9991 | 2.03% | 6.05% | 6.05% | 1.2398 | 4.96% | 6.39% | 6.39% | 0.9961 | 0.9764 |
| attr_u8_bind | 2.1675 | 2.05% | 3.42% | 3.42% | 1.2334 | 4.95% | 6.30% | 6.30% | 0.9969 | 0.9749 |
| attr_u8_read | 2.2238 | 3.07% | 1.96% | 3.07% | 1.1795 | 8.42% | 5.37% | 8.42% | 0.9957 | 1.0002 |
| attr_u16_bind | 2.1563 | 2.11% | 3.15% | 3.15% | 1.4053 | 3.32% | 3.57% | 3.57% | 1.0045 | 0.9857 |
| attr_u16_read | 2.1820 | 1.29% | 1.73% | 1.73% | 1.3762 | 4.27% | 3.86% | 4.27% | 0.9990 | 1.0203 |
| attr_u32_bind | 1.9941 | 2.77% | 2.27% | 2.77% | 1.3876 | 3.82% | 3.61% | 3.82% | 0.9957 | 1.0013 |
| attr_u32_read | 2.0180 | 1.75% | 2.47% | 2.47% | 1.3735 | 5.07% | 7.37% | 7.37% | 0.9924 | 1.0111 |
| attr_u64_bind | 2.1279 | 2.32% | 2.54% | 2.54% | 1.4856 | 4.55% | 6.56% | 6.56% | 1.0009 | 1.0055 |
| attr_u64_read | 2.1669 | 1.00% | 2.14% | 2.14% | 1.5032 | 6.05% | 15.91% | 15.91% | 0.9940 | 1.0112 |
| attr_n32_bind | 2.0607 | 1.81% | 1.91% | 1.91% | 1.5056 | 3.61% | 5.55% | 5.55% | 1.0034 | 0.9989 |
| attr_n32_read | 1.9852 | 1.88% | 1.47% | 1.88% | 1.4042 | 9.22% | 9.46% | 9.46% | 1.0006 | 1.0397 |
| attr_n64_bind | 2.1861 | 2.03% | 1.74% | 2.03% | 1.5057 | 7.51% | 6.80% | 7.51% | 0.9908 | 0.9985 |
| attr_n64_read | 2.0835 | 2.38% | 2.80% | 2.80% | 1.4381 | 12.95% | 16.08% | 16.08% | 0.9968 | 0.9955 |
| attr_s_bind | 2.3377 | 3.43% | 5.22% | 5.22% | 1.4111 | 0.79% | 3.70% | 3.70% | 0.9917 | 0.9988 |
| attr_s_read | 2.4343 | 3.16% | 3.99% | 3.99% | 1.4121 | 1.96% | 4.67% | 4.67% | 1.0063 | 0.9986 |

Without the specialiser the larger spread is at most 2 percent for four kinds (`attr_i64_bind` 1.84,
`attr_u16_read` 1.73, `attr_n32_bind` 1.91, `attr_n32_read` 1.88) and above it for 26, up to 7.24
(`unbox_n`). With the specialiser it is at most 2 percent for five kinds (`box_i` 1.12, `box_u` 1.99,
`box_n` 0.77, `unbox_n` 0.33, `unbox_s` 0.78) and above it for 25; every attribute kind is above, up to
16.08 (`attr_n64_read`) and 15.91 (`attr_u64_read`).

The ratio of the two sides, which with the control on both sides should be 1: without the specialiser
0.9908 to 1.0176 (largest distance from 1: `attr_i8_read` 1.0176, `unbox_n` 1.0168, `attr_i32_read`
1.0128); with it 0.9749 to 1.0696 (`attr_i8_read` 1.0696, `attr_n32_read` 1.0397, `attr_i16_read` 1.0281).
So this control cannot tell a difference of under about 2 percent per kind without the specialiser, or
under about 7 percent per kind with it, from no difference.

## 6. Sums of kinds

`group-spread.tsv` (`group-spread.py`): the same definitions with a run's value being the sum of a group's
kinds.

| Group | nospesh median (s) | spread, first side | second side | ratio | spesh median (s) | spread, first side | second side | ratio |
|---|---|---|---|---|---|---|---|---|
| box and unbox (8 kinds) | 16.38 | 1.49% | 1.44% | 0.9975 | 8.73 | 0.87% | 1.23% | 0.9975 |
| attribute binds (11) | 24.09 | 2.00% | 1.87% | 0.9946 | 14.48 | 1.20% | 2.38% | 1.0041 |
| attribute reads (11) | 23.45 | 2.08% | 2.43% | 0.9967 | 14.19 | 3.32% | 4.48% | 1.0054 |
| P6int kinds (20) | 42.22 | 1.27% | 1.09% | 1.0037 | 25.50 | 1.41% | 4.29% | 1.0099 |
| P6num kinds (6) | 12.34 | 1.22% | 1.75% | 1.0079 | 7.59 | 1.64% | 3.90% | 0.9992 |
| P6str kinds (4) | 9.06 | 1.99% | 2.59% | 1.0020 | 4.31 | 0.88% | 1.60% | 1.0024 |
| all 30 | 63.72 | 1.09% | 1.46% | 1.0012 | 37.58 | 1.78% | 3.60% | 1.0011 |

The sums are steadier than the kinds, and their ratios are within 1 percent of 1 in both settings.

## 7. What wants a ruling

The plan: "This spread, or 2 percent if larger, is the bar of Task 5." The task's instructions: stop and
report if the spread without the specialiser is above 2 percent for some kind after sizing the loops and
one re-run. That is the case. What the data offers:

1. **The plan's sentence as it stands**: the bar per kind is the larger spread of section 5 (1.73 to 7.24
   percent without the specialiser, 0.33 to 16.08 with it). A regression of several percent in one kind
   would pass.
2. **Sums of kinds** (section 6): a bar of about 2.6 percent without the specialiser and 4.5 with it for
   the seven sums, or the ratios, which stayed within 1 percent of 1.
3. **Instruction counts** instead of seconds (`perf stat -e instructions:u`, one kind per process): the
   same to 0.02 percent from run to run in the trial, so a bar of a tenth of a percent per kind is
   possible; it counts work, not time, and needs a driver that starts one process per kind (`KINDS`
   already selects one).
4. **More runs per round**: the run-to-run range with the pin is 5 to 10 percent; by the usual square-root
   rule a 2 percent spread over 7 rounds needs on the order of 20 runs a side per round, four times the
   two hours this run took, and some kind of thirty would still be above by chance.

Nothing here was decided; the driver's default (pinned, 5 runs) and this record are what exists.
