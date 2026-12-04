#!/bin/sh
# p6-crc-ab-driver.sh OUTROOT BASE HEAD [plain|bad ...]: the crc-getter A/B of
# the P6 family campaign (va-crc-ab-driver.sh with the two sides as
# arguments): tools/bench/gc/ab.sh --base=<BASE>/lib --head=<HEAD>/lib
# --rounds=7 --runs=5 --volume=100000, plain then --bad-packages (or the
# settings named), into OUTROOT/<setting>. BASE and HEAD name prefixes under
# <MoarVM>/.superpowers/p6/ (Task 1: b-cc-base against b-zz-base; Task 5:
# p6-c-base against p6-n-base). runs.log records ab.sh's exit status.
# BASE equal to HEAD is refused (exit 64) unless P6_ALLOW_SAME_SIDE=1 is in the
# environment: a control run against itself is asked for, never an accident.
# Every setting is run; the exit status is 1 if ab.sh failed for any of them.
out_root=$1; base_name=$2; head_name=$3
{ [ -n "$out_root" ] && [ -n "$base_name" ] && [ -n "$head_name" ]; } || { echo "usage: p6-crc-ab-driver.sh OUTROOT BASE HEAD [plain|bad ...]" >&2; exit 64; }
[ "$base_name" != "$head_name" ] || [ "${P6_ALLOW_SAME_SIDE:-}" = 1 ] || { echo "BASE and HEAD are both $base_name; set P6_ALLOW_SAME_SIDE=1 for a control run against itself" >&2; exit 64; }
shift 3
settings=${*:-plain bad}
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
base_lib=$moarvm_dir/.superpowers/p6/$base_name/lib; head_lib=$moarvm_dir/.superpowers/p6/$head_name/lib
for lib_dir in "$base_lib" "$head_lib"; do
  [ -f "$lib_dir/libmoar.so" ] || { echo "no $lib_dir/libmoar.so" >&2; exit 64; }
done
mkdir -p "$out_root"
cd $moarvm_dir || exit 1
failed_settings=
for setting in $settings; do
  [ -e "$out_root/$setting" ] && { echo "$out_root/$setting exists" >&2; exit 64; }
  if [ "$setting" = bad ]; then flag=--bad-packages; else flag=; fi
  echo "$setting start $(date '+%F %T') base $base_name head $head_name load $(cut -d' ' -f1-3 /proc/loadavg) moar-procs $(pgrep -x moar | wc -l) raku-procs $(pgrep -x raku | wc -l)" | tee -a "$out_root/runs.log"
  systemd-run --user --scope -q -p MemoryMax=10G sh tools/bench/gc/ab.sh --base="$base_lib" --head="$head_lib" \
      --rounds=7 --runs=5 --volume=100000 $flag --out="$out_root/$setting" > "$out_root/$setting.stderr" 2>&1
  exit_status=$?
  echo "$setting end $(date '+%F %T') exit $exit_status" | tee -a "$out_root/runs.log"
  [ $exit_status = 0 ] || failed_settings="$failed_settings $setting"
done
[ -z "$failed_settings" ] || { echo "ab.sh failed for:$failed_settings" | tee -a "$out_root/runs.log"; exit 1; }
