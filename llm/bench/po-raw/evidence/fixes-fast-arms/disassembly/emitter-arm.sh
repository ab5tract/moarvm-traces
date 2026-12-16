#!/bin/sh
# The machine code the x64 emitter makes for sp_add_I, sp_sub_I and sp_mul_I:
# arith/arith.raku under po-c-base with MVM_SPESH_BLOCKING=1, a spesh log and
# MVM_JIT_DUMP_BYTECODE=1 (the JIT writes each compiled frame to
# $TMPDIR/moar-jit.<pid>/moar-jit-<nr>.bin and names the file in the log, before
# the "After:" of the specialisation it belongs to). The
# first specialisation of Int's infix:<+>, infix:<-> and infix:<*> whose code
# after optimisation holds the op is disassembled whole
# (emitter-<label>-<op>.s: objdump -D -b binary -mi386:x86-64), and the op's
# code is cut out of it (emitter-<label>-<op>-arm.s: from the load of the first
# operand's register to the label after the call of the fallback function).
# The log and the dumps are not kept.
#   emitter-arm.sh <label> [<scratch directory>]
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
P=$M/.superpowers/pb
rakudo_binary=/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m
here=$(cd "$(dirname "$0")" && pwd)
label=${1:?usage: emitter-arm.sh <label> [<scratch directory>]}
scratch=${2:-/home/longwalker/.claude/jobs/141b3e12/tmp}
dump_dir=$scratch/fixes-fast-arms-jitdump-$label
spesh_log=$scratch/fixes-fast-arms-jitdump-$label.spesh.log
[ -e "$dump_dir" ] && { echo "$dump_dir exists" >&2; exit 64; }
mkdir -p "$dump_dir"
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
status=0
{
    echo "$(date '+%F %T') po-c-base: $("$P/po-c-base/bin/moar" --version | head -1)"
    # shellcheck disable=SC2086
    (cd "$scratch" && env $scrub TMPDIR=$dump_dir LD_LIBRARY_PATH=$P/po-c-base/lib RAKUDO_NO_PRECOMPILATION=1 MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG=$spesh_log MVM_JIT_DUMP_BYTECODE=1 timeout 900 $rakudo_binary "$here/../arith/arith.raku" > "$dump_dir/stdout" 2> "$dump_dir/stderr")
    echo "arith.raku with MVM_JIT_DUMP_BYTECODE=1: exit $?; $(find "$dump_dir" -name 'moar-jit-*.bin' | wc -l) frames dumped"
    for op in add sub mul; do
        case $op in add) sign='+' ;; sub) sign='-' ;; mul) sign='*' ;; esac
        dumped=$(awk -v frame="'infix:<$sign>'" -v op="sp_${op}_I" '
            /^Before:/ { last_dump = "" }
            /^JIT: Dumped bytecode to / { last_dump = $5 }
            /^After:/ { in_after = 1; has_op = 0; getline; is_frame = ($3 == frame); next }
            in_after && is_frame && $1 == op { has_op = 1 }
            /^JIT was / { if (in_after && is_frame && has_op && last_dump != "") { print last_dump; exit } in_after = 0 }' "$spesh_log")
        if [ -z "$dumped" ] || [ ! -e "$dumped" ]; then echo "$op: no dumped frame of infix:<$sign> with sp_${op}_I"; status=1; continue; fi
        objdump -D -b binary -mi386:x86-64 --no-show-raw-insn "$dumped" | sed -n '/^ *0:/,$p' > "$here/emitter-$label-$op.s"
        # The op's code: back from the first test of a flag to the load of the
        # first operand's register (eleven instructions), on to the instruction
        # after the third call that follows it (the small arm's allocation, the
        # slow path's allocation, the fallback function).
        awk '
            { line[NR] = $0 }
            /cmp +\$0xffffffff,%r9d/ && !first { first = NR }
            END {
                if (!first) exit 1
                calls = 0
                for (n = first - 11; n <= NR; n++) {
                    print line[n]
                    if (calls == 3) break
                    if (line[n] ~ /call/) calls++
                }
            }' "$here/emitter-$label-$op.s" > "$here/emitter-$label-$op-arm.s" || { echo "$op: no test of the flag found"; status=1; }
        echo "$op: infix:<$sign>, $(basename "$dumped"), $(wc -c < "$dumped") bytes, $(wc -l < "$here/emitter-$label-$op.s") instructions; the op's code $(wc -l < "$here/emitter-$label-$op-arm.s") lines; lock, mfence or xchg in the op's code: $(grep -c 'lock\|mfence\|xchg' "$here/emitter-$label-$op-arm.s")"
    done
    rm -f "$spesh_log"
    rm -rf "$dump_dir"
    echo "exit $status"
} > "$here/emitter-$label.txt" 2>&1
exit $status
