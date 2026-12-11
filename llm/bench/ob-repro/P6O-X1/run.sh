#!/bin/sh
# P6O-X1/run.sh: X1 (can-box.nqp). Expected while X1 is open: P6OIntUint
# answers int 0, num 2; P6OIntUintNum int 0, num 0, str 4; the types with
# one box target answer int 1. The specialiser does not matter (setting
# default).
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { p6o_run "x1" can-box.nqp; }
p6o_run_all
