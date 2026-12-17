#!/bin/sh
# Runs mixin-taken.nqp on the named prefixes under each spesh setting:
#   prefix, setting, exit status, the output
#   run-mixin.sh <output file name, written beside this script> <prefix name>...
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
        case $setting in
            spesh)   run_output=$(LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_BLOCKING=1 timeout 60 "$runner" "$evidence_dir/mixin-taken.nqp" 2>&1); exit_status=$? ;;
            nospesh) run_output=$(LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_DISABLE=1 timeout 60 "$runner" "$evidence_dir/mixin-taken.nqp" 2>&1); exit_status=$? ;;
        esac
        printf '%s\t%s\texit %s\t%s\n' "$prefix_name" "$setting" "$exit_status" "$(printf '%s' "$run_output" | sed "/^ from /d" | tr "\n" "|" | sed "s,|*$,,")" >> "$output_file"
    done
done
