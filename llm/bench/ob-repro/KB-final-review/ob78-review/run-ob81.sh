#!/bin/sh
# run-ob81.sh PREFIX...: OB81's state after OB78 (use-ob81.nqp). KBWidthA is
# built with int 16 / num 64 for KBWidthB, then again with int 8 / num 32
# for the process; its P6int row is damaged (row-start) after the program
# is compiled; the program's bytecode is run with the prefix's moar.
#
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob78-review
width=$here/../../KB2-repossession/width
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; asan_env=
  case $prefix in *-a4) nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m; asan_env=ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 ;; esac
  for setting in spesh nospesh; do
    env_set=; [ $setting = nospesh ] && env_set=MVM_SPESH_DISABLE=1
    work=/tmp/claude-1000/ob78-review/work/ob81-$prefix-$setting; rm -rf "$work"; mkdir -p "$work"
    command cp -f "$width/KBWidthA.nqp" "$width/KBWidthB.nqp" "$here/use-ob81.nqp" "$work/"
    c() { ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" $asan_env "$@" ) >> "$work/compile.txt" 2>&1 || echo "compile failed: $*"; }
    c env KB2_INT_BITS=16 KB2_NUM_BITS=64 "$nqp_bin" --target=mbc --output=KBWidthA.moarvm KBWidthA.nqp
    c "$nqp_bin" --target=mbc --output=KBWidthB.moarvm KBWidthB.nqp
    c env KB2_INT_BITS=8 KB2_NUM_BITS=32 "$nqp_bin" --target=mbc --output=KBWidthA.moarvm KBWidthA.nqp
    c "$nqp_bin" --target=mbc --output=use-ob81.moarvm use-ob81.nqp
    python3 "$here/../../KB2-repossession/part2/damage-own.py" "$work/KBWidthA.moarvm" P6int row-start > "$work/damage.txt" 2>&1
    ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" $env_set $asan_env timeout -k 5 60 "$moarvm_dir/.superpowers/pb/$prefix/bin/moar" --libpath=/tmp/claude-1000/tune-zig-prefix/share/nqp/lib --libpath=. use-ob81.moarvm ) > "$work/out.txt" 2>&1
    echo "--- ob81 $prefix $setting: exit $?"
    sed -e "s|$HOME|<home>|g" "$work/damage.txt" "$work/out.txt" | grep -E -v '^\s*$' | head -20
  done
done
