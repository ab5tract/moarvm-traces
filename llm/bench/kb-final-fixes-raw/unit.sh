#!/bin/sh
# The final review's fixes (kb-final-fixes.md), from kb-task7-raw/unit.sh: `zig build unit-test --summary all` in the three
# REPR selections (default, -Dzig-reprs=VMArray, -Dzig-reprs=false), one after
# the other, each under MemoryMax=10G with the 1-minute load under
# ${KB7_MAX_LOAD:-2.0} before it.
#   unit.sh <output dir under kb-final-fixes-raw> [<extra zig build options>]
# e.g. unit.sh unit-debug-before -Doptimize=debug. One log per selection
# (first line: load, time, command; last line: exit status) and unit.tsv:
#   selection, options, exit status, seconds, load before, Build Summary,
#   the gc-test, repr-test, shim-test and hash-str-test lines.
# With KB7_CACHE_DIR=<dir> the build uses that local cache (--cache-dir),
# so a fresh directory reruns every test that the checkout's cache would
# report as cached.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/$1
shift
extra_options="$*"
mkdir -p "$out_dir" || exit 1
cd "$moarvm_dir" || exit 1
git rev-parse --short HEAD > "$out_dir/commit.txt"
git diff --stat >> "$out_dir/commit.txt"
: > "$out_dir/unit.tsv"
overall_status=0
for selection in default VMArray false; do
    until awk -v max_load="${KB7_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    rm -f src/gen/config.h src/gen/config.c src/gen/config.o
    case $selection in default) build_options="$extra_options" ;; *) build_options="$extra_options -Dzig-reprs=$selection" ;; esac
    log=$out_dir/unit-$selection.log
    echo "load $load_before $(date '+%F %T') zig build unit-test --summary all $build_options ${KB7_CACHE_DIR:+--cache-dir $KB7_CACHE_DIR}" > "$log"
    start_seconds=$(date +%s)
    [ -n "${KB7_CACHE_DIR:-}" ] && build_options="$build_options --cache-dir $KB7_CACHE_DIR"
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
    printf '%s\t%s\texit %s\t%ss\tload %s\t%s%s\n' "$selection" "${build_options:-(none)}" $run_status $elapsed_seconds "$load_before" "$(grep -m1 'Build Summary' "$log")" "$root_lines" >> "$out_dir/unit.tsv"
done
echo "unit.sh exit $overall_status" >> "$out_dir/unit.tsv"
exit $overall_status
