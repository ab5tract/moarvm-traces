#!/bin/sh
# P6opaque campaign, Task 2: runs P6O-X11-get_bigint_offset/handler-sets.nqp
# (the value set in the CATCH) for the cases uncomposed and composed, with
# the specialiser (MVM_SPESH_BLOCKING=1, and that with MVM_JIT_DISABLE=1) and
# without (MVM_SPESH_DISABLE=1), on each prefix named.
#   handler-sets.sh <out file> <prefix>...
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe_dir=$moarvm_dir/traces/llm/bench/ob-repro/P6O-X11-get_bigint_offset
out_file=$1; shift
: > "$out_file"
for prefix in "$@"; do
  for setting in "MVM_SPESH_BLOCKING=1" "MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1" "MVM_SPESH_DISABLE=1"; do
    for case in uncomposed composed; do
      # shellcheck disable=SC2086
      output=$(cd "$probe_dir" && env P6O_CASE=$case $setting LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix/lib timeout 120 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m handler-sets.nqp 2>&1)
      status=$?
      printf '%s\t%s\t%s\texit %s\t%s\n' "$prefix" "$setting" "$case" "$status" "$(printf '%s' "$output" | tr '\n' '|')" >> "$out_file"
    done
  done
done
