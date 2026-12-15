#!/bin/sh
# po-raw/spectest-driver.sh OUTDIR BASE HEAD: p6-spectest-driver.sh re-pointed
# at the po prefixes (P6opaque campaign, Task 2 Step 6: the C reference,
# po-b-base at 0db6c385c against po-r-base), four runs in the order base head
# head base. BASE and HEAD name prefixes under <MoarVM>/.superpowers/pb/.
# runs.log records each run's exit status.
# Changes from the template: the prefix root; four runs, not six; the wait
# for a 1-minute load under 2.0 polls every 60 s with `timeout 60 tail -f
# /dev/null` (no sleep) and logs each value it waits on; each run is under
# MemoryMax=10G (the dispatching session's rule for every long run; the
# template had 24G), in a named scope whose memory.peak and memory.events
# (oom, oom_kill) are read every 5 s while the run lasts and the last
# reading kept as OUTDIR/run<N>-<side>.memory, so that a test killed by the
# limit is seen.
# The caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and RAKULIB are
# removed (as diff.sh); before each run a probe through ./rakudo-m records the
# libmoar.so it maps in runs.log, and one outside the side's prefix stops it.
# Roast is whatever t/spec has checked out (the caller moves it to the latest
# upstream commit before a comparison); each run's commit is in runs.log, and
# a commit that changes between the runs stops the driver.
# BASE equal to HEAD is refused (exit 64).
# PO_SPECTEST_ORDER (environment) gives the sides in run order; the default
# is the four runs above. Task 7 (the gate) runs six: base head head base
# base head (plan, Global Constraints, "Measurement").
ulimit -c 0
out_dir=$1; base_name=$2; head_name=$3
{ [ -n "$out_dir" ] && [ -n "$base_name" ] && [ -n "$head_name" ]; } || { echo "usage: spectest-driver.sh OUTDIR BASE HEAD" >&2; exit 64; }
[ "$base_name" != "$head_name" ] || { echo "BASE and HEAD are both $base_name" >&2; exit 64; }
case $out_dir in /*) ;; *) echo "OUTDIR must be an absolute path (the driver changes directory): $out_dir" >&2; exit 64 ;; esac
[ -e "$out_dir" ] && { echo "$out_dir exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
for name in "$base_name" "$head_name"; do
  [ -f "$prefix_root/$name/lib/libmoar.so" ] || { echo "no $prefix_root/$name/lib/libmoar.so" >&2; exit 64; }
done
mkdir -p "$out_dir"
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo || exit 1
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
run_number=0
first_roast=
for side in ${PO_SPECTEST_ORDER:-base head head base}; do
  case $side in base|head) ;; *) echo "PO_SPECTEST_ORDER: $side is neither base nor head" >&2; exit 64 ;; esac
  run_number=$((run_number + 1))
  case $side in base) lib_dir=$prefix_root/$base_name/lib ;; head) lib_dir=$prefix_root/$head_name/lib ;; esac
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do echo "run $run_number: $(date '+%T') load $(cut -d' ' -f1 /proc/loadavg), waiting" >> "$out_dir/loads.log"; timeout 60 tail -f /dev/null; done
  roast=$(git -C t/spec rev-parse --short HEAD)
  [ -n "$first_roast" ] || first_roast=$roast
  if [ "$roast" != "$first_roast" ]; then echo "run $run_number: roast at $roast, the first run had $first_roast" | tee -a "$out_dir/runs.log"; exit 1; fi
  find t/spec -type d -name .precomp -prune -exec rm -rf {} +
  # shellcheck disable=SC2086
  mapped=$(env $scrub LD_LIBRARY_PATH=$lib_dir ./rakudo-m -e 'say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]' 2>&1)
  [ "$mapped" = "$lib_dir/libmoar.so" ] || { echo "run $run_number: ./rakudo-m maps $mapped, not $lib_dir/libmoar.so" | tee -a "$out_dir/runs.log"; exit 4; }
  moar_count=$(pgrep -x moar | wc -l); raku_count=$(pgrep -x raku | wc -l)
  echo "run $run_number $side start $(date '+%F %T') load $(cut -d' ' -f1-3 /proc/loadavg) roast $roast moar-procs-before $moar_count raku-procs-before $raku_count lib $lib_dir maps $mapped" | tee -a "$out_dir/runs.log"
  unit_name=po-spectest-$$-$run_number
  # shellcheck disable=SC2086
  env $scrub LD_LIBRARY_PATH=$lib_dir TEST_JOBS=24 systemd-run --user --scope -q --unit="$unit_name" -p MemoryMax=10G python3 $moarvm_dir/tools/bench/timev.py "$out_dir/run$run_number-$side.time" make -o spectest_update spectest > "$out_dir/run$run_number-$side.log" 2>&1 &
  run_pid=$!
  cgroup_dir=
  while kill -0 $run_pid 2>/dev/null; do
    if [ -z "$cgroup_dir" ]; then
      control_group=$(systemctl --user show -p ControlGroup --value "$unit_name.scope" 2>/dev/null)
      [ -n "$control_group" ] && cgroup_dir=/sys/fs/cgroup$control_group
    fi
    if [ -n "$cgroup_dir" ] && [ -r "$cgroup_dir/memory.events" ]; then
      { echo "peak $(cat "$cgroup_dir/memory.peak" 2>/dev/null) max $(cat "$cgroup_dir/memory.max" 2>/dev/null)"; cat "$cgroup_dir/memory.events"; } > "$out_dir/run$run_number-$side.memory.tmp" 2>/dev/null && mv -f "$out_dir/run$run_number-$side.memory.tmp" "$out_dir/run$run_number-$side.memory"
    fi
    timeout 5 tail -f /dev/null
  done
  wait $run_pid
  exit_status=$?
  echo "run $run_number $side end $(date '+%F %T') exit $exit_status memory: $(tr '\n' ' ' < "$out_dir/run$run_number-$side.memory" 2>/dev/null)" | tee -a "$out_dir/runs.log"
done
