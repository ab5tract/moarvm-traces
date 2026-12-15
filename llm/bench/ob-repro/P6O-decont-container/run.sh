#!/bin/sh
# P6O-decont-container/run.sh: OB225, found by Task 5 of the P6opaque
# campaign (po-spesh.md section 5 and "Fix wave after the review").
#
# decont-container-box.nqp: decont_s and decont_n of a P6opaque container
# (value_desc_cont) that has a str and a num box target of its own.
# Without the specialiser both are the container's fetch: held and 99.5.
# With the C's hook the specialised decont reads the type's own box
# target: own and 7.5. With the Zig hook, which leaves the decont of a
# container type as it is: held and 99.5.
#
# decont-container-p6family.nqp: the siblings in the P6 family's hooks, on
# P6int, P6num and P6str types with the code_pair container spec, the
# operand read from a lexical, from a call and from a list, in two rounds.
# Specialised, the lexical shape reads the box's own value with the C
# hooks (po-f-base). The Zig ports did the same until 73015a25d
# (out-8d4f9bac0/ has the outputs of the three prefixes before that, C and
# Zig alike); since then, by the author's ruling of 2026-12-14, they leave
# the decont to the fetch and read held everywhere (po-c-base, po-o-base;
# po-spesh.md section 9).
#
# decont-container-p6str.nqp: the first form of the sibling's probe, the
# container as an ARGUMENT. It reads held in every setting, because the
# statistics give no type for an argument whose container's fetch may run
# code (spesh/stats.c incomplete_type_tuple): the routine gets a
# specialization without types and the decont is not handed to the hook.
#
# other-specs.nqp: why code_pair is the spec the sibling's probe uses. The
# two other specs the VM has cannot usefully sit on a P6str or P6int type:
# value_desc_cont's configuration refuses a type that is not a P6opaque
# (after setcontspec has already made the type a container: OB226), and
# native_ref is accepted but its fetch refuses the box (OB227). The two
# have a probe of their own, ../P6O-contspec-setup/.
#
# Since 0bbe7c736 the C hooks leave the decont of a container type to the
# fetch too (the author's ruling of 2026-12-15; po-spesh.md section 12):
# every program reads held, and 99.5, in every setting on the three
# prefixes. out-73015a25d/ has the outputs before that (the C hooks' own
# and 7.5 on po-f-base, and for the P6opaque program on po-c-base).
#
# Prefixes: po-f-base (every REPR is C), po-c-base (P6opaque is C, the P6
# family is Zig) and po-o-base (P6opaque is Zig too). Settings: spesh
# (MVM_SPESH_BLOCKING=1) and nospesh. spesh-log.sh has what the
# specialiser's log says of the routines.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_PREFIXES=${P6O_PREFIXES:-po-f-base po-c-base po-o-base}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_run "p6opaque-container" decont-container-box.nqp
    p6o_run "p6family-container" decont-container-p6family.nqp
    p6o_run "p6str-container-as-argument" decont-container-p6str.nqp
    p6o_run "other-specs" other-specs.nqp
}
p6o_run_all
