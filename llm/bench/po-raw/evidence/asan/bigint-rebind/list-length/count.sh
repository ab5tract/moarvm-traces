#!/bin/sh
# Counts the calls of mp_clear after MVM_vm_destroy_instance is entered, in
# the probe run with moar --full-cleanup under gdb: the big integers that
# still wait on the safe-point list at exit, plus those of live objects (the
# count at one write is that base).
#   count.sh <prefix name> <kind> <times> <allocate 0|1>
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
P=$M/.superpowers/pb
nqp_lib=/tmp/claude-1000/tune-zig-prefix/share/nqp/lib
probe=$M/traces/llm/bench/po-raw/evidence/asan/bigint-rebind/probe.nqp
result=$(PROBE_KIND=$2 PROBE_TIMES=$3 PROBE_ALLOCATE=$4 MVM_SPESH_DISABLE=1 LD_LIBRARY_PATH=$P/$1/lib \
    systemd-run --user --scope -q -p MemoryMax=10G gdb -q -batch -nx \
    -ex 'set breakpoint pending on' -ex 'set debuginfod enabled off' -ex 'tbreak MVM_vm_destroy_instance' -ex run \
    -ex 'break mp_clear' -ex 'ignore 2 2000000000' -ex continue -ex 'info breakpoints' \
    --args $P/$1/bin/moar --full-cleanup --libpath=$nqp_lib $nqp_lib/nqp.moarvm $probe 2>&1 < /dev/null)
value=$(echo "$result" | grep -E '^[0-9]+$' | head -1)
hits=$(echo "$result" | sed -n 's/.*breakpoint already hit \([0-9]*\) time.*/\1/p' | tail -1)
exit_line=$(echo "$result" | grep -o 'exited normally\|exited with code [0-9]*' | tail -1)
printf '%s\t%s\t%s\t%s\tvalue %s\tmp_clear calls after MVM_vm_destroy_instance began: %s\t%s\n' "$1" "$2" "$4" "$3" "$value" "${hits:-0}" "$exit_line"
