#!/bin/sh
# Runs after-clear-probe.nqp (OB242) and type-object-in-slot.nqp (OB243) on
# the named prefixes, one case per process, and writes one line per run:
#   prefix, program, case, setting or use, exit status (128+N is signal N), the output
#   run-probes.sh <output file name, written beside this script> <prefix name>...
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
evidence_dir=/home/longwalker/.claude/jobs/141b3e12/tmp/ob242-243
runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
output_file=$evidence_dir/$1; shift
: > "$output_file"
cd "$moarvm_dir/.." || exit 1
record() {
    printf '%s\t%s\t%s\t%s\texit %s\t%s\n' "$1" "$2" "$3" "$4" "$5" "$(printf '%s' "$6" | sed "/^ from /d" | tr "\n" "|" | sed "s,|*$,,")" >> "$output_file"
}
for prefix_name in "$@"; do
    prefix=$moarvm_dir/.superpowers/pb/$prefix_name
    printf '# %s: %s\n' "$prefix_name" "$("$prefix/bin/moar" --version)" >> "$output_file"
    for target in holder bigint later-row; do
        for use in read exit; do
            run_output=$(PROBE_TARGET=$target PROBE_USE=$use LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_DISABLE=1 timeout 60 "$runner" "$evidence_dir/after-clear-probe.nqp" 2>&1); exit_status=$?
            record "$prefix_name" ob242 "$target" "$use" "$exit_status" "$run_output"
        done
    done
    for case_name in typeobject.vmarray typeobject.vmhash typeobject.p6opaque typeobject.other.vmarray typeobject.other.p6opaque; do
        for setting in spesh nospesh; do
            case $setting in
                spesh)   run_output=$(OB243_CASE=$case_name LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_BLOCKING=1 timeout 60 "$runner" "$evidence_dir/type-object-in-slot.nqp" 2>&1); exit_status=$? ;;
                nospesh) run_output=$(OB243_CASE=$case_name LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_DISABLE=1 timeout 60 "$runner" "$evidence_dir/type-object-in-slot.nqp" 2>&1); exit_status=$? ;;
            esac
            record "$prefix_name" ob243 "$case_name" "$setting" "$exit_status" "$run_output"
        done
    done
done
