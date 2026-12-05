#!/bin/sh
# unit-tests.sh: `zig build unit-test --summary all` with the default
# options and with -Dzig-reprs=VMArray, one after the other, each under
# MemoryMax=10G with the 1-minute load under 2 before it; the logs beside
# this script (first line: load, time, command; last line: exit status).
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw_dir=$moarvm_dir/traces/llm/bench/p6-fixwave-raw
cd "$moarvm_dir" || exit 1
for selection in default VMArray; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 10; done
    rm -f src/gen/config.h src/gen/config.c src/gen/config.o
    case $selection in default) build_options="" ;; *) build_options="-Dzig-reprs=$selection" ;; esac
    echo "load $(cut -d' ' -f1 /proc/loadavg) $(date '+%F %T') zig build unit-test --summary all $build_options" > "$raw_dir/unit-test-$selection.log"
    # shellcheck disable=SC2086
    systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all $build_options >> "$raw_dir/unit-test-$selection.log" 2>&1 < /dev/null
    echo "exit $? $(date '+%T')" >> "$raw_dir/unit-test-$selection.log"
done
