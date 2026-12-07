#!/bin/sh
# verify.sh WORK_DIR: Task 3 Step 3 of the ported-bugs interlude, one stage
# at a time on the scratch pair pbt-c3 (-Dzig-reprs=VMArray) and pbt-zz
# (default) under <MoarVM>/.superpowers/pb/: the differential with the
# comparison against the start and the new cases' check, the reproductions
# (on the start builds pb0-c4 and pb0-zz too, for the before), the unit
# tests in three selections, zig fmt, the exports, the two suites, then the
# nqp build and the Rakudo build under the scratch default build (in copies
# under WORK_DIR, an absolute directory outside every repository).
# Everything goes to <MoarVM>/.superpowers/pb/task3/. (pb-p6-raw/verify.sh
# with the differential and the exports brought in.)
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/task3
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: verify.sh ABSOLUTE-WORK-DIR" >&2; exit 64 ;; esac
cd "$moarvm_dir" || exit 1
mkdir -p "$root"
log() { echo "$(date '+%F %T') $*" >> "$root/verify.log"; }
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }

wait_for_load; log "diff start; load $(cut -d' ' -f1 /proc/loadavg)"
sh tools/bench/repr/diff.sh --programs=p6 --base="$prefix_root/pbt-c3" --head="$prefix_root/pbt-zz" --out="$root/diff-tip" > "$root/diff-tip.log" 2>&1
diff_status=$?; echo "exit=$diff_status" >> "$root/diff-tip.log"; log "diff exit $diff_status"
python3 "$bench_dir/pb-p6-raw/compare.py" "$bench_dir/pb-expected/base-lines" "$root/diff-tip" \
    "$bench_dir/pb-expected/A.tsv" "$bench_dir/pb-expected/D.tsv" "$bench_dir/pb-expected/E.tsv" > "$root/compare-tip.txt" 2>&1
log "compare exit $?"
python3 "$bench_dir/pb-layout-raw/new-cases-check.py" "$root/diff-tip/head-p6int-spesh-1.out" "$root/diff-tip/head-p6num-spesh-1.out" \
    "$root/diff-tip/head-p6-serial-spesh-1.out" "$root/diff-tip/head-p6-serial-read-spesh.out" "$root/diff-tip/head-p6int-spesh-1.census" > "$root/new-cases-tip.txt" 2>&1
log "new cases exit $?"

wait_for_load; log "repro start; load $(cut -d' ' -f1 /proc/loadavg)"
(cd "$bench_dir/ob-repro" && sh PB-run.sh pb-out-task3 pb0-c4 pb0-zz pbt-c3 pbt-zz) > "$root/repro.txt" 2>&1; log "repro exit $?"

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

mkdir -p "$root/exports"; : > "$root/exports/prefixes.tsv"
for name in pb0-c3 pb0-zz pbt-c3 pbt-zz; do
  library=$prefix_root/$name/lib/libmoar.so
  nm -D --defined-only "$library" | awk '{print $3}' | sort > "$root/exports/exports-$name.txt"
  printf '%s\t%s\t%s\t%s\t.text %s\t%s symbols\n' "$name" "$("$prefix_root/$name/bin/moar" --version 2>&1 | head -1)" "$(sha256sum "$library" | cut -d' ' -f1)" \
    "$(stat -c %s "$library")" "$(size -A "$library" | awk '$1 == ".text" { print $2 }')" "$(wc -l < "$root/exports/exports-$name.txt")" >> "$root/exports/prefixes.tsv"
done
{
  cmp "$root/exports/exports-pbt-zz.txt" "$root/exports/exports-pb0-zz.txt"; echo "pbt-zz against the start's pb0-zz: cmp exit $?"
  cmp "$root/exports/exports-pbt-c3.txt" "$root/exports/exports-pb0-c3.txt"; echo "pbt-c3 against the start's pb0-c3: cmp exit $?"
  cmp "$root/exports/exports-pbt-zz.txt" "$root/exports/exports-pbt-c3.txt"; echo "pbt-zz against pbt-c3: cmp exit $?"
} > "$root/exports/exports-cmp.txt" 2>&1
log "exports done"

wait_for_load; log "suites start; load $(cut -d' ' -f1 /proc/loadavg)"
sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:pbt-zz rakudo:pbt-zz > "$root/suites.log" 2>&1; log "suites driver exit $?"
{
  cmp "$root/suites/nqp-pbt-zz.list" "$bench_dir/pb-base-raw/suites/nqp-pb0-zz.list"; echo "nqp verdict list against the base's: cmp exit $?"
  cmp "$root/suites/rakudo-pbt-zz.list" "$bench_dir/pb-base-raw/suites/rakudo-pb0-zz.list"; echo "rakudo verdict list against the base's: cmp exit $?"
} > "$root/suites/lists-cmp.txt" 2>&1
wait_for_load; log "builds start; load $(cut -d' ' -f1 /proc/loadavg)"
sh "$bench_dir/pb-survey-raw/run-survey.sh" "$prefix_root/pbt-zz/lib" "$work_dir" nqp-build rakudo-build > "$root/builds-under-pbt-zz.log" 2>&1; log "builds exit $?"
log "done"
