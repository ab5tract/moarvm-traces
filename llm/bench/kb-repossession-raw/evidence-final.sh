#!/bin/sh
# evidence-final.sh WORK_DIR STAGE...: evidence.sh for the code after the
# review's fix wave (kb-repossession.md section 12), made from it by
# renaming: the prefixes are kb3-c4 kb3-c3 kb3-zz (the fix and the wave),
# kb3-a4 kb3-az (-Dasan), scratch kbt-g4 kbt-gz; the stages' outputs go to
# <MoarVM>/.superpowers/pb/kb3/; the rows go to ob-repro/KB2-repossession/
# out-final/, out-final-asan/ and out-final-hook/. The before side stays
# kb1-* and kba-* (evidence.sh's rows-before). One stage is added:
#   build   the five kb3-* prefixes with pb-base-raw/build.sh, from HEAD
# The other stages are evidence.sh's: rows-after scratch hook census
# diff-c4-zz diff-base-c4 diff-base-zz unit suites ob44 asan-suites.
# A failed build stops the run; a failed stage is logged and the run goes on.
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: evidence.sh ABSOLUTE-WORK-DIR STAGE..." >&2; exit 64 ;; esac
shift
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
raw_dir=$bench_dir/kb-repossession-raw
rows_dir=$bench_dir/ob-repro/KB2-repossession
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/kb3
asan_runner=$prefix_root/kba-zz/bin/nqp-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
mkdir -p "$root" "$work_dir"
cd "$moarvm_dir" || exit 1
log() { echo "$(date '+%F %T') $*" | tee -a "$root/evidence.log"; }
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
for stage in "$@"; do
  wait_for_load
  log "$stage start; load $(cut -d' ' -f1-3 /proc/loadavg); MemAvailable $(awk '/^MemAvailable:/ {print int($2 / 1024)}' /proc/meminfo) MB; HEAD $(git rev-parse --short HEAD)"
  exit_status=0
  case $stage in
    build)
      sh "$bench_dir/pb-base-raw/build.sh" "kb3-c4 -Dzig-reprs=false" "kb3-c3 -Dzig-reprs=VMArray" "kb3-zz" \
          "kb3-a4 -Dasan=true -Dzig-reprs=false" "kb3-az -Dasan=true" > "$root/build.log" 2>&1 || { log "$stage: a build failed"; exit 1; } ;;
    rows-before)
      log "rows-before is evidence.sh's stage (kb1-*, kba-*); not rerun here"; exit_status=64 ;;
    rows-before-unused)
      rm -rf "$rows_dir/out-fix-before" "$rows_dir/out-fix-before-asan"
      sh "$rows_dir/run.sh" "$rows_dir/out-fix-before" kb1-c4 kb1-c3 kb1-zz > "$root/rows-before.log" 2>&1 || exit_status=1
      wait_for_load
      ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run.sh" "$rows_dir/out-fix-before-asan" kba-c4 kba-zz > "$root/rows-before-asan.log" 2>&1 || exit_status=1 ;;
    rows-after)
      rm -rf "$rows_dir/out-final" "$rows_dir/out-final-asan"
      sh "$rows_dir/run.sh" "$rows_dir/out-final" kb3-c4 kb3-c3 kb3-zz > "$root/rows-after.log" 2>&1 || exit_status=1
      wait_for_load
      ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run.sh" "$rows_dir/out-final-asan" kb3-a4 kb3-az > "$root/rows-after-asan.log" 2>&1 || exit_status=1 ;;
    scratch)
      git status --short > "$root/scratch-status-before.txt"
      python3 "$raw_dir/final-instrumentation.py" apply > "$root/scratch.log" 2>&1 || { log "$stage: apply failed"; exit 1; }
      sh "$bench_dir/pb-base-raw/build.sh" "kbt-g4 -Dzig-reprs=false" "kbt-gz" >> "$root/scratch.log" 2>&1 || exit_status=1
      python3 "$raw_dir/final-instrumentation.py" remove >> "$root/scratch.log" 2>&1 || { log "$stage: remove failed"; exit 1; }
      git status --short > "$root/scratch-status-after.txt"
      cmp "$root/scratch-status-before.txt" "$root/scratch-status-after.txt" >> "$root/scratch.log" 2>&1 || exit_status=1 ;;
    hook)
      rm -rf "$rows_dir/out-final-hook"
      KB2_GC_HOOK=1 KB2_EXTRA_ENV=MVM_KB2_WINDOW_NOTE=1 sh "$rows_dir/run.sh" "$rows_dir/out-final-hook" kbt-g4 kbt-gz > "$root/hook.log" 2>&1 || exit_status=1
      wait_for_load
      rm -f "$rows_dir/out-final-hook/window-gc-repeated.txt"
      sh "$rows_dir/window-gc-repeated.sh" "$rows_dir/out-final-hook/window-gc-repeated.txt" 20 kbt-g4 kbt-gz >> "$root/hook.log" 2>&1 || exit_status=1 ;;
    census)
      sh "$raw_dir/run-census.sh" "$prefix_root/kbt-gz/lib" "$work_dir/census" > "$root/census.log" 2>&1
      echo "run-census.sh exit $?" >> "$root/census.log"
      mkdir -p "$root/census"
      command cp -f "$work_dir/census/log/"* "$root/census/" 2>> "$root/census.log"
      wait_for_load
      sh "$raw_dir/census-programs.sh" "$prefix_root/kbt-gz/lib" "$work_dir/census/rakudo" "$root/census-programs" >> "$root/census.log" 2>&1 || exit_status=1
      wait_for_load
      python3 "$raw_dir/start-cost.py" "$work_dir/census/rakudo" 60 kb1-zz="$prefix_root/kb1-zz/lib" kb3-zz="$prefix_root/kb3-zz/lib" > "$root/start-cost.txt" 2>&1 || exit_status=1
      echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)" >> "$root/start-cost.txt"
      # The copies are on a memory-backed file system.
      rm -rf "${work_dir:?}/census/nqp" "${work_dir:?}/census/rakudo" ;;
    diff-c4-zz|diff-base-c4|diff-base-zz)
      case $stage in
        diff-c4-zz)   base_name=kb3-c4; head_name=kb3-zz ;;
        diff-base-c4) base_name=kb1-c4; head_name=kb3-c4 ;;
        diff-base-zz) base_name=kb1-zz; head_name=kb3-zz ;;
      esac
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/$head_name" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
    unit)
      sh "$bench_dir/pb-evidence-raw/task7/unit.sh" "$root/unit" > "$root/unit.log" 2>&1; exit_status=$? ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:kb3-c4 rakudo:kb3-c4 nqp:kb3-zz rakudo:kb3-zz > "$root/suites.log" 2>&1; exit_status=$?
      {
        for name in kb3-c4 kb3-zz; do
          for project in nqp rakudo; do
            cmp "$root/suites/$project-$name.list" "$bench_dir/pb-base-raw/suites/$project-pb0-zz.list"; list_status=$?
            echo "$project verdict list of $name against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
          done
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    ob44)
      repro_dir=$bench_dir/ob-repro/OB44-mixin-stub-layout
      mkdir -p "$root/ob44"
      sh "$repro_dir/run.sh" "$root/ob44/out" kb3-c4 kb3-c3 kb3-zz > "$root/ob44/run.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-rakudo.sh" "$root/ob44/out" kb3-c4 kb3-c3 kb3-zz > "$root/ob44/run-rakudo.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-repossess.sh" "$root/ob44/out-repossess" kb3-c4 kb3-c3 kb3-zz > "$root/ob44/run-repossess.txt" 2>&1 || exit_status=1 ;;
    asan-suites)
      test_memory=${KBA_TEST_MEMORY:?set KBA_TEST_MEMORY to what is free, with headroom}
      limit_bytes=$(numfmt --from=iec "$test_memory")
      rm -f "$work_dir/asan-guard-stop"
      sh "$bench_dir/kb-asan-raw/memory-guard.sh" "$work_dir/asan" "$limit_bytes" "$root/asan-memory-guard.log" "$work_dir/asan-guard-stop" &
      guard_pid=$!
      KBA_BUILD_MEMORY=$test_memory KBA_TEST_MEMORY=$test_memory TEST_JOBS=4 sh "$bench_dir/kb-asan-raw/run-suites.sh" kb3-az "$work_dir/asan" \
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
