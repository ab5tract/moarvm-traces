# GC A/B: crc-getter --volume=100000 --runs=5 --bad-packages

7 rounds, 5 runs per side per round, side order rotated per round.
Cells: median of the round medians [min-max of the round medians].

| side | wall s | peak RSS kB | round medians (wall s) | round medians (RSS kB) |
|---|---:|---:|---|---|
| base | 7.66 [7.59-7.71] | 304328 [304104-307936] | 7.71 7.59 7.62 7.66 7.67 7.66 7.63 | 304232 306156 305844 304160 304104 304328 307936 |
| head | 7.60 [7.57-7.65] | 304728 [304200-306156] | 7.64 7.65 7.60 7.60 7.59 7.57 7.60 | 305976 305988 304280 306156 304200 304728 304328 |

Ratio head/base (medians of round medians): wall 0.992, RSS 1.001
