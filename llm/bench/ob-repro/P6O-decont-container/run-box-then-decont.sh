#!/bin/sh
# P6O-decont-container/run-box-then-decont.sh: the box/unbox elimination
# as a further site of OB225 (po-spesh.md section 10, P1 of the review of
# OB225's siblings). optimize.c post_inline_visit_bb (2714-2725) hands
# every box_X to try_eliminate_box_unbox_pair with decont_X as well as
# unbox_X; a decont_X of the box's result becomes a set of the boxed value
# whenever box_keeps_value (2599-2634) says the box keeps the value, which
# asked nothing of a container spec until f398ebefa (the fix of this site:
# no for a known type with a container spec). The decline in the REPR
# hooks (p6/shared.zig decontIsAFetch) is not on this path.
#
# box-then-decont.nqp: P6int (int, uint), P6num and P6str types with the
# code_pair container spec.
# box-then-decont-p6opaque.nqp: P6opaque types with the code_pair
# container spec and an int, num or str box target.
# box-then-decont-unknown-type.nqp (since the fix of the site, f398ebefa,
# po-spesh.md section 11): the P6 family's four again, each routine's type
# an outer lexical that alternates between two container types, so the
# box instruction's type operand has no facts and box_keeps_value cannot
# ask the type for its container spec.
#
# The line numbers above are optimize.c's before f398ebefa. Since
# 01f6c438a (a decont_X user is removed only when the box's type is
# known) and 143455958 (the same, said with a flag), post_inline_visit_bb's
# box arms are 2730-2741, known_box_type 2595-2604, box_keeps_value
# 2617-2644 and try_eliminate_box_unbox_pair 2645-2674.
#
# Since 0bbe7c736 the C hooks leave the decont of a container type too
# (po-spesh.md section 12): the decont that the elimination now leaves is
# no longer lowered by a C hook, and all three programs read held on the
# three prefixes. out-f398ebefa/ and out-01f6c438a/ have the outputs of
# the steps before.
#
# Prefixes po-f-base, po-c-base, po-o-base; settings spesh
# (MVM_SPESH_BLOCKING=1) and nospesh (MVM_SPESH_DISABLE=1). Outputs in
# out/box-then-decont/ (P6O-lib.sh's form). Then, per prefix, what the
# specialiser's log says of the four routines of each program
# (MVM_SPESH_LOG, MVM_SPESH_BLOCKING=1): the box and decont instructions
# before optimization, the instructions after it, and the facts of the
# box's result register (DeadWriter once the box is gone), in
# out/box-then-decont/spesh-log.<prefix>.txt. The whole logs are not kept.
#   run-box-then-decont.sh SCRATCH_DIR
probe_dir=$(cd "$(dirname "$0")" && pwd)
scratch_dir=${1:?usage: run-box-then-decont.sh SCRATCH_DIR}
P6O_PREFIXES=${P6O_PREFIXES:-po-f-base po-c-base po-o-base}
P6O_OUT_DIR=$probe_dir/out/box-then-decont
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_run "p6family-box-then-decont" box-then-decont.nqp
    p6o_run "p6opaque-box-then-decont" box-then-decont-p6opaque.nqp
    p6o_run "unknown-type-box-then-decont" box-then-decont-unknown-type.nqp
}
p6o_run_all

mkdir -p "$scratch_dir" || exit 1
for prefix_name in $p6o_prefixes; do
    output_file=$out_dir/spesh-log.$prefix_name.txt
    : > "$output_file"
    for program in box-then-decont box-then-decont-p6opaque box-then-decont-unknown-type; do
        log=$scratch_dir/$prefix_name.$program.spesh.log
        rm -f "$log"
        # shellcheck disable=SC2086
        ( cd "$probe_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$log" \
            timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=4G "$ordinary_nqp_bin" "$program.nqp" > "$scratch_dir/$prefix_name.$program.out" 2>&1 )
        echo "==== $program.nqp (exit $?)" >> "$output_file"
        for routine in box_decont_i box_decont_u box_decont_n box_decont_s; do
            echo "-- $routine" >> "$output_file"
            awk -v routine="$routine" '
                $0 ~ "^(Observed type|Certain) specialization of \x27" routine "\x27" { heading = $0; sub(/ \(cuid.*/, "", heading); next }
                $0 ~ "^Specialization of \x27" routine "\x27" { inside = 1; before = 0; after = 0; found = 1; print "   " heading; next }
                inside && /^Before:/ { before = 1; next }
                inside && /^After:/ { before = 0; after = 1; next }
                inside && /^Specialization took/ { inside = 0; next }
                inside && /^JIT was/ { next }
                inside && before && /^ +(box_[iuns]|decont_[iuns]) / { sub(/^ +/, "      before: "); print; next }
                inside && after && /^ +(box_[iuns]|decont_[iuns]|set|sp_[a-z0-9_]+|return_[a-z]+) / { sub(/^ +/, "      after:  "); print; next }
                inside && after && /KBx/ { sub(/^ +/, "      facts   "); print }
                END { if (!found) print "   no specialization of it in the log" }
            ' "$log" | sed -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' >> "$output_file"
        done
        rm -f "$log"
    done
done
