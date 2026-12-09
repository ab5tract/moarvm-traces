#!/bin/bash
# kbx runs: the rows of Task 2 (run.sh, run-part2.sh) and Task 3 (KB3 run.sh)
# under valgrind on kbx-zz and kbx-c4, then the specialiser-on runs again with
# MVM_SPESH_BLOCKING=1. traces commit 0f53500 for every reproduction.
set -u
r=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/kb-valgrind-raw
cd "$r" || exit 1
export KBV_TRACES_COMMIT=0f53500
stage() { echo "$(date '+%F %T') start $*"; }
stage kb2;           ./kbv-kb2.sh kbx kbx-zz kbx-c4; echo "exit $?"
stage part2;         ./kbv-rows.sh kbx-part2 KB2-repossession/run-part2.sh kbx-zz kbx-c4; echo "exit $?"
stage kb3;           ./kbv-rows.sh kbx-kb3 KB3-p6opaque/run.sh kbx-zz kbx-c4; echo "exit $?"
stage kb2-blocking;  KBV_KB2_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-kb2.sh kbx-blocking kbx-zz kbx-c4; echo "exit $?"
stage part2-blocking; KBV_ROWS_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-rows.sh kbx-part2-blocking KB2-repossession/run-part2.sh kbx-zz kbx-c4; echo "exit $?"
stage kb3-blocking;  KBV_ROWS_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-rows.sh kbx-kb3-blocking KB3-p6opaque/run.sh kbx-zz kbx-c4; echo "exit $?"
echo "$(date '+%F %T') done"
