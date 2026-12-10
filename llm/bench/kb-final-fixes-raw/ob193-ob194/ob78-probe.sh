#!/bin/sh
# ob78-probe.sh: a copy of ob78-leak/probe.sh for "OB193 and OB194" (kbn2-*,
# outputs in ob78-probe/ next to this script); that is ob78-ob92/ob78-probe.sh (the final review's probe,
# ob-repro/KB-final-review/run.sh, not changed, in mode row-start, both
# settings) on the prefixes:
#   second: FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1
#   i1:     FR_ROUNDS=400000
# on kbn2-c4 and kbn2-zz, and on kbn2-a4 with kba-zz's nqp, the ASan options of
# ob78-probe.sh (detect_leaks=0) and, as a third ASan run, detect_leaks=1.
# Work directories in <MoarVM>/.superpowers/pb/kbn2-work/ob78-probe; the reports are
# copied to probe/ next to this script with the home directory replaced.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/run.sh
work=$moarvm_dir/.superpowers/pb/kbn2-work/ob78-probe
out=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob193-ob194/ob78-probe
asan_nqp=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
rm -rf "$work"; mkdir -p "$work" "$out"
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" sh "$probe" "$work/second" row-start kbn2-c4 kbn2-zz
FR_ENV="FR_ROUNDS=400000" sh "$probe" "$work/i1" row-start kbn2-c4 kbn2-zz
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/second-asan" row-start kbn2-a4
FR_ENV="FR_ROUNDS=400000" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/i1-asan" row-start kbn2-a4
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/second-asan-leaks" row-start kbn2-a4
for run in second i1 second-asan i1-asan second-asan-leaks; do
  sed -e "s|$HOME|<home>|g" "$work/$run/report-row-start.txt" > "$out/report-$run.txt"
done
grep -h '^---' "$out"/report-*.txt > "$out/exits.txt"
