#!/bin/sh
# rate2.sh TAG LIBDIR RUNS TESTFILE [VAR=VALUE...]: as ../scripts/rate.sh
# (kba-zz's installed rakudo-m, LIBDIR's libmoar through LD_LIBRARY_PATH,
# the same ASAN_OPTIONS), but TESTFILE is a copy under round2/t and the
# working directory is round2 (nothing runs inside the Rakudo checkout).
# Each run waits for a 1-minute load under 2.0 (at most 20 minutes) and
# runs under a 10G memory scope. Rows in round2/runs/TAG/rate.tsv.
tag=$1; lib_dir=$2; runs=$3; test_file=$4; shift 4
round2=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
runner=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/pb/kba-zz/bin/rakudo-m
out_dir=$round2/runs/$tag
mkdir -p "$out_dir"
cd "$round2" || exit 1
printf "# %s lib=%s test=%s env=%s asan_extra=%s runner=%s\n" "$(date "+%F %T")" "$lib_dir" "$test_file" "$*" "${OB61_ASAN_EXTRA:-}" "$runner" >> "$out_dir/rate.tsv"
run_index=1
while [ "$run_index" -le "$runs" ]; do
  [ -e "$out_dir/stop" ] && break
  waited=0
  while ! awk '{ exit !($1 < 2.0) }' /proc/loadavg && [ "$waited" -lt 20 ]; do timeout 60 tail -f /dev/null; waited=$((waited + 1)); done
  load_before=$(cut -d' ' -f1 /proc/loadavg)
  start_seconds=$(date +%s)
  env "$@" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1${OB61_ASAN_EXTRA:+:$OB61_ASAN_EXTRA}:log_path=$out_dir/report-$run_index \
    LD_LIBRARY_PATH=$lib_dir \
    systemd-run --user --scope -q -p MemoryMax=10G \
    timeout -k 5 900 "$runner" "$test_file" > "$out_dir/out-$run_index.txt" 2>&1
  exit_status=$?
  [ "$exit_status" = 0 ] && grep -q '^ok 18 ' "$out_dir/out-$run_index.txt" && rm -f "$out_dir/out-$run_index.txt"
  printf '%s\t%s\texit %s\t%ss\tload %s/%s\n' "$tag" "$run_index" "$exit_status" "$(( $(date +%s) - start_seconds ))" "$load_before" "$(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/rate.tsv"
  run_index=$((run_index + 1))
done
echo done >> "$out_dir/rate.tsv"
