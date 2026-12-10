#!/bin/sh
# probe.sh: ob78-ob92/ob78-probe.sh (the final review's probe,
# ob-repro/KB-final-review/run.sh, not changed, in mode row-start, both
# settings) on the prefixes of "After the review of OB78" (kb-final-fixes.md):
#   second: FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1
#   i1:     FR_ROUNDS=400000
# on kbp-c4 and kbp-zz, and on kbp-a4 with kba-zz's nqp, the ASan options of
# ob78-probe.sh (detect_leaks=0) and, as a third ASan run, detect_leaks=1.
# Work directories in <MoarVM>/.superpowers/pb/kbp-work/probe; the reports are
# copied to probe/ next to this script with the home directory replaced.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/run.sh
work=$moarvm_dir/.superpowers/pb/kbp-work/probe
out=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob78-leak/probe
asan_nqp=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
rm -rf "$work"; mkdir -p "$work" "$out"
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" sh "$probe" "$work/second" row-start kbp-c4 kbp-zz
FR_ENV="FR_ROUNDS=400000" sh "$probe" "$work/i1" row-start kbp-c4 kbp-zz
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/second-asan" row-start kbp-a4
FR_ENV="FR_ROUNDS=400000" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/i1-asan" row-start kbp-a4
FR_ENV="FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1" ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66 KB2_NQP_BIN=$asan_nqp sh "$probe" "$work/second-asan-leaks" row-start kbp-a4
for run in second i1 second-asan i1-asan second-asan-leaks; do
  sed -e "s|$HOME|<home>|g" "$work/$run/report-row-start.txt" > "$out/report-$run.txt"
done
grep -h '^---' "$out"/report-*.txt > "$out/exits.txt"
