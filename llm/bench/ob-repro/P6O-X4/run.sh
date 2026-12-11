#!/bin/sh
# P6O-X4/run.sh: X4, P6opaque's unbox_u/decont_u arm (P6opaque.c 2510-2565) turns unbox_u into sp_p6oget_bi, which reads the P6bigint body as signed (interp.c 6245-6254), and folds a known value to its magnitude (2530-2536, not reached here: the box is no constant). Expected while X4 is open: with the specialiser the edited file's unbox of 2**63 and 2**64 - 1 throws 'Cannot unbox 64 bit wide bigint into native integer', and of -2**70 throws with '71 bit wide' where P6bigint's get_uint throws 'Cannot unbox negative bigint into native unsigned integer'; without it, the values and get_uint's refusal.
#
# The unit and the program are P6O-X5's (P6OBigBox.nqp, use-bigbox.nqp):
# the crafted file is the int-box-to-uint edit of P6O-X5 (P6O-row.py: the
# row of P6OBigBox, whose one attribute is a P6bigint box target, gets the
# int box slot -1 and the uint box slot 0, one byte each). Cases: the
# unedited copy and the edited one, each with P6O_DO=unbox-u. Settings:
# spesh and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    command cp -f "$probe_dir/../P6O-X5/"*.nqp "$work_dir/"
    p6o_compile P6OBigBox
    for edit in none int-box-to-uint; do
        command cp -f "$work_dir/P6OBigBox.moarvm" "$work_dir/P6OBigBoxLoaded.moarvm"
        [ $edit = none ] || p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OBigBoxLoaded.moarvm" 1 int-box-to-uint 2>&1)"
        p6o_run "x4 $edit" use-bigbox.nqp P6O_DO=unbox-u
    done
}
p6o_run_all
