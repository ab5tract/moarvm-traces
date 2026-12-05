#!/bin/sh
# step0.sh OUT_DIR: the checks of Task 4's Step 0 (four minor findings of
# the P6int port's review), at the checked-out commit. OUT_DIR is on disk.
#   1. `zig build unit-test --summary all` in the default configuration and
#      with -Dzig-reprs=VMArray
#   2. build p6-i-base (-Dzig-reprs=VMArray,P6int) and boot it: say(42)
#   3. diff.sh --programs=all, base p6-c-base, head p6-i-base
#   4. zig fmt --check
# Before each build, test run and differential: the 1-minute load under 2.0
# (polled every 60 s) and, for a build, src/gen/config.* removed. Each
# step's exit status goes to OUT_DIR/steps.tsv; the driver goes on after a
# failing step.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/p6
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: step0.sh OUT_DIR" >&2; exit 64; }
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
step() { printf '%s\texit %s\tload before %s\t%s\n' "$1" "$2" "$3" "$(date '+%F %T %Z')" >> "$out_dir/steps.tsv"; }
{ git rev-parse HEAD; git status --short; pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg; } > "$out_dir/start.txt" 2>&1

: > "$out_dir/unit-configs.tsv"
while read -r name build_options; do
  wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
  rm -f src/gen/config.h src/gen/config.c src/gen/config.o
  start_seconds=$(date +%s)
  # shellcheck disable=SC2086
  systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all $build_options > "$out_dir/unit-$name.log" 2>&1
  exit_status=$?
  echo "exit $exit_status" >> "$out_dir/unit-$name.log"
  printf '%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' "$name" "${build_options:-(none)}" $exit_status $(( $(date +%s) - start_seconds )) "$load_before" \
    "$(grep -m1 'Build Summary' "$out_dir/unit-$name.log")" \
    "$(grep -m1 'run test repr-test' "$out_dir/unit-$name.log" | sed 's/^[^r]*//')" \
    "$(grep -m1 'run test shim-test' "$out_dir/unit-$name.log" | sed 's/^[^r]*//')" >> "$out_dir/unit-configs.tsv"
  step "unit-$name" $exit_status "$load_before"
done <<LIST
default
vmarray -Dzig-reprs=VMArray
LIST

load_before=$(cut -d' ' -f1 /proc/loadavg)
sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-i-base -Dzig-reprs=VMArray,P6int" > "$out_dir/build.txt" 2>&1
step build $? "$load_before"

wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
LD_LIBRARY_PATH=$prefix_root/p6-i-base/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' > "$out_dir/boot.txt" 2>&1
step boot $? "$load_before"

wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
start_seconds=$(date +%s)
sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/p6-c-base" --head="$prefix_root/p6-i-base" --out="$out_dir/diff-all" > "$out_dir/diff-all.log" 2>&1
exit_status=$?
echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$out_dir/diff-all.log"
step diff-all $exit_status "$load_before"

zig fmt --check src/zig build.zig build/zig tools/zig > "$out_dir/fmt.txt" 2>&1
step fmt $? -
echo done > "$out_dir/step0.done"
