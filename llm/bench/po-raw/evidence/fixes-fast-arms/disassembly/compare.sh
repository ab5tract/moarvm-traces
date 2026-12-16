#!/bin/sh
# OB238, round 5: the x86-64 code of the rebuilt po-c-base and of gcc's objects against round
# 4's (2683329be), now that the small arms of sp_add_I, sp_sub_I and sp_mul_I load each
# operand's body once and the body helpers have no arm for 32-bit pointers.
#   round4/p6bigint-po-c-base.s     P6bigint.c's functions in po-c-base at 2683329be (the record of 4.3)
#   round4/interp-run-po-c-base.s   MVM_interp_run in po-c-base at 2683329be
#   round4/gcc-P6bigint.s, round4/gcc-interp.norm   gcc's objects at 2683329be (C11 atomics)
# Against the rebuilt po-c-base and gcc's objects of ../gcc/ (gcc-compile.sh), with
# normalize.sh taking the addresses out. Run after the builds and after checks.sh gcc.
# P6bigint.c's functions are expected identical; MVM_interp_run is expected to differ in the
# three ops (exit 1 says that something differs).
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$(cd "$(dirname "$0")" && pwd)
scratch=${1:-/home/longwalker/.claude/jobs/141b3e12/tmp}
library=$moarvm_dir/.superpowers/pb/po-c-base/lib/libmoar.so
status=0
cd "$here" || exit 1
echo "po-c-base: $($moarvm_dir/.superpowers/pb/po-c-base/bin/moar --version | head -1)"

# The region of P6bigint.c: from MVM_p6bigint_get_int64 to the next REPR's initialize.
start_address=$(nm -D --defined-only "$library" | awk '$3 == "MVM_p6bigint_get_int64" {print $1}')
stop_address=$(nm -D --defined-only "$library" | awk '$3 == "MVMNFA_initialize" {print $1}')
objdump -d --no-show-raw-insn --start-address=0x$start_address --stop-address=0x$stop_address "$library" | sed "s|$moarvm_dir/||" > p6bigint-po-c-base.s
sh "$here/dump-function.sh" "$library" MVM_interp_run | sed "s|$moarvm_dir/||" > "$scratch/interp-run-po-c-base.s"

compare() {
    label=$1 before=$2 after=$3
    sh "$here/normalize.sh" "$before" > "$scratch/compare-before.norm"
    sh "$here/normalize.sh" "$after" > "$scratch/compare-after.norm"
    if cmp -s "$scratch/compare-before.norm" "$scratch/compare-after.norm"; then
        echo "$label: IDENTICAL to round 4 with the addresses masked ($(grep -c . "$scratch/compare-after.norm") lines)"
    else
        echo "$label: DIFFERS from round 4: $(diff "$scratch/compare-before.norm" "$scratch/compare-after.norm" | grep -c '^[<>]') lines of diff in $(grep -c . "$scratch/compare-after.norm")"
        diff "$scratch/compare-before.norm" "$scratch/compare-after.norm" > "$here/$4"
        return 1
    fi
}
echo
echo "== clang (zig cc), po-c-base, -Doptimize=fast"
compare "P6bigint.c's functions (set_int, set_uint, copy_to, initialize, deserialize, the getters)" round4/p6bigint-po-c-base.s p6bigint-po-c-base.s clang-p6bigint.diff || status=1
compare "MVM_interp_run (sp_add_I, sp_sub_I, sp_mul_I)" round4/interp-run-po-c-base.s "$scratch/interp-run-po-c-base.s" clang-interp-run.diff || status=1
echo "barrier instructions (lock, mfence, xchg with memory) in P6bigint.c's functions: $(grep -c 'lock \|mfence\|xchg .*(%' p6bigint-po-c-base.s)"
echo
for op in add sub mul; do
    # The op's block in MVM_interp_run: the 140 instructions that end in the call of its
    # fallback (the op's entry is some 135 instructions before that call in both builds).
    call_line=$(grep -n "call .*<MVM_bigint_fallback_$op@plt>" "$scratch/interp-run-po-c-base.s" | head -1 | cut -d: -f1)
    if [ -n "$call_line" ]; then
        sed -n "$((call_line - 140)),$((call_line + 2))p" "$scratch/interp-run-po-c-base.s" > interp-sp_${op}_I-po-c-base.s
        round4_call_line=$(grep -n "call .*<MVM_bigint_fallback_$op@plt>" round4/interp-run-po-c-base.s | head -1 | cut -d: -f1)
        sed -n "$((round4_call_line - 140)),$((round4_call_line + 2))p" round4/interp-run-po-c-base.s > round4/interp-sp_${op}_I-po-c-base.s
        half_loads='cmpl +\$0xffffffff,-0x18\(%r[a-z0-9]+,%r[a-z0-9]+,1\)|movslq +-0x14\(%r[a-z0-9]+,%r[a-z0-9]+,1\)'
        word_loads='mov +-0x18\(%r[a-z0-9]+,%r[a-z0-9]+,1\),%r[a-z0-9]+$'
        echo "sp_${op}_I in MVM_interp_run (interp-sp_${op}_I-po-c-base.s, round4/interp-sp_${op}_I-po-c-base.s: the 140 instructions before the call of MVM_bigint_fallback_$op), round 4 / now: 32-bit reads of a half of an operand's body (cmpl of the flag in memory, movslq of the value) $(grep -cE "$half_loads" round4/interp-sp_${op}_I-po-c-base.s) / $(grep -cE "$half_loads" interp-sp_${op}_I-po-c-base.s); 64-bit loads of an operand's body $(grep -cE "$word_loads" round4/interp-sp_${op}_I-po-c-base.s) / $(grep -cE "$word_loads" interp-sp_${op}_I-po-c-base.s); lock, mfence or xchg with memory $(grep -c 'lock \|mfence\|xchg .*(%' round4/interp-sp_${op}_I-po-c-base.s) / $(grep -c 'lock \|mfence\|xchg .*(%' interp-sp_${op}_I-po-c-base.s)"
        grep -E "$word_loads|cmp +\\\$0xffffffff,%e|sar +\\\$0x20|(add|sub|imul) +%r[a-z0-9]+,%rbx" interp-sp_${op}_I-po-c-base.s | head -7
    else
        echo "sp_${op}_I: the call of MVM_bigint_fallback_$op NOT FOUND"; status=1
    fi
done
echo
echo "== gcc (the Perl build's compiler), C11 atomics, objects not linked"
if cmp -s round4/gcc-P6bigint.s ../gcc/P6bigint-c11.s; then
    echo "P6bigint.o: IDENTICAL to round 4"
else
    echo "P6bigint.o: differs from round 4 (the functions do not move in an object, so no masking):"
    diff round4/gcc-P6bigint.s ../gcc/P6bigint-c11.s | tee gcc-p6bigint.diff
fi
sh "$here/normalize.sh" "$scratch/gcc-interp-c11.s" > "$scratch/gcc-interp-c11.norm"
if cmp -s round4/gcc-interp.norm "$scratch/gcc-interp-c11.norm"; then
    echo "interp.o: IDENTICAL to round 4 with the addresses masked"
else
    diff round4/gcc-interp.norm "$scratch/gcc-interp-c11.norm" > gcc-interp.diff
    echo "interp.o: $(grep -c '^[<>]' gcc-interp.diff) lines of diff in $(grep -c . "$scratch/gcc-interp-c11.norm") with the addresses masked (gcc-interp.diff); of them lock, mfence or xchg with memory: $(grep -c 'lock \|mfence\|xchg .*(%' gcc-interp.diff)"
fi
echo "barrier instructions in gcc's MVM_interp_run and P6bigint.o, round 4 / now: $(grep -c 'lock \|mfence\|xchg .*(%' round4/gcc-interp.norm) / $(grep -c 'lock \|mfence\|xchg .*(%' "$scratch/gcc-interp-c11.norm") and $(grep -c 'lock \|mfence\|xchg .*(%' round4/gcc-P6bigint.s) / $(grep -c 'lock \|mfence\|xchg .*(%' ../gcc/P6bigint-c11.s)"
exit $status
