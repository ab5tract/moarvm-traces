#!/bin/sh
# P6O-X10/run.sh: X10, the first pass of P6opaque's deserialize_repr_data
# (P6opaque.c 1306-1318) lays a flattened attribute out by the storage
# spec's align and bits and never asks inlineable; a type that is not
# inlineable (P6opaque: REFERENCE, bits 0) takes 0 bytes there, where
# deserialize_stable_size (1157-1170) gave it a pointer's 8.
#
# The crafted files: P6OFlat.moarvm compiled by the prefix's runner,
# copied to P6OFlatLoaded.moarvm, and the row of P6OFlatHolder (2
# attributes, int $!a flattened) edited by P6O-row.py flattened-to 0 5 or
# 0 6: the STable reference of $!a (4 bytes, NQP's int) becomes a reference
# to the unit's P6OFlatEarly or P6OFlatLate, in the same 4 bytes. Cases:
# the unedited copy (control) and both edits. Expected: both edited loads
# are refused, by the size check (1332: "layout needs an object of 40
# bytes and the type's size is 48"), whose text is about the sizes, not
# about the attribute. Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_compile P6OFlat
    for target_attributes in none 5 6; do
        command cp -f "$work_dir/P6OFlat.moarvm" "$work_dir/P6OFlatLoaded.moarvm"
        [ $target_attributes = none ] || p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OFlatLoaded.moarvm" 2 flattened-to 0 $target_attributes 2>&1)"
        p6o_run "x10 flattened-to $target_attributes" use-flat.nqp
    done
}
p6o_run_all
