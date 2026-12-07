#!/bin/sh
# master.sh WORK_DIR: the evidence of the ported-bugs interlude at the tip
# (plan traces/llm/plans/2026-12-06-ported-bugs-interlude.md, Task 5, Steps 2
# to 7), one stage at a time, on the prefixes under <MoarVM>/.superpowers/pb/
# that pb-base-raw/build.sh made:
#   pb0-c4 pb0-c3 pb0-zz   the branch's start (-Dzig-reprs=false, =VMArray, default)
#   pb1-c4 pb1-c3 pb1-zz   the tip, the same three
#   pb1-sf                 the tip, default with -Doptimize=safe -Dstrip=false
#   pb1-cs pb1-zs          the tip, -Dzig-reprs=false and default, each with
#                          -Dgc-debug=1 -Dnursery-size=524288
# WORK_DIR is an absolute directory outside every git repository (the copies
# of the nqp and Rakudo checkouts of the stage builds-under go there).
# Everything else goes to <MoarVM>/.superpowers/pb/task5/.
# Stages, in this order unless STAGES (environment) names others:
#   exports       export lists, checksums, sizes and .text sizes of the nine
#                 libraries; the lists compared between the builds and with
#                 the start's; a boot probe through each tip library
#   diff-c4       diff.sh --programs=all, base pb1-c4, head pb1-zz
#   diff-c3       diff.sh --programs=all, base pb1-c3, head pb1-zz
#   compare       pb-vmarray-raw/compare.py: the start's lines against the
#                 tip's (the head of each of the two comparisons), held to
#                 the expected-differences lists; the new cases' checkers
#   repro         ob-repro/PB-run.sh on the three start builds and the three
#                 tip builds; the start's rows compared with the kept ones
#   ob44          OB44's two runners on pb1-c4 and pb1-zz; the rows compared
#                 with the start's
#   unit          zig build test with the default, -Dzig-reprs=VMArray and
#                 -Dzig-reprs=false; zig build unit-test -Doptimize=safe
#                 -Dstrip=false; zig fmt --check
#   suites        pb-maketest-driver.sh: nqp's suite under pb1-c4, pb1-zz and
#                 pb1-sf, Rakudo's make test under pb1-c4 and pb1-zz; the
#                 verdict lists compared with the base's
#   builds-under  pb-survey-raw/run-survey.sh: the nqp build and the Rakudo
#                 build in copies under WORK_DIR, with pb1-zz's library; the
#                 full logs are kept
#   refusals      grep of every output of the stages suites and builds-under
#                 (and of the spectest logs, when they exist) for the texts
#                 of the refusals
#   cleanup       tools/bench/gc/cleanup.sh --runs=20 on pb1-c4 and pb1-zz,
#                 --stress --runs=100 on pb1-cs and pb1-zs; coredumpctl's
#                 list for the stage's time
#   instructions  pb-bench-instructions.sh, 3 runs per kind and setting,
#                 pb0-zz and pb1-zz
# (The spectest is run by pb-spectest-driver.sh by hand, after roast was
# fetched: which sides run depends on whether roast moved.)
# Each stage's start, end and exit status go to task5/master.log. A stage
# that exits non-zero does not stop the run; task5/done lists the stages
# that failed (or "all 0").
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: master.sh ABSOLUTE-WORK-DIR" >&2; exit 64 ;; esac
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/task5
start_diff_dir=$prefix_root/base/diff-c4
stages=${STAGES:-exports diff-c4 diff-c3 compare repro ob44 unit suites builds-under refusals cleanup instructions}
mkdir -p "$root" "$work_dir"
cd "$moarvm_dir" || exit 1
log() { echo "$(date '+%F %T') $*" | tee -a "$root/master.log"; }
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
{ git rev-parse HEAD; git status --short; git -C traces rev-parse HEAD; pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg; } > "$root/start-$(date +%H%M%S).txt" 2>&1
failed_stages=
for stage in $stages; do
  wait_for_load
  log "$stage start; raku: $(pgrep -x raku | wc -l) moar: $(pgrep -x moar | wc -l); load $(cut -d' ' -f1-3 /proc/loadavg)"
  case $stage in
    exports)
      mkdir -p "$root/exports"; exit_status=0
      : > "$root/exports/prefixes.tsv"; : > "$root/exports/exports-cmp.txt"; : > "$root/exports/boot.txt"
      for name in pb0-c4 pb0-c3 pb0-zz pb1-c4 pb1-c3 pb1-zz pb1-sf pb1-cs pb1-zs; do
        library=$prefix_root/$name/lib/libmoar.so
        nm -D --defined-only "$library" | awk '{print $3}' | sort > "$root/exports/exports-$name.txt"
        printf '%s\t%s\t%s\t%s\t.text %s\t%s symbols\n' "$name" "$("$prefix_root/$name/bin/moar" --version 2>&1 | head -1)" "$(sha256sum "$library" | cut -d' ' -f1)" \
          "$(stat -c %s "$library")" "$(size -A "$library" | awk '$1 == ".text" { print $2 }')" "$(wc -l < "$root/exports/exports-$name.txt")" >> "$root/exports/prefixes.tsv"
      done
      for name in pb1-c4 pb1-c3 pb1-zz pb1-sf pb1-cs pb1-zs; do
        printf '%s\t' "$name" >> "$root/exports/boot.txt"
        LD_LIBRARY_PATH="$prefix_root/$name/lib" /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42 ~ " " ~ nqp::backendconfig()<prefix>)' >> "$root/exports/boot.txt" 2>&1 || exit_status=1
      done
      while read -r first_list second_list; do
        cmp "$first_list" "$second_list" >> "$root/exports/exports-cmp.txt" 2>&1
        pair_status=$?
        echo "$(basename "$first_list") against $second_list: cmp exit $pair_status" >> "$root/exports/exports-cmp.txt"
        [ $pair_status = 0 ] || exit_status=1
      done <<LIST
$root/exports/exports-pb1-zz.txt $root/exports/exports-pb1-c4.txt
$root/exports/exports-pb1-zz.txt $root/exports/exports-pb1-c3.txt
$root/exports/exports-pb1-zz.txt $root/exports/exports-pb1-sf.txt
$root/exports/exports-pb1-zz.txt $root/exports/exports-pb0-zz.txt
$root/exports/exports-pb1-c4.txt $root/exports/exports-pb0-c4.txt
$root/exports/exports-pb1-c3.txt $root/exports/exports-pb0-c3.txt
$root/exports/exports-pb0-zz.txt $bench_dir/pb-base-raw/exports/exports-pb0-zz.txt
$root/exports/exports-pb1-zs.txt $root/exports/exports-pb1-cs.txt
LIST
      # The stress builds export what -Dgc-debug=1 adds; say what.
      { echo "in pb1-zs and not in pb1-zz:"; comm -13 "$root/exports/exports-pb1-zz.txt" "$root/exports/exports-pb1-zs.txt"
        echo "in pb1-zz and not in pb1-zs:"; comm -23 "$root/exports/exports-pb1-zz.txt" "$root/exports/exports-pb1-zs.txt"; } > "$root/exports/gc-debug-exports.txt"
      # The safe build is not stripped: the Zig REPRs' symbols, and none of the C tables.
      { for symbol_pattern in '6model\.reprs\.p6\.int\.' '6model\.reprs\.p6\.num\.' '6model\.reprs\.p6\.str\.' '6model\.reprs\.p6\.shared\.' '6model\.reprs\.vmarray\.' \
            'P6int_this_repr' 'P6num_this_repr' 'P6str_this_repr' 'VMArray_this_repr'; do
          echo "$symbol_pattern: $(nm "$prefix_root/pb1-sf/lib/libmoar.so" | grep -c "$symbol_pattern") symbols in pb1-sf"
        done; } > "$root/exports/zig-symbols-in-safe-head.txt" 2>&1 ;;
    diff-c4|diff-c3)
      base_name=pb1-${stage#diff-}
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/pb1-zz" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
    compare)
      exit_status=0
      for diff_name in diff-c4 diff-c3; do
        python3 "$bench_dir/pb-vmarray-raw/compare.py" "$bench_dir/pb-expected/base-lines" "$start_diff_dir" "$root/$diff_name" \
            "$bench_dir/pb-expected/A.tsv" "$bench_dir/pb-expected/B.tsv" "$bench_dir/pb-expected/C.tsv" "$bench_dir/pb-expected/D.tsv" \
            "$bench_dir/pb-expected/E.tsv" "$bench_dir/pb-expected/F.tsv" "$bench_dir/pb-expected/G.tsv" "$bench_dir/pb-expected/H.tsv" > "$root/compare-$diff_name.txt" 2>&1
        check_status=$?; echo "exit $check_status" >> "$root/compare-$diff_name.txt"; [ $check_status = 0 ] || exit_status=1
        python3 "$bench_dir/pb-vmarray-raw/new-cases-check.py" "$root/$diff_name" "$start_diff_dir" > "$root/new-cases-array-$diff_name.txt" 2>&1
        check_status=$?; echo "exit $check_status" >> "$root/new-cases-array-$diff_name.txt"; [ $check_status = 0 ] || exit_status=1
        python3 "$bench_dir/pb-layout-raw/new-cases-check.py" "$root/$diff_name/head-p6int-spesh-1.out" "$root/$diff_name/head-p6num-spesh-1.out" \
            "$root/$diff_name/head-p6-serial-spesh-1.out" "$root/$diff_name/head-p6-serial-read-spesh.out" "$root/$diff_name/head-p6int-spesh-1.census" > "$root/new-cases-p6-$diff_name.txt" 2>&1
        check_status=$?; echo "exit $check_status" >> "$root/new-cases-p6-$diff_name.txt"; [ $check_status = 0 ] || exit_status=1
      done ;;
    repro)
      (cd "$bench_dir/ob-repro" && sh PB-run.sh pb-out-task5 pb0-c4 pb0-c3 pb0-zz pb1-c4 pb1-c3 pb1-zz) > "$root/repro.txt" 2>&1; exit_status=$? ;;
    ob44)
      (cd "$bench_dir/ob-repro/OB44-mixin-stub-layout" && sh run.sh out-tip-task5 pb1-c4 pb1-zz) > "$root/ob44.txt" 2>&1; exit_status=$?
      wait_for_load
      (cd "$bench_dir/ob-repro/OB44-mixin-stub-layout" && sh run-rakudo.sh out-tip-task5 pb1-c4 pb1-zz) > "$root/ob44-rakudo.txt" 2>&1 || exit_status=1 ;;
    unit)
      mkdir -p "$root/unit"; : > "$root/unit/unit.tsv"; exit_status=0
      while read -r name step build_options; do
        wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
        rm -f src/gen/config.h src/gen/config.c src/gen/config.o
        start_seconds=$(date +%s)
        # shellcheck disable=SC2086
        systemd-run --user --scope -q -p MemoryMax=10G zig build "$step" --summary all $build_options < /dev/null > "$root/unit/$name.log" 2>&1
        run_status=$?
        [ $run_status = 0 ] || exit_status=1
        echo "exit $run_status" >> "$root/unit/$name.log"
        printf '%s\t%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' "$name" "$step" "${build_options:-(none)}" $run_status $(( $(date +%s) - start_seconds )) "$load_before" \
          "$(grep -m1 'Build Summary' "$root/unit/$name.log")" "$(grep -m1 'run test repr-test' "$root/unit/$name.log" | sed 's/^[^r]*//')" "$(grep -m1 'run test shim-test' "$root/unit/$name.log" | sed 's/^[^r]*//')" >> "$root/unit/unit.tsv"
      done <<LIST
test-default test
test-vmarray test -Dzig-reprs=VMArray
test-none test -Dzig-reprs=false
unit-safe-default unit-test -Doptimize=safe -Dstrip=false
LIST
      rm -f src/gen/config.h src/gen/config.c src/gen/config.o
      zig fmt --check src/zig build.zig build/zig tools/zig > "$root/unit/fmt.txt" 2>&1
      fmt_status=$?; echo "zig fmt --check src/zig build.zig build/zig tools/zig: exit $fmt_status" >> "$root/unit/fmt.txt"
      [ $fmt_status = 0 ] || exit_status=1 ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:pb1-c4 nqp:pb1-zz nqp:pb1-sf rakudo:pb1-c4 rakudo:pb1-zz > "$root/suites.log" 2>&1; exit_status=$?
      {
        for name in pb1-c4 pb1-zz pb1-sf; do
          cmp "$root/suites/nqp-$name.list" "$bench_dir/pb-base-raw/suites/nqp-pb0-zz.list"; list_status=$?
          echo "nqp verdict list of $name against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
        done
        for name in pb1-c4 pb1-zz; do
          cmp "$root/suites/rakudo-$name.list" "$bench_dir/pb-base-raw/suites/rakudo-pb0-zz.list"; list_status=$?
          echo "rakudo verdict list of $name against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    builds-under)
      sh "$bench_dir/pb-survey-raw/run-survey.sh" "$prefix_root/pb1-zz/lib" "$work_dir/pb1-zz" nqp-build rakudo-build > "$root/builds-under-pb1-zz.log" 2>&1; exit_status=$?
      mkdir -p "$root/builds-under-pb1-zz"
      for log_name in stages.log nqp-build.configure.out nqp-build.out rakudo-build.configure.out rakudo-build.out; do
        command cp -f "$work_dir/pb1-zz/log/$log_name" "$root/builds-under-pb1-zz/$log_name" || exit_status=1
      done ;;
    refusals)
      # The stop rule of areas D and G: no refusal anywhere in the builds, the
      # suites or the spectest. Exit 0 when no file has any of the texts.
      exit_status=0
      {
        echo "files searched:"
        ls -l "$root"/builds-under-pb1-zz/*.out "$root"/suites/*.out "$root"/spectest/*.log 2>/dev/null | awk '{ print "  " $5 " bytes  " $NF }'
        for refusal_text in 'already composed with another width' 'already has instances and cannot be composed' \
            'already composed with another element kind' 'Unsupported int size' 'Unsupported num size'; do
          matching_files=$(grep -l -e "$refusal_text" "$root"/builds-under-pb1-zz/*.out "$root"/suites/*.out "$root"/spectest/*.log 2>/dev/null)
          echo "\"$refusal_text\": $(echo "$matching_files" | grep -c .) files"
          if [ -n "$matching_files" ]; then exit_status=1; grep -n -e "$refusal_text" $matching_files | cut -c1-400; fi
        done
      } > "$root/refusals.txt" 2>&1 ;;
    cleanup)
      mkdir -p "$root/cleanup" "$root/cleanup/tmp"; exit_status=0
      stage_start_stamp=$(date '+%F %T')
      for spec in "pb1-c4 20" "pb1-zz 20" "pb1-cs 100 --stress" "pb1-zs 100 --stress"; do
        # shellcheck disable=SC2086
        set -- $spec
        wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
        start_stamp=$(date '+%F %T')
        TMPDIR="$root/cleanup/tmp" sh tools/bench/gc/cleanup.sh --prefix="$prefix_root/$1" --runs="$2" $3 > "$root/cleanup/$1.out" 2> "$root/cleanup/$1.err"
        run_status=$?
        [ $run_status = 0 ] || exit_status=1
        printf '%s\t%s\texit %s\tload %s\tstart %s\tend %s\t%s\n' "$1" "--runs=$2 $3" $run_status "$load_before" "$start_stamp" "$(date '+%F %T')" "$(grep '^passed ' "$root/cleanup/$1.out")" >> "$root/cleanup/runs.tsv"
      done
      coredumpctl list --no-pager --since "$stage_start_stamp" > "$root/cleanup/coredumpctl-list.txt" 2>&1 ;;
    instructions)
      rm -rf "$root/instructions"
      sh "$bench_dir/pb-bench-instructions.sh" "$root/instructions" 3 pb0-zz pb1-zz > "$root/instructions.log" 2>&1; exit_status=$? ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
  [ $exit_status = 0 ] || failed_stages="$failed_stages $stage"
done
if [ -z "$failed_stages" ]; then log "all stages exited 0"; echo "all 0" > "$root/done"; else log "stages that exited non-zero:$failed_stages"; echo "failed:$failed_stages" > "$root/done"; fi
