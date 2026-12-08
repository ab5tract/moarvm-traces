#!/bin/sh
# evidence.sh WORK_DIR STAGE...: the evidence of the fix of Task 2 of "the
# other known bugs" (kb-repossession.md), one stage at a time. Prefixes
# under <MoarVM>/.superpowers/pb/:
#   kb1-c4 kb1-c3 kb1-zz   before the fix (-Dzig-reprs=false, =VMArray, default)
#   kba-c4 kba-zz          before the fix, -Dasan
#   kb2-c4 kb2-c3 kb2-zz   the fix
#   kb2-a4 kb2-az          the fix, -Dasan (-Dzig-reprs=false, default)
#   kbt-f4 kbt-fz          scratch: the fix with fix-instrumentation.py
#                          (-Dzig-reprs=false, default); built by the stage
#                          scratch, removed by hand at the end
# WORK_DIR is an absolute directory outside every git repository (the
# copies of the nqp and Rakudo checkouts go there). The stages' own outputs
# go to <MoarVM>/.superpowers/pb/kb2/, and what the record cites is copied
# from there into traces by hand.
# Stages:
#   rows-before   ob-repro/KB2-repossession/run.sh on kb1-* and on kba-*,
#                 into its out-fix-before/ and out-fix-before-asan/
#   rows-after    the same on kb2-c4 kb2-c3 kb2-zz and on kb2-a4 kb2-az,
#                 into out-fix-after/ and out-fix-after-asan/
#   scratch       fix-instrumentation.py apply; build kbt-f4 and kbt-fz;
#                 fix-instrumentation.py remove
#   hook          run.sh with KB2_GC_HOOK=1 and the note on kbt-f4 kbt-fz
#                 (out-fix-hook/), then window-gc-repeated.sh, 20 runs each
#   census        run-census.sh with kbt-fz's library (WORK_DIR/census),
#                 then census-programs.sh, then start-cost.py with the
#                 census's Rakudo, kb1-zz against kb2-zz, 60 runs
#   diff-c4-zz    tools/bench/repr/diff.sh --programs=all, kb2-c4 and kb2-zz
#   diff-base-c4  the same, kb1-c4 and kb2-c4
#   diff-base-zz  the same, kb1-zz and kb2-zz
#   unit          pb-evidence-raw/task7/unit.sh (zig build test in the three
#                 selections, zig fmt --check)
#   suites        pb-maketest-driver.sh: nqp's suite and Rakudo's make test
#                 under kb2-c4 and kb2-zz; the verdict lists compared with
#                 the base's (pb-base-raw/suites, pb0-zz)
#   ob44          ob-repro/OB44-mixin-stub-layout: run.sh, run-rakudo.sh and
#                 run-repossess.sh on kb2-c4 kb2-c3 kb2-zz
#   asan-suites   kb-asan-raw/run-suites.sh kb2-az WORK_DIR/asan: nqp and
#                 Rakudo built and tested against kb2-az, 4 test jobs,
#                 KBA_TEST_MEMORY from the environment (the caller says what
#                 is free), kb-asan-raw/memory-guard.sh beside it
# Each stage's start, end and exit status go to kb2/evidence.log.
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: evidence.sh ABSOLUTE-WORK-DIR STAGE..." >&2; exit 64 ;; esac
shift
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
raw_dir=$bench_dir/kb-repossession-raw
rows_dir=$bench_dir/ob-repro/KB2-repossession
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/kb2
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
    rows-before)
      rm -rf "$rows_dir/out-fix-before" "$rows_dir/out-fix-before-asan"
      sh "$rows_dir/run.sh" "$rows_dir/out-fix-before" kb1-c4 kb1-c3 kb1-zz > "$root/rows-before.log" 2>&1 || exit_status=1
      wait_for_load
      ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run.sh" "$rows_dir/out-fix-before-asan" kba-c4 kba-zz > "$root/rows-before-asan.log" 2>&1 || exit_status=1 ;;
    rows-after)
      rm -rf "$rows_dir/out-fix-after" "$rows_dir/out-fix-after-asan"
      sh "$rows_dir/run.sh" "$rows_dir/out-fix-after" kb2-c4 kb2-c3 kb2-zz > "$root/rows-after.log" 2>&1 || exit_status=1
      wait_for_load
      ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run.sh" "$rows_dir/out-fix-after-asan" kb2-a4 kb2-az > "$root/rows-after-asan.log" 2>&1 || exit_status=1 ;;
    scratch)
      git status --short > "$root/scratch-status-before.txt"
      python3 "$raw_dir/fix-instrumentation.py" apply > "$root/scratch.log" 2>&1 || { log "$stage: apply failed"; exit 1; }
      sh "$bench_dir/pb-base-raw/build.sh" "kbt-f4 -Dzig-reprs=false" "kbt-fz" >> "$root/scratch.log" 2>&1 || exit_status=1
      python3 "$raw_dir/fix-instrumentation.py" remove >> "$root/scratch.log" 2>&1 || { log "$stage: remove failed"; exit 1; }
      git status --short > "$root/scratch-status-after.txt"
      cmp "$root/scratch-status-before.txt" "$root/scratch-status-after.txt" >> "$root/scratch.log" 2>&1 || exit_status=1 ;;
    hook)
      rm -rf "$rows_dir/out-fix-hook"
      KB2_GC_HOOK=1 KB2_EXTRA_ENV=MVM_KB2_WINDOW_NOTE=1 sh "$rows_dir/run.sh" "$rows_dir/out-fix-hook" kbt-f4 kbt-fz > "$root/hook.log" 2>&1 || exit_status=1
      wait_for_load
      rm -f "$rows_dir/out-fix-hook/window-gc-repeated.txt"
      sh "$rows_dir/window-gc-repeated.sh" "$rows_dir/out-fix-hook/window-gc-repeated.txt" 20 kbt-f4 kbt-fz >> "$root/hook.log" 2>&1 || exit_status=1 ;;
    census)
      sh "$raw_dir/run-census.sh" "$prefix_root/kbt-fz/lib" "$work_dir/census" > "$root/census.log" 2>&1
      echo "run-census.sh exit $?" >> "$root/census.log"
      mkdir -p "$root/census"
      command cp -f "$work_dir/census/log/"* "$root/census/" 2>> "$root/census.log"
      wait_for_load
      sh "$raw_dir/census-programs.sh" "$prefix_root/kbt-fz/lib" "$work_dir/census/rakudo" "$root/census-programs" >> "$root/census.log" 2>&1 || exit_status=1
      wait_for_load
      python3 "$raw_dir/start-cost.py" "$work_dir/census/rakudo" 60 kb1-zz="$prefix_root/kb1-zz/lib" kb2-zz="$prefix_root/kb2-zz/lib" > "$root/start-cost.txt" 2>&1 || exit_status=1
      echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)" >> "$root/start-cost.txt"
      # The copies are on a memory-backed file system.
      rm -rf "${work_dir:?}/census/nqp" "${work_dir:?}/census/rakudo" ;;
    diff-c4-zz|diff-base-c4|diff-base-zz)
      case $stage in
        diff-c4-zz)   base_name=kb2-c4; head_name=kb2-zz ;;
        diff-base-c4) base_name=kb1-c4; head_name=kb2-c4 ;;
        diff-base-zz) base_name=kb1-zz; head_name=kb2-zz ;;
      esac
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/$head_name" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
    unit)
      sh "$bench_dir/pb-evidence-raw/task7/unit.sh" "$root/unit" > "$root/unit.log" 2>&1; exit_status=$? ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:kb2-c4 rakudo:kb2-c4 nqp:kb2-zz rakudo:kb2-zz > "$root/suites.log" 2>&1; exit_status=$?
      {
        for name in kb2-c4 kb2-zz; do
          for project in nqp rakudo; do
            cmp "$root/suites/$project-$name.list" "$bench_dir/pb-base-raw/suites/$project-pb0-zz.list"; list_status=$?
            echo "$project verdict list of $name against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
          done
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    ob44)
      repro_dir=$bench_dir/ob-repro/OB44-mixin-stub-layout
      mkdir -p "$root/ob44"
      sh "$repro_dir/run.sh" "$root/ob44/out" kb2-c4 kb2-c3 kb2-zz > "$root/ob44/run.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-rakudo.sh" "$root/ob44/out" kb2-c4 kb2-c3 kb2-zz > "$root/ob44/run-rakudo.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-repossess.sh" "$root/ob44/out-repossess" kb2-c4 kb2-c3 kb2-zz > "$root/ob44/run-repossess.txt" 2>&1 || exit_status=1 ;;
    asan-suites)
      test_memory=${KBA_TEST_MEMORY:?set KBA_TEST_MEMORY to what is free, with headroom}
      limit_bytes=$(numfmt --from=iec "$test_memory")
      rm -f "$work_dir/asan-guard-stop"
      sh "$bench_dir/kb-asan-raw/memory-guard.sh" "$work_dir/asan" "$limit_bytes" "$root/asan-memory-guard.log" "$work_dir/asan-guard-stop" &
      guard_pid=$!
      KBA_BUILD_MEMORY=$test_memory KBA_TEST_MEMORY=$test_memory TEST_JOBS=4 sh "$bench_dir/kb-asan-raw/run-suites.sh" kb2-az "$work_dir/asan" \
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
