# GC A/B: crc-getter --volume=100000 --runs=5

7 rounds, 5 runs per side per round, side order rotated per round.
Cells: median of the round medians [min-max of the round medians].

| side | wall s | peak RSS kB | round medians (wall s) | round medians (RSS kB) |
|---|---:|---:|---|---|
| base | 7.28 [7.24-7.37] | 303744 [302072-305372] | 7.28 7.30 7.24 7.28 7.27 7.30 7.37 | 303744 304044 303516 305372 302072 303692 303832 |
| head | 7.25 [7.20-7.32] | 302020 [301740-303864] | 7.20 7.32 7.24 7.27 7.25 7.30 7.22 | 301972 301740 303600 302008 302020 303292 303864 |

Ratio head/base (medians of round medians): wall 0.996, RSS 0.994
