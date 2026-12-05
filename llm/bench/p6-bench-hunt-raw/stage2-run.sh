#!/bin/sh
# stage2-run.sh STEP PREFIX...: for each prefix (a name under
# <MoarVM>/.superpowers/p6), STEP diff: the differential of the P6 programs
# against the control p6-c-base (it has to exit 0); STEP bench: the boxing
# benchmark's driver without the specialiser, p6-c-base against the prefix,
# 7 rounds, into p6-bench-hunt-raw/p6-c-base-<prefix>. One thing at a time.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw_dir=$moarvm_dir/traces/llm/bench/p6-bench-hunt-raw
hunt_dir=$moarvm_dir/.superpowers/p6/hunt
cd "$moarvm_dir" || exit 1
step=$1; shift
[ "$step" = diff ] && for prefix in "$@"; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 10; done
    start_seconds=$(date +%s)
    sh tools/bench/repr/diff.sh --programs=p6 --base=.superpowers/p6/p6-c-base --head=.superpowers/p6/"$prefix" --out="$hunt_dir/diff-$prefix" > "$raw_dir/diff-$prefix.log" 2>&1
    diff_status=$?
    echo "$(date '+%F %T') diff.sh --programs=p6 p6-c-base $prefix exit $diff_status $(( $(date +%s) - start_seconds ))s" >> "$raw_dir/stage2-run.log"
    [ $diff_status = 0 ] || exit 1
done
[ "$step" = bench ] && for prefix in "$@"; do
    start_seconds=$(date +%s)
    SETTINGS=nospesh OUT_ROOT="$raw_dir/p6-c-base-$prefix" sh traces/llm/bench/p6-bench-driver.sh p6-c-base "$prefix" 7 > "$raw_dir/driver-$prefix.log" 2>&1
    echo "$(date '+%F %T') driver nospesh p6-c-base $prefix 7 exit $? $(( $(date +%s) - start_seconds ))s" >> "$raw_dir/stage2-run.log"
done
