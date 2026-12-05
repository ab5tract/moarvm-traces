#!/bin/sh
# chain.sh PROCESSES: the differential of one padded build a side against
# the control, then the timed runs of both settings, one thing at a time.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw_dir=$moarvm_dir/traces/llm/bench/p6-bench-layouts-raw
cd "$moarvm_dir" || exit 1
for prefix in p6-c-lay1 p6-n-lay1; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 10; done
    start_seconds=$(date +%s)
    sh tools/bench/repr/diff.sh --programs=p6 --base=.superpowers/p6/p6-c-base --head=.superpowers/p6/$prefix --out="$moarvm_dir/.superpowers/p6/layouts-diff-$prefix" > "$raw_dir/diff-$prefix.log" 2>&1
    echo "$(date '+%F %T') diff.sh --programs=p6 p6-c-base $prefix exit $? $(( $(date +%s) - start_seconds ))s" >> "$raw_dir/chain.log"
done
for setting in nospesh spesh; do
    start_seconds=$(date +%s)
    python3 "$raw_dir/run.py" "$raw_dir/runs-$setting" $setting "$1" > "$raw_dir/run-$setting.log" 2>&1 # both logs were empty and are not kept
    echo "$(date '+%F %T') run.py $setting $1 exit $? $(( $(date +%s) - start_seconds ))s" >> "$raw_dir/chain.log"
done
