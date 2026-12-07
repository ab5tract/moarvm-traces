#!/bin/sh
# failing-rows.sh UNIT_DIR: per selection, the tests that failed in the logs
# unit.sh left, and for the three table tests the rows that did not hold
# (row number and side: z the Zig function, L the linked library's).
unit_dir=$1
for name in test-default test-vmarray test-none; do
    echo "== $name: $(grep -a -m1 'Build Summary' "$unit_dir/$name.log")"
    grep -a "^error: 'test\." "$unit_dir/$name.log" | sed "s/^error: 'test\./  failed: /; s/' failed:$//"
    awk '/^error: .test\./ { name = $0; sub(/^error: .test\./, "", name); sub(/. failed:$/, "", name) }
         /^ +row [0-9]+, (zig|library): / { rows[name] = rows[name] " " $2 $3 }
         /expected 0, found [0-9]+/ { found[name] = $NF }
         END { for (name in rows) print "  rows of " name ": " found[name] " failed:" rows[name] }' "$unit_dir/$name.log" | sed 's/,zig:/z/g; s/,library:/L/g' | sort
done
