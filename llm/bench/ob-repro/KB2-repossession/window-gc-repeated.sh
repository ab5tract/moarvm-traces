#!/bin/sh
# window-gc-repeated.sh OUT_FILE RUNS PREFIX...: window/use-window-gc.nqp
# RUNS times on each scratch prefix <MoarVM>/.superpowers/pb/PREFIX that has
# a collection hook (MVM_KB2_WINDOW_GC: the instrumented builds of
# kb-repossession-raw/census-instrumentation.py, or the prototype built
# with prototype-read-aside.py apply-with-hook), specialiser on. Appends
# one line per prefix to OUT_FILE: the exit statuses, and the wall seconds
# of all runs together. Each run: core dumps off, timeout 120 s. A run's
# own output is not kept (run.sh keeps one per prefix and setting).
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
[ $# -ge 3 ] || { echo "usage: window-gc-repeated.sh OUT_FILE RUNS PREFIX..." >&2; exit 64; }
out_file=$1; runs=$2; shift 2
for prefix_name in "$@"; do
    library_dir=$moarvm_dir/.superpowers/pb/$prefix_name/lib
    [ -f "$library_dir/libmoar.so" ] || { echo "no $library_dir/libmoar.so" >&2; exit 64; }
    work_dir=$(mktemp -d "${TMPDIR:-/tmp}/kb2-window-gc.XXXXXX")
    command cp -f "$script_dir"/window/*.nqp "$work_dir/"
    for unit in KBWinA KBWinPlainB; do
        ( cd "$work_dir" && LD_LIBRARY_PATH="$library_dir" "$nqp_bin" --target=mbc --output="$unit.moarvm" "$unit.nqp" ) > /dev/null 2>&1
    done
    statuses=
    start_seconds=$(date +%s)
    run=0
    while [ "$run" -lt "$runs" ]; do
        { ( cd "$work_dir" && ulimit -c 0 && MVM_KB2_WINDOW_GC=KBWinBase LD_LIBRARY_PATH="$library_dir" \
            timeout -k 5 120 "$nqp_bin" use-window-gc.nqp ) > /dev/null 2>&1; } 2>/dev/null
        statuses="$statuses $?"
        run=$((run + 1))
    done
    echo "$prefix_name:$statuses ($(( $(date +%s) - start_seconds )) s)" >> "$out_file"
    rm -rf "$work_dir"
done
