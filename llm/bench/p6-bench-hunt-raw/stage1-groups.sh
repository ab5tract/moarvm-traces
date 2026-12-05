#!/bin/sh
# stage1-groups.sh HUNT_DIR STEP...: Stage 1 of the benchmark hunt on the two
# builds of record (control p6-c-base, head p6-n-base), one process per kind
# (modes.py). Steps:
#   thp-off        the two kinds with transparent huge pages off for the
#                  process, 24 processes a side
#   groups-KIND    eight groups of counters for KIND, 16 processes a side
#                  each. Every group has cycles and instructions and three
#                  more hardware events: five at once is what this machine
#                  counts without multiplexing (a first attempt with six read
#                  83 percent in perf's coverage field and was stopped; its
#                  one finished directory is kept as mux-storeload-*).
#   record-KIND    perf record -e cycles:u, 8 processes a side
hunt_dir=$1; shift
modes=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/p6-bench-hunt-raw/modes.py
base=cycles:u,instructions:u
for step in "$@"; do
    case $step in
        thp-off)
            for kind in attr_s_read attr_n32_bind; do
                python3 "$modes" "$hunt_dir/thp-off-$kind" "$kind" 24 "$base,page-faults:u" --thp-off > "$hunt_dir/thp-off-$kind.out" 2>&1
            done ;;
        groups-*)
            kind=${step#groups-}
            while read -r group events; do
                python3 "$modes" "$hunt_dir/g-$group-$kind" "$kind" 16 "$base,$events" > "$hunt_dir/g-$group-$kind.out" 2>&1
            done <<LIST
storeload ls_stlf:u,ls_bad_status2.stli_other:u,ls_misal_loads.ma64:u
dcache L1-dcache-load-misses:u,ls_dmnd_fills_from_sys.lcl_l2:u,ls_dmnd_fills_from_sys.int_cache:u
frontend ic_fetch_stall.ic_stall_any:u,ic_oc_mode_switch.ic_oc_mode_switch:u,de_dis_uop_queue_empty_di0:u
itlb bp_l1_tlb_miss_l2_tlb_hit:u,bp_l1_tlb_miss_l2_tlb_miss:u,ic_tag_hit_miss.instruction_cache_miss:u
branch ex_ret_brn_misp:u,bp_l2_btb_correct:u,bp_l1_btb_correct:u
indirect bp_dyn_ind_pred:u,ex_ret_brn_ind_misp:u,bp_de_redirect:u
stalls de_dis_dispatch_token_stalls1.load_queue_rsrc_stall:u,de_dis_dispatch_token_stalls1.store_queue_rsrc_stall:u,de_dis_dispatch_token_stalls2.retire_token_stall:u
misc de_dis_dispatch_token_stalls1.int_phy_reg_file_rsrc_stall:u,ic_oc_mode_switch.oc_ic_mode_switch:u,ls_dmnd_fills_from_sys.mem_io_local:u
LIST
            ;;
        record-*)
            kind=${step#record-}
            python3 "$modes" "$hunt_dir/record-$kind" "$kind" 8 none --record > "$hunt_dir/record-$kind.out" 2>&1 ;;
        *) echo "unknown step $step" >&2; exit 64 ;;
    esac
    echo "$(date '+%F %T') $step done" >> "$hunt_dir/stage1-groups.log"
done
