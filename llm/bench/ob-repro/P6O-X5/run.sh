#!/bin/sh
# P6O-X5/run.sh: X5, the reader's check of a box slot (P6opaque.c
# deserialize_repr_data 1505-1519) asks only that the slot is a flattened
# attribute, not that its type boxes what compose would have made it the
# box target of (863-885: the boxed primitive of the attribute's storage
# spec chooses the slot).
#
# The crafted files: P6OBigBox.moarvm compiled by the prefix's runner,
# copied to P6OBigBoxLoaded.moarvm, and edited by P6O-row.py:
#   int-box-to-uint  the row of P6OBigBox (1 attribute, a P6bigint box
#                    target in the int box slot 0): the int box slot
#                    becomes -1 and the uint box slot 0, a P6bigint as the
#                    uint box target, which compose never makes
#   uint-box-to-int  the row of P6OUintBox (2 attributes, a uint box
#                    target in the uint box slot 0): the uint box slot
#                    becomes -1 and the int box slot 0, an unsigned P6int
#                    as the int box target
# Each is one byte per slot, the file keeps its length. Cases: the unedited
# copy and each edit, then box-u (OB116), unbox-u (X4) or box-i.
# Expected while X5 is open: both edited files load without an exception.
# P6O-OB116 and P6O-X4 run the same unit and program (this directory's).
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_compile P6OBigBox
    for edit in none int-box-to-uint uint-box-to-int; do
        command cp -f "$work_dir/P6OBigBox.moarvm" "$work_dir/P6OBigBoxLoaded.moarvm"
        case $edit in
            int-box-to-uint) p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OBigBoxLoaded.moarvm" 1 int-box-to-uint 2>&1)"; action=box-u ;;
            uint-box-to-int) p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OBigBoxLoaded.moarvm" 2 uint-box-to-int 2>&1)"; action=box-i ;;
            *) action=box-i ;;
        esac
        p6o_run "x5 $edit" use-bigbox.nqp P6O_DO=$action
    done
}
p6o_run_all
