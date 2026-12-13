#!/bin/sh
# P6O-OB221/run.sh: OB221 (atomic-type-object.nqp, cases cas-uncomposed,
# bind-class, cas-class, bind-neighbour, int-ref, plain, concrete).
# Expected while OB221 is open: no atomic case is refused for the type
# object's sake (cas-uncomposed gets the uncomposed text after the read);
# the stores go past the type object or to a wild address (a crash, under
# AddressSanitizer a SEGV report). Expected once fixed: every atomic case
# on a type object refused with the text getattr and bindattr have
# ("Cannot bind attributes in a ... type object", "Cannot look up
# attributes in a ... type object"); plain and concrete unchanged.
# Settings spesh and nospesh (the ops are not lowered by the specialiser
# and have no JIT form; both are run to show it).
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_PREFIXES=${P6O_PREFIXES:-po-r-base po-r-asan}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in cas-uncomposed bind-class cas-class bind-neighbour int-ref plain concrete; do p6o_run "ob221 $case_name" atomic-type-object.nqp P6O_CASE=$case_name; done; }
p6o_run_all
