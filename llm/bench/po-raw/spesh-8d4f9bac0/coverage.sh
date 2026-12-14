#!/bin/sh
# The hook arms of P6opaque's spesh hook (src/6model/reprs/P6opaque.c,
# `spesh`) that each p6opaque program reaches, from the whole specialiser
# log of one blocking spesh run on the prefix named (the census keeps only the
# program's own routines and the instructions of interest; this counts every
# comment the hook writes, wherever it lands, and the instructions it
# produces). The log prints an instruction's comment after its operands when
# it has one comment, and each on a line of its own before the instruction
# when it has more (src/spesh/dump.c); the patterns that name an instruction
# expect the first form, the "commented, left as it is" one the second.
# This is base-review/coverage.sh with the prefix as an argument (Task 5,
# po-spesh.md: po-c-base, whose hook is the C, against po-o-base, whose hook
# is the Zig one). That one is base/coverage.sh after Task 3's review (po-base.md, "After the
# review"): the const_i64 row's label names only unbox_i and decont_i (the
# fold of unbox_u/decont_u writes the same comment, and no program can reach
# it), and one more row counts a commented attribute instruction that
# carries the comment in the first form (none so far: the JIT's comment
# always stands beside the hook's there).
#   coverage.sh PREFIX_NAME SCRATCH_DIR OUTPUT_FILE
# One block per program: per pattern, the number of log lines that match.
# The box_i/box_u rewrites to sp_fastbox_i(_ic)/sp_fastbox_u(_ic) are
# P6int's hook (same comment text), so they are not counted.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix=$moarvm_dir/.superpowers/pb/$1
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
rakudo=/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m
scratch_dir=$2 output_file=$3
mkdir -p "$scratch_dir" || exit 1
cd "$moarvm_dir" || exit 1
: > "$output_file"
for program in p6opaque-attrs p6opaque-autoviv p6opaque-box p6opaque-mixin p6opaque-serial p6opaque-errors; do
    case $program in
        p6opaque-mixin) runner=$rakudo file=tools/bench/repr/$program.raku ;;
        *) runner=$nqp file=tools/bench/repr/$program.nqp ;;
    esac
    log=$scratch_dir/$program.spesh.log
    systemd-run --user --scope -q -p MemoryMax=10G \
        env -i HOME="$HOME" PATH="$PATH" LD_LIBRARY_PATH="$prefix/lib" RAKUDO_NO_PRECOMPILATION=1 MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$log" \
        timeout 900 "$runner" "$file" > "$scratch_dir/$program.out" 2> "$scratch_dir/$program.err"
    echo "== $program (exit $?, stderr $(wc -c < "$scratch_dir/$program.err") bytes)" >> "$output_file"
    while IFS='|' read -r label pattern; do
        printf '%s\t%s\n' "$(grep -c -E -e "$pattern" "$log")" "$label" >> "$output_file"
    done <<'PATTERNS'
create: sp_fastcreate|sp_fastcreate .*# \[[0-9]+\] sp_fastcreate of a
getattr_o: sp_get_o|sp_get_o .*# \[[0-9]+\] getattrs?_o of
getattr_o: sp_getvt_o|sp_getvt_o .*# \[[0-9]+\] getattrs?_o of
getattr_o: sp_getvc_o|sp_getvc_o .*# \[[0-9]+\] getattrs?_o of
getattr_o: sp_p6oget_o (mixin)|sp_p6oget_o .*# \[[0-9]+\] getattrs?_o of
getattr_o: sp_p6ogetvt_o (mixin)|sp_p6ogetvt_o .*# \[[0-9]+\] getattrs?_o of
getattr_o: sp_p6ogetvc_o (mixin)|sp_p6ogetvc_o .*# \[[0-9]+\] getattrs?_o of
getattr_i: sp_p6oget_i|sp_p6oget_i .*# \[[0-9]+\] getattrs?_i of
getattr_i: sp_p6oget_i32|sp_p6oget_i32 .*# \[[0-9]+\] getattrs?_i of
getattr_u: sp_p6oget_u|sp_p6oget_u .*# \[[0-9]+\] getattrs?_u of
getattr_u: sp_p6oget_u32|sp_p6oget_u32 .*# \[[0-9]+\] getattrs?_u of
getattr_n: sp_p6oget_n|sp_p6oget_n .*# \[[0-9]+\] getattrs?_n of
getattr_s: sp_p6oget_s|sp_p6oget_s .*# \[[0-9]+\] getattrs?_s of
bindattr_o: sp_bind_o|sp_bind_o .*# \[[0-9]+\] bindattrs?_o of
bindattr_o: sp_p6obind_o (mixin)|sp_p6obind_o .*# \[[0-9]+\] bindattrs?_o of
bindattr_i: sp_p6obind_i|sp_p6obind_i .*# \[[0-9]+\] bindattrs?_i of
bindattr_i: sp_p6obind_i32|sp_p6obind_i32 .*# \[[0-9]+\] bindattrs?_i of
bindattr_u: sp_p6obind_u|sp_p6obind_u .*# \[[0-9]+\] bindattrs?_u of
bindattr_u: sp_p6obind_u32|sp_p6obind_u32 .*# \[[0-9]+\] bindattrs?_u of
bindattr_n: sp_p6obind_n|sp_p6obind_n .*# \[[0-9]+\] bindattrs?_n of
bindattr_s: sp_p6obind_s|sp_p6obind_s .*# \[[0-9]+\] bindattrs?_s of
getattr/bindattr _i/_u commented, left as it is (the comment on its own line)|^ *# \[[0-9]+\] (get|bind)attrs?_[iu] of '
getattr/bindattr _i/_u commented, left as it is (the comment after the operands)|^ +(get|bind)attrs?_[iu] .*# \[[0-9]+\] (get|bind)attrs?_[iu] of '
box_i: sp_fastbox_bi|sp_fastbox_bi .*# \[[0-9]+\] box_i into a
box_i: sp_fastbox_bi_ic|sp_fastbox_bi_ic .*# \[[0-9]+\] box_i into a
box_u: sp_fastbox_bu|sp_fastbox_bu .*# \[[0-9]+\] box_u into a
box_u: sp_fastbox_bu_ic|sp_fastbox_bu_ic .*# \[[0-9]+\] box_u into a
box_i/box_u: could have made literal|# \[[0-9]+\] could have made literal
box_n: sp_fastcreate + sp_bind_n (P6num writes the same comment; types below)|# \[[0-9]+\] box_n into a
box_s: sp_fastcreate + sp_bind_s_nowb (P6str writes the same comment; types below)|# \[[0-9]+\] box_s into a
box_s: would have known literal value|# \[[0-9]+\] would have known literal value
unbox_i/decont_i: const_i64 (unboxed literal; the unbox_u/decont_u fold, same comment, is unreachable)|const_i64 .*# \[[0-9]+\] unboxed literal to value -?[0-9]+
unbox_i/decont_i: sp_p6oget_bi|sp_p6oget_bi .*# \[[0-9]+\] (unbox|decont)_i a
unbox_u/decont_u: sp_p6oget_bu|sp_p6oget_bu .*# \[[0-9]+\] (unbox|decont)_u a
unbox_n/decont_n: const_n64 (unboxed literal)|const_n64 .*# \[[0-9]+\] unboxed literal to value -?[0-9]+\.[0-9]+
unbox_n/decont_n: sp_p6oget_n|sp_p6oget_n .*# \[[0-9]+\] (unbox|decont)_n a
unbox_s/decont_s: sp_getspeshslot (unboxed literal string)|sp_getspeshslot .*# \[[0-9]+\] unboxed literal string
unbox_s/decont_s: sp_p6oget_s|sp_p6oget_s .*# \[[0-9]+\] (unbox|decont)_s a
default: reprop unsupported (any type)|# \[[0-9]+\] reprop .* unsupported in P6Opaque
PATTERNS
    echo "-- the types of the box_n and box_s comments (a P6opaque box type is P6opaque's arm, BOOTNum and BOOTStr are P6num's and P6str's):" >> "$output_file"
    grep -o -E '# \[[0-9]+\] box_[ns] into a .*' "$log" | sed 's/^# \[[0-9]*\] //' | sort | uniq -c >> "$output_file"
    rm -f "$log"
done
