#!/bin/sh
# pb-spectest-driver.sh OUTDIR PREFIX...: one spectest run per named prefix
# of the ported-bugs interlude, in the order given (spec, decision 5: one run
# a side; a file that differs is run again by hand). PREFIX names a directory
# under <MoarVM>/.superpowers/pb/. Each run: `make -o spectest_update
# spectest` in the rakudo checkout with TEST_JOBS=24 and
# LD_LIBRARY_PATH=<prefix>/lib, under MemoryMax=24G (24 test jobs together
# need more than the 10G of the other scripts), timed by tools/bench/timev.py.
# The caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and RAKULIB are
# removed (as diff.sh); before each run the 1-minute load must be under 2.0,
# the .precomp directories under t/spec are removed, and a probe through
# ./rakudo-m records the libmoar.so it maps; one outside the prefix stops the
# driver (exit 4). Roast is whatever t/spec has checked out (the caller moves
# it to the latest upstream commit first); each run's commit is in runs.log
# and a commit that changes between runs stops the driver.
# Writes OUTDIR/<prefix>.log (the harness's output), <prefix>.time,
# <prefix>.list (sorted per-file verdicts: ok, skipped or notok) and runs.log.
out_dir=$1; [ $# -gt 0 ] && shift
{ [ -n "$out_dir" ] && [ $# -gt 0 ]; } || { echo "usage: pb-spectest-driver.sh OUTDIR PREFIX..." >&2; exit 64; }
case $out_dir in /*) ;; *) echo "OUTDIR must be an absolute path (the driver changes directory): $out_dir" >&2; exit 64 ;; esac
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
for prefix_name in "$@"; do
  [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
  [ -e "$out_dir/$prefix_name.log" ] && { echo "$out_dir/$prefix_name.log exists" >&2; exit 64; }
done
mkdir -p "$out_dir"
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo || exit 1
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
first_roast=
for prefix_name in "$@"; do
  lib_dir=$prefix_root/$prefix_name/lib
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
  roast=$(git -C t/spec rev-parse --short HEAD)
  [ -n "$first_roast" ] || first_roast=$roast
  if [ "$roast" != "$first_roast" ]; then echo "$prefix_name: roast at $roast, the first run had $first_roast" | tee -a "$out_dir/runs.log"; exit 1; fi
  find t/spec -type d -name .precomp -prune -exec rm -rf {} +
  # shellcheck disable=SC2086
  mapped=$(env $scrub LD_LIBRARY_PATH=$lib_dir ./rakudo-m -e 'say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]' 2>&1)
  [ "$mapped" = "$lib_dir/libmoar.so" ] || { echo "$prefix_name: ./rakudo-m maps $mapped, not $lib_dir/libmoar.so" | tee -a "$out_dir/runs.log"; exit 4; }
  moar_count=$(pgrep -x moar | wc -l); raku_count=$(pgrep -x raku | wc -l)
  echo "$prefix_name start $(date '+%F %T') load $(cut -d' ' -f1-3 /proc/loadavg) roast $roast moar-procs-before $moar_count raku-procs-before $raku_count lib $lib_dir maps $mapped" | tee -a "$out_dir/runs.log"
  # shellcheck disable=SC2086
  env $scrub LD_LIBRARY_PATH=$lib_dir TEST_JOBS=24 systemd-run --user --scope -q -p MemoryMax=24G python3 $moarvm_dir/tools/bench/timev.py "$out_dir/$prefix_name.time" make -o spectest_update spectest > "$out_dir/$prefix_name.log" 2>&1
  exit_status=$?
  grep -E '^t/.* \.\.' "$out_dir/$prefix_name.log" | sed -E 's/ \.+ / /; s/ +[0-9]+\/[0-9]+ *$//' | awk '{print $1, ($NF=="ok" ? "ok" : ($2=="skipped:" ? "skipped" : "notok"))}' | sort > "$out_dir/$prefix_name.list"
  echo "$prefix_name end $(date '+%F %T') exit $exit_status; $(grep -E '^Files=' "$out_dir/$prefix_name.log"); $(grep -E '^Result' "$out_dir/$prefix_name.log"); list $(wc -l < "$out_dir/$prefix_name.list") files, $(grep -c ' notok$' "$out_dir/$prefix_name.list") notok" | tee -a "$out_dir/runs.log"
done
