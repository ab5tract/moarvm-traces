# GC A/B: crc-getter --volume=100000 --runs=5

7 rounds, 5 runs per side per round, side order rotated per round.
Cells: median of the round medians [min-max of the round medians].

| side | wall s | peak RSS kB | round medians (wall s) | round medians (RSS kB) |
|---|---:|---:|---|---|
| base | 7.21 [7.20-7.31] | 303380 [301900-305924] | 7.31 7.21 7.20 7.20 7.23 7.25 7.21 | 301992 305924 303052 303508 301900 303608 303380 |
| head | 7.24 [7.21-7.34] | 303660 [301884-305608] | 7.21 7.34 7.24 7.25 7.24 7.28 7.23 | 303660 305608 301884 303968 301936 304568 302016 |

Ratio head/base (medians of round medians): wall 1.004, RSS 1.001
