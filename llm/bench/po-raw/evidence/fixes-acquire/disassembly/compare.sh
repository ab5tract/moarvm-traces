#!/bin/sh
# OB238, round 4: is the x86-64 code of a body's stores and loads what it was in round 3
# (01d8fc6c9, relaxed), now that they are a release store and an acquire load?
#   round3/p6bigint-po-c-base.s     P6bigint.c's functions in po-c-base at 01d8fc6c9 (the record of 4.2)
#   round3/interp-run-po-c-base.s   MVM_interp_run in po-c-base at 01d8fc6c9
#   round3/gcc-P6bigint.s, round3/gcc-interp.norm   gcc's objects at 01d8fc6c9 (C11 atomics)
# Against the rebuilt po-c-base and gcc's objects of ../gcc/ (gcc-compile.sh), with
# normalize.sh taking the addresses out. Run after the builds and after checks.sh gcc.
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
        echo "$label: IDENTICAL to round 3 with the addresses masked ($(grep -c . "$scratch/compare-after.norm") lines)"
    else
        echo "$label: DIFFERS from round 3: $(diff "$scratch/compare-before.norm" "$scratch/compare-after.norm" | grep -c '^[<>]') lines of diff in $(grep -c . "$scratch/compare-after.norm")"
        diff "$scratch/compare-before.norm" "$scratch/compare-after.norm" > "$here/$4"
        return 1
    fi
}
echo
echo "== clang (zig cc), po-c-base, -Doptimize=fast"
compare "P6bigint.c's functions (set_int, set_uint, copy_to, initialize, deserialize, the getters)" round3/p6bigint-po-c-base.s p6bigint-po-c-base.s clang-p6bigint.diff || status=1
compare "MVM_interp_run (sp_p6oget_bi, sp_p6oget_bu, sp_bool_I, the fast boxes, sp_add_I)" round3/interp-run-po-c-base.s "$scratch/interp-run-po-c-base.s" clang-interp-run.diff || status=1
echo "barrier instructions (lock, mfence, xchg with memory) in P6bigint.c's functions: $(grep -c 'lock \|mfence\|xchg .*(%' p6bigint-po-c-base.s)"
echo
echo "sp_p6oget_bi in MVM_interp_run (the arm that ends in the jump to the call of MVM_p6bigint_get_int64):"
call_line=$(grep -n 'call .*<MVM_p6bigint_get_int64@plt>' "$scratch/interp-run-po-c-base.s" | head -1 | cut -d: -f1)
# The call's block starts three instructions before it (lea, mov, vzeroupper): find the jump to it.
block_address=$(sed -n "$((call_line - 3))p" "$scratch/interp-run-po-c-base.s" | sed -E 's/^ *([0-9a-f]+):.*/\1/')
jump_line=$(grep -n "j[a-z]* *$block_address " "$scratch/interp-run-po-c-base.s" | head -1 | cut -d: -f1)
if [ -n "$jump_line" ]; then
    sed -n "$((jump_line - 3)),$((jump_line + 3))p" "$scratch/interp-run-po-c-base.s" > sp_p6oget_bi-po-c-base.s
    cat sp_p6oget_bi-po-c-base.s
else
    echo "NOT FOUND"; status=1
fi
echo
echo "== gcc (the Perl build's compiler), C11 atomics, objects not linked"
if cmp -s round3/gcc-P6bigint.s ../gcc/P6bigint-c11.s; then
    echo "P6bigint.o: IDENTICAL to round 3"
else
    echo "P6bigint.o: differs from round 3 (the functions do not move in an object, so no masking):"
    diff round3/gcc-P6bigint.s ../gcc/P6bigint-c11.s | tee gcc-p6bigint.diff
fi
sh "$here/normalize.sh" "$scratch/gcc-interp-c11.s" > "$scratch/gcc-interp-c11.norm"
if cmp -s round3/gcc-interp.norm "$scratch/gcc-interp-c11.norm"; then
    echo "interp.o: IDENTICAL to round 3 with the addresses masked"
else
    diff round3/gcc-interp.norm "$scratch/gcc-interp-c11.norm" > gcc-interp.diff
    echo "interp.o: $(grep -c '^[<>]' gcc-interp.diff) lines of diff in $(grep -c . "$scratch/gcc-interp-c11.norm") with the addresses masked (gcc-interp.diff); of them lock, mfence or xchg with memory: $(grep -c 'lock \|mfence\|xchg .*(%' gcc-interp.diff)"
fi
echo "barrier instructions in gcc's MVM_interp_run and P6bigint.o, round 3 / now: $(grep -c 'lock \|mfence\|xchg .*(%' round3/gcc-interp.norm) / $(grep -c 'lock \|mfence\|xchg .*(%' "$scratch/gcc-interp-c11.norm") and $(grep -c 'lock \|mfence\|xchg .*(%' round3/gcc-P6bigint.s) / $(grep -c 'lock \|mfence\|xchg .*(%' ../gcc/P6bigint-c11.s)"
exit $status
