#!/bin/sh
# stage2-counters.sh HUNT_DIR: the two kinds, one process per kind, on all
# five builds (control, head, and the three diagnostic builds), 12 processes
# a build, the builds taking turns; two groups of counters per kind, each
# cycles and instructions and three more events (not multiplexed).
hunt_dir=$1
modes=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/p6-bench-hunt-raw/modes.py
sides=p6-c-base,p6-n-base,p6-q-base,p6-r-base,p6-p-base
base=cycles:u,instructions:u
for kind in attr_s_read attr_n32_bind; do
    python3 "$modes" "$hunt_dir/five-front-$kind" "$kind" 12 "$base,bp_l1_btb_correct:u,ic_oc_mode_switch.ic_oc_mode_switch:u,de_dis_uop_queue_empty_di0:u" --sides=$sides > "$hunt_dir/five-front-$kind.out" 2>&1
    python3 "$modes" "$hunt_dir/five-store-$kind" "$kind" 12 "$base,ls_stlf:u,ls_bad_status2.stli_other:u,bp_dyn_ind_pred:u" --sides=$sides > "$hunt_dir/five-store-$kind.out" 2>&1
done
echo "$(date '+%F %T') five builds done" >> "$hunt_dir/stage1-groups.log"
