#!/bin/sh
# Counts, in the probe run with moar --full-cleanup under gdb, up to the
# entry of MVM_vm_destroy_instance: the collections (the coordinator calls
# MVM_profile_heap_take_snapshot once in each, just before it frees what
# waits on the safe-point list) and the calls of mp_clear. The probe's
# writers call mp_clear only through that list, so the calls of mp_clear
# divided among the collections are the big integers that waited; with one
# collection they are the list's length when it ran.
#   count-before-exit.sh <prefix name> <kind> <times> <allocate 0|1>
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
P=$M/.superpowers/pb
nqp_lib=/tmp/claude-1000/tune-zig-prefix/share/nqp/lib
probe=$M/traces/llm/bench/po-raw/evidence/asan/bigint-rebind/probe.nqp
result=$(PROBE_KIND=$2 PROBE_TIMES=$3 PROBE_ALLOCATE=$4 MVM_SPESH_DISABLE=1 LD_LIBRARY_PATH=$P/$1/lib \
    systemd-run --user --scope -q -p MemoryMax=10G gdb -q -batch -nx \
    -ex 'set breakpoint pending on' -ex 'set debuginfod enabled off' \
    -ex 'break MVM_profile_heap_take_snapshot' -ex 'ignore 1 2000000000' \
    -ex 'break mp_clear' -ex 'ignore 2 2000000000' \
    -ex 'break MVM_vm_destroy_instance' -ex run -ex 'info breakpoints' -ex 'delete' -ex continue \
    --args $P/$1/bin/moar --full-cleanup --libpath=$nqp_lib $nqp_lib/nqp.moarvm $probe 2>&1 < /dev/null)
value=$(echo "$result" | grep -E '^[0-9]+$' | head -1)
counts=$(echo "$result" | awk '/^[0-9]+ +breakpoint/ { name = $NF; gsub(/[<>]|\+[0-9]+/, "", name); hits[name] = 0; last = name } /breakpoint already hit/ { hits[last] = $4 } END { printf "collections %d\tmp_clear calls %d", hits["MVM_profile_heap_take_snapshot"], hits["mp_clear"] }')
exit_line=$(echo "$result" | grep -o 'exited normally\|exited with code [0-9]*' | tail -1)
printf '%s\t%s\t%s\t%s\tvalue %s\t%s\t%s\n' "$1" "$2" "$4" "$3" "$value" "$counts" "$exit_line"
if [ -n "$COUNT_SHOW_RAW" ]; then echo "$result"; fi
