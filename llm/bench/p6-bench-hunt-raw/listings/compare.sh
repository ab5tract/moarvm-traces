#!/bin/sh
# compare.sh DIRECTORY: are the listings <prefix>-<symbol>.txt of the control
# (p6-c-base) and of another prefix the same instructions? Addresses, branch
# targets and %rip-relative displacements are masked (they move with the
# code); everything else has to be equal.
directory=$1
normalise() { sed 's/^ *[0-9a-f]*:\s*//; s/[0-9a-f]\{6\} <[^>]*>/ADDR/g; s/-\{0,1\}0x[0-9a-f]*(%rip)/DISP(%rip)/; s/\s*# .*//; /^0000/d; /^$/d' "$1"; }
for control_file in "$directory"/p6-c-base-*.txt; do
    symbol=$(basename "$control_file" .txt); symbol=${symbol#p6-c-base-}
    for other_file in "$directory"/p6-?-base-"$symbol".txt; do
        [ "$other_file" = "$control_file" ] && continue
        normalise "$control_file" > /tmp/claude-1000/compare-a.$$; normalise "$other_file" > /tmp/claude-1000/compare-b.$$
        if cmp -s /tmp/claude-1000/compare-a.$$ /tmp/claude-1000/compare-b.$$; then verdict="same instructions"; else verdict="DIFFERENT"; fi
        echo "$symbol: $(basename "$other_file" .txt | cut -c1-9) against p6-c-base: $verdict ($(wc -l < /tmp/claude-1000/compare-a.$$) lines; starts at $(sed -n '1s/ .*//p' "$control_file") and $(sed -n '1s/ .*//p' "$other_file"))"
        rm -f /tmp/claude-1000/compare-a.$$ /tmp/claude-1000/compare-b.$$
    done
done
