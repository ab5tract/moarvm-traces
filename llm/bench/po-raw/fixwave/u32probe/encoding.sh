#!/bin/sh
# Task 8 fix wave, the u32 JIT probe: what DynASM makes of
#     | mov TMP3d, [TMP2d];         (src/jit/x64/emit.dasc, sp_p6oget_u32)
# A 32-bit base register would need the address-size prefix 0x67
# ("67 44 8b 02" = mov r8d,[edx]); without it the bytes are
# "44 8b 02" = mov r8d,DWORD PTR [rdx], a read through the full pointer.
#   encoding.sh <emit.c that the build generated> > encoding.txt
# Run from this directory. Prints the .dasc lines, the action-list bytes
# of the three arms from emit.c, the count of both byte sequences in the
# JIT's own dumps of the probe (MVM_JIT_DUMP_BYTECODE=1, the two frames
# that have the read) and the instructions around the read.
emit_c=$1
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
echo "== src/jit/x64/emit.dasc"
grep -n 'MVM_OP_sp_p6oget_i32) {' -A8 "$moarvm_dir/src/jit/x64/emit.dasc"
echo "== bracketed 32-bit registers in emit.dasc: $(grep -c '\[[A-Z0-9]*d[]+ ]' "$moarvm_dir/src/jit/x64/emit.dasc") line(s)"
grep -n '\[[A-Z0-9]*d[]+ ]' "$moarvm_dir/src/jit/x64/emit.dasc"
echo "== address-size prefix in 3rdparty/dynasm/dasm_x86.lua: $(grep -ci 'addr32\|0x67' "$moarvm_dir/3rdparty/dynasm/dasm_x86.lua") line(s) with addr32 or 0x67"
echo "== the action list of $emit_c (bytes up to the 0xff stop)"
python3 - "$emit_c" <<'PY'
import re, sys
source = open(sys.argv[1]).read()
action_text = re.search(r'static const unsigned char actions\[\d+\] = \{(.*?)\};', source, re.S).group(1)
actions = [int(number) for number in re.findall(r'\d+', action_text)]
for line in re.finditer(r'//\| (movsxd TMP3, dword \[TMP2\];|mov TMP3d, \[TMP2d\];|mov TMP3, \[TMP2\];)\n\s*dasm_put\(Dst, (\d+)\);', source):
    offset = int(line.group(2))
    stop = actions.index(255, offset)
    print('%-32s dasm_put(Dst, %4d): %s' % (line.group(1), offset, ' '.join('%02x' % byte for byte in actions[offset:stop])))
PY
for side in po-o-base po-c-base; do
    for dump in jit-$side/moar-jit-*.bin; do
        listing=$(objdump -D -b binary -mi386:x86-64 -M intel "$dump")
        echo "== $dump: '44 8b 02' $(echo "$listing" | grep -c '	44 8b 02 '), '67 44 8b 02' $(echo "$listing" | grep -c '67 44 8b 02')"
        echo "$listing" | grep -B6 -A1 '	44 8b 02 '
    done
done
