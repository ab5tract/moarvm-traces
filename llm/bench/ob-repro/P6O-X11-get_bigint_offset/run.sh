#!/bin/sh
# P6O-X11-get_bigint_offset/run.sh: X11 at MVM_p6opaque_get_bigint_offset
# (uncomposed-bool.nqp, cases composed and uncomposed). Expected while it
# is open: with the specialiser, the uncomposed case crashes on the
# specialiser's thread (ASan: SEGV in MVM_p6opaque_get_bigint_offset from
# optimize_bigint_bool_op, a NULL REPR data); without it, every call throws
# in the try. The composed case crashes with the specialiser too, in the
# specialised code (sp_bool_I of a type object: a new candidate, X13 of
# po-interlude.md); a third case runs it with MVM_JIT_DISABLE=1, where the
# interpreter's sp_bool_I faults. Settings: spesh and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in composed uncomposed; do p6o_run "x11 get_bigint_offset $case_name" uncomposed-bool.nqp P6O_CASE=$case_name; done
    p6o_run "x13 composed without the JIT" uncomposed-bool.nqp P6O_CASE=composed MVM_JIT_DISABLE=1; }
p6o_run_all
