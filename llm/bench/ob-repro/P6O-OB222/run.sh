#!/bin/sh
# P6O-OB222/run.sh: OB222 (atomic-array-type-object.nqp, cases pos-vmarray,
# pos-multidim, nd-vmarray, nd-multidim, plain, concrete, nd-store). Expected while
# OB222 is open: no atomic case is refused for the type object's sake (an
# answer read from the memory after the type object, "Index out of bounds
# in atomic operation on array", or a crash). Expected once fixed: every
# atomic case on a type object refused with the text of a read through the
# reference ("atpos_i requires a concrete object (got a ... type object
# instead)"; "atposnd_i ..." for a multi-dimensional reference); concrete
# unchanged. The case nd-store is OB223's (a write through bindposnd_i into
# a type object), which OB222's fix does not change. Settings spesh and
# nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_PREFIXES=${P6O_PREFIXES:-po-r-base po-r-asan}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in pos-vmarray pos-multidim nd-vmarray nd-multidim plain concrete nd-store; do p6o_run "ob222 $case_name" atomic-array-type-object.nqp P6O_CASE=$case_name; done; }
p6o_run_all
