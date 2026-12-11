#!/bin/sh
# P6opaque campaign, Task 2 (po-interlude.md, section 3): `zig build
# unit-test --summary all` of the working tree in the selections given
# (default: "default false"; default is no -Dzig-reprs, false is
# -Dzig-reprs=false), one after the other, each under MemoryMax=10G with the
# 1-minute load under ${PO_UNIT_MAX_LOAD:-12} before it. From
# kb-final-fixes-raw/unit.sh.
#   unit.sh <output dir under po-raw/t2> [<selection>...]
# One log per selection (first line: load, time, command; last line: exit
# status) and unit.tsv: selection, options, exit status, seconds, load
# before, the Build Summary line, the repr-test line.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$moarvm_dir/traces/llm/bench/po-raw/t2/$1
shift
selections=${*:-default false}
mkdir -p "$out_dir" || exit 1
cd "$moarvm_dir" || exit 1
git rev-parse --short HEAD > "$out_dir/commit.txt"
git diff --stat -- src >> "$out_dir/commit.txt"
: > "$out_dir/unit.tsv"
overall_status=0
for selection in $selections; do
    until awk -v max_load="${PO_UNIT_MAX_LOAD:-12}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    rm -f src/gen/config.h src/gen/config.c src/gen/config.o
    case $selection in default) build_options="" ;; *) build_options="-Dzig-reprs=$selection" ;; esac
    log=$out_dir/unit-$selection.log
    echo "load $load_before $(date '+%F %T') zig build unit-test --summary all $build_options" > "$log"
    start_seconds=$(date +%s)
    # shellcheck disable=SC2086
    systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all $build_options >> "$log" 2>&1 < /dev/null
    run_status=$?
    elapsed_seconds=$(( $(date +%s) - start_seconds ))
    echo "exit $run_status $(date '+%T')" >> "$log"
    [ $run_status = 0 ] || overall_status=1
    printf '%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\n' "$selection" "${build_options:-(none)}" $run_status $elapsed_seconds "$load_before" "$(grep -m1 'Build Summary' "$log")" "$(grep -m1 'run test repr-test ' "$log" | sed 's/^[^r]*//')" >> "$out_dir/unit.tsv"
done
echo "unit.sh exit $overall_status" >> "$out_dir/unit.tsv"
exit $overall_status
