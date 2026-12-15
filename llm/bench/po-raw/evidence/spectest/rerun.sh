#!/bin/sh
# (Task 7: a copy of po-raw/cref/rerun.sh with the sides po-c-base and po-o-base.)
# po-raw/cref/rerun.sh OUTDIR FILE [COUNT]: a spectest file that failed on one
# side only, run alone COUNT times (default 20) on each side, alternating
# po-c-base and po-o-base (equal-length prefixes under
# <MoarVM>/.superpowers/pb/), as the harness runs it: ./rakudo-m FILE in the
# rakudo checkout, LD_LIBRARY_PATH at the side's lib, RAKULIB=./lib (t/harness5
# sets it: Test is in lib/), the caller's MVM_*,
# RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and own RAKULIB removed, under
# MemoryMax=10G and timeout 300. A probe first records the libmoar.so each
# side maps (one outside the prefix stops it). Writes OUTDIR/<side>-<n>.out
# (standard output and error) and one line per run to OUTDIR/runs.tsv:
# side, run, exit status, plan, ok count, not-ok count, wall seconds, load.
ulimit -c 0
out_dir=$1; test_file=$2; count=${3:-20}
{ [ -n "$out_dir" ] && [ -n "$test_file" ]; } || { echo "usage: rerun.sh OUTDIR FILE [COUNT]" >&2; exit 64; }
prefix_root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/pb
mkdir -p "$out_dir" || exit 64
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo || exit 1
[ -f "$test_file" ] || { echo "no $test_file" >&2; exit 64; }
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
for side in po-c-base po-o-base; do
  lib_dir=$prefix_root/$side/lib
  # shellcheck disable=SC2086
  mapped=$(env $scrub LD_LIBRARY_PATH=$lib_dir ./rakudo-m -e 'say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]' 2>&1)
  echo "$side maps $mapped" >> "$out_dir/probe.txt"
  [ "$mapped" = "$lib_dir/libmoar.so" ] || { echo "$side maps $mapped, not $lib_dir/libmoar.so" >&2; exit 4; }
done
printf 'side\trun\texit\tplan\tok\tnot_ok\twall_s\tload\n' > "$out_dir/runs.tsv"
run_number=0
while [ $run_number -lt "$count" ]; do
  run_number=$((run_number + 1))
  for side in po-c-base po-o-base; do
    lib_dir=$prefix_root/$side/lib
    load=$(cut -d' ' -f1 /proc/loadavg)
    start_seconds=$(date +%s)
    # shellcheck disable=SC2086
    env $scrub RAKULIB=./lib LD_LIBRARY_PATH=$lib_dir systemd-run --user --scope -q -p MemoryMax=10G timeout 300 ./rakudo-m "$test_file" > "$out_dir/$side-$run_number.out" 2>&1
    exit_status=$?
    elapsed_seconds=$(( $(date +%s) - start_seconds ))
    plan=$(grep -m1 -E '^1\.\.[0-9]+' "$out_dir/$side-$run_number.out")
    ok_count=$(grep -cE '^ok ' "$out_dir/$side-$run_number.out")
    not_ok_count=$(grep -cE '^not ok ' "$out_dir/$side-$run_number.out")
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$side" $run_number $exit_status "$plan" $ok_count $not_ok_count $elapsed_seconds "$load" >> "$out_dir/runs.tsv"
  done
done
awk -F'\t' 'NR > 1 { runs[$1]++; if ($3 != 0) failed[$1]++ } END { for (side in runs) print side ": " runs[side] " runs, " (failed[side] + 0) " with a non-zero exit" }' "$out_dir/runs.tsv"
