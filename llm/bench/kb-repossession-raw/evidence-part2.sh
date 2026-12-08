#!/bin/sh
# evidence-part2.sh WORK_DIR STAGE...: the evidence for the second part of
# Task 2 (kb-repossession-part2.md section 12), made from evidence-final.sh:
# the prefixes are kb4-c4 kb4-c3 kb4-zz, kb4-a4 kb4-az (-Dasan), built
# before this script runs; the stages' outputs go to
# <MoarVM>/.superpowers/pb/kb4/; the before side of the differentials and of
# the start cost is kb3-* (the first part's final code). Stages:
#   unit           zig build test in three selections, zig fmt (reads the
#                  working tree: run it while the tree is the commit)
#   rows           the 78 rows (out-part2-final*/) and the 12 new ones
#                  (out-part2-final-new*/), ordinary and -Dasan builds
#   p6opaque-rows  ob-repro/KB3-p6opaque/run.sh whole, the -Dasan pair with
#                  LeakSanitizer in its leak rows
#   ob44           Task 1's reproductions
#   start          Rakudo's start, 60 runs a library, kb3-zz against kb4-zz
#   diff-c4-zz diff-base-c4 diff-base-zz   diff.sh --programs=all
#   suites         nqp's suite and Rakudo's make test on kb4-c4 and kb4-zz
#   asan-suites    nqp and Rakudo built and tested on kb4-az (KBA_TEST_MEMORY)
# A failed stage is logged and the run goes on.
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: evidence.sh ABSOLUTE-WORK-DIR STAGE..." >&2; exit 64 ;; esac
shift
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
raw_dir=$bench_dir/kb-repossession-raw
rows_dir=$bench_dir/ob-repro/KB2-repossession
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/kb4
asan_runner=$prefix_root/kba-zz/bin/nqp-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
mkdir -p "$root" "$work_dir"
cd "$moarvm_dir" || exit 1
log() { echo "$(date '+%F %T') $*" | tee -a "$root/evidence.log"; }
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
for stage in "$@"; do
  wait_for_load
  log "$stage start; load $(cut -d' ' -f1-3 /proc/loadavg); MemAvailable $(awk '/^MemAvailable:/ {print int($2 / 1024)}' /proc/meminfo) MB; HEAD $(git rev-parse --short HEAD)"
  exit_status=0
  case $stage in
    rows)
      rm -rf "$rows_dir/out-part2-final" "$rows_dir/out-part2-final-asan" "$rows_dir/out-part2-final-new" "$rows_dir/out-part2-final-new-asan"
      sh "$rows_dir/run.sh" "$rows_dir/out-part2-final" kb4-c4 kb4-c3 kb4-zz > "$root/rows.log" 2>&1 || exit_status=1
      wait_for_load
      ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run.sh" "$rows_dir/out-part2-final-asan" kb4-a4 kb4-az > "$root/rows-asan.log" 2>&1 || exit_status=1
      wait_for_load
      sh "$rows_dir/run-part2.sh" "$rows_dir/out-part2-final-new" kb4-c4 kb4-c3 kb4-zz > "$root/rows-new.log" 2>&1 || exit_status=1
      wait_for_load
      ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run-part2.sh" "$rows_dir/out-part2-final-new-asan" kb4-a4 kb4-az > "$root/rows-new-asan.log" 2>&1 || exit_status=1 ;;
    p6opaque-rows)
      rm -rf "$root/p6opaque-rows" "$root/p6opaque-rows-asan"
      sh "$bench_dir/ob-repro/KB3-p6opaque/run.sh" "$root/p6opaque-rows" kb4-c4 kb4-zz > "$root/p6opaque-rows.log" 2>&1 || exit_status=1
      wait_for_load
      ASAN_OPTIONS=$asan_options KB3_LEAK_ASAN_OPTIONS=$leak_options KB3_NQP_BIN=$asan_runner sh "$bench_dir/ob-repro/KB3-p6opaque/run.sh" "$root/p6opaque-rows-asan" kb4-a4 kb4-az > "$root/p6opaque-rows-asan.log" 2>&1 || exit_status=1 ;;
    start)
      python3 "$raw_dir/start-cost.py" /home/longwalker/code/raku/x.core/zmoarz/rakudo 60 kb3-zz="$prefix_root/kb3-zz/lib" kb4-zz="$prefix_root/kb4-zz/lib" > "$root/start-cost.txt" 2>&1 || exit_status=1
      echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)" >> "$root/start-cost.txt" ;;
    diff-c4-zz|diff-base-c4|diff-base-zz)
      case $stage in
        diff-c4-zz)   base_name=kb4-c4; head_name=kb4-zz ;;
        diff-base-c4) base_name=kb3-c4; head_name=kb4-c4 ;;
        diff-base-zz) base_name=kb3-zz; head_name=kb4-zz ;;
      esac
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/$head_name" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
    unit)
      sh "$bench_dir/pb-evidence-raw/task7/unit.sh" "$root/unit" > "$root/unit.log" 2>&1; exit_status=$? ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:kb4-c4 rakudo:kb4-c4 nqp:kb4-zz rakudo:kb4-zz > "$root/suites.log" 2>&1; exit_status=$?
      {
        for name in kb4-c4 kb4-zz; do
          for project in nqp rakudo; do
            cmp "$root/suites/$project-$name.list" "$bench_dir/pb-base-raw/suites/$project-pb0-zz.list"; list_status=$?
            echo "$project verdict list of $name against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
          done
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    ob44)
      repro_dir=$bench_dir/ob-repro/OB44-mixin-stub-layout
      mkdir -p "$root/ob44"
      sh "$repro_dir/run.sh" "$root/ob44/out" kb4-c4 kb4-c3 kb4-zz > "$root/ob44/run.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-rakudo.sh" "$root/ob44/out" kb4-c4 kb4-c3 kb4-zz > "$root/ob44/run-rakudo.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-repossess.sh" "$root/ob44/out-repossess" kb4-c4 kb4-c3 kb4-zz > "$root/ob44/run-repossess.txt" 2>&1 || exit_status=1 ;;
    asan-suites)
      test_memory=${KBA_TEST_MEMORY:?set KBA_TEST_MEMORY to what is free, with headroom}
      limit_bytes=$(numfmt --from=iec "$test_memory")
      rm -f "$work_dir/asan-guard-stop"
      sh "$bench_dir/kb-asan-raw/memory-guard.sh" "$work_dir/asan" "$limit_bytes" "$root/asan-memory-guard.log" "$work_dir/asan-guard-stop" &
      guard_pid=$!
      KBA_BUILD_MEMORY=$test_memory KBA_TEST_MEMORY=$test_memory TEST_JOBS=4 sh "$bench_dir/kb-asan-raw/run-suites.sh" kb4-az "$work_dir/asan" \
          nqp-build nqp-test nqp-install rakudo-build rakudo-test > "$root/asan-suites.log" 2>&1; exit_status=$?
      touch "$work_dir/asan-guard-stop"; wait "$guard_pid"
      mkdir -p "$root/asan-suites"
      command cp -f "$work_dir/asan/log/"*.out "$work_dir/asan/log/"*.list "$work_dir/asan/log/stages.log" "$root/asan-suites/" 2>> "$root/asan-suites.log"
      command cp -rf "$work_dir/asan/log/asan" "$root/asan-suites/reports" 2>> "$root/asan-suites.log"
      rm -rf "${work_dir:?}/asan/nqp" "${work_dir:?}/asan/rakudo" ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
done
