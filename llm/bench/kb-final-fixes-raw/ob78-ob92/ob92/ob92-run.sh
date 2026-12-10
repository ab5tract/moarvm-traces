#!/bin/sh
# ob92-run.sh NAME PREFIX...: OB92 (kb-final-fixes.md, "OB78 and OB92"):
# ob-repro/KB4-nativecall/raku/big-offset.raku (not changed) at the pads of
# cases.txt, with the specialiser in blocking mode and its log on, with the
# JIT and without (MVM_JIT_DISABLE=1). The far member is at offset
# 8 * ((8 + pad + 7) div 8). Per case: the program's line, its exit, and the
# lines of the spesh log that are sp_get_i64 / sp_bind_i64 at that offset
# (the rewrite), counted. A private NativeCall as run-raku.sh copies it.
# Runner: the Rakudo checkout's rakudo-m (KB4_RAKUDO_BIN for another).
ulimit -c 0
name=$1; shift
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
script_dir=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob78-ob92/ob92
rakudo_bin=${KB4_RAKUDO_BIN:-$rakudo_dir/rakudo-m}
work_root=$moarvm_dir/.superpowers/pb/kbq-work/ob92-$name
out=$script_dir/$name.txt
rm -rf "$work_root"; mkdir -p "$work_root/lib"
command cp -f "$rakudo_dir/lib/NativeCall.rakumod" "$work_root/lib/"
command cp -rf "$rakudo_dir/lib/NativeCall" "$work_root/lib/"
command cp -f "$moarvm_dir/traces/llm/bench/ob-repro/KB4-nativecall/raku/big-offset.raku" "$work_root/"
: > "$out"
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  while IFS= read -r case_environment <&3; do
    pad=$(echo "$case_environment" | sed 's/.*KB4_PAD=\([0-9]*\).*/\1/')
    offset=$(( 8 * ((8 + pad + 7) / 8) ))
    log=$work_root/spesh-$prefix-$(echo "$case_environment" | tr ' =' '_-').log
    # shellcheck disable=SC2086
    { ( cd "$work_root" && ulimit -c 0 && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$log" $case_environment \
        timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=4G "$rakudo_bin" -I"$work_root/lib" big-offset.raku ) > "$work_root/case.txt" 2>&1; } 2>/dev/null
    status=$?
    get_lines=$(grep -c "sp_get_i64 .*litui16($offset)" "$log" 2>/dev/null)
    bind_lines=$(grep -c "sp_bind_i64 .*litui16($offset)" "$log" 2>/dev/null)
    signed_lines=$(grep -c "sp_\(get\|bind\)_i64 .*liti16(" "$log" 2>/dev/null)
    { echo "--- $prefix $case_environment: exit $status"
      sed -e "s|$HOME|<home>|g" "$work_root/case.txt"
      echo "spesh log: sp_get_i64 at litui16($offset): $get_lines lines; sp_bind_i64 at litui16($offset): $bind_lines lines; sp_get/bind_i64 with a signed operand: $signed_lines lines"
      grep -m2 "sp_\(get\|bind\)_i64 .*litui16($offset)" "$log" | sed 's/^ */  /'
    } >> "$out"
    rm -f "$log"
  done 3< "$script_dir/cases.txt"
done
