#!/bin/sh
# rate.sh RUNS: t/12-rakuast/sub.rakutest of the rakudo checkout, RUNS times
# per library, one run at a time, with kba-zz's installed rakudo-m (built
# against an AddressSanitizer libmoar) and the libmoar of kba-zz (before the
# fix of Task 2) or kb3-az (after it), mapped through LD_LIBRARY_PATH.
runs=$1
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
out_dir=$prefix_root/kb3/sub-rakutest-rate
cd "$moarvm_dir/../.." || exit 1
run_index=1
while [ "$run_index" -le "$runs" ]; do
  for library_name in kba-zz kb3-az; do
    start_seconds=$(date +%s)
    ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:log_path=$out_dir/report-$library_name-$run_index \
    LD_LIBRARY_PATH=$prefix_root/$library_name/lib \
      timeout -k 5 600 "$prefix_root/kba-zz/bin/rakudo-m" t/12-rakuast/sub.rakutest > "$out_dir/out-$library_name-$run_index.txt" 2>&1
    exit_status=$?
    printf '%s\t%s\texit %s\t%ss\tload %s\n' "$library_name" "$run_index" "$exit_status" "$(( $(date +%s) - start_seconds ))" "$(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/rate.tsv"
  done
  run_index=$((run_index + 1))
done
echo done > "$out_dir/rate.done"
