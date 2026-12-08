#!/bin/sh
# final-rows.sh OUT_DIR: the rows of the three scripts on the wave's final
# scratch prefixes (kbt-*, built at the commit in OUT_DIR/commit.txt),
# ordinary and under AddressSanitizer, and the layout and first rows on the
# Debug build.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$1; mkdir -p "$out_dir" || exit 1
git -C "$moarvm_dir" rev-parse --short HEAD > "$out_dir/commit.txt"
kb2_dir=$moarvm_dir/traces/llm/bench/ob-repro/KB2-repossession
kb3_dir=$moarvm_dir/traces/llm/bench/ob-repro/KB3-p6opaque
asan_runner=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
step() { name=$1; shift; "$@" > "$out_dir/$name.log" 2>&1; echo "$name: exit $? at $(date '+%T')"; }
step kb2-debug-layout env KB2_ONLY=layout sh "$kb2_dir/run.sh" "$out_dir/kb2-debug-layout" kbt-d4
step kb2-debug-first env KB2_ONLY=first sh "$kb2_dir/run.sh" "$out_dir/kb2-debug-first" kbt-d4
step kb3-review env KB3_ONLY=review sh "$kb3_dir/run.sh" "$out_dir/kb3-review-debug" kbt-d4
step kb2-rows sh "$kb2_dir/run.sh" "$out_dir/kb2-rows" kbt-c4 kbt-c3 kbt-zz
step kb2-part2 sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2" kbt-c4 kbt-c3 kbt-zz
step kb3 sh "$kb3_dir/run.sh" "$out_dir/kb3" kbt-c4 kbt-zz
step kb2-rows-asan env KB2_NQP_BIN="$asan_runner" ASAN_OPTIONS=$asan_options sh "$kb2_dir/run.sh" "$out_dir/kb2-rows-asan" kbt-a4 kbt-az
step kb2-part2-asan env KB2_NQP_BIN="$asan_runner" ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-part2-asan" kbt-a4 kbt-az
step kb3-asan env KB3_NQP_BIN="$asan_runner" ASAN_OPTIONS=$asan_options KB3_LEAK_ASAN_OPTIONS=$leak_options sh "$kb3_dir/run.sh" "$out_dir/kb3-asan" kbt-a4 kbt-az
step kb2-debug-rows sh "$kb2_dir/run.sh" "$out_dir/kb2-debug-rows" kbt-d4
step kb2-debug-part2 sh "$kb2_dir/run-part2.sh" "$out_dir/kb2-debug-part2" kbt-d4
