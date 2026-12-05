#!/bin/sh
# text-cmp.sh PREFIX_A PREFIX_B SCRATCH_DIR: the disassembly of .text of the
# two libmoar.so (objdump -d --no-show-raw-insn): lines in each, lines that
# differ, the first three pairs, and the lines that still differ once the
# displacement of a (%rip) operand and objdump's "# address <symbol>" note
# are replaced by a placeholder (0: the two differ only in where
# rip-relative operands point).
prefix_root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/p6
for side in "$1" "$2"; do objdump -d --no-show-raw-insn -j .text "$prefix_root/$side/lib/libmoar.so" | sed -n '8,$p' > "$3/$side.dis"; done
echo "lines: $(wc -l < "$3/$1.dis") and $(wc -l < "$3/$2.dis")"
echo "lines that differ: $(diff "$3/$1.dis" "$3/$2.dis" | grep -c '^<')"
diff "$3/$1.dis" "$3/$2.dis" | grep '^[<>]' | head -6
normalise() { sed -E 's/-?0x[0-9a-f]+\(%rip\)/D(%rip)/; s/ +# [0-9a-f]+ <.*$//' "$1"; }
normalise "$3/$1.dis" > "$3/$1.norm"; normalise "$3/$2.dis" > "$3/$2.norm"
echo "lines that differ with the rip-relative displacements replaced: $(diff "$3/$1.norm" "$3/$2.norm" | grep -c '^[<>]')"
