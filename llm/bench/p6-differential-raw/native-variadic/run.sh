#!/bin/sh
# run.sh: that a P6int object given as a variadic argument of a native call
# reaches determine_type_from_arg (src/core/nativecall.c) as an object, which
# is where MVMP6int_is_unsigned is asked (it is inlined there in this build;
# a breakpoint on it is never hit). gdb breaks on determine_type_from_arg and
# prints its `pos` argument and the callsite flag of that argument
# (args.callsite->arg_flags[pos + 1]; 1 is MVM_CALLSITE_ARG_OBJ). The program
# is ob-repro/OB34-variadic-unsigned-read-signed.raku: five snprintf calls,
# four with a box of an own P6int type and one with a uint8 variable.
# Output: gdb-output.txt beside this script.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
script_dir=$(cd "$(dirname "$0")" && pwd)
until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 20; done
env LD_LIBRARY_PATH=$moarvm_dir/.superpowers/p6/p6-c-base/lib RAKUDO_NO_PRECOMPILATION=1 MVM_SPESH_DISABLE=1 \
    systemd-run --user --scope -q -p MemoryMax=10G timeout 300 \
    gdb -batch -x "$script_dir/gdb-commands.txt" --args "$rakudo_dir/rakudo-m" "-I$rakudo_dir/lib" \
    "$moarvm_dir/traces/llm/bench/ob-repro/OB34-variadic-unsigned-read-signed.raku" 2>&1 |
    grep "^HIT\|^snprintf\|^the unsigned box\|exited" > "$script_dir/gdb-output.txt"
