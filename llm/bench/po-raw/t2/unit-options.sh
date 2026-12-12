#!/bin/sh
# P6opaque campaign, Task 2's fix wave (po-interlude.md, "Fix wave after
# the review", item 4): `zig build unit-test --summary all` of the working
# tree with the build options given (for example -Dgc-debug=3), under
# MemoryMax=10G with the 1-minute load under ${PO_UNIT_MAX_LOAD:-12}
# before it. unit.sh with options in place of the selections.
#   unit-options.sh <output dir under po-raw/t2> <label> [<zig build option>...]
# Writes <label>.log (first line: load, time, command; last line: exit
# status) and a row of unit.tsv: label, options, exit status, seconds,
# load before, the Build Summary line, the repr-test line.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$moarvm_dir/traces/llm/bench/po-raw/t2/$1
label=$2
shift 2
mkdir -p "$out_dir" || exit 1
cd "$moarvm_dir" || exit 1
{ git rev-parse --short HEAD; git diff --stat -- src; } > "$out_dir/commit-$label.txt"
until awk -v max_load="${PO_UNIT_MAX_LOAD:-12}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
rm -f src/gen/config.h src/gen/config.c src/gen/config.o
log=$out_dir/$label.log
echo "load $load_before $(date '+%F %T') zig build unit-test --summary all $*" > "$log"
start_seconds=$(date +%s)
systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all "$@" >> "$log" 2>&1 < /dev/null
run_status=$?
elapsed_seconds=$(( $(date +%s) - start_seconds ))
echo "exit $run_status $(date '+%T')" >> "$log"
printf '%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\n' "$label" "${*:-(none)}" $run_status $elapsed_seconds "$load_before" "$(grep -m1 'Build Summary' "$log")" "$(grep -m1 'run test repr-test ' "$log" | sed 's/^[^r]*//')" >> "$out_dir/unit.tsv"
exit $run_status
