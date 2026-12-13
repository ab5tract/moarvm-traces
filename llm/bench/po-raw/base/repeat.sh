#!/bin/sh
# Task 3 Step 5 (plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md):
# the p6opaque set on po-r-base against itself, all four settings, twice.
#   repeat.sh SCRATCH_DIR RECORD_DIR
# Each run writes into SCRATCH_DIR/run-<n> (removed first); into RECORD_DIR
# go its log (repeat-<n>.log, last line the exit status), load.log and
# libmoar.log (repeat-<n>-load.log, repeat-<n>-libmoar.log) and the sha256
# of every output file (repeat-<n>-sha256.txt); from run 1 also one output
# per program (<program>.out, base side, spesh run 1), one census per
# program (<program>.census) and the serialization cross-read
# (p6opaque-serial-read.out, head reading base, spesh).
ulimit -c 0
scratch_dir=$1 record_dir=$2
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix=$moarvm_dir/.superpowers/pb/po-r-base
[ -n "$record_dir" ] || { echo "usage: repeat.sh SCRATCH_DIR RECORD_DIR" >&2; exit 64; }
mkdir -p "$record_dir" || exit 1
cd "$moarvm_dir" || exit 1
for run in 1 2; do
    out=$scratch_dir/run-$run
    rm -rf "$out"
    log=$record_dir/repeat-$run.log
    echo "start $(date '+%F %T %Z') load $(cut -d' ' -f1-3 /proc/loadavg); HEAD $(git rev-parse --short HEAD); prefix $prefix ($("$prefix/bin/moar" --version))" > "$log"
    status=0
    P6_ALLOW_SAME_SIDE=1 systemd-run --user --scope -q -p MemoryMax=10G \
        sh tools/bench/repr/diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit" \
        --base="$prefix" --head="$prefix" --out="$out" >> "$log" 2>&1 || status=$?
    echo "exit $status end $(date '+%F %T %Z')" >> "$log"
    cp "$out/load.log" "$record_dir/repeat-$run-load.log"
    cp "$out/libmoar.log" "$record_dir/repeat-$run-libmoar.log"
    (cd "$out" && sha256sum $(ls | grep -v -e '^load.log$' -e '^libmoar.log$')) > "$record_dir/repeat-$run-sha256.txt"
    if [ $run = 1 ]; then
        for program in p6opaque-attrs p6opaque-autoviv p6opaque-box p6opaque-mixin p6opaque-serial p6opaque-errors; do
            cp "$out/base-$program-spesh-1.out" "$record_dir/$program.out"
            [ -f "$out/base-$program-spesh-1.census" ] && cp "$out/base-$program-spesh-1.census" "$record_dir/$program.census"
        done
        cp "$out/head-p6opaque-serial-read-spesh.out" "$record_dir/p6opaque-serial-read.out"
    fi
done
