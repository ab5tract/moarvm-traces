#!/bin/sh
# P6O-dump-leak/run.sh: the dump helper's leak, dump_p6opaque (P6opaque.c,
# under #ifdef DEBUG_HELPERS, 2846 on) prints three
# MVM_string_utf8_maybe_encode_C_string results (2903-2905) and never frees
# them. A source check: the helper is compiled only with DEBUG_HELPERS,
# which Configure.pl --debug defines (568) and the Zig build does not (no
# build file names it); it is called only from a debugger session. Writes
# out/source-check.txt.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe_dir=$(cd "$(dirname "$0")" && pwd)
out_dir=$probe_dir/out; mkdir -p "$out_dir"
excerpt() { echo "--- $1 $2-$3 (MoarVM $(git -C "$moarvm_dir" rev-parse --short HEAD))"; sed -n "$2,$3p" "$moarvm_dir/$1"; }
{
    excerpt src/6model/reprs/P6opaque.c 2896 2907
    echo "--- where DEBUG_HELPERS is defined"
    ( cd "$moarvm_dir" && grep -n "DEBUG_HELPERS" Configure.pl build.zig build/*.zig src/zig/build*.zig 2>/dev/null; echo "(the end of the list)" )
    echo "--- the frees of the dump helper (the count of MVM_free in 2846-2960)"
    sed -n 2846,2960p "$moarvm_dir/src/6model/reprs/P6opaque.c" | grep -c "MVM_free"
} > "$out_dir/source-check.txt"
