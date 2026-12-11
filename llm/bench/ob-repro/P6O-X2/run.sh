#!/bin/sh
# P6O-X2/run.sh: X2 (atomic-object.nqp, cases reference, narrow, cas, str).
# Expected while X2 is open: the stores into flattened attributes are not
# refused; narrow and cas change b and c; str reads something that is no
# string (or crashes). Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in reference narrow cas str; do p6o_run "x2 $case_name" atomic-object.nqp P6O_CASE=$case_name; done; }
p6o_run_all
