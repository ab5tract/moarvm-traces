#!/bin/sh
# rate.sh TAG LIBDIR RUNS TESTFILE [VAR=VALUE...]: TESTFILE (relative to the
# rakudo checkout) RUNS times, one at a time, with kba-zz's installed
# rakudo-m (built against an AddressSanitizer libmoar) and the libmoar in
# LIBDIR mapped through LD_LIBRARY_PATH; extra VAR=VALUE go to the
# environment. Rows in runs/TAG/rate.tsv; ASan reports runs/TAG/report-N.pid.
tag=$1; lib_dir=$2; runs=$3; test_file=$4; shift 4
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$moarvm_dir/.superpowers/ob61/runs/$tag
mkdir -p "$out_dir"
cd "$moarvm_dir/../.." || exit 1
printf "# %s lib=%s test=%s env=%s asan_extra=%s\n" "$(date "+%F %T")" "$lib_dir" "$test_file" "$*" "${OB61_ASAN_EXTRA:-}" >> "$out_dir/rate.tsv"
run_index=1
while [ "$run_index" -le "$runs" ]; do
  [ -e "$out_dir/stop" ] && break
  start_seconds=$(date +%s)
  env "$@" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1${OB61_ASAN_EXTRA:+:$OB61_ASAN_EXTRA}:log_path=$out_dir/report-$run_index \
    LD_LIBRARY_PATH=$lib_dir \
    timeout -k 5 900 "$moarvm_dir/.superpowers/pb/kba-zz/bin/rakudo-m" "$test_file" > "$out_dir/out-$run_index.txt" 2>&1
  exit_status=$?
  printf '%s\t%s\texit %s\t%ss\tload %s\n' "$tag" "$run_index" "$exit_status" "$(( $(date +%s) - start_seconds ))" "$(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/rate.tsv"
  run_index=$((run_index + 1))
done
echo done >> "$out_dir/rate.tsv"
