#!/bin/sh
# How much memory the writes of probe.nqp keep until the process ends: the
# peak resident set (tools/bench/timev.py, wait4's ru_maxrss) of each kind
# at 1 and at 1,000,000 writes, the specialiser off, without and with
# PROBE_ALLOCATE=1 (a loop that allocates nothing on the collector's heap
# reaches no collection, so nothing that waits for a safe point is freed
# in it). On a prefix that is not an AddressSanitizer build (its allocator
# keeps freed blocks back), through the runner's nqp-m.
# Usage: growth.sh <prefix name under .superpowers/pb> <out dir>
# One line per run in <out dir>/growth.tsv:
#   prefix, kind, allocate, times, exit, peak RSS in kB, the value read back
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
P=$M/.superpowers/pb
prefix_name=$1 out=$2
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$out"
for allocate in 0 1; do
    for kind in int uint copy shrink; do
        for times in 1 1000000; do
            run_name=$prefix_name-$kind-alloc$allocate-$times
            PROBE_KIND=$kind PROBE_TIMES=$times PROBE_ALLOCATE=$allocate MVM_SPESH_DISABLE=1 LD_LIBRARY_PATH=$P/$prefix_name/lib \
                systemd-run --user --scope -q -p MemoryMax=10G python3 -I $M/tools/bench/timev.py "$out/$run_name.time" \
                /tmp/claude-1000/tune-zig-prefix/bin/nqp-m $here/probe.nqp > "$out/$run_name.out" 2>&1
            run_status=$?
            printf '%s\t%s\t%s\t%s\texit %s\t%s\t%s\n' "$prefix_name" $kind $allocate $times $run_status \
                "$(sed -n 's/.*Maximum resident set size (kbytes): //p' "$out/$run_name.time")" "$(head -1 "$out/$run_name.out")" >> "$out/growth.tsv"
        done
    done
done
