#!/bin/sh
# P6O-L/run.sh: L, a flattened attribute whose type is not inlineable,
# read into the second STable of a repossession (the read-aside STable has
# size 0, so the size check of P6opaque.c 1332 that refuses X10's rows is
# skipped, and the first pass's 0 bytes become the row's size).
#
# By reading, L and X10 are one root cause (the first pass never asks
# inlineable) and L does not arise: the exchange compares the flattened
# STables by identity (serialization.c p6opaque_layout_differs 2711-2713)
# and refuses the row, except where the held STable has no REPR data
# (repossessed_layout_differs returns 0, 2751-2752), which is OB81's stub,
# and OB78's fix empties that stub (P6O-OB81: the repossession is refused
# at the stub). What this probe runs is the fresh-STable half: X10's unit,
# program and edits (P6O-row.py flattened-to 0 5 and 0 6, P6O-X10's
# header), so that the record of L shows the reader's answer to the row
# itself. Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    command cp -f "$probe_dir/../P6O-X10/"*.nqp "$work_dir/"
    p6o_compile P6OFlat
    for target_attributes in 5 6; do
        command cp -f "$work_dir/P6OFlat.moarvm" "$work_dir/P6OFlatLoaded.moarvm"
        p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OFlatLoaded.moarvm" 2 flattened-to 0 $target_attributes 2>&1)"
        p6o_run "l flattened-to $target_attributes" use-flat.nqp
    done
}
p6o_run_all
