#!/bin/sh
# run-rob.sh UNIT SLOT MODE FULL PREFIX...: compiles KBP2A and UNIT.nqp
# (ob78-review) with each prefix, damages STable SLOT of UNIT (MODE
# row-start or repr-data, or none), runs use-rob.nqp (full-gc.nqp pasted
# in) with ROB_FULL=FULL (heap or alloc), spesh and nospesh. Work in
# /tmp/claude-1000/ob78-review/work; prints one block per run.
ulimit -c 0
unit=$1; slot=$2; mode=$3; full=$4; shift 4
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob78-review
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; asan_env=
  case $prefix in *-a4) nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m; asan_env=ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 ;; esac
  for setting in spesh nospesh; do
    env_set=; [ $setting = nospesh ] && env_set=MVM_SPESH_DISABLE=1
    work=/tmp/claude-1000/ob78-review/work/$unit-$slot-$mode-$full-$prefix-$setting; rm -rf "$work"; mkdir -p "$work"
    command cp -f "$here/../KBP2A.nqp" "$here/$unit.nqp" "$work/"
    python3 -c "import sys; u=open(sys.argv[1]).read(); g=open(sys.argv[2]).read(); open(sys.argv[3],'w').write(u.replace('#FULLGC', g))" "$here/use-rob.nqp" "$here/full-gc.nqp" "$work/use-rob.nqp"
    for u in KBP2A $unit; do
      ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" $asan_env timeout 120 "$nqp_bin" --target=mbc --output=$u.moarvm $u.nqp ) > "$work/compile.txt" 2>&1 || echo "compile $u failed"
    done
    command cp -f "$work/$unit.moarvm" "$work/ROBLoaded.moarvm"
    : > "$work/damage.txt"
    [ "$mode" = none ] || python3 "$here/list-stables.py" "$work/ROBLoaded.moarvm" "$slot" "$mode" > "$work/damage.txt" 2>&1
    ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_FULL=$full $env_set $asan_env timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=3G "$nqp_bin" use-rob.nqp ) > "$work/out.txt" 2>&1
    status=$?
    echo "--- $unit slot $slot $mode $full $prefix $setting: exit $status"
    cat "$work/damage.txt"; grep -v '^\s*$' "$work/out.txt" | sed -e "s|$HOME|<home>|g" | head -30
  done
done
