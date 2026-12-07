#!/bin/sh
# master.sh WORK_DIR: the evidence of Task 7 of the ported-bugs interlude
# (the spec's "Amendment after the hand-back (2026-12-07)": the texts of the
# refused composes), one stage at a time. It is pb-evidence-raw/master.sh
# (Task 5) cut down to what Task 7 was asked for and pointed at Task 7's
# prefixes under <MoarVM>/.superpowers/pb/:
#   pb2-c4 pb2-c3 pb2-zz   Task 7's tip (-Dzig-reprs=false, =VMArray, default)
#   pb1-c4 pb1-c3 pb1-zz   the campaign's tip (kept; read and run, never built)
# WORK_DIR is an absolute directory outside every git repository (the copies
# of the nqp and Rakudo checkouts of the stage builds-under go there).
# Everything else goes to <MoarVM>/.superpowers/pb/task7/.
# Stages, in this order unless STAGES (environment) names others:
#   build         pb-base-raw/build.sh: the three pb2 prefixes, one at a time
#   exports       export lists, checksums and sizes of the three libraries;
#                 the lists compared between the builds and with pb1-zz's
#                 kept list; a boot probe through each library
#   diff-c4       diff.sh --programs=all, base pb2-c4, head pb2-zz
#   diff-c3       diff.sh --programs=all, base pb2-c3, head pb2-zz
#   compare       for the head of each of the two comparisons:
#                 pb-expected/compare-tips.py, the campaign's tip (the kept
#                 outputs of Task 5's first comparison, task5/diff-c4)
#                 against Task 7's, held to D2.tsv and G2.tsv; then the
#                 branch's start against Task 7's tip with Task 5's checkers:
#                 pb-vmarray-raw/compare.py with the lists A to H, and the
#                 two new-cases checkers with D2.tsv and G2.tsv on top; and
#                 the census files of the two tips compared with cmp
#   repro         ob-repro/PB-run.sh on the campaign's three tip builds and
#                 on Task 7's three, in one pass
#   suites        pb-maketest-driver.sh: nqp's suite and Rakudo's make test
#                 under pb2-zz; the verdict lists compared with the base's
#   builds-under  pb-survey-raw/run-survey.sh: the nqp build and the Rakudo
#                 build in copies under WORK_DIR, with pb2-zz's library
#   refusals      grep of every output of the stages suites and builds-under
#                 for the old and the new texts of the refusals
# (The unit tests are run by unit.sh, three times: with the tests alone,
# after the C commits and at the tip.)
# Note after the run (2026-12-07): the stage compare exited 1, and only by
# its last part. The census of p6int-diff.nqp cannot be byte-equal between
# the two tips, because Task 7 added two cases to the program; that the
# difference is the program's and not the library's is shown by
# census-check.sh, and what it consists of by census-difference.py. The
# script is left as it ran.
# Each stage's start, end and exit status go to task7/master.log. A stage
# that exits non-zero does not stop the run, except build; task7/done lists
# the stages that failed (or "all 0").
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: master.sh ABSOLUTE-WORK-DIR" >&2; exit 64 ;; esac
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/task7
start_diff_dir=$prefix_root/base/diff-c4
campaign_tip_diff_dir=$prefix_root/task5/diff-c4
stages=${STAGES:-build exports diff-c4 diff-c3 compare repro suites builds-under refusals}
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
    build)
      sh "$bench_dir/pb-base-raw/build.sh" "pb2-c4 -Dzig-reprs=false" "pb2-c3 -Dzig-reprs=VMArray" "pb2-zz" > "$root/builds.driver.out" 2>&1; exit_status=$?
      mkdir -p "$root/builds"
      grep -P '\tpb2-' "$prefix_root/builds/builds.tsv" > "$root/builds/builds.tsv"
      for name in pb2-c4 pb2-c3 pb2-zz; do command cp -f "$prefix_root/builds/$name.out" "$root/builds/$name.out"; done
      if [ $exit_status != 0 ]; then log "build end exit $exit_status; stopping"; echo "failed: build" > "$root/done"; exit 1; fi ;;
    exports)
      mkdir -p "$root/exports"; exit_status=0
      : > "$root/exports/prefixes.tsv"; : > "$root/exports/exports-cmp.txt"; : > "$root/exports/boot.txt"
      for name in pb1-zz pb2-c4 pb2-c3 pb2-zz; do
        library=$prefix_root/$name/lib/libmoar.so
        nm -D --defined-only "$library" | awk '{print $3}' | sort > "$root/exports/exports-$name.txt"
        printf '%s\t%s\t%s\t%s\t.text %s\t%s symbols\n' "$name" "$("$prefix_root/$name/bin/moar" --version 2>&1 | head -1)" "$(sha256sum "$library" | cut -d' ' -f1)" \
          "$(stat -c %s "$library")" "$(size -A "$library" | awk '$1 == ".text" { print $2 }')" "$(wc -l < "$root/exports/exports-$name.txt")" >> "$root/exports/prefixes.tsv"
      done
      for name in pb2-c4 pb2-c3 pb2-zz; do
        printf '%s\t' "$name" >> "$root/exports/boot.txt"
        LD_LIBRARY_PATH="$prefix_root/$name/lib" /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42 ~ " " ~ nqp::backendconfig()<prefix>)' >> "$root/exports/boot.txt" 2>&1 || exit_status=1
      done
      while read -r first_list second_list; do
        cmp "$first_list" "$second_list" >> "$root/exports/exports-cmp.txt" 2>&1
        pair_status=$?
        echo "$(basename "$first_list") against $second_list: cmp exit $pair_status" >> "$root/exports/exports-cmp.txt"
        [ $pair_status = 0 ] || exit_status=1
      done <<LIST
$root/exports/exports-pb2-zz.txt $root/exports/exports-pb2-c4.txt
$root/exports/exports-pb2-zz.txt $root/exports/exports-pb2-c3.txt
$root/exports/exports-pb2-zz.txt $root/exports/exports-pb1-zz.txt
$root/exports/exports-pb1-zz.txt $prefix_root/task5/exports/exports-pb1-zz.txt
LIST
      ;;
    diff-c4|diff-c3)
      base_name=pb2-${stage#diff-}
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/pb2-zz" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
    compare)
      exit_status=0
      on_top="--on-top=$bench_dir/pb-expected/D2.tsv --on-top=$bench_dir/pb-expected/G2.tsv"
      for diff_name in diff-c4 diff-c3; do
        python3 "$bench_dir/pb-expected/compare-tips.py" "$campaign_tip_diff_dir" "$root/$diff_name" \
            "$bench_dir/pb-expected/D2.tsv" "$bench_dir/pb-expected/G2.tsv" > "$root/compare-tips-$diff_name.txt" 2>&1
        check_status=$?; echo "exit $check_status" >> "$root/compare-tips-$diff_name.txt"; [ $check_status = 0 ] || exit_status=1
        python3 "$bench_dir/pb-vmarray-raw/compare.py" "$bench_dir/pb-expected/base-lines" "$start_diff_dir" "$root/$diff_name" \
            "$bench_dir/pb-expected/A.tsv" "$bench_dir/pb-expected/B.tsv" "$bench_dir/pb-expected/C.tsv" "$bench_dir/pb-expected/D.tsv" \
            "$bench_dir/pb-expected/E.tsv" "$bench_dir/pb-expected/F.tsv" "$bench_dir/pb-expected/G.tsv" "$bench_dir/pb-expected/H.tsv" > "$root/compare-start-$diff_name.txt" 2>&1
        check_status=$?; echo "exit $check_status" >> "$root/compare-start-$diff_name.txt"; [ $check_status = 0 ] || exit_status=1
        # shellcheck disable=SC2086
        python3 "$bench_dir/pb-vmarray-raw/new-cases-check.py" $on_top "$root/$diff_name" "$start_diff_dir" > "$root/new-cases-array-$diff_name.txt" 2>&1
        check_status=$?; echo "exit $check_status" >> "$root/new-cases-array-$diff_name.txt"; [ $check_status = 0 ] || exit_status=1
        # shellcheck disable=SC2086
        python3 "$bench_dir/pb-layout-raw/new-cases-check.py" $on_top "$root/$diff_name/head-p6int-spesh-1.out" "$root/$diff_name/head-p6num-spesh-1.out" \
            "$root/$diff_name/head-p6-serial-spesh-1.out" "$root/$diff_name/head-p6-serial-read-spesh.out" "$root/$diff_name/head-p6int-spesh-1.census" > "$root/new-cases-p6-$diff_name.txt" 2>&1
        check_status=$?; echo "exit $check_status" >> "$root/new-cases-p6-$diff_name.txt"; [ $check_status = 0 ] || exit_status=1
        # The specialiser's census: Task 7 adds no routine to it.
        for census_file in "$campaign_tip_diff_dir"/head-*.census; do
          cmp "$census_file" "$root/$diff_name/$(basename "$census_file")"; census_status=$?
          echo "$(basename "$census_file"), the campaign's tip against $diff_name: cmp exit $census_status"; [ $census_status = 0 ] || exit_status=1
        done > "$root/census-cmp-$diff_name.txt" 2>&1
      done ;;
    repro)
      (cd "$bench_dir/ob-repro" && sh PB-run.sh pb-out-task7 pb1-c4 pb1-c3 pb1-zz pb2-c4 pb2-c3 pb2-zz) > "$root/repro.txt" 2>&1; exit_status=$? ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:pb2-zz rakudo:pb2-zz > "$root/suites.log" 2>&1; exit_status=$?
      {
        for project in nqp rakudo; do
          cmp "$root/suites/$project-pb2-zz.list" "$bench_dir/pb-base-raw/suites/$project-pb0-zz.list"; list_status=$?
          echo "$project verdict list of pb2-zz against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    builds-under)
      sh "$bench_dir/pb-survey-raw/run-survey.sh" "$prefix_root/pb2-zz/lib" "$work_dir/pb2-zz" nqp-build rakudo-build > "$root/builds-under-pb2-zz.log" 2>&1; exit_status=$?
      mkdir -p "$root/builds-under-pb2-zz"
      for log_name in stages.log nqp-build.configure.out nqp-build.out rakudo-build.configure.out rakudo-build.out; do
        command cp -f "$work_dir/pb2-zz/log/$log_name" "$root/builds-under-pb2-zz/$log_name" || exit_status=1
      done ;;
    refusals)
      # No refusal anywhere in the builds or the suites, under its old text
      # or its new one. Exit 0 when no file has any of the texts.
      exit_status=0
      {
        echo "files searched:"
        ls -l "$root"/builds-under-pb2-zz/*.out "$root"/suites/*.out 2>/dev/null | awk '{ print "  " $5 " bytes  " $NF }'
        for refusal_text in 'already composed with another width' 'already in use and cannot be composed with another width' \
            'already has instances and cannot be composed' 'already in use and cannot be composed with another element kind' \
            'already composed with another element kind' 'already in use and cannot be composed' 'Unsupported int size' 'Unsupported num size'; do
          matching_files=$(grep -l -e "$refusal_text" "$root"/builds-under-pb2-zz/*.out "$root"/suites/*.out 2>/dev/null)
          echo "\"$refusal_text\": $(echo "$matching_files" | grep -c .) files"
          if [ -n "$matching_files" ]; then exit_status=1; grep -n -e "$refusal_text" $matching_files | cut -c1-400; fi
        done
      } > "$root/refusals.txt" 2>&1 ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
  [ $exit_status = 0 ] || failed_stages="$failed_stages $stage"
done
if [ -z "$failed_stages" ]; then log "all stages exited 0"; echo "all 0" > "$root/done"; else log "stages that exited non-zero:$failed_stages"; echo "failed:$failed_stages" > "$root/done"; fi
