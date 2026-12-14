#!/bin/sh
# P6O-decont-container/run.sh: found by Task 5 of the P6opaque campaign
# (po-spesh.md, "A defect of the C's hook"). decont_s and decont_n of a
# P6opaque container (value_desc_cont) that has a str and a num box target
# of its own. Without the specialiser both are the container's fetch: held
# and 99.5. With the C's hook the specialised decont reads the type's own
# box target: own and 7.5. With the Zig hook, which leaves the decont of a
# container type as it is: held and 99.5.
# decont-container-p6str.nqp is the sibling asked of the P6 family's hook:
# a P6str type with the code_pair container spec. It reads held in every
# setting on both prefixes: not reproduced there by this program.
# Prefixes: po-c-base (P6opaque is C) and po-o-base (P6opaque is Zig), both
# at the commit po-spesh.md names. Settings: spesh and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_PREFIXES=${P6O_PREFIXES:-po-c-base po-o-base}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_run "p6opaque-container" decont-container-box.nqp
    p6o_run "p6str-container" decont-container-p6str.nqp
}
p6o_run_all
