#!/bin/sh
# P6O-decont-container/spesh-log.sh: what the specialiser's log says of the
# probes' routines, per prefix (MVM_SPESH_BLOCKING=1, MVM_SPESH_LOG).
# Writes out/spesh-log.<prefix>.txt: for each routine that holds a decont,
# every specialization the log has of it: its heading ("Observed type
# specialization", by the types seen, or "Certain specialization", without
# types), then from the graph after optimization the instructions that
# fetch the operand, guard it and decont it (the hook's comment stands on a
# lowered one), and the facts of every register known to be concrete with
# an unnamed type (the probes' container types have no name; "(type: )").
# The whole logs are not kept (10 MB each).
#   spesh-log.sh SCRATCH_DIR [PREFIX ...]
ulimit -c 0
probe_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
scratch_dir=$1; shift
prefixes=${*:-po-f-base po-c-base po-o-base}
mkdir -p "$scratch_dir" "$probe_dir/out" || exit 1
for prefix_name in $prefixes; do
    output_file=$probe_dir/out/spesh-log.$prefix_name.txt
    : > "$output_file"
    for program in decont-container-box decont-container-p6family decont-container-p6str; do
        log=$scratch_dir/$prefix_name.$program.spesh.log
        rm -f "$log"
        ( cd "$probe_dir" && systemd-run --user --scope -q -p MemoryMax=4G \
            env -i HOME="$HOME" PATH="$PATH" LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$prefix_name/lib" MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$log" \
            timeout 300 "$nqp" "$program.nqp" > "$scratch_dir/$prefix_name.$program.out" 2>&1 )
        echo "==== $program.nqp (exit $?)" >> "$output_file"
        case $program in
            decont-container-box) routines="decont_s_once decont_n_once" ;;
            decont-container-p6family) routines="lexical_i called_i listed_i lexical_u called_u listed_u lexical_n called_n listed_n lexical_s called_s listed_s" ;;
            decont-container-p6str) routines="decont_s_once" ;;
        esac
        for routine in $routines; do
            echo "-- $routine" >> "$output_file"
            awk -v routine="$routine" '
                $0 ~ "^(Observed type|Certain) specialization of \x27" routine "\x27" { heading = $0; sub(/ \(cuid.*/, "", heading); next }
                $0 ~ "^Specialization of \x27" routine "\x27" { inside = 1; after = 0; found = 1; print "   " heading; next }
                inside && /^After:/ { after = 1; next }
                inside && /^Specialization took/ { inside = 0; next }
                inside && after && /^ +(sp_getarg_o|sp_getlex_o|sp_getlexvia_o|atpos_o|sp_guard[a-z]*|decont_[iuns]|sp_get_[a-z0-9]+|sp_p6oget_[a-z0-9]+) / { sub(/^ +/, "      "); print; next }
                inside && after && /Concr \(type: \)/ { sub(/^ +/, "      facts "); print }
                END { if (!found) print "   no specialization of it in the log" }
            ' "$log" | sed -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' >> "$output_file"
        done
        rm -f "$log"
    done
done
