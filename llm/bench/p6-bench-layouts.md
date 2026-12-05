# The boxing benchmark over many layouts (ruling R18, Part A)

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
