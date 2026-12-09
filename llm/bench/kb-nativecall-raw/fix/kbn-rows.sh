#!/bin/sh
# kbn-rows.sh OUT: the KB4 rows on kbn-c4, kbn-zz (both settings) and kbn-a4 (spesh, ASan)
out=$1
m=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
kb4=$m/traces/llm/bench/ob-repro/KB4-nativecall
mkdir -p "$out"
sh $kb4/run.sh "$out/nqp" kbn-c4 kbn-zz > "$out/nqp.log" 2>&1
ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 KB4_NQP_BIN=$m/.superpowers/pb/kba-zz/bin/nqp-m sh $kb4/run.sh "$out/nqp-asan" kbn-a4 > "$out/nqp-asan.log" 2>&1
sh $kb4/fix/run-fix.sh "$out/raku" kbn-c4 kbn-zz > "$out/raku.log" 2>&1
ASAN_OPTIONS=detect_leaks=0 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$m/.superpowers/pb/kba-zz/bin/rakudo-m sh $kb4/fix/run-fix.sh "$out/raku-asan" kbn-a4 > "$out/raku-asan.log" 2>&1
echo done > "$out/done"
