#!/bin/sh
# run-probes.sh PREFIX [RUNNER]: the review's probes (*.nqp beside this
# script) on <MoarVM>/.superpowers/pb/PREFIX, core dumps off, 60 s each.
# One line per probe: prefix, program, exit status, output (" | " joined;
# backtrace lines dropped).
probe_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$probe_dir/../../../../../.." && pwd)
prefix_name=$1
runner=${2:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
library_dir=$moarvm_dir/.superpowers/pb/$prefix_name/lib
for program in "$probe_dir"/*.nqp; do
    ( cd "$probe_dir" && ulimit -c 0 && env -u LD_PRELOAD LD_LIBRARY_PATH="$library_dir" timeout -k 5 60 "$runner" "$program" ) > /tmp/claude-probe-out.$$ 2>&1
    status=$?
    output=$(grep -v '^ *at \|^ *from \|^ *#[0-9]' /tmp/claude-probe-out.$$ | tr '\n' '|' | sed 's/|$//; s/|/ | /g' | cut -c1-600)
    printf '%s\t%s\t%s\t%s\n' "$prefix_name" "$(basename "$program")" "$status" "$output"
done
rm -f /tmp/claude-probe-out.$$
