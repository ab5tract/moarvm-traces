#!/bin/bash
# big-4200 alone, whole output (no -q), with MVM_SPESH_BLOCKING=1 (the
# runs of runs2.sh without it did not reach the JIT-compiled code).
set -u
r=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/kb-valgrind-raw
cd "$r" || exit 1
big_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/kbv/work/rows/kbx-big4200-whole
for prefix_name in kbx-zz kbx-c4 kbw-zz kbw-c4; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
    echo "$(date '+%F %T') start big-4200 whole blocking $prefix_name"
    KBV_ENV=MVM_SPESH_BLOCKING=1 KBV_WORK_DIR="$big_dir" KBV_TIMEOUT=1800 ./kbv-run.sh "$prefix_name" nqp-m big-4200.nqp > "$big_dir/$prefix_name.spesh-blocking.txt" 2>&1
    echo "exit $?" | tee -a "$big_dir/$prefix_name.spesh-blocking.txt"
done
echo "$(date '+%F %T') done"
