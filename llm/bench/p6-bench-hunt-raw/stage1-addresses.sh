#!/bin/sh
# stage1-addresses.sh HUNT_DIR: what the fast and slow processes of one build
# depend on. Per kind, 16 processes a side (control p6-c-base, head
# p6-n-base) with address randomisation off (`setarch -R`), then with it on
# and the environment 1,000 and 3,000 bytes larger (the stack starts lower).
# Counters: cycles, instructions and three front-end events.
hunt_dir=$1
modes=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/p6-bench-hunt-raw/modes.py
events=cycles:u,instructions:u,bp_l1_btb_correct:u,bp_dyn_ind_pred:u,de_dis_uop_queue_empty_di0:u
for kind in attr_s_read attr_n32_bind; do
    python3 "$modes" "$hunt_dir/noaslr-$kind" "$kind" 16 "$events" --no-aslr > "$hunt_dir/noaslr-$kind.out" 2>&1
    python3 "$modes" "$hunt_dir/pad1000-$kind" "$kind" 16 "$events" --env-pad=1000 > "$hunt_dir/pad1000-$kind.out" 2>&1
    python3 "$modes" "$hunt_dir/pad3000-$kind" "$kind" 16 "$events" --env-pad=3000 > "$hunt_dir/pad3000-$kind.out" 2>&1
done
echo "$(date '+%F %T') addresses done" >> "$hunt_dir/stage1-groups.log"
