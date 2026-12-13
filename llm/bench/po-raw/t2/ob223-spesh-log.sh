#!/bin/sh
# P6opaque campaign, R30 (OB223): what the specialiser does with the
# multi-index ops. Each _i op of the six families 1000 times on a VMArray
# type object (ob-repro/P6O-OB223/multi-index-type-object.nqp, P6O_ROUNDS)
# on po-r-base with MVM_SPESH_BLOCKING=1 and MVM_SPESH_LOG; the lines of
# the log that name the op, counted, go to po-raw/t2/ob223/spesh-log.txt
# (the log itself, about 37 MB a run, is not kept).
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
record_file=$moarvm_dir/traces/llm/bench/po-raw/t2/ob223/spesh-log.txt
work_dir=$moarvm_dir/.superpowers/pb/po-t2/ob223/spesh-log
rm -rf "$work_dir"; mkdir -p "$work_dir" || exit 1
command cp -f "$moarvm_dir/traces/llm/bench/ob-repro/P6O-OB223/multi-index-type-object.nqp" "$work_dir/"
cd "$work_dir" || exit 1
echo "po-r-base at $(git -C "$moarvm_dir" rev-parse --short HEAD), $(date '+%F %T'), load $(cut -d' ' -f1 /proc/loadavg)" > "$record_file"
for op_name in atposnd_i atpos2d_i atpos3d_i bindposnd_i bindpos2d_i bindpos3d_i; do
    env LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/po-r-base/lib" MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$work_dir/spesh.log" \
        P6O_OP=$op_name P6O_ARRAY=vmarray P6O_ROUNDS=1000 \
        timeout 60 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m multi-index-type-object.nqp > "$work_dir/out.txt" 2>&1
    { echo "== $op_name: exit $?; $(head -1 "$work_dir/out.txt")"
      echo "   the log's lines that name the op, spaces squeezed, counted ($(wc -l < "$work_dir/spesh.log") lines in all):"
      grep " $op_name \|<$op_name>" "$work_dir/spesh.log" | sed -e 's/  */ /g' -e 's/r[0-9]*([0-9]*)/rN(V)/g' | sort | uniq -c
    } >> "$record_file"
    rm -f "$work_dir/spesh.log"
done
rm -rf "$work_dir"
