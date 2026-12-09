#!/bin/sh
# rows.sh OUT_DIR: the reproduction rows of the E wave (kb-ewave.md) on the
# scratch prefixes kbe-c4 (-Dzig-reprs=false), kbe-zz (the default) and
# kbe-a4 (-Dasan=true -Dzig-reprs=false), each compared with the kept
# outputs at the tip (kb-p6opaque-raw/tip/rows/, kb5-*), matched by the last
# two letters of the prefix (compare-rows.py). As the rows stage of
# kb-repossession-raw/evidence-tip.sh, without kb5-c3, kb5-az, the Debug
# build and run-raku.sh. Specialiser on and off: the scripts' own.
out_dir=$1
case $out_dir in /*) ;; *) echo "usage: rows.sh ABSOLUTE-OUT-DIR" >&2; exit 64 ;; esac
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
kb2_dir=$bench_dir/ob-repro/KB2-repossession
kb3_dir=$bench_dir/ob-repro/KB3-p6opaque
tip_dir=$bench_dir/kb-p6opaque-raw/tip/rows
asan_runner=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
mkdir -p "$out_dir"
exit_status=0
sh "$kb2_dir/run.sh" "$out_dir/kb2-rows" kbe-c4 kbe-zz > "$out_dir/kb2-rows.log" 2>&1 || exit_status=1
sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2" kbe-c4 kbe-zz > "$out_dir/kb2-part2.log" 2>&1 || exit_status=1
ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$kb2_dir/run.sh" "$out_dir/kb2-rows-asan" kbe-a4 > "$out_dir/kb2-rows-asan.log" 2>&1 || exit_status=1
ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_runner sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2-asan" kbe-a4 > "$out_dir/kb2-part2-asan.log" 2>&1 || exit_status=1
sh "$kb3_dir/run.sh" "$out_dir/kb3" kbe-c4 kbe-zz > "$out_dir/kb3.log" 2>&1 || exit_status=1
ASAN_OPTIONS=$asan_options KB3_LEAK_ASAN_OPTIONS=$leak_options KB3_NQP_BIN=$asan_runner sh "$kb3_dir/run.sh" "$out_dir/kb3-asan" kbe-a4 > "$out_dir/kb3-asan.log" 2>&1 || exit_status=1
for name in kb2-rows kb2-part2 kb2-rows-asan kb2-part2-asan kb3 kb3-asan; do
    python3 "$bench_dir/kb-p6opaque-raw/fix/compare-rows.py" "$tip_dir/$name.summary.tsv" "$out_dir/$name/summary.tsv" > "$out_dir/compare-$name.txt" 2>&1 || exit_status=1
done
echo "rows.sh: exit $exit_status"
exit $exit_status
