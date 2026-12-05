#!/bin/sh
# p6-spectest-driver.sh OUTDIR BASE HEAD: the spectest A/B of the P6 family
# campaign (va-spectest-driver.sh with the two sides as arguments), six runs
# in the order base head head base base head. BASE and HEAD name prefixes
# under <MoarVM>/.superpowers/p6/ (Task 1: b-cc-base against b-zz-base;
# Task 5: p6-c-base against p6-n-base). runs.log records each run's exit
# status. As the va and ngc drivers, each run is under MemoryMax=24G: 24 test
# jobs together need more than the 10G the other scripts run under.
# The caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and RAKULIB are
# removed (as diff.sh); before each run a probe through ./rakudo-m records the
# libmoar.so it maps in runs.log, and one outside the side's prefix stops it.
# Roast is whatever t/spec has checked out (the caller moves it to the latest
# upstream commit before a comparison); each run's commit is in runs.log, and
# a commit that changes between the six runs stops the driver.
# BASE equal to HEAD is refused (exit 64) unless P6_ALLOW_SAME_SIDE=1 is in the
# environment: a control run against itself is asked for, never an accident.
out_dir=$1; base_name=$2; head_name=$3
{ [ -n "$out_dir" ] && [ -n "$base_name" ] && [ -n "$head_name" ]; } || { echo "usage: p6-spectest-driver.sh OUTDIR BASE HEAD" >&2; exit 64; }
[ "$base_name" != "$head_name" ] || [ "${P6_ALLOW_SAME_SIDE:-}" = 1 ] || { echo "BASE and HEAD are both $base_name; set P6_ALLOW_SAME_SIDE=1 for a control run against itself" >&2; exit 64; }
case $out_dir in /*) ;; *) echo "OUTDIR must be an absolute path (the driver changes directory): $out_dir" >&2; exit 64 ;; esac
[ -e "$out_dir" ] && { echo "$out_dir exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/p6
for name in "$base_name" "$head_name"; do
  [ -f "$prefix_root/$name/lib/libmoar.so" ] || { echo "no $prefix_root/$name/lib/libmoar.so" >&2; exit 64; }
done
mkdir -p "$out_dir"
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo || exit 1
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
run_number=0
first_roast=
for side in base head head base base head; do
  run_number=$((run_number + 1))
  case $side in base) lib_dir=$prefix_root/$base_name/lib ;; head) lib_dir=$prefix_root/$head_name/lib ;; esac
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 60; done
  roast=$(git -C t/spec rev-parse --short HEAD)
  [ -n "$first_roast" ] || first_roast=$roast
  if [ "$roast" != "$first_roast" ]; then echo "run $run_number: roast at $roast, the first run had $first_roast" | tee -a "$out_dir/runs.log"; exit 1; fi
  find t/spec -type d -name .precomp -prune -exec rm -rf {} +
  # shellcheck disable=SC2086
  mapped=$(env $scrub LD_LIBRARY_PATH=$lib_dir ./rakudo-m -e 'say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]' 2>&1)
  [ "$mapped" = "$lib_dir/libmoar.so" ] || { echo "run $run_number: ./rakudo-m maps $mapped, not $lib_dir/libmoar.so" | tee -a "$out_dir/runs.log"; exit 4; }
  moar_count=$(pgrep -x moar | wc -l); raku_count=$(pgrep -x raku | wc -l)
  echo "run $run_number $side start $(date '+%F %T') load $(cut -d' ' -f1-3 /proc/loadavg) roast $roast moar-procs-before $moar_count raku-procs-before $raku_count lib $lib_dir maps $mapped" | tee -a "$out_dir/runs.log"
  # shellcheck disable=SC2086
  env $scrub LD_LIBRARY_PATH=$lib_dir TEST_JOBS=24 systemd-run --user --scope -q -p MemoryMax=24G python3 $moarvm_dir/tools/bench/timev.py "$out_dir/run$run_number-$side.time" make -o spectest_update spectest > "$out_dir/run$run_number-$side.log" 2>&1
  exit_status=$?
  echo "run $run_number $side end $(date '+%F %T') exit $exit_status" | tee -a "$out_dir/runs.log"
done
