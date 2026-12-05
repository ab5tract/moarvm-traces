#!/bin/sh
# pin-try.sh OUT_DIR RUNS: the same four kinds of p6-box-bench.nqp without the
# specialiser, alternately unpinned and pinned to CPU 1, to see whether the
# run-to-run range of a kind comes from the core the process lands on.
out_dir=$1; runs=$2
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM || exit 1
prefix=$PWD/.superpowers/p6/p6-c-base
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
kinds="unbox_i box_s attr_i16_bind attr_n32_bind"
run=1
while [ "$run" -le "$runs" ]; do
    for mode in unpinned pinned; do
        if [ "$mode" = pinned ]; then pin_command="taskset -c 1"; else pin_command=""; fi
        echo "$mode-$run load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/load.log"
        # shellcheck disable=SC2086
        LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_DISABLE=1 $pin_command \
            systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
            "$nqp" tools/bench/repr/p6-box-bench.nqp $kinds > "$out_dir/$mode-$run.out" 2> "$out_dir/$mode-$run.err"
    done
    run=$((run + 1))
done
