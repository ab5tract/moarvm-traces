#!/bin/sh
# Writes a big value into one P6opaque object's flattened P6bigint attribute
# PROBE_TIMES times (1, 2, 1000) through each writer (PROBE_KIND int, uint,
# copy, shrink; probe.nqp), on po-c-asan with LeakSanitizer on, the
# specialiser off; one output file per kind and count (out-<kind>-<times>.txt;
# the first record, out/, is the int kind before the fix, named out-<times>.txt).
# Then each kind once more at 1000 writes with moar --full-cleanup, which
# frees what waits for a safe point (out-<kind>-1000-full-cleanup.txt).
# Usage: run.sh <nqp build directory of the asan work tree> <out dir>
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
P=$M/.superpowers/pb
nqp_dir=$1 out=$2
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$out"
: > "$out/summary.txt"
for kind in int uint copy shrink; do
    for times in 1 2 1000; do
        PROBE_KIND=$kind PROBE_TIMES=$times MVM_SPESH_DISABLE=1 ASAN_OPTIONS=detect_leaks=1:exitcode=66 LD_LIBRARY_PATH=$P/po-c-asan/lib \
            $P/po-c-asan/bin/moar --libpath=$nqp_dir $nqp_dir/nqp.moarvm $here/probe.nqp > "$out/out-$kind-$times.txt" 2>&1
        probe_status=$?
        echo "kind $kind times $times exit $probe_status; value $(head -1 "$out/out-$kind-$times.txt"); $(grep '^SUMMARY' "$out/out-$kind-$times.txt" || echo 'no report')" >> "$out/summary.txt"
    done
done
for kind in int uint copy shrink; do
    PROBE_KIND=$kind PROBE_TIMES=1000 MVM_SPESH_DISABLE=1 ASAN_OPTIONS=detect_leaks=1:exitcode=66 LD_LIBRARY_PATH=$P/po-c-asan/lib \
        $P/po-c-asan/bin/moar --full-cleanup --libpath=$nqp_dir $nqp_dir/nqp.moarvm $here/probe.nqp > "$out/out-$kind-1000-full-cleanup.txt" 2>&1
    probe_status=$?
    echo "kind $kind times 1000 --full-cleanup exit $probe_status; value $(head -1 "$out/out-$kind-1000-full-cleanup.txt"); $(grep '^SUMMARY' "$out/out-$kind-1000-full-cleanup.txt" || echo 'no report')" >> "$out/summary.txt"
done
