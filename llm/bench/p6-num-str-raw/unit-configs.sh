#!/bin/sh
# unit-configs.sh OUT_DIR: `zig build unit-test --summary all` in the
# configurations of Task 4 Step 4, one after the other: the default (all
# four REPRs in Zig), each of the two new REPRs alone beside the array,
# the array alone, no REPR in Zig, and the default and both single-REPR
# selections again as -Doptimize=safe -Dstrip=false.
# Before each: the 1-minute load must be under 2.0 (polled every 60 s) and
# src/gen/config.* is removed. Each runs under MemoryMax=10G. Per
# configuration OUT_DIR/unit-<name>.log (the build's output, then "exit N")
# and one row in OUT_DIR/unit-configs.tsv:
#   name, options, exit status, seconds, load before, the summary line,
#   the repr-test line, the shim-test line
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: unit-configs.sh OUT_DIR" >&2; exit 64; }
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
: > "$out_dir/unit-configs.tsv"
failed=0
while read -r name build_options; do
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
  load_before=$(cut -d' ' -f1 /proc/loadavg)
  rm -f src/gen/config.h src/gen/config.c src/gen/config.o
  start_seconds=$(date +%s)
  # shellcheck disable=SC2086
  systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all $build_options > "$out_dir/unit-$name.log" 2>&1
  exit_status=$?
  [ $exit_status = 0 ] || failed=1
  echo "exit $exit_status" >> "$out_dir/unit-$name.log"
  elapsed_seconds=$(( $(date +%s) - start_seconds ))
  summary_line=$(grep -m1 'Build Summary' "$out_dir/unit-$name.log")
  repr_test_line=$(grep -m1 'run test repr-test' "$out_dir/unit-$name.log" | sed 's/^[^r]*//')
  shim_test_line=$(grep -m1 'run test shim-test' "$out_dir/unit-$name.log" | sed 's/^[^r]*//')
  printf '%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' "$name" "${build_options:-(none)}" $exit_status $elapsed_seconds "$load_before" "$summary_line" "$repr_test_line" "$shim_test_line" >> "$out_dir/unit-configs.tsv"
done <<LIST
default
vmarray-p6num -Dzig-reprs=VMArray,P6num
vmarray-p6str -Dzig-reprs=VMArray,P6str
vmarray -Dzig-reprs=VMArray
none -Dzig-reprs=false
safe-default -Doptimize=safe -Dstrip=false
safe-vmarray-p6num -Doptimize=safe -Dstrip=false -Dzig-reprs=VMArray,P6num
safe-vmarray-p6str -Doptimize=safe -Dstrip=false -Dzig-reprs=VMArray,P6str
LIST
echo done > "$out_dir/unit-configs.done"
exit $failed
