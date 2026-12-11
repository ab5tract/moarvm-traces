#!/bin/sh
# P6O-X3/run.sh: X3 (delegates.nqp, its six cases). Expected while X3 is
# open: every case but bound ends in a segmentation fault (exit 139, under
# timeout's report; ASan: SEGV in the delegate function). Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in bound push-unbound push-autoviv elems-unbound atkey-unbound push-typeobject; do p6o_run "x3 $case_name" delegates.nqp P6O_CASE=$case_name; done; }
p6o_run_all
