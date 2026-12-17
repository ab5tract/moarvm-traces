#!/bin/sh
# Runs after-clear-probe.nqp on the named prefixes: each target, read after
# the refusal or just ended. One line per run:
#   prefix, target, use, exit status (128+N is signal N), the output
#   run-probe.sh <output file name, written beside this script> <prefix name>...
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
evidence_dir=/home/longwalker/.claude/jobs/141b3e12/tmp/ob241
runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
output_file=$evidence_dir/$1; shift
: > "$output_file"
cd "$moarvm_dir/.." || exit 1
for prefix_name in "$@"; do
    prefix=$moarvm_dir/.superpowers/pb/$prefix_name
    printf '# %s: %s\n' "$prefix_name" "$("$prefix/bin/moar" --version)" >> "$output_file"
    for target in holder bigint; do
        for use in read exit; do
            run_output=$(PROBE_TARGET=$target PROBE_USE=$use LD_LIBRARY_PATH=$prefix/lib MVM_SPESH_DISABLE=1 timeout 60 "$runner" "$evidence_dir/after-clear-probe.nqp" 2>&1); exit_status=$?
            printf '%s\t%s\t%s\texit %s\t%s\n' "$prefix_name" "$target" "$use" "$exit_status" "$(printf '%s' "$run_output" | sed "/^ from /d" | tr "\n" "|" | sed "s,|*$,,")" >> "$output_file"
        done
    done
done
