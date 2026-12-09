#!/bin/sh
# orate.sh TAG LIBDIR RUNS TESTFILE [VAR=VALUE...]: as rate.sh, for an
# ordinary (non-instrumented) libmoar: the rakudo checkout's rakudo-m
# (runner prefix /tmp/claude-1000/tune-zig-prefix, read only) with -Ilib
# and LIBDIR's libmoar mapped through LD_LIBRARY_PATH.
tag=$1; lib_dir=$2; runs=$3; test_file=$4; shift 4
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$moarvm_dir/.superpowers/ob61/runs/$tag
mkdir -p "$out_dir"
cd "$moarvm_dir/../.." || exit 1
printf "# %s lib=%s test=%s env=%s runner=checkout\n" "$(date "+%F %T")" "$lib_dir" "$test_file" "$*" >> "$out_dir/rate.tsv"
run_index=1
while [ "$run_index" -le "$runs" ]; do
  [ -e "$out_dir/stop" ] && break
  start_seconds=$(date +%s)
  env "$@" LD_LIBRARY_PATH=$lib_dir timeout -k 5 600 ./rakudo-m -Ilib "$test_file" > "$out_dir/out-$run_index.txt" 2>&1
  exit_status=$?
  [ "$exit_status" = 0 ] && rm -f "$out_dir/out-$run_index.txt"
  printf '%s\t%s\texit %s\t%ss\tload %s\n' "$tag" "$run_index" "$exit_status" "$(( $(date +%s) - start_seconds ))" "$(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/rate.tsv"
  run_index=$((run_index + 1))
done
echo done >> "$out_dir/rate.tsv"
