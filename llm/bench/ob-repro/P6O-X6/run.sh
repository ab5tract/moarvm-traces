#!/bin/sh
# P6O-X6/run.sh: X6 (bind-type-object.nqp, cases concrete, int, num, str).
# Expected while X6 is open: no case is refused; int and num read the bytes
# after the type object; str reads a pointer from there and crashes
# (ASan: SEGV). Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in concrete int num str; do p6o_run "x6 $case_name" bind-type-object.nqp P6O_CASE=$case_name; done; }
p6o_run_all
