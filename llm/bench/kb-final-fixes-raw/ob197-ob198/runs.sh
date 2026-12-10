#!/bin/sh
# runs.sh: the re-runs of "OB197 and OB198" (kb-final-fixes.md) on the kbm2
# prefixes, one after the other, each start logged with the 1-minute load in
# logs/runs.log: OB78's probe (ob78-probe.sh), the leak run (leak.sh kbm2-a4),
# OB193's and OB194's probes (ob193-probe/before.sh after kbm2-c4 kbm2-zz --
# kbm2-a4), the KB2 and KB3 rows (rows.sh rows; compare.py rows), and nqp's
# and Rakudo's `make test` on kbm2-zz (pb-maketest-driver.sh suites).
ulimit -c 0
here=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/kb-final-fixes-raw/ob197-ob198
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$here/logs/runs.log"; }
step ob78-probe; sh "$here/ob78-probe.sh" > "$here/logs/ob78-probe.log" 2>&1
step leak; sh "$here/leak.sh" kbm2-a4 > "$here/logs/leak.log" 2>&1
step ob193-probe; sh "$here/ob193-probe/before.sh" after kbm2-c4 kbm2-zz -- kbm2-a4
step rows; sh "$here/rows.sh" "$here/rows" > "$here/logs/rows.log" 2>&1
python3 "$here/compare.py" "$here/rows" > "$here/rows/compare.txt" 2>&1
step suites; sh "$here/../../pb-maketest-driver.sh" "$here/suites" nqp:kbm2-zz rakudo:kbm2-zz > "$here/suites/driver.log" 2>&1
step done
