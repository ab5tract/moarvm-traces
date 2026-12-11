#!/bin/sh
# P6O-OB67/run.sh: OB67 (replaced-body-container.nqp). Expected while OB67
# is open: after the rebless getattr reads new, and decont, atomicload and
# the specialised decont read the container itself (the stale inline
# value). Settings: spesh
# and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() { p6o_run "ob67" replaced-body-container.nqp; }
p6o_run_all
