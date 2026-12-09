#!/bin/sh
# evidence-cost.sh BEFORE_PREFIX AFTER_PREFIX OUT_FILE: the instruction
# counts that the fixes of Task 5 report (kb-spesh-proposal.md, section 7,
# run E3), in the manner of kb-repossession-raw/evidence-tip.sh stage cost:
# perf stat -e instructions:u, -r 5 (-r 10 for a start), on the prefixes
# <MoarVM>/.superpowers/pb/BEFORE_PREFIX (kb5-c4 or kb5-zz, built at
# 240095695) and AFTER_PREFIX (the same selection, built after the fixes).
# Written by Step 0, not run by it. Each row says which fix it is for. Two
# rows added after the review of the proposal (m8, I4), not run either.
before_name=$1
after_name=$2
out_file=$3
case $out_file in /*) ;; *) echo "usage: evidence-cost.sh BEFORE AFTER ABSOLUTE-OUT-FILE" >&2; exit 64 ;; esac
moarvm_dir=$(cd "$(dirname "$0")/../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
cost_dir=$moarvm_dir/traces/llm/bench/ob-repro/KB5-spesh/cost
kb3_dir=$moarvm_dir/traces/llm/bench/ob-repro/KB3-p6opaque
repro_dir=$moarvm_dir/traces/llm/bench/ob-repro/KB5-spesh
nqp_runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
for name in "$before_name" "$after_name"; do
  [ -f "$prefix_root/$name/lib/libmoar.so" ] || { echo "evidence-cost.sh: no $prefix_root/$name" >&2; exit 64; }
done
count() { # LIBRARY_DIR REPEATS VARIABLE=VALUE|- COMMAND...
  library_dir=$1; repeats=$2; extra=$3; shift 3
  [ "$extra" = - ] && extra=KB5_COST_NONE=1
  env LD_LIBRARY_PATH="$library_dir" "$extra" perf stat -x, -e instructions:u -r "$repeats" "$@" 2>&1
}
{
  echo "load before: $(cut -d' ' -f1-3 /proc/loadavg)"
  for name in "$before_name" "$after_name"; do
    library_dir=$prefix_root/$name/lib
    echo "== P1 (OB23) positional and associative ops on concrete objects, lego JIT, $name"
    count "$library_dir" 5 - "$nqp_runner" "$cost_dir/cost-repr-ops.nqp"
    echo "== P1 (OB23) the same, expression JIT, $name"
    count "$library_dir" 5 MVM_JIT_EXPR_ENABLE=1 "$nqp_runner" "$cost_dir/cost-repr-ops.nqp"
    for bits in 64 8; do
      echo "== P2 (OB29) box/unbox pairs into a $bits-bit type, $name"
      count "$library_dir" 5 KB5_COST_BITS=$bits "$nqp_runner" "$cost_dir/cost-box-unbox.nqp"
    done
    echo "== P3 (D9) box_u through MVM_repr_box_uint, $name"
    count "$library_dir" 5 - "$nqp_runner" "$cost_dir/cost-box-u.nqp"
    echo "== P3 (D9) box_u in specialised, JIT-compiled code (sp_fastbox_u_ic in the lego JIT; added after the review, m8), $name"
    count "$library_dir" 5 - "$nqp_runner" "$repro_dir/review/d9-jit-fastbox-u-ic.nqp"
    echo "== P8 (OB113) a Raku sub --> uint taken into a scalar, 200,000 calls (added after the review, I4), $name"
    ( cd "$rakudo_dir" && count "$library_dir" 5 - ./rakudo-m "$repro_dir/review/ob111-sibling-return-u.raku" )
    echo "== P8 (OB111) 100,000 native calls returning an unsigned long into an object, $name"
    ( cd "$rakudo_dir" && count "$library_dir" 5 - ./rakudo-m -Ilib "$repro_dir/ob111-native-uint-return.raku" )
    echo "== P9 (OB56) 200,000 throws at depth 8 and 200,000 rethrows, $name"
    ( cd "$rakudo_dir" && count "$library_dir" 5 - ./rakudo-m "$cost_dir/cost-throw.raku" )
    for attributes in 1 8 64; do
      echo "== P11 (OB63) KB3's rebless loop, $attributes attributes (P6opaque attribute ops in JIT code), $name"
      count "$library_dir" 5 KB3_LOOP_ATTRIBUTES=$attributes "$nqp_runner" "$kb3_dir/rebless/rebless-loop.nqp"
    done
    echo "== all (P4 to P7, P10, P12: specialiser-time or rare paths) rakudo-m -e '', $name"
    ( cd "$rakudo_dir" && count "$library_dir" 10 - ./rakudo-m -e '' )
  done
  echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)"
} > "$out_file" 2>&1
