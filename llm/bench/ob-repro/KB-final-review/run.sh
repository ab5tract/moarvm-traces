#!/bin/sh
# run.sh OUT_DIR MODE PREFIX...: the final review's probe (kb-final-review.md).
# MODE is a damage-own.py mode (repr-data, row-start) or "none" (the control).
# Per prefix and setting: compile KBP2A and FRLazyB with the prefix's library,
# FR_ENV (assignments) is given to the run. Copy FRLazyB.moarvm to FRLazyLoaded.moarvm, damage its P6int row, run use-fr.nqp.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
nqp_bin=${KB2_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
out_dir=$1; mode=$2; shift 2
mkdir -p "$out_dir"; out_dir=$(cd "$out_dir" && pwd)
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  for setting in spesh nospesh; do
    env_set=; [ $setting = nospesh ] && env_set=MVM_SPESH_DISABLE=1
    work=$out_dir/work-$prefix-$setting-$mode; rm -rf "$work"; mkdir -p "$work"
    cp "$script_dir"/KBP2A.nqp "$script_dir"/FRLazyB.nqp "$script_dir"/use-fr.nqp "$work/"
    for unit in KBP2A FRLazyB; do
      ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" "$nqp_bin" --target=mbc --output=$unit.moarvm $unit.nqp ) > "$work/compile.txt" 2>&1 || echo "compile $unit failed"
    done
    cp "$work/FRLazyB.moarvm" "$work/FRLazyLoaded.moarvm"
    [ "$mode" = none ] || python3 "$script_dir/../KB2-repossession/part2/damage-own.py" "$work/FRLazyLoaded.moarvm" P6int "$mode" > "$work/damage.txt" 2>&1
    { ( cd "$work" && ulimit -c 0 && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" $env_set $FR_ENV timeout -k 5 60 systemd-run --user --scope -q -p MemoryMax=2G "$nqp_bin" use-fr.nqp ) > "$work/out.txt" 2>&1; } 2>/dev/null
    status=$?
    { echo "--- $prefix $setting $mode $FR_ENV: exit $status"; cat "$work/damage.txt" 2>/dev/null; cat "$work/out.txt"; } >> "$out_dir/report-$mode.txt"
  done
done
