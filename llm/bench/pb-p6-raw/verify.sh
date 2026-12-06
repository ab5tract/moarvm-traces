#!/bin/sh
# verify.sh: Task 2 Step 7 after the differential, one stage at a time:
# the reproductions, the unit tests in three selections, zig fmt, the two
# suites, then the nqp build and the Rakudo build under the scratch default
# build. Everything goes to .superpowers/pb/task2/.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
root=$moarvm_dir/.superpowers/pb/task2
work_dir=$1
cd "$moarvm_dir" || exit 1
log() { echo "$(date '+%F %T') $*" >> "$root/verify.log"; }
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
wait_for_load; log "repro start; load $(cut -d' ' -f1 /proc/loadavg)"
(cd "$bench_dir/ob-repro" && sh PB-run.sh pb-out-task2 pbt-c3 pbt-zz) > "$root/repro.txt" 2>&1; log "repro exit $?"
mkdir -p "$root/unit"; : > "$root/unit/unit.tsv"
while read -r name step build_options; do
  wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
  rm -f src/gen/config.h src/gen/config.c src/gen/config.o
  start_seconds=$(date +%s)
  # shellcheck disable=SC2086
  systemd-run --user --scope -q -p MemoryMax=10G zig build "$step" --summary all $build_options < /dev/null > "$root/unit/$name.log" 2>&1
  run_status=$?
  echo "exit $run_status" >> "$root/unit/$name.log"
  printf '%s\t%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' "$name" "$step" "${build_options:-(none)}" $run_status $(( $(date +%s) - start_seconds )) "$load_before" \
    "$(grep -m1 'Build Summary' "$root/unit/$name.log")" "$(grep -m1 'run test repr-test' "$root/unit/$name.log" | sed 's/^[^r]*//')" "$(grep -m1 'run test shim-test' "$root/unit/$name.log" | sed 's/^[^r]*//')" >> "$root/unit/unit.tsv"
  log "unit $name exit $run_status"
done <<LIST
test-default test
test-vmarray test -Dzig-reprs=VMArray
test-none test -Dzig-reprs=false
LIST
rm -f src/gen/config.h src/gen/config.c src/gen/config.o
zig fmt --check src/zig build.zig build/zig tools/zig > "$root/unit/fmt.txt" 2>&1
echo "zig fmt --check src/zig build.zig build/zig tools/zig: exit $?" >> "$root/unit/fmt.txt"
wait_for_load; log "suites start; load $(cut -d' ' -f1 /proc/loadavg)"
sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:pbt-zz rakudo:pbt-zz > "$root/suites.log" 2>&1; log "suites driver exit $?"
wait_for_load; log "builds start; load $(cut -d' ' -f1 /proc/loadavg)"
sh "$bench_dir/pb-survey-raw/run-survey.sh" "$moarvm_dir/.superpowers/pb/pbt-zz/lib" "$work_dir" nqp-build rakudo-build > "$root/builds-under-pbt-zz.log" 2>&1; log "builds exit $?"
log "done"
