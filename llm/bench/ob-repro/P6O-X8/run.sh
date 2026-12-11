#!/bin/sh
# P6O-X8/run.sh: X8 (atomic-bigint.nqp, cases int and big). Expected while
# X8 is open: big is not refused; atomicinc returns the raw body
# (180388626431 = 41 << 32 | 0xFFFFFFFF) and the next unbox crashes
# (ASan: SEGV in P6bigint). Setting default.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in int big; do p6o_run "x8 $case_name" atomic-bigint.nqp P6O_CASE=$case_name; done; }
p6o_run_all
