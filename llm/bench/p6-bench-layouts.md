# The boxing benchmark over many layouts (ruling R19)

2026-12-05. Diagnostic only: no committed code change; every working-tree change made for a build is put back
by the build script. Raw files and scripts: `p6-bench-layouts-raw/`.

Why: `p6-bench-hunt.md` shows that a change of layout alone moves a kind of this benchmark by as much as the
head's miss, and that one layout of the head misses on nothing. With two layouts of the head's code and three
of the control's it does not say whether the REPRs themselves cost anything below about 5 percent per kind.
This experiment measures the head's code and the control's code over eight layouts each and gives the ratio
with an interval.

## 1. Method, fixed before the data

This section, `plan.py`, `plan.tsv`, `build-all.sh`, `run.py` and `analyse.py` were written and committed to
traces before the first layout was built and before any run; the commit is the timestamp. What was changed
afterwards, if anything, is listed in section 2 with the reason.

**Builds.** Sixteen padded builds from the tip of the branch (MoarVM 8f9d8db3d; its difference from the commit
of the builds of record, eed2b308b, is in `docs/`, `tools/bench/repr/README.md` and the traces pointer): eight
of the control's code (`-Dzig-reprs=VMArray`, prefixes `p6-c-lay1` to `p6-c-lay8`) and eight of the head's
code (default options, `p6-n-lay1` to `p6-n-lay8`). Each is made by `p6-bench-hunt-raw/stage2-build.sh` from
four pads drawn by `plan.py` from `random.Random(20261205)`, sixteen independent draws, the control's first
(`plan.tsv`):

- one section pad: bytes of nop that the linker places between libuv's code and the Zig object's, so that
  everything behind libuv moves by its size;
- three function pads: a kept, never-called function of nop at the top of a C file, which moves that file's
  code and all C code behind it in the link order by its size (and adds a frame description, which moves the
  whole of `.text` by a further 0x10 or 0x20). The three files are drawn without replacement from 135
  candidates: the C files of the `[core]` section of `build/sources.list` that begin with `#include "moar.h"`,
  that no Zig file replaces, that are not generated, and that are not `src/core/callsite.c` (which carries the
  section pad).

Every pad's size is 16 k bytes, k uniform in 1 to 256 (16 to 4,096 bytes; three sizes in four are not
multiples of 64). Sizes finer than 16 are not possible this way, because functions are aligned to 16. A pad
moves code, and with it every section behind `.text`; it does not reorder functions, and it does not move
libuv, which sits before every pad. The Zig object moves as a block (by the section pad); the C files move
against each other and against the Zig object.

The two unpadded builds of record, `p6-c-base` and `p6-n-base`, are measured in the same rounds and reported,
and are **not** in the analysis: the unpadded head is the reading that started the hunt.

Checks per padded build (`build-all.sh`, `builds-check.tsv`): the build exits 0; the exported names and types
are the control's list; `.text` grew by exactly the sum of the four pads (a pad in a file that is not compiled
would be missing); `nqp-m -e 'say("boots")'` prints `boots`; `git status --short -- src build build.zig` is
empty after the build. `diff.sh --programs=p6` against `p6-c-base` is run on one padded build a side
(`p6-c-lay1`, `p6-n-lay1`).

**Runs.** `run.py`. Eight kinds: the four that missed (`attr_n32_bind`, `attr_n64_bind`, `attr_s_bind`,
`attr_s_read`), `attr_i8_bind`, `attr_u64_bind`, `box_s`, `box_i`. One process per run of one kind, pinned to
CPU 1 as the driver pins, under `MemoryMax=10G`, with `perf stat -e cycles:u,instructions:u`. Ten processes
per build and kind in each of two settings, first without the specialiser (`MVM_SPESH_DISABLE=1`), then with
it (`MVM_SPESH_BLOCKING=1`), which are the driver's two settings. Ten rounds a setting; in a round each kind is
run once on each of the 18 builds before the next kind. Within a kind the two sides alternate build by build,
the side that goes first alternates from round to round, and each side's list and the list of kinds are
rotated from round to round, so no build and no side keeps a place in the order. The 1-minute load has to be
under 2 before every process and is recorded.

If the runs cost more than the time allows, processes per build are cut (fewer rounds) before layouts are.

**Statistic** (`analyse.py`), per kind and setting:

- The measure is the kind's own timer in seconds, the number the gate uses. Cycles and instructions of the
  whole process are computed the same way and reported beside it; they are secondary.
- A build's value is the median over its processes. A side's value is the mean of its eight padded layouts'
  values. The ratio is head over control.
- The interval is the 2.5th to 97.5th percentile of that ratio over 10,000 bootstrap resamples, each drawing
  eight layouts with replacement within each side; the generator is seeded with the string
  `20261205 <setting> <kind> <measure>`.
- The spread of the layouts within each side: the lowest and the highest layout value over the side's mean.
- The same for the four kinds that missed taken together: per build the geometric mean of the four kinds'
  values (`four_missed`).
- Separately: the unpadded head over the unpadded control, and each unpadded build over its side's mean.

**What will be said.** Per kind and setting: the ratio, the interval, its width, and whether the interval is
wholly above 1 (the head's code slower over layouts), wholly below 1, or includes 1. Nothing stronger than
that. Two limits are known before the data:

- With eight layouts a side, a percentile bootstrap interval is somewhat too narrow (it tends to cover less
  than 95 percent). An interval that just excludes 1 is weak evidence; one that includes 1 says that an effect
  of up to about half its width in either direction is not excluded.
- If layouts move a kind by ±5 percent as in the hunt, the interval of one kind will be about ±2.5 percent
  wide (a dry run of `analyse.py` on made-up numbers of that spread gave widths of 0.048 to 0.069 per kind
  and 0.029 for the four together). A REPR effect smaller than that will not be resolved per kind.
- The layouts are draws of one mechanism (pads that shift code). Layouts that reorder functions, or that move
  the Zig object's functions against each other, are not sampled.

## 2. What was built and run, and where it departs from section 1

2026-12-05, 19:14:41 to 21:14:36 CET: two hours of machine time of the two and a half allowed. Nothing was
cut: 8 layouts a side, 10 processes per build and kind, both settings. One job at a time; every build and
process under `MemoryMax=10G`.

| what | when (CET) | command | result | load before | raw |
|---|---|---|---|---|---|
| the plan | 19:13 | `plan.py 20261205 > plan.tsv` | 16 layouts, four pads each | | `plan.tsv` (in the commit of section 1, traces a6be016, 19:14:33) |
| the control's eight builds | 19:14:41-19:19:25 | `build-all.sh` | each exit 0, 35 to 38 s | 0.14-1.18 | `builds-rows.tsv`, `build-logs/`, `builds-check.tsv` |
| the head's eight builds | 19:21:29-19:26:10 | `build-all.sh p6-n-lay1 ... p6-n-lay8` | each exit 0, 34 to 35 s | 0.16-1.11 | the same |
| address maps | 19:26 | `p6-bench-hunt-raw/deltas.sh <unpadded> <layout>`, `sections.sh` | | | `deltas/`, `sections-*.txt` |
| differentials | 19:26:23-19:34:14 | `diff.sh --programs=p6 --base=p6-c-base --head=<layout>` for `p6-c-lay1` and `p6-n-lay1` | both exit 0, `identical`, 3 runs a side (237 s, 234 s) | 0.83-1.67 | `diff-p6-c-lay1.log`, `diff-p6-n-lay1.log`, `chain.log` |
| runs without the specialiser | 19:34:14-20:35:05 | `run.py <dir> nospesh 10` | 1,440 processes, all exit 0, 3,651 s | 1.00-1.82 | `runs-nospesh/` |
| runs with the specialiser | 20:35:05-21:14:36 | `run.py <dir> spesh 10` | 1,440 processes, all exit 0, 2,371 s | 1.01-1.61 | `runs-spesh/` |

**The checks of the 16 padded builds** (`builds-check.tsv`): every build exit 0; 3,037 exported names and
types with the control's checksum (`db572e12...`) in each; `.text` longer than the side's unpadded build by
exactly the sum of the four pads (5,152 to 12,720 bytes); `nqp-m -e 'say("boots")'` prints `boots`; `git
status --short -- src build build.zig` empty after each build. The libraries' checksums are in
`runs-*/settings.log`.

**Departures and corrections:**

1. **The head's first build did not start.** `build-all.sh` read the plan's lines with a tab as the shell's
   field separator, which swallows an empty field: the head's lines have no options, so the pads were handed
   to the build as options and it stopped in 0 seconds (`build-logs/p6-n-lay1-first-call.out`, the row in
   `builds-rows.tsv`). Nothing was built from it. The script now cuts the fields, and takes prefixes as
   arguments to build only those; the control's eight were kept, the head's eight built by the second call.
   `plan.py`, `plan.tsv`, `run.py`, `analyse.py` and section 1 are as committed before the first build
   (`git diff a6be016` over them is empty).
2. **Section 1 is wrong about libuv.** It says a pad "does not move libuv, which sits before every pad".
   The frame description of each function pad moves the whole of `.text`, libuv included: by 0x60 in every
   control layout and by 0x50 in every head layout (`deltas/`, the first line of each file). Against the
   unpadded control that is +0x60 for the control's eight and +0x120 for the head's eight (the unpadded
   head's libuv is at +0xd0). Both are 32 bytes further into a 64-byte line than the unpadded control's
   libuv. So libuv, and the library's own `memcmp` right behind it (which the string comparison calls;
   `p6-bench-hunt.md` 3.4, 4.2), are at one place within the line in all 16 padded builds, the same on both
   sides, and at another place than in either unpadded build. Their placement is not sampled; the sides
   are equal in it.
3. **The data moves with the code.** Every section behind `.text` moves by the growth of `.text` (in
   `p6-c-lay1`: `.plt` by 0x21a0, `.data.rel.ro`, `.got`, `.data` and `.bss` by 0x21c0;
   `sections-p6-c-base-p6-c-lay1.txt`); `.rodata` lies before `.text` and stays. A layout here is a layout
   of code and data.
4. **Scripts written after the commit of section 1:** `chain.sh` (runs the differentials and the two
   settings one after the other), `sections.sh`, `per-build.py`, `per-build-table.py`, `instructions.py`.
   The last three print the values the fixed analysis starts from; none computes a statistic of its own.
5. **The Zig sources of the working tree were edited while the runs ran** (comments for the fix wave, from
   19:27, after the last build at 19:26:10). The runs use the built prefixes and
   `tools/bench/repr/p6-box-bench.nqp`, which was not touched; no build and no test ran during the runs.
6. The sixteen prefixes and the differentials' scratch were removed after the last run. Each layout is
   rebuilt from its line of `plan.tsv` by `build-all.sh <prefix>` in about 35 seconds, at MoarVM 8f9d8db3d
   (or any later commit that changes no C file and no Zig code).

## 3. The result

`analyse.py runs-nospesh/runs.tsv runs-spesh/runs.tsv` (`analysis.tsv`; the table below is
`analysis-table.md`). The measure is the kind's own timer. "head / control over layouts" is the mean of the
head's eight per-layout medians over the mean of the control's eight; the interval is the percentile
bootstrap of section 1 (10,000 resamples of the layouts within each side). The last column is the pair that
started the hunt, the two unpadded builds measured in the same rounds; it is not part of the estimate.

**Without the specialiser** (`MVM_SPESH_DISABLE=1`):

| setting | kind | head / control over layouts | 95 % interval | width | the interval | control's layouts, lowest to highest over their mean | head's layouts | unpadded head / unpadded control |
|---|---|---:|---|---:|---|---|---|---:|
| nospesh | `attr_n32_bind` | 1.0109 | 0.9700 to 1.0555 | 0.0855 | includes 1 | 0.9278 to 1.0735 | 0.9286 to 1.0973 | 1.0408 |
| nospesh | `attr_n64_bind` | 1.0023 | 0.9605 to 1.0457 | 0.0851 | includes 1 | 0.9241 to 1.0709 | 0.9104 to 1.0897 | 1.0240 |
| nospesh | `attr_s_bind` | 0.9820 | 0.9361 to 1.0269 | 0.0908 | includes 1 | 0.9403 to 1.0725 | 0.8840 to 1.0901 | 1.0879 |
| nospesh | `attr_s_read` | 0.9841 | 0.9473 to 1.0223 | 0.0750 | includes 1 | 0.9690 to 1.0250 | 0.9091 to 1.0869 | 1.0803 |
| nospesh | `attr_i8_bind` | 1.0059 | 0.9809 to 1.0334 | 0.0525 | includes 1 | 0.9671 to 1.0309 | 0.9698 to 1.0552 | 0.9810 |
| nospesh | `attr_u64_bind` | 0.9867 | 0.9578 to 1.0149 | 0.0571 | includes 1 | 0.9510 to 1.0522 | 0.9371 to 1.0431 | 1.0217 |
| nospesh | `box_s` | 0.9756 | 0.9593 to 0.9925 | 0.0332 | below 1 | 0.9803 to 1.0202 | 0.9657 to 1.0341 | 0.9882 |
| nospesh | `box_i` | 0.9767 | 0.9605 to 0.9942 | 0.0337 | below 1 | 0.9621 to 1.0280 | 0.9781 to 1.0120 | 0.9879 |
| nospesh | `four_missed` | 0.9948 | 0.9578 to 1.0306 | 0.0728 | includes 1 | 0.9495 to 1.0458 | 0.9081 to 1.0732 | 1.0579 |

**With the specialiser** (`MVM_SPESH_BLOCKING=1`):

| setting | kind | head / control over layouts | 95 % interval | width | the interval | control's layouts, lowest to highest over their mean | head's layouts | unpadded head / unpadded control |
|---|---|---:|---|---:|---|---|---|---:|
| spesh | `attr_n32_bind` | 0.9880 | 0.9414 to 1.0344 | 0.0929 | includes 1 | 0.9310 to 1.0701 | 0.9146 to 1.0676 | 1.1399 |
| spesh | `attr_n64_bind` | 0.9829 | 0.9354 to 1.0334 | 0.0980 | includes 1 | 0.9306 to 1.0828 | 0.9187 to 1.0781 | 1.0932 |
| spesh | `attr_s_bind` | 1.0110 | 0.9640 to 1.0579 | 0.0938 | includes 1 | 0.9631 to 1.0593 | 0.8978 to 1.0850 | 1.1607 |
| spesh | `attr_s_read` | 0.9772 | 0.9369 to 1.0188 | 0.0818 | includes 1 | 0.9322 to 1.0768 | 0.9365 to 1.0692 | 1.1070 |
| spesh | `attr_i8_bind` | 0.9991 | 0.9877 to 1.0108 | 0.0231 | includes 1 | 0.9829 to 1.0278 | 0.9851 to 1.0116 | 1.0099 |
| spesh | `attr_u64_bind` | 0.9824 | 0.9282 to 1.0414 | 0.1132 | includes 1 | 0.9044 to 1.1015 | 0.9244 to 1.0886 | 1.1314 |
| spesh | `box_s` | 1.0015 | 0.9908 to 1.0120 | 0.0212 | includes 1 | 0.9962 to 1.0047 | 0.9790 to 1.0175 | 1.0126 |
| spesh | `box_i` | 0.9994 | 0.9812 to 1.0160 | 0.0348 | includes 1 | 0.9792 to 1.0390 | 0.9731 to 1.0202 | 1.0099 |
| spesh | `four_missed` | 0.9897 | 0.9533 to 1.0260 | 0.0727 | includes 1 | 0.9492 to 1.0476 | 0.9396 to 1.0647 | 1.1249 |

`four_missed` is the four kinds that missed taken together: per build the geometric mean of their four
medians.

**Cycles** of the whole process give the same picture (`analysis.tsv`, the `cycles` rows): the ratio is
within 0.003 of the timer's for every kind and setting, and the same two intervals exclude 1 (`box_s` 0.9767,
0.9605 to 0.9924; `box_i` 0.9788, 0.9634 to 0.9945, both without the specialiser).

**Instructions** (`instructions.tsv`): the head's layouts execute the control's count to 0.001 percent in
every kind and setting but three: `attr_s_bind` 1.0014 without the specialiser and 1.0018 with it (50
million more per process, one per iteration), `box_s` 1.0029 without the specialiser (100 million more: one
per box, two boxes per iteration) and 1.0004 with it. That is the one instruction more per `set_str` that
`p6-bench.md` found. Within a side the layouts are at most 0.005 percent apart: a pad executes nothing.

**The spread columns mix two things** (noted after the re-review): the "lowest to highest" columns above
are over per-layout medians of 10 processes, and a build's processes differ among themselves by 2 to 5
percent (standard deviation over the median, `posthoc.tsv`), about as much as the layouts differ. For a
kind such as `box_i` on the head without the specialiser, the spread between layouts is no more than that
run noise predicts. The columns are an upper limit on what layout does, not a measure of it.

**The per-layout values**, the median of the kind's timer over a build's 10 processes, in seconds
(`per-build-nospesh.tsv`, `per-build-spesh.tsv`, which also have each build's lowest and highest process).
Without the specialiser:

| build | `attr_n32_bind` | `attr_n64_bind` | `attr_s_bind` | `attr_s_read` | `attr_i8_bind` | `attr_u64_bind` | `box_s` | `box_i` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `p6-c-base` | 2.163 | 2.302 | 2.318 | 2.394 | 2.413 | 2.203 | 2.255 | 1.977 |
| `p6-c-lay1` | 2.262 | 2.378 | 2.494 | 2.456 | 2.364 | 2.398 | 2.326 | 1.968 |
| `p6-c-lay2` | 2.182 | 2.319 | 2.459 | 2.546 | 2.343 | 2.250 | 2.420 | 2.076 |
| `p6-c-lay3` | 2.233 | 2.363 | 2.564 | 2.508 | 2.342 | 2.292 | 2.346 | 1.995 |
| `p6-c-lay4` | 2.373 | 2.497 | 2.633 | 2.408 | 2.381 | 2.341 | 2.421 | 2.055 |
| `p6-c-lay5` | 2.205 | 2.337 | 2.308 | 2.488 | 2.404 | 2.280 | 2.390 | 2.011 |
| `p6-c-lay6` | 2.169 | 2.262 | 2.429 | 2.548 | 2.294 | 2.253 | 2.351 | 1.943 |
| `p6-c-lay7` | 2.050 | 2.155 | 2.355 | 2.453 | 2.256 | 2.167 | 2.344 | 2.032 |
| `p6-c-lay8` | 2.207 | 2.341 | 2.395 | 2.477 | 2.274 | 2.249 | 2.384 | 2.074 |
| `p6-n-base` | 2.251 | 2.358 | 2.521 | 2.586 | 2.367 | 2.251 | 2.229 | 1.953 |
| `p6-n-lay1` | 2.276 | 2.394 | 2.425 | 2.399 | 2.308 | 2.345 | 2.309 | 1.972 |
| `p6-n-lay2` | 2.260 | 2.350 | 2.628 | 2.658 | 2.364 | 2.268 | 2.283 | 1.970 |
| `p6-n-lay3` | 2.265 | 2.365 | 2.389 | 2.413 | 2.453 | 2.228 | 2.285 | 1.973 |
| `p6-n-lay4` | 2.147 | 2.282 | 2.356 | 2.434 | 2.295 | 2.182 | 2.351 | 1.929 |
| `p6-n-lay5` | 2.452 | 2.546 | 2.499 | 2.616 | 2.476 | 2.306 | 2.394 | 1.996 |
| `p6-n-lay6` | 2.228 | 2.331 | 2.431 | 2.449 | 2.288 | 2.279 | 2.235 | 1.973 |
| `p6-n-lay7` | 2.075 | 2.128 | 2.131 | 2.224 | 2.275 | 2.107 | 2.315 | 1.978 |
| `p6-n-lay8` | 2.172 | 2.300 | 2.426 | 2.374 | 2.311 | 2.271 | 2.347 | 1.988 |

With the specialiser:

| build | `attr_n32_bind` | `attr_n64_bind` | `attr_s_bind` | `attr_s_read` | `attr_i8_bind` | `attr_u64_bind` | `box_s` | `box_i` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `p6-c-base` | 1.325 | 1.428 | 1.324 | 1.347 | 0.923 | 1.324 | 1.062 | 1.321 |
| `p6-c-lay1` | 1.529 | 1.652 | 1.467 | 1.465 | 0.950 | 1.367 | 1.078 | 1.335 |
| `p6-c-lay2` | 1.389 | 1.561 | 1.454 | 1.637 | 0.912 | 1.447 | 1.084 | 1.354 |
| `p6-c-lay3` | 1.553 | 1.606 | 1.539 | 1.564 | 0.919 | 1.567 | 1.075 | 1.341 |
| `p6-c-lay4` | 1.514 | 1.699 | 1.558 | 1.528 | 0.932 | 1.511 | 1.078 | 1.392 |
| `p6-c-lay5` | 1.471 | 1.570 | 1.449 | 1.567 | 0.923 | 1.454 | 1.083 | 1.359 |
| `p6-c-lay6` | 1.351 | 1.460 | 1.417 | 1.546 | 0.913 | 1.327 | 1.081 | 1.353 |
| `p6-c-lay7` | 1.418 | 1.533 | 1.453 | 1.440 | 0.936 | 1.423 | 1.078 | 1.413 |
| `p6-c-lay8` | 1.382 | 1.473 | 1.430 | 1.417 | 0.908 | 1.287 | 1.075 | 1.332 |
| `p6-n-base` | 1.510 | 1.561 | 1.537 | 1.491 | 0.932 | 1.498 | 1.075 | 1.334 |
| `p6-n-lay1` | 1.471 | 1.583 | 1.613 | 1.484 | 0.922 | 1.398 | 1.095 | 1.374 |
| `p6-n-lay2` | 1.531 | 1.653 | 1.559 | 1.589 | 0.920 | 1.471 | 1.097 | 1.386 |
| `p6-n-lay3` | 1.481 | 1.516 | 1.579 | 1.488 | 0.915 | 1.469 | 1.058 | 1.322 |
| `p6-n-lay4` | 1.311 | 1.417 | 1.418 | 1.443 | 0.934 | 1.292 | 1.094 | 1.364 |
| `p6-n-lay5` | 1.449 | 1.534 | 1.437 | 1.557 | 0.926 | 1.384 | 1.063 | 1.344 |
| `p6-n-lay6` | 1.361 | 1.478 | 1.508 | 1.457 | 0.909 | 1.321 | 1.077 | 1.380 |
| `p6-n-lay7` | 1.384 | 1.495 | 1.335 | 1.391 | 0.924 | 1.325 | 1.100 | 1.371 |
| `p6-n-lay8` | 1.481 | 1.663 | 1.446 | 1.478 | 0.934 | 1.522 | 1.062 | 1.331 |

## 4. What this allows one to say, and what it does not

**The four kinds that missed.** In both settings, for each of the four kinds and for the four together, the
interval includes 1.

- Without the specialiser the estimates are 1.011, 1.002, 0.982 and 0.984, and 0.995 for the four together
  (0.958 to 1.031). The intervals are 0.075 to 0.091 wide per kind and 0.073 for the four together.
- With the specialiser they are 0.988, 0.983, 1.011 and 0.977, and 0.990 for the four together (0.953 to
  1.026); 0.082 to 0.098 wide per kind, 0.073 together.

So over eight layouts a side, the head's code is not shown to be slower than the control's on these kinds,
and not shown to be faster. What is not excluded is as large as the intervals are wide: per kind, the head's
code slower by up to 2.2 to 5.6 percent without the specialiser (the upper ends: 1.056, 1.046, 1.027, 1.022)
and by up to 1.9 to 5.8 percent with it, or faster by up to 3 to 6.5 percent; for the four together, slower
by up to 3.1 percent or faster by up to 4.2 without the specialiser, and slower by up to 2.6 or faster by up
to 4.7 with it. By the interval fixed in section 1, the bound this experiment gives on a cost of the REPRs on
these kinds is therefore about 3 percent for the four together and 2 to 6 percent for a single kind,
depending on the kind. **That interval is the narrow one** (section 1 says so before the data); the interval
of section 5, computed after the re-review, gives about 4 percent for the four together and 3 to 7 percent
for a single kind, and is the bound to quote. It is not zero and it is not smaller than that. The estimate
itself is on the fast side of 1 for the four together in both settings, by half a
percent and by one percent, which is well inside the interval and says nothing.

**The other four kinds.** `attr_i8_bind` and `attr_u64_bind` include 1 in both settings (the widest interval
of the experiment is `attr_u64_bind` with the specialiser, 0.928 to 1.041). `box_s` and `box_i` include 1
with the specialiser, in intervals 0.021 and 0.035 wide.

**Two intervals exclude 1, both on the fast side:** `box_s` (0.976; 0.959 to 0.993) and `box_i` (0.977;
0.961 to 0.994), without the specialiser. Taken as they stand they say the head's code is 2.3 percent faster
on the two box kinds over these layouts. Three things weaken that, and it is reported as a reading, not as a
result:

- the percentile bootstrap with eight layouts a side is too narrow (section 1), and these two clear 1 by
  0.8 and 0.6 of a percent;
- 18 intervals were computed; one or two that exclude 1 are within what chance gives;
- the box kinds spend their time in the allocator and the REPR's functions. The allocator is in the Zig
  object on both sides; the REPR's functions are in the Zig object only on the head (on the control
  `P6int.c` and `P6str.c` are C files, which the function pads move against the rest). The layouts move
  the Zig object as one block (section 1), it is not the same object on the two sides (the head's holds
  the three REPRs), and how it is arranged inside is not varied. A difference between the sides that is
  fixed over the layouts can be the REPRs' code or that arrangement; the experiment does not tell them
  apart. (Corrected after the re-review: this bullet said the REPR's functions are in the Zig object on
  both sides.)
- over the 16 per-kind tests an exact permutation test gives 0.019 and 0.027 for these two, 0.31 and 0.40
  after Holm's adjustment (section 5).

No interval excludes 1 on the slow side, in either setting.

**The unpadded pair** (outside the estimate; the last column of the tables). The two builds of record read
1.041, 1.024, 1.088 and 1.080 on the four kinds without the specialiser and 1.140, 1.093, 1.161 and 1.107
with it, each kind alone in its process (the driver's readings in `p6-bench.md`, 30 kinds in a process, are
1.024 to 1.106 and 1.07 to 1.17). Set beside the layouts of their own code (`analysis.tsv`, the last two
columns; the per-layout tables above):

- The unpadded control is a fast build of the control's code. With the specialiser it is faster than every
  one of the eight padded control layouts on all four kinds (0.886 to 0.913 of their mean); without it, it is
  faster than 6 to 8 of the eight (0.944 to 0.988 of their mean).
- The unpadded head is inside the head's layouts, on their slow side: with the specialiser 5 to 7 of the
  eight padded head layouts are faster (it is at 1.003 to 1.053 of their mean); without it, 4 and 5 of the
  eight on the two number kinds (1.008, 1.009) and 7 and 6 on the two string kinds (1.046, 1.057).
- For the four kinds together: without the specialiser the unpadded control is 3.2 percent below the mean
  of the control's layouts and the unpadded head 3.0 percent above the mean of the head's, about equal
  parts of the pair's 1.058. With the specialiser the control is 9.8 percent below and the head 2.6 percent
  above: most of the pair's 1.125 is the control of record being a fast build of the control's code.

This is an observation, not part of the estimate: the unpadded builds are not draws of the pads (they have
no pad, and libuv at another place: item 2 of section 2), so "the fastest of nine" is not a probability.

**What this does not say.**

- Nothing about layouts the pads do not make: another order of the functions, another arrangement inside
  the Zig object, another place of libuv and `memcmp`. The string kinds are measured at one place of
  `memcmp` within its 64-byte line, the same on both sides (item 2 of section 2).
- The place of the Zig object within a 64-byte line is sampled unevenly (found by the re-review from
  `deltas/`; the controller did not recompute it). Its functions are aligned to 16, so there are four
  places; the control's eight layouts sit at 0x00 four times, 0x30 three times, 0x10 once and never at
  0x20; the head's at 0x20 four times, 0x10 twice, 0x00 once, 0x30 once. The section pads were drawn
  independently per layout; drawing them in pairs or by class would have removed this. The re-review's
  check by class did not find it behind the box kinds' reading.
- Nothing below the width of the intervals. Sixteen layouts a side would narrow them by about 30 percent; the
  instruction counts, which no layout moves, stay the measure for anything finer, and they are equal bar
  the one instruction per `set_str`.
- Nothing about the gate. The benchmark row of the plan's Outcome stays MISS: the bar is per kind on the
  builds of record, and those read as they read. What this adds for the ruling is that the same comparison
  made over eight layouts a side finds no difference between the sides on the four kinds, in either setting.

**What it rests on.** Every number in sections 2 and 3 is from a run made for this record and is in a raw
file named beside it. On reading and not on a run: that the Zig object's inner arrangement is not varied by
the pads (the address maps in `deltas/` show it moving as a block; that this matters for the box kinds is a
possibility, not a finding), and the "about 30 percent" for sixteen layouts (one over the square root of
two; not run).

## 5. After the scoped re-review: a wider interval and a test, both post hoc

Not part of the method of section 1. The re-review of this record (Opus, 2026-12-05, in
`p6-final-review.md`) recomputed every number of sections 3 and 4 with its own script and confirmed that
the method and the scripts were committed before the first build. Its one important finding: the bound of
section 4 rests on the percentile bootstrap, which section 1 itself calls too narrow with eight layouts a
side. `posthoc.py` (written by the controller after that finding; `posthoc.tsv`) computes on the same
per-layout medians:

- a t interval on the logarithm of the layout values (two samples, pooled variance, 14 degrees of freedom);
  its centre is a ratio of geometric means, within 0.001 of the ratio of section 3;
- an exact permutation test over the layout labels (all 12,870 splits of the 16 values into eight and
  eight, two-sided).

| setting | kind | ratio | t interval, 95 % | permutation p |
|---|---|---:|---|---:|
| nospesh | `attr_n32_bind` | 1.0106 | 0.9625 to 1.0611 | 0.648 |
| nospesh | `attr_n64_bind` | 1.0020 | 0.9533 to 1.0531 | 0.916 |
| nospesh | `attr_s_bind` | 0.9813 | 0.9281 to 1.0377 | 0.502 |
| nospesh | `attr_s_read` | 0.9829 | 0.9398 to 1.0281 | 0.464 |
| nospesh | `attr_i8_bind` | 1.0057 | 0.9758 to 1.0365 | 0.679 |
| nospesh | `attr_u64_bind` | 0.9866 | 0.9533 to 1.0210 | 0.416 |
| nospesh | `box_s` | 0.9755 | 0.9564 to 0.9951 | 0.019 |
| nospesh | `box_i` | 0.9769 | 0.9576 to 0.9967 | 0.027 |
| nospesh | four missed together | 0.9941 | 0.9520 to 1.0381 | 0.806 |
| spesh | `attr_n32_bind` | 0.9880 | 0.9342 to 1.0450 | 0.644 |
| spesh | `attr_n64_bind` | 0.9827 | 0.9275 to 1.0412 | 0.528 |
| spesh | `attr_s_bind` | 1.0097 | 0.9559 to 1.0666 | 0.674 |
| spesh | `attr_s_read` | 0.9775 | 0.9309 to 1.0264 | 0.326 |
| spesh | `attr_i8_bind` | 0.9991 | 0.9857 to 1.0128 | 0.890 |
| spesh | `attr_u64_bind` | 0.9827 | 0.9189 to 1.0509 | 0.573 |
| spesh | `box_s` | 1.0014 | 0.9889 to 1.0141 | 0.812 |
| spesh | `box_i` | 0.9995 | 0.9791 to 1.0203 | 0.952 |
| spesh | four missed together | 0.9894 | 0.9471 to 1.0336 | 0.609 |

What changes and what does not:

- **The bound to quote is this one.** For the four kinds together a cost of the head's code above 3.8
  percent without the specialiser and 3.4 percent with it is excluded; per kind above 6.1, 5.3, 3.8 and 2.8
  percent without it and 4.5, 4.1, 6.7 and 2.6 percent with it. Section 4's "about 3 percent, and 2 to 6
  per kind" is the narrower interval's.
- **No interval excludes 1 on the slow side** here either, and no permutation p of the four kinds is below
  0.32.
- **The two box kinds** still exclude 1 on the fast side without the specialiser, with p 0.019 and 0.027;
  over the 16 per-kind tests Holm's adjustment makes that 0.31 and 0.40. "A reading, not a result" stands.
- The re-review's and the controller's figures agree to the digits given.
