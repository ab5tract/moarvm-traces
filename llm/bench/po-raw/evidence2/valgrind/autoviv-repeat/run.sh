#!/bin/bash
# Three more valgrind runs a side of p6opaque-autoviv, spesh, alternating
# (hypothesis.txt). As valgrind.sh's run step, one program only.
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
K=$M/traces/llm/bench/kb-valgrind-raw
kbv_root=$M/.superpowers/kbv
out_dir=$(cd "$(dirname "$0")" && pwd)
for round in 1 2 3; do
    if [ $((round % 2)) = 1 ]; then sides="c o"; else sides="o c"; fi
    for side in $sides; do
        until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
        stem=$out_dir/po-$side-vsaf-spesh-$round
        KBV_ENV="MVM_SPESH_BLOCKING=1 RAKUDO_NO_PRECOMPILATION=1" KBV_MOUNTS="$M/tools/bench/repr" \
            KBV_VALGRIND_EXTRA="--leak-check=full --log-file=$kbv_root/work/vg-current.log" \
            bash "$K/kbv-run.sh" po-$side-vsaf nqp-m --full-cleanup "$M/tools/bench/repr/p6opaque-autoviv.nqp" > "$stem.out" 2> "$stem.err"
        run_status=$?
        mv -f "$kbv_root/work/vg-current.log" "$stem.vg"
        printf '%s\t%s\texit %s\t%s\t%s\n' "po-$side-vsaf" "$round" "$run_status" \
            "$(grep -m1 'ERROR SUMMARY' "$stem.vg" | sed 's/^==[0-9]*== //')" \
            "$(grep -m1 'are possibly lost\|are definitely lost' "$stem.vg" | sed 's/^==[0-9]*== //')" >> "$out_dir/summary.tsv"
    done
done
