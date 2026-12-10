#!/bin/sh
# ob78-gc.sh OUT_NAME PREFIX...: OB78 with full collections (use-fr-gc.nqp)
# after the caught failed demand, mode row-start, both settings; the units
# and the damage as the final review's run.sh makes them. An a4 prefix runs
# with kba-zz's nqp under AddressSanitizer.
ulimit -c 0
name=$1; shift
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe_dir=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review
script_dir=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob78-ob92
work_root=$moarvm_dir/.superpowers/pb/kbq-work/gc-$name
out=$script_dir/$name.txt
: > "$out"
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; asan_env=
  case $prefix in *-a4) nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m; asan_env=ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 ;; esac
  for setting in spesh nospesh; do
    env_set=; [ $setting = nospesh ] && env_set=MVM_SPESH_DISABLE=1
    work=$work_root/$prefix-$setting; rm -rf "$work"; mkdir -p "$work"
    command cp -f "$probe_dir"/KBP2A.nqp "$probe_dir"/FRLazyB.nqp "$script_dir"/use-fr-gc.nqp "$work/"
    for unit in KBP2A FRLazyB; do
      ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" $asan_env "$nqp_bin" --target=mbc --output=$unit.moarvm $unit.nqp ) > "$work/compile.txt" 2>&1 || echo "compile $unit failed" >> "$out"
    done
    command cp -f "$work/FRLazyB.moarvm" "$work/FRLazyLoaded.moarvm"
    python3 "$probe_dir/../KB2-repossession/part2/damage-own.py" "$work/FRLazyLoaded.moarvm" P6int row-start > "$work/damage.txt" 2>&1
    { ( cd "$work" && ulimit -c 0 && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" $env_set $asan_env timeout -k 5 60 systemd-run --user --scope -q -p MemoryMax=2G "$nqp_bin" use-fr-gc.nqp ) > "$work/out.txt" 2>&1; } 2>/dev/null
    status=$?
    { echo "--- $prefix $setting row-start: exit $status"; sed -e "s|$HOME|<home>|g" "$work/damage.txt" "$work/out.txt"; } >> "$out"
  done
done
