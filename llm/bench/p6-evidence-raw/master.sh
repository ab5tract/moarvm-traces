#!/bin/sh
# master.sh ROOT WORK_DIR: the runs of the P6 family's evidence task (plan
# traces/llm/plans/2026-12-04-zig-p6-family-reprs.md, Task 5, Steps 2 to 8
# and 10), one stage at a time, control p6-c-* (-Dzig-reprs=VMArray) against
# head p6-n-* (the default build: the array and the three P6 REPRs in Zig),
# all prefixes built at the checked-out commit beforehand (Step 1).
#   ROOT      where the stages write (an absolute directory on disk)
#   WORK_DIR  an absolute directory outside every git repository, for the
#             whole-system check's copies
# Stages, in this order unless STAGES (environment) names others:
#   exports       export lists of the seven prefixes; head against control
#   diff-all      diff.sh --programs=all, base p6-c-base, head p6-n-base
#   oracle        p6-oracle-driver.sh, p6-c-orcl against p6-n-orcl (8 cells)
#   unit          zig build test and zig build unit-test with the default,
#                 -Dzig-reprs=VMArray and -Dzig-reprs=false; and unit-test
#                 with -Doptimize=safe -Dstrip=false
#   suites        p6-maketest-driver.sh: nqp's suite on p6-c-base, p6-n-base
#                 and p6-s-base; rakudo's make test on p6-c-base, p6-n-base,
#                 p6-c-strs and p6-n-strs
#   diff-safe     diff.sh --programs=all --runs=1, head p6-s-base
#   whole-system  three nqp builds (c1, c2 with the control's moar, n1 with
#                 the head's) and the comparison of their .moarvm files
#   spectest      p6-spectest-driver.sh, p6-c-base against p6-n-base
#   crc-ab        p6-crc-ab-driver.sh, the same two
#   bench         p6-bench-driver.sh p6-c-base p6-n-base 7
#   instructions  p6-bench-instructions.sh, 3 runs a side per kind
#   cleanup       cleanup.sh --runs=20 on the two base prefixes, then
#                 --stress --runs=100 on the two stress prefixes
# Each stage's start, end and exit status go to ROOT/master.log. A stage that
# exits non-zero does not stop the run: every stage is run, so that one run
# shows everything, and ROOT/done lists the stages that failed (or "all 0").
root=$1; work_dir=$2
case $root in /*) ;; *) echo "usage: master.sh ABSOLUTE-ROOT ABSOLUTE-WORK_DIR" >&2; exit 64 ;; esac
case $work_dir in /*) ;; *) echo "usage: master.sh ABSOLUTE-ROOT ABSOLUTE-WORK_DIR" >&2; exit 64 ;; esac
mkdir -p "$root" "$work_dir"
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
prefix_root=$moarvm_dir/.superpowers/p6
stages=${STAGES:-exports diff-all oracle unit suites diff-safe whole-system spectest crc-ab bench instructions cleanup}
cd "$moarvm_dir" || exit 1
log() { echo "$(date '+%F %T') $*" | tee -a "$root/master.log"; }
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
{ git rev-parse HEAD; git status --short; git -C traces rev-parse HEAD; pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg; } > "$root/start.txt" 2>&1
failed_stages=
for stage in $stages; do
  wait_for_load
  log "$stage start; raku: $(pgrep -x raku | wc -l) moar: $(pgrep -x moar | wc -l); load $(cut -d' ' -f1-3 /proc/loadavg)"
  case $stage in
    exports)
      mkdir -p "$root/exports"; exit_status=0
      for name in p6-c-base p6-n-base p6-c-orcl p6-n-orcl p6-c-strs p6-n-strs p6-s-base; do
        nm -D --defined-only "$prefix_root/$name/lib/libmoar.so" | awk '{print $3}' | sort > "$root/exports/exports-$name.txt"
        printf '%s\t%s\t%s\t%s\n' "$name" "$("$prefix_root/$name/bin/moar" --version)" "$(sha256sum "$prefix_root/$name/lib/libmoar.so" | cut -d' ' -f1)" "$(stat -c %s "$prefix_root/$name/lib/libmoar.so")" >> "$root/exports/prefixes.tsv"
        size -A "$prefix_root/$name/lib/libmoar.so" | awk -v name="$name" '$1 == ".text" { print name "\t.text\t" $2 }' >> "$root/exports/text-sizes.tsv"
      done
      for pair in "p6-c-base p6-n-base" "p6-c-orcl p6-n-orcl" "p6-c-strs p6-n-strs" "p6-c-base p6-s-base"; do
        set -- $pair
        cmp "$root/exports/exports-$1.txt" "$root/exports/exports-$2.txt" >> "$root/exports/exports-cmp.txt" 2>&1
        pair_status=$?
        echo "$2 against $1: cmp exit $pair_status" >> "$root/exports/exports-cmp.txt"
        [ $pair_status = 0 ] || exit_status=1
      done
      wc -l "$root"/exports/exports-p6-*.txt >> "$root/exports/exports-cmp.txt" ;;
    diff-all)
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/p6-c-base" --head="$prefix_root/p6-n-base" --out="$root/diff-all" > "$root/diff-all.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/diff-all.log" ;;
    oracle)
      sh "$bench_dir/p6-oracle-driver.sh" "$root/oracle" p6-c-orcl p6-n-orcl > "$root/oracle.log" 2>&1; exit_status=$? ;;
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
unit-default unit-test
test-vmarray test -Dzig-reprs=VMArray
unit-vmarray unit-test -Dzig-reprs=VMArray
test-none test -Dzig-reprs=false
unit-none unit-test -Dzig-reprs=false
unit-safe-default unit-test -Doptimize=safe -Dstrip=false
LIST
      rm -f src/gen/config.h src/gen/config.c src/gen/config.o
      zig fmt --check src/zig build.zig build/zig tools/zig > "$root/unit/fmt.txt" 2>&1
      echo "zig fmt --check src/zig build.zig build/zig tools/zig: exit $?" >> "$root/unit/fmt.txt" ;;
    suites)
      sh "$bench_dir/p6-maketest-driver.sh" "$root/suites" nqp:p6-c-base nqp:p6-n-base nqp:p6-s-base rakudo:p6-c-base rakudo:p6-n-base rakudo:p6-c-strs rakudo:p6-n-strs > "$root/suites.log" 2>&1; exit_status=$? ;;
    diff-safe)
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --runs=1 --base="$prefix_root/p6-c-base" --head="$prefix_root/p6-s-base" --out="$root/diff-safe" > "$root/diff-safe.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/diff-safe.log" ;;
    whole-system)
      exit_status=0
      {
        sh "$bench_dir/p6-whole-system-raw/build-nqp.sh" c1 "$prefix_root/p6-c-base" "$work_dir" || exit_status=1
        sh "$bench_dir/p6-whole-system-raw/build-nqp.sh" c2 "$prefix_root/p6-c-base" "$work_dir" || exit_status=1
        sh "$bench_dir/p6-whole-system-raw/build-nqp.sh" n1 "$prefix_root/p6-n-base" "$work_dir" || exit_status=1
        for pair in "c1 c2" "c1 n1" "c2 n1"; do
          set -- $pair
          sh "$bench_dir/p6-whole-system-raw/compare.sh" "$work_dir" "$1" "$2" > "$work_dir/out/cmp-$1-$2.txt" 2>&1
          echo "$1 vs $2: same $(grep -c ' same ' "$work_dir/out/cmp-$1-$2.txt") differs $(grep -c ' differs ' "$work_dir/out/cmp-$1-$2.txt") only-in-one $(grep -c ' only in ' "$work_dir/out/cmp-$1-$2.txt")"
        done
      } > "$root/whole-system.log" 2>&1
      grep -q 'differs [1-9]\|only-in-one [1-9]' "$root/whole-system.log" && exit_status=1 ;;
    spectest)
      sh "$bench_dir/p6-spectest-driver.sh" "$root/spectest" p6-c-base p6-n-base > "$root/spectest.log" 2>&1; exit_status=$? ;;
    crc-ab)
      sh "$bench_dir/p6-crc-ab-driver.sh" "$root/crc-ab" p6-c-base p6-n-base > "$root/crc-ab.log" 2>&1; exit_status=$? ;;
    bench)
      OUT_ROOT="$root/bench" sh "$bench_dir/p6-bench-driver.sh" p6-c-base p6-n-base 7 > "$root/bench.log" 2>&1; exit_status=$? ;;
    instructions)
      sh "$bench_dir/p6-bench-instructions.sh" "$root/instructions" p6-c-base p6-n-base 3 > "$root/instructions.log" 2>&1; exit_status=$? ;;
    cleanup)
      mkdir -p "$root/cleanup" "$root/cleanup/tmp"; exit_status=0
      for spec in "p6-c-base 20" "p6-n-base 20" "p6-c-strs 100 --stress" "p6-n-strs 100 --stress"; do
        set -- $spec
        wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
        start_stamp=$(date '+%F %T')
        TMPDIR="$root/cleanup/tmp" sh tools/bench/gc/cleanup.sh --prefix="$prefix_root/$1" --runs="$2" $3 > "$root/cleanup/$1.out" 2> "$root/cleanup/$1.err"
        run_status=$?
        [ $run_status = 0 ] || exit_status=1
        printf '%s\t%s\texit %s\tload %s\tstart %s\tend %s\t%s\n' "$1" "--runs=$2 $3" $run_status "$load_before" "$start_stamp" "$(date '+%F %T')" "$(grep '^passed ' "$root/cleanup/$1.out")" >> "$root/cleanup/runs.tsv"
      done ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
  [ $exit_status = 0 ] || failed_stages="$failed_stages $stage"
done
if [ -z "$failed_stages" ]; then log "all stages exited 0"; echo "all 0" > "$root/done"; else log "stages that exited non-zero:$failed_stages"; echo "failed:$failed_stages" > "$root/done"; fi
