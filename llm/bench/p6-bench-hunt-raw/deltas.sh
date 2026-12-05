#!/bin/sh
# deltas.sh PREFIX_A PREFIX_B: how far every exported function of
# PREFIX_B's libmoar.so sits from the same function in PREFIX_A's (prefix
# names under <MoarVM>/.superpowers/p6). One line per run of functions, in
# A's address order, that moved by the same amount: the amount (hex, B minus
# A), the first and last function of the run with A's addresses, and the
# number of functions.
prefix_root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/p6
symbols() { nm -D --defined-only "$prefix_root/$1/lib/libmoar.so" | awk '$2 ~ /[Tt]/ { print $1, $3 }' | sort -k2; }
symbols "$1" > /tmp/claude-1000/deltas-a.$$; symbols "$2" > /tmp/claude-1000/deltas-b.$$
join -j2 /tmp/claude-1000/deltas-a.$$ /tmp/claude-1000/deltas-b.$$ | awk '{ a = strtonum("0x" $2); b = strtonum("0x" $3); printf "%x %d %s\n", a, b - a, $1 }' | sort |
    awk 'function show(d) { return d < 0 ? sprintf("-0x%x", -d) : sprintf("+0x%x", d) }
         NR == 1 || $2 != previous { if (NR > 1) printf "  to %s (%d functions)\n", last, count; printf "%10s from %s %s", show($2), $1, $3; previous = $2; count = 0 }
         { count++; last = $1 " " $3 }
         END { printf "  to %s (%d functions)\n", last, count }'
rm -f /tmp/claude-1000/deltas-a.$$ /tmp/claude-1000/deltas-b.$$
