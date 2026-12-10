#!/bin/sh
# runs.sh: the runs of "OB141, after the review of OB198" (kb-final-fixes.md),
# one after the other, each start logged with the 1-minute load in
# logs/runs.log: the probes before (probe/probe.sh before on a8fae9b6d's
# kbm2-c4, kbm2-zz, kbm2-a4) and after (probe/probe.sh after on kbl-c4,
# kbl-zz, kbl-a4), OB78's probe (ob78-probe.sh), the leak run (leak.sh
# kbl-a4), and nqp's `make test` on kbl-zz (pb-maketest-driver.sh suites).
ulimit -c 0
here=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/kb-final-fixes-raw/ob141
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$here/logs/runs.log"; }
mkdir -p "$here/logs" "$here/suites"
step probe-before; sh "$here/probe/probe.sh" before kbm2-c4 kbm2-zz kbm2-a4 > "$here/logs/probe-before.log" 2>&1
step probe-after; sh "$here/probe/probe.sh" after kbl-c4 kbl-zz kbl-a4 > "$here/logs/probe-after.log" 2>&1
step ob78-probe; sh "$here/ob78-probe.sh" > "$here/logs/ob78-probe.log" 2>&1
step leak; sh "$here/leak.sh" kbl-a4 > "$here/logs/leak.log" 2>&1
step suites; sh "$here/../../pb-maketest-driver.sh" "$here/suites" nqp:kbl-zz > "$here/suites/driver.log" 2>&1
step done
