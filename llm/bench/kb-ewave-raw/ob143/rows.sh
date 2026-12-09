#!/bin/sh
# rows.sh OUT_DIR: KB2 run-part2.sh on kbh-zz (the default) and kbh-a4
# (-Dzig-reprs=false -Dasan=true; plain and a leak pass), compared with the
# E wave's outputs (kb-ewave-raw/rows/, kbe-*) by compare-rows.py. The
# runner and the ASan options are those of kb-ewave-raw/rows.sh.
out_dir=$1
case $out_dir in /*) ;; *) echo "usage: rows.sh ABSOLUTE-OUT-DIR" >&2; exit 64 ;; esac
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
kb2_dir=$bench_dir/ob-repro/KB2-repossession
before_dir=$bench_dir/kb-ewave-raw/rows
asan_runner=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
mkdir -p "$out_dir"
exit_status=0
sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2" kbh-zz > "$out_dir/kb2-part2.log" 2>&1 || exit_status=1
ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_runner sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2-asan" kbh-a4 > "$out_dir/kb2-part2-asan.log" 2>&1 || exit_status=1
for name in kb2-part2 kb2-part2-asan; do
    python3 "$bench_dir/kb-p6opaque-raw/fix/compare-rows.py" "$before_dir/$name/summary.tsv" "$out_dir/$name/summary.tsv" > "$out_dir/compare-$name.txt" 2>&1 || exit_status=1
done
echo "rows.sh: exit $exit_status"
exit $exit_status
