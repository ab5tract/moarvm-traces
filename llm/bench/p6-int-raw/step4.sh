#!/bin/sh
# step4.sh OUT_DIR: the runs of Task 3, Steps 3 and 4, in order, at the
# checked-out commit (P6int in Zig). OUT_DIR is on disk (the differential
# writes the specialiser's logs there before it reduces them).
#   1. build p6-i-base (-Dzig-reprs=VMArray,P6int) and p6-k-base (the
#      control's options, to compare with the control built earlier)
#   2. boot: say(42) through the runner on p6-i-base
#   3. the export lists of p6-i-base and p6-c-base
#   4. the eight unit-test configurations (unit-configs.sh)
#   5. nqp's suite on p6-c-base and p6-i-base (nqp-suite.sh)
#   6. diff.sh --programs=p6 and --programs=vmarray, base p6-c-base, head p6-i-base
# Every step waits for a 1-minute load under 2.0 (inside the scripts it
# calls, or here) and writes its exit status to OUT_DIR/steps.tsv; the
# driver goes on after a failing step, so that one run shows everything.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw_dir=$moarvm_dir/traces/llm/bench/p6-int-raw
prefix_root=$moarvm_dir/.superpowers/p6
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: step4.sh OUT_DIR" >&2; exit 64; }
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
step() { printf '%s\texit %s\tload before %s\t%s\n' "$1" "$2" "$3" "$(date '+%F %T %Z')" >> "$out_dir/steps.tsv"; }
{ git rev-parse HEAD; git status --short; pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg; } > "$out_dir/start.txt" 2>&1

load_before=$(cut -d' ' -f1 /proc/loadavg)
sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-i-base -Dzig-reprs=VMArray,P6int" "p6-k-base -Dzig-reprs=VMArray" > "$out_dir/build.txt" 2>&1
step build $? "$load_before"

wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
LD_LIBRARY_PATH=$prefix_root/p6-i-base/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' > "$out_dir/boot.txt" 2>&1
step boot $? "$load_before"

for name in p6-c-base p6-i-base p6-k-base; do
  nm -D --defined-only "$prefix_root/$name/lib/libmoar.so" | awk '{print $3}' | sort > "$out_dir/exports-$name.txt"
done
cmp "$out_dir/exports-p6-c-base.txt" "$out_dir/exports-p6-i-base.txt" > "$out_dir/exports-cmp.txt" 2>&1
step exports $? -
wc -l "$out_dir"/exports-p6-?-base.txt >> "$out_dir/exports-cmp.txt"

sh "$raw_dir/unit-configs.sh" "$out_dir"
step unit-configs $? -

sh "$raw_dir/nqp-suite.sh" "$out_dir" p6-c-base p6-i-base > "$out_dir/nqp-suite.txt" 2>&1
step nqp-suite $? -

for set in p6 vmarray; do
  wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
  start_seconds=$(date +%s)
  sh tools/bench/repr/diff.sh --programs=$set --base="$prefix_root/p6-c-base" --head="$prefix_root/p6-i-base" --out="$out_dir/diff-$set" > "$out_dir/diff-$set.log" 2>&1
  exit_status=$?
  echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$out_dir/diff-$set.log"
  step "diff-$set" $exit_status "$load_before"
done
echo done > "$out_dir/step4.done"
