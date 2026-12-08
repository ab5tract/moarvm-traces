#!/bin/sh
# evidence-tip.sh WORK_DIR STAGE...: the evidence at the tip after Task 3 and
# the wave (kb-p6opaque.md 10.10), made from evidence-part2.sh: the prefixes
# are kb5-c4 kb5-c3 kb5-zz, kb5-a4 kb5-az (-Dasan), kb5-d4 (-Doptimize=debug);
# outputs go to <MoarVM>/.superpowers/pb/kb5/; the before side is kb4-*
# (Task 2's second part). Stages:
#   build          the six prefixes, from the working tree at HEAD
#   unit           zig build test in three selections, zig fmt (reads the tree)
#   rows           KB2 run.sh and run-part2.sh, KB3 run.sh and run-raku.sh, on
#                  the ordinary, -Dasan and Debug builds, each compared with
#                  the implementer's kept outputs (rows/compare-*.txt)
#   ob44           Task 1's reproductions
#   start          Rakudo's start, 60 runs a library, kb3-zz kb4-zz kb5-zz
#   cost           instruction counts: the rebless loop with 1, 8 and 64
#                  attributes, 200,000 mixins in Raku, a start; kb4-c4, kb5-c4
#   diff-c4-zz diff-base-c4 diff-base-zz   diff.sh --programs=all
#   suites         nqp's suite and Rakudo's make test on kb5-c4, kb5-zz and
#                  the Debug kb5-d4; the new refusals' texts counted in the logs
#   asan-suites    nqp and Rakudo built and tested on kb5-az (KBA_TEST_MEMORY)
# A failed build stops the run; a failed stage is logged and the run goes on.
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: evidence.sh ABSOLUTE-WORK-DIR STAGE..." >&2; exit 64 ;; esac
shift
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
raw_dir=$bench_dir/kb-repossession-raw
rows_dir=$bench_dir/ob-repro/KB2-repossession
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/kb5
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
    build)
      sh "$bench_dir/pb-base-raw/build.sh" "kb5-c4 -Dzig-reprs=false" "kb5-c3 -Dzig-reprs=VMArray" "kb5-zz" \
          "kb5-a4 -Dasan=true -Dzig-reprs=false" "kb5-az -Dasan=true" "kb5-d4 -Doptimize=debug -Dzig-reprs=false" > "$root/build.log" 2>&1 || { log "$stage: a build failed"; exit 1; } ;;
    rows)
      out=$root/rows; rm -rf "$out"; mkdir -p "$out"
      kb3_dir=$bench_dir/ob-repro/KB3-p6opaque
      p9_ref=$bench_dir/kb-p6opaque-raw/fix/p9/final
      wave_ref=$bench_dir/kb-repossession-part2-raw/wave/final
      sh "$rows_dir/run.sh" "$out/kb2-rows" kb5-c4 kb5-c3 kb5-zz > "$out/kb2-rows.log" 2>&1 || exit_status=1
      sh "$rows_dir/run-part2.sh" "$out/kb2-part2" kb5-c4 kb5-c3 kb5-zz > "$out/kb2-part2.log" 2>&1 || exit_status=1
      ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run.sh" "$out/kb2-rows-asan" kb5-a4 kb5-az > "$out/kb2-rows-asan.log" 2>&1 || exit_status=1
      ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_runner sh "$rows_dir/run-part2.sh" "$out/kb2-part2-asan" kb5-a4 kb5-az > "$out/kb2-part2-asan.log" 2>&1 || exit_status=1
      sh "$rows_dir/run.sh" "$out/kb2-debug-rows" kb5-d4 > "$out/kb2-debug-rows.log" 2>&1 || exit_status=1
      sh "$rows_dir/run-part2.sh" "$out/kb2-debug-part2" kb5-d4 > "$out/kb2-debug-part2.log" 2>&1 || exit_status=1
      wait_for_load
      sh "$kb3_dir/run.sh" "$out/kb3" kb5-c4 kb5-zz > "$out/kb3.log" 2>&1 || exit_status=1
      sh "$kb3_dir/run.sh" "$out/kb3-debug" kb5-d4 > "$out/kb3-debug.log" 2>&1 || exit_status=1
      ASAN_OPTIONS=$asan_options KB3_LEAK_ASAN_OPTIONS=$leak_options KB3_NQP_BIN=$asan_runner sh "$kb3_dir/run.sh" "$out/kb3-asan" kb5-a4 kb5-az > "$out/kb3-asan.log" 2>&1 || exit_status=1
      sh "$kb3_dir/run-raku.sh" "$out/kb3-raku" kb5-c4 kb5-zz > "$out/kb3-raku.log" 2>&1 || exit_status=1
      for pair in kb2-rows:$p9_ref/kb2-rows kb2-rows-asan:$p9_ref/kb2-rows-asan kb2-debug-rows:$p9_ref/kb2-debug-rows \
                  kb2-part2:$wave_ref/kb2-part2 kb2-part2-asan:$wave_ref/kb2-part2-asan kb2-debug-part2:$wave_ref/kb2-debug-part2 \
                  kb3:$p9_ref/kb3 kb3-asan:$p9_ref/kb3-asan kb3-raku:$bench_dir/kb-p6opaque-raw/fix/repro-raku-after; do
        name=${pair%%:*}; reference=${pair#*:}
        python3 "$bench_dir/kb-p6opaque-raw/fix/compare-rows.py" "$reference/summary.tsv" "$out/$name/summary.tsv" > "$out/compare-$name.txt" 2>&1 || exit_status=1
      done ;;
    start)
      python3 "$raw_dir/start-cost.py" /home/longwalker/code/raku/x.core/zmoarz/rakudo 60 kb3-zz="$prefix_root/kb3-zz/lib" kb4-zz="$prefix_root/kb4-zz/lib" kb5-zz="$prefix_root/kb5-zz/lib" > "$root/start-cost.txt" 2>&1 || exit_status=1
      echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)" >> "$root/start-cost.txt" ;;
    cost)
      rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
      nqp_runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
      {
        for name in kb4-c4 kb5-c4; do
          for count in 1 8 64; do
            echo "== rebless-loop, $count attributes, $name"
            env LD_LIBRARY_PATH="$prefix_root/$name/lib" KB3_LOOP_ATTRIBUTES=$count perf stat -x, -e instructions:u -r 5 "$nqp_runner" "$bench_dir/ob-repro/KB3-p6opaque/rebless/rebless-loop.nqp" 2>&1
          done
          echo "== 200,000 mixins in Raku, $name"
          ( cd "$rakudo_dir" && env LD_LIBRARY_PATH="$prefix_root/$name/lib" perf stat -x, -e instructions:u -r 5 ./rakudo-m -e 'my role R { }; my $s = 0; for ^200_000 { my $x = 42 but R; $s++ }; say $s' 2>&1 )
          echo "== rakudo-m -e '', $name"
          ( cd "$rakudo_dir" && env LD_LIBRARY_PATH="$prefix_root/$name/lib" perf stat -x, -e instructions:u -r 10 ./rakudo-m -e '' 2>&1 )
        done
        echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)"
      } > "$root/cost.txt" 2>&1 || exit_status=1 ;;
    diff-c4-zz|diff-base-c4|diff-base-zz)
      case $stage in
        diff-c4-zz)   base_name=kb5-c4; head_name=kb5-zz ;;
        diff-base-c4) base_name=kb4-c4; head_name=kb5-c4 ;;
        diff-base-zz) base_name=kb4-zz; head_name=kb5-zz ;;
      esac
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/$head_name" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
    unit)
      sh "$bench_dir/pb-evidence-raw/task7/unit.sh" "$root/unit" > "$root/unit.log" 2>&1; exit_status=$? ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:kb5-c4 rakudo:kb5-c4 nqp:kb5-zz rakudo:kb5-zz nqp:kb5-d4 rakudo:kb5-d4 > "$root/suites.log" 2>&1; exit_status=$?
      {
        for name in kb5-c4 kb5-zz kb5-d4; do
          for project in nqp rakudo; do
            cmp "$root/suites/$project-$name.list" "$bench_dir/pb-base-raw/suites/$project-pb0-zz.list"; list_status=$?
            echo "$project verdict list of $name against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
          done
        done
        for text in "P6opaque's layout needs an object of" "missing attribute name" "changed while the type was composed" "Incompatible attribute layouts" "out of range"; do
          echo "lines with '$text' in the suites' outputs: $(cat "$root/suites/"*.out | grep -c -- "$text")"
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    ob44)
      repro_dir=$bench_dir/ob-repro/OB44-mixin-stub-layout
      mkdir -p "$root/ob44"
      sh "$repro_dir/run.sh" "$root/ob44/out" kb5-c4 kb5-c3 kb5-zz > "$root/ob44/run.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-rakudo.sh" "$root/ob44/out" kb5-c4 kb5-c3 kb5-zz > "$root/ob44/run-rakudo.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-repossess.sh" "$root/ob44/out-repossess" kb5-c4 kb5-c3 kb5-zz > "$root/ob44/run-repossess.txt" 2>&1 || exit_status=1 ;;
    asan-suites)
      test_memory=${KBA_TEST_MEMORY:?set KBA_TEST_MEMORY to what is free, with headroom}
      limit_bytes=$(numfmt --from=iec "$test_memory")
      rm -f "$work_dir/asan-guard-stop"
      sh "$bench_dir/kb-asan-raw/memory-guard.sh" "$work_dir/asan" "$limit_bytes" "$root/asan-memory-guard.log" "$work_dir/asan-guard-stop" &
      guard_pid=$!
      KBA_BUILD_MEMORY=$test_memory KBA_TEST_MEMORY=$test_memory TEST_JOBS=4 sh "$bench_dir/kb-asan-raw/run-suites.sh" kb5-az "$work_dir/asan" \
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
