#!/bin/sh
# ob78-probe.sh NAME C4 ZZ D4 A4: the final review's probe
# (ob-repro/KB-final-review/run.sh, not changed) in mode row-start, both
# settings, for OB78 (kb-final-fixes.md, "OB78 and OB92"):
#   second: FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1 (the review's out4 run)
#   i1:     FR_ROUNDS=400000 (the I1 run, with the backtrace)
# on the three plain prefixes, and on the ASan prefix with kba-zz's nqp.
# Work directories in <MoarVM>/.superpowers/pb/kbq-work/NAME; the reports
# are copied next to this script with the home directory replaced.
ulimit -c 0
name=$1 c4=$2 zz=$3 d4=$4 a4=$5
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/run.sh
work=$moarvm_dir/.superpowers/pb/kbq-work/$name
out=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob78-ob92/$name
asan_nqp=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
rm -rf "$work"; mkdir -p "$work" "$out"
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" sh "$probe" "$work/second" row-start $c4 $zz $d4
FR_ENV="FR_ROUNDS=400000" sh "$probe" "$work/i1" row-start $c4 $zz $d4
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/second-asan" row-start $a4
FR_ENV="FR_ROUNDS=400000" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/i1-asan" row-start $a4
for run in second i1 second-asan i1-asan; do
  sed -e "s|$HOME|<home>|g" "$work/$run/report-row-start.txt" > "$out/report-$run.txt"
done
grep -h '^---' "$out"/report-*.txt > "$out/exits.txt"
