#!/bin/sh
# master.sh WORK_DIR: the evidence of Task 1 of the "other known bugs"
# campaign (OB44 of cfix-open-bugs.md: a stubbed P6int or P6num type
# answers its own width), one stage at a time. Modelled on
# pb-evidence-raw/task7/master.sh. Prefixes under <MoarVM>/.superpowers/pb/:
#   kb1-c4 kb1-c3 kb1-zz   the fix (-Dzig-reprs=false, =VMArray, default)
#   pb2-c4 pb2-c3 pb2-zz   the branch's start (kept; read and run, never built)
# WORK_DIR is an absolute directory outside every git repository (the copies
# of the nqp and Rakudo checkouts of the stage builds-under go there).
# Everything else goes to <MoarVM>/.superpowers/pb/kb1/.
# Stages, in this order unless STAGES (environment) names others:
#   build         pb-base-raw/build.sh: the three kb1 prefixes, one at a time
#   exports       export lists, checksums and sizes of the six libraries;
#                 each kb1 list compared with its pb2 list and with kb1-zz's;
#                 a boot probe through each kb1 library with the runner's
#                 nqp (its precompiled files were written by another build)
#   repro         ob-repro/OB44-mixin-stub-layout/run.sh and run-rakudo.sh
#                 on the three kb1 prefixes, into its out-fixed/
#   diff-base-c4  diff.sh --programs=all, base pb2-c4, head kb1-c4
#   diff-base-zz  diff.sh --programs=all, base pb2-zz, head kb1-zz
#   diff-c4-zz    diff.sh --programs=all, base kb1-c4, head kb1-zz
#   compare       per comparison: the head's lines against the kept lines of
#                 the tip before this task (task7/diff-c4, the program
#                 without the new cases) with pb-expected/compare-tips.py
#                 and kb-expected/OB44-new-cases.tsv; the new cases of every
#                 run of both sides with kb-expected/hold-new-cases.py; the
#                 census of both sides with kb-expected/census-check.py.
#                 For the two comparisons whose base has no fix: the base's
#                 lines against the head's with compare-tips.py and
#                 kb-expected/OB44-without-the-fix.tsv (through a directory
#                 of links that names the base's files as a head's), the
#                 two censuses with census-check.py between, and cmp of
#                 every other pair of files diff.sh compares
#   suites        pb-maketest-driver.sh: nqp's suite and Rakudo's make test
#                 under kb1-c4 and under kb1-zz; the verdict lists compared
#                 with the base's (pb-base-raw/suites, pb0-zz)
#   builds-under  pb-survey-raw/run-survey.sh: the nqp build and the Rakudo
#                 build in copies under WORK_DIR, with kb1-zz's library and
#                 then with kb1-c4's
#   throws        grep of every output of the stages repro, suites and
#                 builds-under and of every .err of the three comparisons
#                 for the texts the stub-time read can throw
#   instructions  instructions.sh: user-space instruction counts of an nqp
#                 start and a Rakudo start, 5 runs a build and setting
# Each stage's start, end and exit status go to kb1/master.log. A stage that
# exits non-zero does not stop the run, except build; kb1/done lists the
# stages that failed (or "all 0").
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: master.sh ABSOLUTE-WORK-DIR" >&2; exit 64 ;; esac
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
expected_dir=$bench_dir/kb-expected
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/kb1
old_tip_diff_dir=$prefix_root/task7/diff-c4
stages=${STAGES:-build exports repro diff-base-c4 diff-base-zz diff-c4-zz compare suites builds-under throws instructions}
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
      sh "$bench_dir/pb-base-raw/build.sh" "kb1-c4 -Dzig-reprs=false" "kb1-c3 -Dzig-reprs=VMArray" "kb1-zz" > "$root/builds.driver.out" 2>&1; exit_status=$?
      mkdir -p "$root/builds"
      grep -P '\tkb1-' "$prefix_root/builds/builds.tsv" > "$root/builds/builds.tsv"
      for name in kb1-c4 kb1-c3 kb1-zz; do command cp -f "$prefix_root/builds/$name.out" "$root/builds/$name.out"; done
      if [ $exit_status != 0 ]; then log "build end exit $exit_status; stopping"; echo "failed: build" > "$root/done"; exit 1; fi ;;
    exports)
      mkdir -p "$root/exports"; exit_status=0
      : > "$root/exports/prefixes.tsv"; : > "$root/exports/exports-cmp.txt"; : > "$root/exports/boot.txt"
      for name in pb2-c4 pb2-c3 pb2-zz kb1-c4 kb1-c3 kb1-zz; do
        library=$prefix_root/$name/lib/libmoar.so
        nm -D --defined-only "$library" | awk '{print $3}' | sort > "$root/exports/exports-$name.txt"
        printf '%s\t%s\t%s\t%s\t.text %s\t%s symbols\n' "$name" "$("$prefix_root/$name/bin/moar" --version 2>&1 | head -1)" "$(sha256sum "$library" | cut -d' ' -f1)" \
          "$(stat -c %s "$library")" "$(size -A "$library" | awk '$1 == ".text" { print $2 }')" "$(wc -l < "$root/exports/exports-$name.txt")" >> "$root/exports/prefixes.tsv"
      done
      for name in kb1-c4 kb1-c3 kb1-zz; do
        printf '%s\t' "$name" >> "$root/exports/boot.txt"
        LD_LIBRARY_PATH="$prefix_root/$name/lib" /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42 ~ " " ~ nqp::backendconfig()<prefix>)' >> "$root/exports/boot.txt" 2>&1 || exit_status=1
      done
      while read -r first_list second_list; do
        cmp "$first_list" "$second_list" >> "$root/exports/exports-cmp.txt" 2>&1
        pair_status=$?
        echo "$(basename "$first_list") against $(basename "$second_list"): cmp exit $pair_status" >> "$root/exports/exports-cmp.txt"
        [ $pair_status = 0 ] || exit_status=1
      done <<LIST
$root/exports/exports-kb1-c4.txt $root/exports/exports-pb2-c4.txt
$root/exports/exports-kb1-c3.txt $root/exports/exports-pb2-c3.txt
$root/exports/exports-kb1-zz.txt $root/exports/exports-pb2-zz.txt
$root/exports/exports-kb1-zz.txt $root/exports/exports-kb1-c4.txt
$root/exports/exports-kb1-zz.txt $root/exports/exports-kb1-c3.txt
LIST
      ;;
    repro)
      repro_dir=$bench_dir/ob-repro/OB44-mixin-stub-layout; exit_status=0
      sh "$repro_dir/run.sh" "$repro_dir/out-fixed" kb1-c4 kb1-c3 kb1-zz > "$root/repro.txt" 2>&1 || exit_status=1
      wait_for_load
      sh "$repro_dir/run-rakudo.sh" "$repro_dir/out-fixed" kb1-c4 kb1-c3 kb1-zz > "$root/repro-rakudo.txt" 2>&1 || exit_status=1 ;;
    diff-base-c4|diff-base-zz|diff-c4-zz)
      case $stage in
        diff-base-c4) base_name=pb2-c4; head_name=kb1-c4 ;;
        diff-base-zz) base_name=pb2-zz; head_name=kb1-zz ;;
        diff-c4-zz)   base_name=kb1-c4; head_name=kb1-zz ;;
      esac
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/$head_name" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log"
      # The two comparisons across the fix differ by the fix: their
      # verdict is the stage compare's.
      case $stage in diff-base-*) [ $exit_status = 1 ] && exit_status=0 ;; esac ;;
    compare)
      exit_status=0
      for diff_name in diff-base-c4 diff-base-zz diff-c4-zz; do
        diff_dir=$root/$diff_name
        {
          echo "== $diff_name: the head against the tip before this task (the program without the new cases)"
          python3 "$bench_dir/pb-expected/compare-tips.py" "$old_tip_diff_dir" "$diff_dir" "$expected_dir/OB44-new-cases.tsv"
          check_status=$?; echo "exit $check_status"; [ $check_status = 0 ] || exit_status=1
          case $diff_name in diff-base-*) base_mode=without ;; *) base_mode=with ;; esac
          for side_and_mode in "base $base_mode" "head with"; do
            side=${side_and_mode% *}; mode=${side_and_mode#* }
            for setting in spesh nospesh; do
              for run_number in 1 2 3; do
                echo "== $diff_name: the new cases of the $side ($mode the fix), $setting, run $run_number"
                python3 "$expected_dir/hold-new-cases.py" "$mode" "$diff_dir/$side-p6int-$setting-$run_number.out" "$diff_dir/$side-p6num-$setting-$run_number.out"
                check_status=$?; echo "exit $check_status"; [ $check_status = 0 ] || exit_status=1
              done
            done
            for run_number in 1 2 3; do
              echo "== $diff_name: the census of the $side ($mode the fix), run $run_number"
              python3 "$expected_dir/census-check.py" "$mode" "$diff_dir/$side-p6int-spesh-$run_number.census"
              check_status=$?; echo "exit $check_status"; [ $check_status = 0 ] || exit_status=1
            done
          done
          case $diff_name in diff-base-*)
            echo "== $diff_name: the base (without the fix) against the head (with it)"
            links_dir=$root/$diff_name-base-as-head; rm -rf "$links_dir"; mkdir -p "$links_dir"
            for base_file in "$diff_dir"/base-*; do ln -s "$base_file" "$links_dir/head-${base_file##*/base-}"; done
            python3 "$bench_dir/pb-expected/compare-tips.py" "$links_dir" "$diff_dir" "$expected_dir/OB44-without-the-fix.tsv"
            check_status=$?; echo "exit $check_status"; [ $check_status = 0 ] || exit_status=1
            for run_number in 1 2 3; do
              python3 "$expected_dir/census-check.py" between "$diff_dir/base-p6int-spesh-$run_number.census" "$diff_dir/head-p6int-spesh-$run_number.census"
              check_status=$?; echo "exit $check_status"; [ $check_status = 0 ] || exit_status=1
            done
            echo "== $diff_name: every other pair of files (cmp of base-X and head-X; p6int's and p6num's outputs and p6int's census are held above)"
            identical_pairs=0; differing_pairs=0
            for base_file in "$diff_dir"/base-*; do
              file_name=${base_file##*/base-}
              case $file_name in p6int-*spesh-[123].out|p6num-*spesh-[123].out|p6int-spesh-[123].census|*.expect) continue ;; esac
              if cmp -s "$base_file" "$diff_dir/head-$file_name"; then identical_pairs=$((identical_pairs + 1)); else differing_pairs=$((differing_pairs + 1)); echo "  DIFFERS $file_name"; exit_status=1; fi
            done
            echo "$identical_pairs pairs identical, $differing_pairs differ" ;;
          esac
        } > "$root/compare-$diff_name.txt" 2>&1
      done ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:kb1-c4 rakudo:kb1-c4 nqp:kb1-zz rakudo:kb1-zz > "$root/suites.log" 2>&1; exit_status=$?
      {
        for name in kb1-c4 kb1-zz; do
          for project in nqp rakudo; do
            cmp "$root/suites/$project-$name.list" "$bench_dir/pb-base-raw/suites/$project-pb0-zz.list"; list_status=$?
            echo "$project verdict list of $name against the base's (pb0-zz): cmp exit $list_status"; [ $list_status = 0 ] || exit_status=1
          done
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    builds-under)
      exit_status=0
      for name in kb1-zz kb1-c4; do
        sh "$bench_dir/pb-survey-raw/run-survey.sh" "$prefix_root/$name/lib" "$work_dir/$name" nqp-build rakudo-build > "$root/builds-under-$name.log" 2>&1 || exit_status=1
        mkdir -p "$root/builds-under-$name"
        for log_name in stages.log nqp-build.configure.out nqp-build.out rakudo-build.configure.out rakudo-build.out; do
          command cp -f "$work_dir/$name/log/$log_name" "$root/builds-under-$name/$log_name" || exit_status=1
        done
        # The copies are on a memory-backed file system: one at a time.
        rm -rf "${work_dir:?}/$name/nqp" "${work_dir:?}/$name/rakudo"
      done ;;
    throws)
      # What the stub-time read can throw: a width no type can have, or data
      # that ends early. Exit 0 when no file has any of the texts.
      exit_status=0
      {
        echo "files searched:"
        ls -l "$root"/builds-under-*/*.out "$root"/suites/*.out "$root"/repro*.txt "$bench_dir"/ob-repro/OB44-mixin-stub-layout/out-fixed/* "$root"/diff-*.log 2>/dev/null | awk '{ print "  " $5 " bytes  " $NF }'
        echo "  and the $(ls "$root"/diff-*/*.err 2>/dev/null | wc -l) .err files of the three comparisons, $(cat "$root"/diff-*/*.err 2>/dev/null | wc -c) bytes in all"
        for thrown_text in 'Unsupported int size' 'Unsupported num size' 'Read past end of serialization data buffer' 'already composed with another width' 'already in use and cannot be composed with another width'; do
          matching_files=$(grep -l -e "$thrown_text" "$root"/builds-under-*/*.out "$root"/suites/*.out "$root"/repro*.txt "$bench_dir"/ob-repro/OB44-mixin-stub-layout/out-fixed/* "$root"/diff-*.log "$root"/diff-*/*.err 2>/dev/null)
          echo "\"$thrown_text\": $(echo "$matching_files" | grep -c .) files"
          if [ -n "$matching_files" ]; then exit_status=1; grep -n -e "$thrown_text" $matching_files | cut -c1-400; fi
        done
      } > "$root/throws.txt" 2>&1 ;;
    instructions)
      sh "$bench_dir/kb-ob44-raw/instructions.sh" "$root/instructions" 5 pb2-c4 kb1-c4 pb2-zz kb1-zz > "$root/instructions.log" 2>&1; exit_status=$? ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
  [ $exit_status = 0 ] || failed_stages="$failed_stages $stage"
done
if [ -z "$failed_stages" ]; then log "all stages exited 0"; echo "all 0" > "$root/done"; else log "stages that exited non-zero:$failed_stages"; echo "failed:$failed_stages" > "$root/done"; fi
