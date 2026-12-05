# GC A/B: crc-getter --volume=100000 --runs=5 --bad-packages

7 rounds, 5 runs per side per round, side order rotated per round.
Cells: median of the round medians [min-max of the round medians].

| side | wall s | peak RSS kB | round medians (wall s) | round medians (RSS kB) |
|---|---:|---:|---|---|
| base | 7.58 [7.54-7.66] | 304220 [303468-306164] | 7.54 7.57 7.58 7.62 7.66 7.55 7.61 | 306164 304188 303468 304220 303992 306104 306124 |
| head | 7.63 [7.59-7.73] | 305848 [304176-306628] | 7.63 7.63 7.63 7.61 7.73 7.59 7.67 | 305848 304260 306148 304176 306504 304232 306628 |

Ratio head/base (medians of round medians): wall 1.007, RSS 1.005
