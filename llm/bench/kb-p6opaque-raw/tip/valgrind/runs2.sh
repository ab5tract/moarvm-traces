#!/bin/bash
# kbx runs, second part: the big rows of KB3 again with a case limit of 1800 s
# (they ended at run.sh's 120 s under valgrind), with and without the blocking
# specialiser; the same rows and run-part2.sh on kbw-zz/kbw-c4 (d38ddd6d8) to
# see whether their reports are new; big-4200 with spesh on its own, without
# -q, for the whole valgrind output.
set -u
r=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/kb-valgrind-raw
cd "$r" || exit 1
export KBV_TRACES_COMMIT=0f53500
stage() { echo "$(date '+%F %T') start $*"; }
stage kb3-big-long;          KBV_ROWS_ONLY=big KBV_CASE_TIMEOUT=1800 ./kbv-rows.sh kbx-kb3-big-long KB3-p6opaque/run.sh kbx-zz kbx-c4; echo "exit $?"
stage kb3-big-long-blocking; KBV_ROWS_ONLY=big KBV_CASE_TIMEOUT=1800 KBV_ROWS_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-rows.sh kbx-kb3-big-long-blocking KB3-p6opaque/run.sh kbx-zz kbx-c4; echo "exit $?"
stage kbw-part2;             ./kbv-rows.sh kbw-part2 KB2-repossession/run-part2.sh kbw-zz kbw-c4; echo "exit $?"
stage kbw-kb3-big-long;      KBV_ROWS_ONLY=big KBV_CASE_TIMEOUT=1800 ./kbv-rows.sh kbw-kb3-big-long KB3-p6opaque/run.sh kbw-zz kbw-c4; echo "exit $?"
# big-4200 alone, whole output (no -q), on each prefix
kbv_root=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/kbv
big_dir=$kbv_root/work/rows/kbx-big4200-whole
mkdir -p "$big_dir"
python3 "$kbv_root/repro/0f53500/traces/llm/bench/ob-repro/KB3-p6opaque/big/make-big-class.py" nqp 4200 4150 > "$big_dir/big-4200.nqp" || exit 1
for prefix_name in kbx-zz kbx-c4 kbw-zz kbw-c4; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
    stage "big-4200 whole $prefix_name"
    KBV_WORK_DIR="$big_dir" KBV_TIMEOUT=1800 ./kbv-run.sh "$prefix_name" nqp-m big-4200.nqp > "$big_dir/$prefix_name.spesh.txt" 2>&1
    echo "exit $?" | tee -a "$big_dir/$prefix_name.spesh.txt"
done
echo "$(date '+%F %T') done"
