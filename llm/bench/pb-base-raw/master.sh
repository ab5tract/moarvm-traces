#!/bin/sh
# master.sh ROOT: the base readings of the ported-bugs interlude (plan
# traces/llm/plans/2026-12-06-ported-bugs-interlude.md, Task 1, Steps 1 and
# 2), one stage at a time, on the three prefixes of the branch's start
# (.superpowers/pb/pb0-c4, pb0-c3, pb0-zz; pb-base-raw/build.sh).
#   ROOT  where the stages write (an absolute directory on disk)
# Stages, in this order unless STAGES (environment) names others:
#   exports       export lists, checksums and .text sizes of the three
#   diff-c4       diff.sh --programs=all, base pb0-c4, head pb0-zz
#   diff-c3       diff.sh --programs=all, base pb0-c3, head pb0-zz
#   unit          zig build test with the default, -Dzig-reprs=VMArray and
#                 -Dzig-reprs=false
#   suites        pb-maketest-driver.sh: nqp's suite and rakudo's make test
#                 under pb0-zz
#   spectest      pb-spectest-driver.sh, one run under pb0-zz
#   instructions  pb-bench-instructions.sh, 3 runs per kind under pb0-zz
# Each stage's start, end and exit status go to ROOT/master.log. A stage that
# exits non-zero does not stop the run; ROOT/done lists the stages that
# failed (or "all 0").
root=$1
case $root in /*) ;; *) echo "usage: master.sh ABSOLUTE-ROOT" >&2; exit 64 ;; esac
mkdir -p "$root"
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
prefix_root=$moarvm_dir/.superpowers/pb
stages=${STAGES:-exports diff-c4 diff-c3 unit suites spectest instructions}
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
      : > "$root/exports/prefixes.tsv"; : > "$root/exports/text-sizes.tsv"; : > "$root/exports/exports-cmp.txt"; : > "$root/exports/boot.txt"
      for name in pb0-c4 pb0-c3 pb0-zz; do
        nm -D --defined-only "$prefix_root/$name/lib/libmoar.so" | awk '{print $3}' | sort > "$root/exports/exports-$name.txt"
        printf '%s\t%s\t%s\t%s\n' "$name" "$("$prefix_root/$name/bin/moar" --version)" "$(sha256sum "$prefix_root/$name/lib/libmoar.so" | cut -d' ' -f1)" "$(stat -c %s "$prefix_root/$name/lib/libmoar.so")" >> "$root/exports/prefixes.tsv"
        size -A "$prefix_root/$name/lib/libmoar.so" | awk -v name="$name" '$1 == ".text" { print name "\t.text\t" $2 }' >> "$root/exports/text-sizes.tsv"
        printf '%s\t' "$name" >> "$root/exports/boot.txt"
        LD_LIBRARY_PATH="$prefix_root/$name/lib" /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42 ~ " " ~ nqp::backendconfig()<prefix>)' >> "$root/exports/boot.txt" 2>&1 || exit_status=1
      done
      for pair in "pb0-c4 pb0-zz" "pb0-c3 pb0-zz"; do
        set -- $pair
        cmp "$root/exports/exports-$1.txt" "$root/exports/exports-$2.txt" >> "$root/exports/exports-cmp.txt" 2>&1
        pair_status=$?
        echo "$2 against $1: cmp exit $pair_status" >> "$root/exports/exports-cmp.txt"
        [ $pair_status = 0 ] || exit_status=1
      done
      wc -l "$root"/exports/exports-pb0-*.txt >> "$root/exports/exports-cmp.txt" ;;
    diff-c4|diff-c3)
      base_name=pb0-${stage#diff-}
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/pb0-zz" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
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
LIST
      rm -f src/gen/config.h src/gen/config.c src/gen/config.o
      zig fmt --check src/zig build.zig build/zig tools/zig > "$root/unit/fmt.txt" 2>&1
      echo "zig fmt --check src/zig build.zig build/zig tools/zig: exit $?" >> "$root/unit/fmt.txt" ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:pb0-zz rakudo:pb0-zz > "$root/suites.log" 2>&1; exit_status=$? ;;
    spectest)
      sh "$bench_dir/pb-spectest-driver.sh" "$root/spectest" pb0-zz > "$root/spectest.log" 2>&1; exit_status=$? ;;
    instructions)
      sh "$bench_dir/pb-bench-instructions.sh" "$root/instructions" 3 pb0-zz > "$root/instructions.log" 2>&1; exit_status=$? ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
  [ $exit_status = 0 ] || failed_stages="$failed_stages $stage"
done
if [ -z "$failed_stages" ]; then log "all stages exited 0"; echo "all 0" > "$root/done"; else log "stages that exited non-zero:$failed_stages"; echo "failed:$failed_stages" > "$root/done"; fi
