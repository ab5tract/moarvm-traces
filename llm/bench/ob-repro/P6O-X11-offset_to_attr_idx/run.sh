#!/bin/sh
# P6O-X11-offset_to_attr_idx/run.sh: X11 at MVM_p6opaque_offset_to_attr_idx
# (P6opaque.c 2837-2844), which reads type->st->REPR_data unchecked. A
# source check: its one caller is spesh/pea.c attribute_offset_to_reg (396),
# for an allocation that escape analysis tracks, which is an sp_fastcreate
# (pea.c 555), and the specialiser makes sp_fastcreate only of a create
# whose type is composed (P6opaque's hook, the create arm: it needs the
# size and REPR data). Not reproduced. Writes out/source-check.txt.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe_dir=$(cd "$(dirname "$0")" && pwd)
out_dir=$probe_dir/out; mkdir -p "$out_dir"
excerpt() { echo "--- $1 $2-$3 (MoarVM $(git -C "$moarvm_dir" rev-parse --short HEAD))"; sed -n "$2,$3p" "$moarvm_dir/$1"; }
{
    excerpt src/6model/reprs/P6opaque.c 2837 2844
    excerpt src/spesh/pea.c 391 398
    echo "--- the callers"
    ( cd "$moarvm_dir" && grep -rn "MVM_p6opaque_offset_to_attr_idx" src | grep -v "^src/6model/reprs/P6opaque\.[ch]:" )
} > "$out_dir/source-check.txt"
