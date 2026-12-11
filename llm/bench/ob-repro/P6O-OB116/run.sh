#!/bin/sh
# P6O-OB116/run.sh: OB116, P6opaque's box_u arm (P6opaque.c 2342-2376) turns box_u into sp_fastbox_bi[_ic], which reads the uint64 register as signed (interp.c 6362-6376, 6405-6421): a value of 2**63 or more becomes a negative big integer. Expected while OB116 is open: with the specialiser the edited file's boxes of 2**63 and 2**64 - 1 print -9223372036854775808 and -1; without it, the values; the unedited file prints the values on both settings (compose never makes the arm reachable).
#
# The unit and the program are P6O-X5's (P6OBigBox.nqp, use-bigbox.nqp):
# the crafted file is the int-box-to-uint edit of P6O-X5 (P6O-row.py: the
# row of P6OBigBox, whose one attribute is a P6bigint box target, gets the
# int box slot -1 and the uint box slot 0, one byte each). Cases: the
# unedited copy and the edited one, each with P6O_DO=box-u. Settings:
# spesh and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    command cp -f "$probe_dir/../P6O-X5/"*.nqp "$work_dir/"
    p6o_compile P6OBigBox
    for edit in none int-box-to-uint; do
        command cp -f "$work_dir/P6OBigBox.moarvm" "$work_dir/P6OBigBoxLoaded.moarvm"
        [ $edit = none ] || p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OBigBoxLoaded.moarvm" 1 int-box-to-uint 2>&1)"
        p6o_run "ob116 $edit" use-bigbox.nqp P6O_DO=box-u
    done
}
p6o_run_all
