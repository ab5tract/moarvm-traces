#!/bin/sh
# P6O-X11-box/run.sh: X11 at the site this directory names, run with the
# uncomposed type object of P6O-X11-box/uncomposed-type.nqp (its header),
# cases: unbox_i unbox_n unbox_s unbox_u box_i. Expected: every case throws before the box function (the interpreter's and reprconv's concreteness checks; allocate's 'must compose'): not reproduced. Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    command cp -f "$probe_dir/../P6O-X11-box/uncomposed-type.nqp" "$work_dir/"
    for case_name in unbox_i unbox_n unbox_s unbox_u box_i; do p6o_run "x11 $case_name" uncomposed-type.nqp P6O_CASE=$case_name; done
}
p6o_run_all
