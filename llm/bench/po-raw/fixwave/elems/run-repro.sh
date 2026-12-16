#!/bin/sh
# Runs continuation-elems.nqp, one case per process, on the named prefixes
# under each spesh setting, and writes one line per run:
#   prefix, setting, case, exit status (128+N is signal N), the output
#   run-repro.sh <output file name, written beside this script> <prefix name>...
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
evidence_dir=/home/longwalker/.claude/jobs/141b3e12/tmp/elems-fix
runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
output_file=$evidence_dir/$1; shift
: > "$output_file"
cd "$moarvm_dir/.." || exit 1
for prefix_name in "$@"; do
    prefix=$moarvm_dir/.superpowers/pb/$prefix_name
    printf '# %s: %s\n' "$prefix_name" "$("$prefix/bin/moar" --version)" >> "$output_file"
    for setting in spesh nospesh; do
        for case_name in direct delegate.positional delegate.associative compose.protocol compose.parents compose.attributes splice.source all; do
            case $setting in
                spesh)   run_output=$(ELEMS_CASE=$case_name LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_BLOCKING=1 timeout 60 "$runner" "$evidence_dir/continuation-elems.nqp" 2>&1); exit_status=$? ;;
                nospesh) run_output=$(ELEMS_CASE=$case_name LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_DISABLE=1 timeout 60 "$runner" "$evidence_dir/continuation-elems.nqp" 2>&1); exit_status=$? ;;
            esac
            printf '%s\t%s\t%s\texit %s\t%s\n' "$prefix_name" "$setting" "$case_name" "$exit_status" "$(printf '%s' "$run_output" | tr '\n' '|')" >> "$output_file"
        done
    done
done
