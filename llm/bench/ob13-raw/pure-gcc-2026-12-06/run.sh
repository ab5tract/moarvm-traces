#!/bin/bash
# OB13 side investigation: blocked.nqp (stress loops) under --full-cleanup on the
# pure gcc stress build of upstream #2074 (tree gcx-2074), run serially.
# usage: run.sh RUNS
set -u
ulimit -c 0
tree=<prt-work>/t/gcx-2074
out=<out>
results=$out/runs.tsv
: > "$results"
cat /proc/loadavg > "$out/load-before.txt"
date '+%F %T' > "$out/start.txt"
i=1
while [ "$i" -le "$1" ]; do
    log=$out/failing/run-$i.out
    start_ns=$(date +%s%N)
    timeout 60 "$tree/install/bin/moar" --full-cleanup --libpath="$tree/install/share/nqp/lib" "$tree/install/share/nqp/lib/nqp.moarvm" "$out/blocked.nqp" > "$log" 2>&1
    code=$?
    ms=$(( ($(date +%s%N) - start_ns) / 1000000 ))
    clean=no; [ "$(tail -n 1 "$log")" = "main returning" ] && clean=yes
    printf '%s\t%s\t%s\t%s\n' "$i" "$code" "$clean" "$ms" >> "$results"
    [ "$code" -eq 0 ] && [ "$clean" = yes ] && rm -f "$log"
    i=$((i + 1))
done
date '+%F %T' > "$out/end.txt"
cat /proc/loadavg > "$out/load-after.txt"
echo "exit codes: $(cut -f2 "$results" | sort | uniq -c | awk '{printf "%s x%s ", $2, $1}')"
