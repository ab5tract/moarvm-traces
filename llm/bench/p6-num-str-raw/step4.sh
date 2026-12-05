#!/bin/sh
# step4.sh OUT_DIR: the runs of Task 4, Steps 3 and 4, in order, at the
# checked-out commit (P6int, P6num and P6str in Zig). OUT_DIR is on disk
# (the differential writes the specialiser's logs there before it reduces
# them).
#   1. build, from this commit:
#        p6-c-base  -Dzig-reprs=VMArray        the control, rebuilt
#        p6-n-base  (default options)          the head: all four in Zig
#        p6-u-base  -Dzig-reprs=VMArray,P6num  scratch: P6num alone
#        p6-v-base  -Dzig-reprs=VMArray,P6str  scratch: P6str alone
#        p6-w-base  -Doptimize=safe -Dstrip=false   scratch: the safe head
#   2. boot: say(42) through the runner on each of the five
#   3. the export lists of the five; p6-n-base's must equal p6-c-base's
#   4. the eight unit-test configurations (unit-configs.sh)
#   5. nqp's suite on p6-c-base and p6-n-base (p6-int-raw/nqp-suite.sh)
#   6. diff.sh, base p6-c-base: --programs=all with head p6-n-base, then
#      --programs=p6 with each of p6-u-base, p6-v-base, p6-w-base as head;
#      and, while Task 3's p6-k-base exists (the control's options built at
#      91c0858e4), --programs=p6 with it as base and the rebuilt control as
#      head: the control did not change with the rebuild
#   7. zig fmt --check
# Every step waits for a 1-minute load under 2.0 (inside the scripts it
# calls, or here) and writes its exit status to OUT_DIR/steps.tsv; the
# driver goes on after a failing step, so that one run shows everything.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw_dir=$moarvm_dir/traces/llm/bench/p6-num-str-raw
prefix_root=$moarvm_dir/.superpowers/p6
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: step4.sh OUT_DIR" >&2; exit 64; }
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
step() { printf '%s\texit %s\tload before %s\t%s\n' "$1" "$2" "$3" "$(date '+%F %T %Z')" >> "$out_dir/steps.tsv"; }
{ git rev-parse HEAD; git status --short; pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg; } > "$out_dir/start.txt" 2>&1
"$prefix_root/p6-c-base/bin/moar" --version > "$out_dir/control-before.txt" 2>&1
sha256sum "$prefix_root/p6-c-base/lib/libmoar.so" >> "$out_dir/control-before.txt" 2>&1

load_before=$(cut -d' ' -f1 /proc/loadavg)
sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-c-base -Dzig-reprs=VMArray" "p6-n-base" "p6-u-base -Dzig-reprs=VMArray,P6num" "p6-v-base -Dzig-reprs=VMArray,P6str" "p6-w-base -Doptimize=safe -Dstrip=false" > "$out_dir/build.txt" 2>&1
step build $? "$load_before"

: > "$out_dir/boot.txt"
boot_status=0
wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
for name in p6-c-base p6-n-base p6-u-base p6-v-base p6-w-base; do
  printed=$(LD_LIBRARY_PATH=$prefix_root/$name/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' 2>&1)
  printf '%s\texit %s\t%s\n' "$name" $? "$printed" >> "$out_dir/boot.txt"
  [ "$printed" = 42 ] || boot_status=1
done
step boot $boot_status "$load_before"

for name in p6-c-base p6-n-base p6-u-base p6-v-base p6-w-base; do
  nm -D --defined-only "$prefix_root/$name/lib/libmoar.so" | awk '{print $3}' | sort > "$out_dir/exports-$name.txt"
done
cmp "$out_dir/exports-p6-c-base.txt" "$out_dir/exports-p6-n-base.txt" > "$out_dir/exports-cmp.txt" 2>&1
step exports $? -
for name in p6-u-base p6-v-base p6-w-base; do
  cmp "$out_dir/exports-p6-c-base.txt" "$out_dir/exports-$name.txt" >> "$out_dir/exports-cmp.txt" 2>&1
  echo "$name against p6-c-base: cmp exit $?" >> "$out_dir/exports-cmp.txt"
done
wc -l "$out_dir"/exports-p6-?-base.txt >> "$out_dir/exports-cmp.txt"
sha256sum "$out_dir"/exports-p6-?-base.txt | sed "s|$out_dir/||" >> "$out_dir/exports-cmp.txt"

sh "$raw_dir/unit-configs.sh" "$out_dir"
step unit-configs $? -

sh "$moarvm_dir/traces/llm/bench/p6-int-raw/nqp-suite.sh" "$out_dir" p6-c-base p6-n-base > "$out_dir/nqp-suite.txt" 2>&1
step nqp-suite $? -
cmp "$out_dir/nqp-p6-c-base.list" "$out_dir/nqp-p6-n-base.list" > "$out_dir/nqp-lists-cmp.txt" 2>&1
step nqp-lists-equal $? -

run_diff() {
  wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
  start_seconds=$(date +%s)
  sh tools/bench/repr/diff.sh --programs="$2" --base="$prefix_root/$3" --head="$prefix_root/$4" --out="$out_dir/$1" > "$out_dir/$1.log" 2>&1
  exit_status=$?
  echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$out_dir/$1.log"
  step "$1" $exit_status "$load_before"
}
run_diff diff-all all p6-c-base p6-n-base
run_diff diff-p6-num-alone p6 p6-c-base p6-u-base
run_diff diff-p6-str-alone p6 p6-c-base p6-v-base
run_diff diff-p6-safe p6 p6-c-base p6-w-base
[ -e "$prefix_root/p6-k-base/lib/libmoar.so" ] && run_diff diff-control-continuity p6 p6-k-base p6-c-base

zig fmt --check src/zig build.zig build/zig tools/zig > "$out_dir/fmt.txt" 2>&1
fmt_status=$?
echo "zig fmt --check src/zig build.zig build/zig tools/zig: exit $fmt_status" >> "$out_dir/fmt.txt"
step fmt $fmt_status -
echo done > "$out_dir/step4.done"
