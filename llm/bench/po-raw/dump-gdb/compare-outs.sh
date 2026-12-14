#!/bin/sh
# P6opaque campaign (po), Task 6's fix wave: what two sessions of run.sh
# printed, one against the other, with every address (0x and hexadecimal
# digits) replaced by <address>: the addresses are each process's own.
#   compare-outs.sh <out dir name> <out dir name>
here=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/po-raw/dump-gdb
first=$here/${1:?usage: compare-outs.sh <out dir> <out dir>}
second=$here/${2:?usage: compare-outs.sh <out dir> <out dir>}
status=0
for file in main.stderr code-type.stderr frameless.stderr unsigned.stderr wide.stderr.head wide.stderr.tail; do
    first_sum=$(sed 's/0x[0-9a-f][0-9a-f]*/<address>/g' "$first/$file" | sha256sum)
    second_sum=$(sed 's/0x[0-9a-f][0-9a-f]*/<address>/g' "$second/$file" | sha256sum)
    if [ "$first_sum" = "$second_sum" ]
    then echo "$file: the same, $(wc -c < "$first/$file") bytes"
    else echo "$file: DIFFERENT"; status=1
    fi
done
echo "wide: $(grep '^wide.stderr:' "$first/check.txt")"
echo "wide: $(grep '^wide.stderr:' "$second/check.txt")"
[ "$(grep '^wide.stderr:' "$first/check.txt")" = "$(grep '^wide.stderr:' "$second/check.txt")" ] || status=1
echo "compare-outs.sh $1 $2: exit $status"
exit $status
