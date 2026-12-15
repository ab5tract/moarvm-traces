#!/bin/sh
# Binds a big native int into one P6opaque object's flattened P6bigint
# attribute PROBE_TIMES times (1, 2, 1000), on po-c-asan with LeakSanitizer
# on, the specialiser off; one output file per count.
# Usage: run.sh <nqp build directory of the asan work tree> <out dir>
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
P=$M/.superpowers/pb
nqp_dir=$1 out=$2
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$out"
for times in 1 2 1000; do
    PROBE_TIMES=$times MVM_SPESH_DISABLE=1 ASAN_OPTIONS=detect_leaks=1:exitcode=66 LD_LIBRARY_PATH=$P/po-c-asan/lib \
        $P/po-c-asan/bin/moar --libpath=$nqp_dir $nqp_dir/nqp.moarvm $here/probe.nqp > "$out/out-$times.txt" 2>&1
    echo "times $times exit $?" >> "$out/summary.txt"
done
