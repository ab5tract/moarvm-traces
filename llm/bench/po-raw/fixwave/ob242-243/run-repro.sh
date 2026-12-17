#!/bin/sh
# Runs repossess-change-type.nqp, one case per process, on the named prefixes
# under each spesh setting, and writes one line per run:
#   prefix, setting, case, exit status (128+N is signal N), the output
#   run-repro.sh <output file name, written beside this script> <prefix name>...
# (from elems-fix/run-repro.sh)
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
evidence_dir=/home/longwalker/.claude/jobs/141b3e12/tmp/ob242-243
runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
output_file=$evidence_dir/$1; shift
: > "$output_file"
cd "$moarvm_dir/.." || exit 1
for prefix_name in "$@"; do
    prefix=$moarvm_dir/.superpowers/pb/$prefix_name
    printf '# %s: %s\n' "$prefix_name" "$("$prefix/bin/moar" --version)" >> "$output_file"
    for setting in spesh nospesh; do
        for case_name in rebless.guard unmutated vmarray.to.vmarray vmhash.to.vmarray p6int.to.vmarray p6bigint.to.vmarray vmarray.to.p6opaque p6opaque.to.vmarray p6opaque.to.p6opaque; do
            case $setting in
                spesh)   run_output=$(OB241_CASE=$case_name LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_BLOCKING=1 timeout 60 "$runner" "$evidence_dir/repossess-change-type.nqp" 2>&1); exit_status=$? ;;
                nospesh) run_output=$(OB241_CASE=$case_name LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_DISABLE=1 timeout 60 "$runner" "$evidence_dir/repossess-change-type.nqp" 2>&1); exit_status=$? ;;
            esac
            printf '%s\t%s\t%s\texit %s\t%s\n' "$prefix_name" "$setting" "$case_name" "$exit_status" "$(printf '%s' "$run_output" | sed "/^ from /d" | tr "\n" "|" | sed "s,|*$,,")" >> "$output_file"
        done
    done
done
