#!/bin/sh
# sections.sh PREFIX_A PREFIX_B: every section of the two libraries, with
# A's address and size and how far B's address and size are from them.
prefix_root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/p6
table() { readelf -SW "$prefix_root/$1/lib/libmoar.so" | awk '/^ *\[ *[0-9]+\] \./ { sub(/^ *\[ *[0-9]+\] /, ""); print $1, $3, $5 }' | sort; }
table "$1" > /tmp/claude-1000/sections-a.$$; table "$2" > /tmp/claude-1000/sections-b.$$
join /tmp/claude-1000/sections-a.$$ /tmp/claude-1000/sections-b.$$ | awk -v a="$1" -v b="$2" 'BEGIN { printf "%-16s %-10s %-8s %s\n", "section", a, "size", b " minus " a ": address, size" }
    { address_a = strtonum("0x" $2); address_b = strtonum("0x" $4); printf "%-16s 0x%-8x 0x%-6x %+#x, %+d\n", $1, address_a, strtonum("0x" $3), address_b - address_a, strtonum("0x" $5) - strtonum("0x" $3) }' | sort -k2,2
rm -f /tmp/claude-1000/sections-a.$$ /tmp/claude-1000/sections-b.$$
