#!/bin/sh
# P6opaque campaign (po), from kb-final-fixes-raw/unit.sh: `zig build
# unit-test --summary all` in four REPR selections, one after the other,
# each under MemoryMax=10G with the 1-minute load under ${PO_UNIT_MAX_LOAD:-2.0}
# before it:
#   false                               every REPR is C
#   VMArray,P6int,P6num,P6str           the control: P6opaque is C
#   VMArray,P6int,P6num,P6str,P6opaque  the head: P6opaque is Zig
#   P6opaque                            P6opaque alone is Zig
# The last two need P6opaque's line in [zig-reprs] of build/sources.list
# (the held-back line, R11: in the working tree until the gate passes).
#   unit.sh <output dir under po-raw> [<extra zig build options>]
# e.g. unit.sh unit-safe -Doptimize=safe -Dstrip=false. One log per
# selection (first line: load, time, command; last line: exit status) and
# unit.tsv:
#   selection, options, exit status, seconds, load before, Build Summary,
#   the gc-test, repr-test, shim-test and hash-str-test lines.
# commit.txt has the commit and `git diff --stat` (the held-back line).
# With PO_UNIT_CACHE_DIR=<dir> the build uses that local cache
# (--cache-dir), so a fresh directory reruns every test that the
# checkout's cache would report as cached. With PO_UNIT_SELECTIONS="<a> <b>"
# only those selections run.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
[ -n "${1:-}" ] || { echo "usage: unit.sh <output dir under po-raw> [<extra zig build options>]" >&2; exit 2; }
out_dir=$moarvm_dir/traces/llm/bench/po-raw/$1
shift
extra_options="$*"
mkdir -p "$out_dir" || exit 1
cd "$moarvm_dir" || exit 1
git rev-parse --short HEAD > "$out_dir/commit.txt"
git diff --stat >> "$out_dir/commit.txt"
: > "$out_dir/unit.tsv"
overall_status=0
for selection in ${PO_UNIT_SELECTIONS:-false VMArray,P6int,P6num,P6str VMArray,P6int,P6num,P6str,P6opaque P6opaque}; do
    until awk -v max_load="${PO_UNIT_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    rm -f src/gen/config.h src/gen/config.c src/gen/config.o
    build_options="$extra_options -Dzig-reprs=$selection"
    log=$out_dir/unit-$selection.log
    echo "load $load_before $(date '+%F %T') zig build unit-test --summary all $build_options ${PO_UNIT_CACHE_DIR:+--cache-dir $PO_UNIT_CACHE_DIR}" > "$log"
    start_seconds=$(date +%s)
    [ -n "${PO_UNIT_CACHE_DIR:-}" ] && build_options="$build_options --cache-dir $PO_UNIT_CACHE_DIR"
    # shellcheck disable=SC2086
    systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all $build_options >> "$log" 2>&1 < /dev/null
    run_status=$?
    elapsed_seconds=$(( $(date +%s) - start_seconds ))
    echo "exit $run_status $(date '+%T')" >> "$log"
    [ $run_status = 0 ] || overall_status=1
    root_lines=""
    for root in gc-test repr-test shim-test hash-str-test; do
        root_lines="$root_lines	$(grep -m1 "run test $root " "$log" | sed 's/^[^r]*//')"
    done
    printf '%s\t%s\texit %s\t%ss\tload %s\t%s%s\n' "$selection" "$build_options" $run_status $elapsed_seconds "$load_before" "$(grep -m1 'Build Summary' "$log")" "$root_lines" >> "$out_dir/unit.tsv"
done
echo "unit.sh exit $overall_status" >> "$out_dir/unit.tsv"
exit $overall_status
