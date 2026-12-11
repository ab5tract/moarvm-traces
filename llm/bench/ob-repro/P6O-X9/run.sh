#!/bin/sh
# P6O-X9/run.sh: X9, serialize (P6opaque.c 1658-1680) throws between the
# serializer's MVM_gc_allocate_gen2_default_set and _clear (an instance of
# OB74). A source check, since neither throw is reachable: the first needs
# a concrete object (only those are serialized as objects) of a type with
# no REPR data, which allocate refuses (94-96) and OB78's fix leaves no
# stub of; the second needs a flattened REPR without serialize, and every
# REPR whose storage spec is inlineable (P6int, P6num, P6str, P6bigint,
# NativeCall; the INLINED of VMArray and MultiDimArray are their element
# specs) has one. Writes out/source-check.txt.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe_dir=$(cd "$(dirname "$0")" && pwd)
out_dir=$probe_dir/out; mkdir -p "$out_dir"
excerpt() { echo "--- $1 $2-$3 (MoarVM $(git -C "$moarvm_dir" rev-parse --short HEAD))"; sed -n "$2,$3p" "$moarvm_dir/$1"; }
{
    excerpt src/6model/reprs/P6opaque.c 1658 1680
    excerpt src/6model/reprs/P6opaque.c 92 97
    echo "--- the storage specs that say INLINED, and whether the REPR has serialize"
    ( cd "$moarvm_dir/src/6model/reprs" && grep -n "inlineable *= *MVM_STORAGE_SPEC_INLINED\|MVM_STORAGE_SPEC_INLINED, */\*" *.c )
    for repr_name in P6int P6num P6str P6bigint NativeCall; do echo "$repr_name: $(grep -c "^static void serialize(" "$moarvm_dir/src/6model/reprs/$repr_name.c") serialize function"; done
} > "$out_dir/source-check.txt"
