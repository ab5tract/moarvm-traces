#!/bin/sh
# rows.sh WORK_DIR: the rows of KB2 (run.sh, run-part2.sh), KB3 (run.sh)
# and KB4 (run.sh, fix/run-fix.sh) on kbq-zz, and under AddressSanitizer on
# kbq-a4 with the ASan nqp and rakudo of kba-zz and the evidence's options
# (kb-evidence-raw/master.sh), for "OB78 and OB92" (kb-final-fixes.md).
ulimit -c 0
out=$1; mkdir -p "$out"
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
repro_dir=$moarvm_dir/traces/llm/bench/ob-repro
kb4=$repro_dir/KB4-nativecall
asan_nqp=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
asan_rakudo=$moarvm_dir/.superpowers/pb/kba-zz/bin/rakudo-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$out/steps.log"; }
wait_for_load() { until awk '{ exit !($1 < 4.0) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done; }
step kb2; sh "$repro_dir/KB2-repossession/run.sh" "$out/kb2-rows" kbq-zz > "$out/kb2-rows.log" 2>&1
sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-part2" kbq-zz > "$out/kb2-part2.log" 2>&1
step kb3; sh "$repro_dir/KB3-p6opaque/run.sh" "$out/kb3" kbq-zz > "$out/kb3.log" 2>&1
step kb4; wait_for_load
sh "$kb4/run.sh" "$out/kb4-nqp" kbq-zz > "$out/kb4-nqp.log" 2>&1
sh "$kb4/fix/run-fix.sh" "$out/kb4-raku" kbq-zz > "$out/kb4-raku.log" 2>&1
step kb2-asan; wait_for_load
ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_nqp sh "$repro_dir/KB2-repossession/run.sh" "$out/kb2-rows-asan" kbq-a4 > "$out/kb2-rows-asan.log" 2>&1
ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_nqp sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-part2-asan" kbq-a4 > "$out/kb2-part2-asan.log" 2>&1
step kb3-asan
ASAN_OPTIONS=$asan_options KB3_LEAK_ASAN_OPTIONS=$leak_options KB3_NQP_BIN=$asan_nqp sh "$repro_dir/KB3-p6opaque/run.sh" "$out/kb3-asan" kbq-a4 > "$out/kb3-asan.log" 2>&1
step kb4-asan; wait_for_load
ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 KB4_NQP_BIN=$asan_nqp sh "$kb4/run.sh" "$out/kb4-nqp-asan" kbq-a4 > "$out/kb4-nqp-asan.log" 2>&1
ASAN_OPTIONS=detect_leaks=0 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$asan_rakudo sh "$kb4/fix/run-fix.sh" "$out/kb4-raku-asan" kbq-a4 > "$out/kb4-raku-asan.log" 2>&1
step done
