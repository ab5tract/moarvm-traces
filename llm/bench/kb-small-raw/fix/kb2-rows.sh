#!/bin/sh
# kb2-rows.sh OUT_DIR: KB2 run.sh and run-part2.sh on kbs-zz (the default)
# and kbs-a4 (-Dzig-reprs=false -Dasan=true; run-part2.sh with a leak pass
# too), at Task 6's last commit (kb-small.md), each compared by
# compare-rows.py with the E wave's outputs (kb-ewave-raw/rows/, kbe-*) and
# with those of the tip before the E wave (kb-p6opaque-raw/tip/rows/,
# kb5-*). The runner and the ASan options are those of kb-ewave-raw/rows.sh.
out_dir=$1
case $out_dir in /*) ;; *) echo "usage: kb2-rows.sh ABSOLUTE-OUT-DIR" >&2; exit 64 ;; esac
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
kb2_dir=$bench_dir/ob-repro/KB2-repossession
ewave_dir=$bench_dir/kb-ewave-raw/rows
tip_dir=$bench_dir/kb-p6opaque-raw/tip/rows
asan_runner=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
mkdir -p "$out_dir"
exit_status=0
sh "$kb2_dir/run.sh" "$out_dir/kb2-rows" kbs-zz > "$out_dir/kb2-rows.log" 2>&1 || exit_status=1
sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2" kbs-zz > "$out_dir/kb2-part2.log" 2>&1 || exit_status=1
ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_runner sh "$kb2_dir/run.sh" "$out_dir/kb2-rows-asan" kbs-a4 > "$out_dir/kb2-rows-asan.log" 2>&1 || exit_status=1
ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_runner sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2-asan" kbs-a4 > "$out_dir/kb2-part2-asan.log" 2>&1 || exit_status=1
for name in kb2-rows kb2-part2 kb2-rows-asan kb2-part2-asan; do
    python3 "$bench_dir/kb-p6opaque-raw/fix/compare-rows.py" "$ewave_dir/$name/summary.tsv" "$out_dir/$name/summary.tsv" > "$out_dir/compare-ewave-$name.txt" 2>&1 || exit_status=1
    python3 "$bench_dir/kb-p6opaque-raw/fix/compare-rows.py" "$tip_dir/$name.summary.tsv" "$out_dir/$name/summary.tsv" > "$out_dir/compare-tip-$name.txt" 2>&1 || exit_status=1
done
echo "kb2-rows.sh: exit $exit_status"
exit $exit_status
