#!/bin/sh
# mutant-run.sh NAME BASE HEAD [RUNS]: diff.sh --programs=p6 of BASE against HEAD, log and exit kept
m=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
name=$1; base=$2; head=$3; runs=${4:-3}
cd $m
start=$(date +%s)
echo "load before: $(cut -d' ' -f1-3 /proc/loadavg)" > .superpowers/p6/mut-$name.log
sh tools/bench/repr/diff.sh --programs=p6 --runs=$runs --base=$m/.superpowers/p6/$base --head=$m/.superpowers/p6/$head --out=$m/.superpowers/p6/mut-$name >> .superpowers/p6/mut-$name.log 2>&1
status=$?
echo "diff.sh exit $status after $(( $(date +%s) - start )) s" >> .superpowers/p6/mut-$name.log
grep -v "^diff.sh: \(base\|head\) [a-z0-9-]* \(spesh\|nospesh\) run\|loads /" .superpowers/p6/mut-$name.log | cut -c1-700
