#!/bin/sh
# rows.sh WORK_DIR: the rows of KB2 (run.sh, run-part2.sh) and KB3 (run.sh)
# on kbn2-zz, and under AddressSanitizer on kbn2-a4 with the ASan nqp of
# kba-zz and the evidence's options (kb-evidence-raw/master.sh), for "OB193
# and OB194" (kb-final-fixes.md); ob78-ob92/rows.sh without KB4.
ulimit -c 0
out=$1; mkdir -p "$out"
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
repro_dir=$moarvm_dir/traces/llm/bench/ob-repro
asan_nqp=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$out/steps.log"; }
step kb2; sh "$repro_dir/KB2-repossession/run.sh" "$out/kb2-rows" kbn2-zz > "$out/kb2-rows.log" 2>&1
sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-part2" kbn2-zz > "$out/kb2-part2.log" 2>&1
step kb3; sh "$repro_dir/KB3-p6opaque/run.sh" "$out/kb3" kbn2-zz > "$out/kb3.log" 2>&1
step kb2-asan
ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_nqp sh "$repro_dir/KB2-repossession/run.sh" "$out/kb2-rows-asan" kbn2-a4 > "$out/kb2-rows-asan.log" 2>&1
ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_nqp sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-part2-asan" kbn2-a4 > "$out/kb2-part2-asan.log" 2>&1
step kb3-asan
ASAN_OPTIONS=$asan_options KB3_LEAK_ASAN_OPTIONS=$leak_options KB3_NQP_BIN=$asan_nqp sh "$repro_dir/KB3-p6opaque/run.sh" "$out/kb3-asan" kbn2-a4 > "$out/kb3-asan.log" 2>&1
step done
