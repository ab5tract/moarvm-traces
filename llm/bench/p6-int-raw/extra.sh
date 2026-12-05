#!/bin/sh
# extra.sh OUT_DIR: two checks beyond the plan's Step 4, at the checked-out
# commit.
#   1. diff.sh --programs=p6 with the control of the records (p6-c-base) as
#      base and the control's options built at this commit (p6-k-base,
#      built by step4.sh) as head: the control did not change.
#   2. an installed safe build with the Zig P6int (p6-j-base:
#      -Dzig-reprs=VMArray,P6int -Doptimize=safe -Dstrip=false), booted, and
#      diff.sh --programs=p6 with it as head against p6-c-base: the Zig
#      P6int with its safety checks on, the spesh hook included, prints the
#      control's lines and gives the specialiser the control's instructions.
# Each step's exit status goes to OUT_DIR/extra-steps.tsv.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/p6
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: extra.sh OUT_DIR" >&2; exit 64; }
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
step() { printf '%s\texit %s\tload before %s\t%s\n' "$1" "$2" "$3" "$(date '+%F %T %Z')" >> "$out_dir/extra-steps.tsv"; }
run_diff() {
  wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
  start_seconds=$(date +%s)
  sh tools/bench/repr/diff.sh --programs=p6 --base="$prefix_root/p6-c-base" --head="$prefix_root/$2" --out="$out_dir/$1" > "$out_dir/$1.log" 2>&1
  exit_status=$?
  echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$out_dir/$1.log"
  step "$1" $exit_status "$load_before"
}
run_diff diff-control-at-commit p6-k-base

load_before=$(cut -d' ' -f1 /proc/loadavg)
sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-j-base -Dzig-reprs=VMArray,P6int -Doptimize=safe -Dstrip=false" > "$out_dir/build-safe.txt" 2>&1
step build-safe $? "$load_before"
wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
LD_LIBRARY_PATH=$prefix_root/p6-j-base/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' > "$out_dir/boot-safe.txt" 2>&1
step boot-safe $? "$load_before"
run_diff diff-safe-head p6-j-base
echo done > "$out_dir/extra.done"
