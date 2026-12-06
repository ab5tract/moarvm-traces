#!/bin/bash
# As run.sh, but core dumps are allowed and the loop stops at the first run that is not clean.
# usage: core-run.sh MAX_RUNS
set -u
ulimit -c unlimited
tree=<prt-work>/t/gcx-2074
out=<out>/core-run
: > "$out/runs.tsv"
date '+%F %T' > "$out/start.txt"
i=1
while [ "$i" -le "$1" ]; do
    log=$out/run-$i.out
    "$tree/install/bin/moar" --full-cleanup --libpath="$tree/install/share/nqp/lib" "$tree/install/share/nqp/lib/nqp.moarvm" "<out>/blocked.nqp" > "$log" 2>&1 &
    pid=$!
    wait $pid
    code=$?
    printf '%s\t%s\t%s\n' "$i" "$code" "$pid" >> "$out/runs.tsv"
    if [ "$code" -ne 0 ]; then
        date '+%F %T' > "$out/end.txt"
        echo "run $i exit $code pid $pid"
        exit 0
    fi
    rm -f "$log"
    i=$((i + 1))
done
date '+%F %T' > "$out/end.txt"
echo "no failing run in $1"
