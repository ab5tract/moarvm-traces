#!/bin/sh
# P6O-X7/run.sh: X7 (num32-box.nqp). Expected while X7 is open: with the
# specialiser, the num32 box of 1.5 reads 0 through getattr_n, and the
# num32 holding 2.5 unboxes to a value near 5e-315; without it 1.5 and 2.5;
# the num64 box is right on both settings. Settings: spesh and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() { p6o_run "x7" num32-box.nqp; }
p6o_run_all
