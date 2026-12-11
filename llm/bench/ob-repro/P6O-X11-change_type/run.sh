#!/bin/sh
# P6O-X11-change_type/run.sh: X11 at the site this directory names, run with the
# uncomposed type object of P6O-X11-box/uncomposed-type.nqp (its header),
# cases: rebless rebless-uncomposed-mixin. Expected: rebless to the type object throws 'is not a mixin type'; to an uncomposed mixin 'must compose ... before using change_type' (1756-1758): not reproduced. Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    command cp -f "$probe_dir/../P6O-X11-box/uncomposed-type.nqp" "$work_dir/"
    for case_name in rebless rebless-uncomposed-mixin; do p6o_run "x11 $case_name" uncomposed-type.nqp P6O_CASE=$case_name; done
}
p6o_run_all
