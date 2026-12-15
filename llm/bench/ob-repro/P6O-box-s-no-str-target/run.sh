#!/bin/sh
# P6O-box-s-no-str-target/run.sh: a box_s into a type that cannot box a
# string, paired by the specialiser with its unbox_s or decont_s (found by
# the review of OB225's two optimize.c commits; po-spesh.md section 12).
# optimize.c box_keeps_value says yes for a str box of any type without a
# container spec, known or not, and does not ask whether the type can box
# a string; try_eliminate_box_unbox_pair then turns the unbox_s or decont_s
# into a set of the boxed string and deletes the box once it has no user.
# Unspecialised, the box_s throws in the REPR's set_str.
#
# That is OB233, facet a, fixed in the C since MoarVM d652a39bc (po-spesh.md
# section 13; its comment on CStr d82d6761b): box_keeps_value says yes for
# a str box only into a known type that boxes a string, so these pairs
# stay and the box throws. Facet b, the box that nobody reads, is open,
# register only (author 2026-12-15): MVM_spesh_eliminate_dead_ins deletes
# every unused :pure instruction, a box_* among them. The outputs before
# the fix are kept as out-4c15b2a89/.
#
# box-s-no-str-target.nqp: eight routines (unbox_s and decont_s of a box_s
# into a P6int, a P6num, a P6opaque with an int box target and a P6opaque
# without attributes), four controls whose pair is still removed (the same
# into a P6str and into a P6opaque with a str box target), six for CStr
# (its pair stays: its set_str throws for a string UTF-8 cannot encode and
# for a null string; the addendum of section 13), one control beside
# them (a null string into a P6str) and two with a box that nobody reads;
# one routine a process, named by PROBE_CASE.
#
# Prefixes po-f-base, po-c-base, po-o-base; settings spesh
# (MVM_SPESH_BLOCKING=1) and nospesh (MVM_SPESH_DISABLE=1). Outputs in out/
# (P6O-lib.sh's form). Then, per prefix, what the specialiser's log says of
# the routines (MVM_SPESH_LOG, MVM_SPESH_BLOCKING=1): the box, unbox and
# decont instructions before optimization and the instructions after it, in
# out/spesh-log.<prefix>.txt. The whole logs are not kept.
#   run.sh SCRATCH_DIR
probe_dir=$(cd "$(dirname "$0")" && pwd)
scratch_dir=${1:?usage: run.sh SCRATCH_DIR}
P6O_PREFIXES=${P6O_PREFIXES:-po-f-base po-c-base po-o-base}
. "$probe_dir/../P6O-lib.sh"
routines="unbox_p6int decont_p6int unbox_p6num decont_p6num unbox_opaque_int decont_opaque_int unbox_opaque_plain decont_opaque_plain unbox_p6str decont_p6str unbox_opaque_str decont_opaque_str unbox_cstr decont_cstr unbox_cstr_nul unbox_cstr_surrogate decont_cstr_surrogate unbox_cstr_null unbox_p6str_null unused_box_s_p6int unused_box_i_p6str"
probe_cases() {
    for routine in $routines; do
        p6o_run "$routine" box-s-no-str-target.nqp PROBE_CASE=$routine
    done
}
p6o_run_all

mkdir -p "$scratch_dir" || exit 1
for prefix_name in $p6o_prefixes; do
    output_file=$out_dir/spesh-log.$prefix_name.txt
    : > "$output_file"
    for routine in $routines; do
        log=$scratch_dir/$prefix_name.$routine.spesh.log
        rm -f "$log"
        # shellcheck disable=SC2086
        ( cd "$probe_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$log" PROBE_CASE=$routine \
            timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=4G "$ordinary_nqp_bin" box-s-no-str-target.nqp > "$scratch_dir/$prefix_name.$routine.out" 2>&1 )
        echo "-- $routine (exit $?)" >> "$output_file"
        awk -v routine="$routine" '
            $0 ~ "^(Observed type|Certain) specialization of \x27" routine "\x27" { heading = $0; sub(/ \(cuid.*/, "", heading); next }
            $0 ~ "^Specialization of \x27" routine "\x27" { inside = 1; before = 0; after = 0; found = 1; print "   " heading; next }
            inside && /^Before:/ { before = 1; next }
            inside && /^After:/ { before = 0; after = 1; next }
            inside && /^Specialization took/ { inside = 0; next }
            inside && /^JIT was/ { next }
            inside && before && /^ +(box_[iuns]|unbox_[iuns]|decont_[iuns]|decont) / { sub(/^ +/, "      before: "); print; next }
            inside && after && /^ +(box_[iuns]|unbox_[iuns]|decont_[iuns]|decont|set|const_s|sp_[a-z0-9_]+|return_[a-z]+) / { sub(/^ +/, "      after:  "); print; next }
            END { if (!found) print "   no specialization of it in the log" }
        ' "$log" | sed -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' >> "$output_file"
        rm -f "$log"
    done
done
