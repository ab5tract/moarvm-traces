#!/bin/sh
# shape.sh OUT_DIR: the machine code of the box functions of P6num and P6str
# in the control's and the head's libmoar.so (both stripped; no build is
# made). P6str's are exported (MVMP6str_get_str, MVMP6str_set_str). P6num's
# are reached through its table only: the table's address is what
# MVMP6num_initialize returns, and the functions' addresses are the
# R_X86_64_RELATIVE relocations of the table's slots 11 (box_funcs.set_num)
# and 12 (box_funcs.get_num), counted in pointers from the table's start
# (struct MVMREPROps, src/6model/6model.h: four pointers, the five of
# attr_funcs, then set_int, get_int, set_num, get_num).
# P6int's set_int and get_int are exported (MVMP6int_set_int,
# MVMP6int_get_int); its set_uint and get_uint are the table's slots 15 and
# 16, found as P6num's are.
# Writes OUT_DIR/<prefix>-p6str.txt, <prefix>-p6num.txt, <prefix>-p6int.txt
# (objdump -d --no-show-raw-insn) and <prefix>-p6num-table.txt,
# <prefix>-p6int-table.txt (the table's address and the slots read).
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: shape.sh OUT_DIR" >&2; exit 64; }
prefix_root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/p6
for prefix in p6-c-base p6-n-base; do
    library=$prefix_root/$prefix/lib/libmoar.so
    for symbol in MVMP6str_get_str MVMP6str_set_str; do
        objdump -d --no-show-raw-insn --disassemble=$symbol "$library" | sed -n '/>:$/,/^$/p'
    done > "$out_dir/$prefix-p6str.txt"
    table_address=$(objdump -d --no-show-raw-insn --disassemble=MVMP6num_initialize "$library" | sed -n 's/.*lea .*# \([0-9a-f]*\) .*/\1/p' | head -1)
    {
        echo "table 0x$table_address (from the lea in MVMP6num_initialize)"
        for slot in 11 12; do
            slot_address=$(printf '%016x' $(( 0x$table_address + 8 * slot )))
            function_address=$(readelf -rW "$library" | awk -v slot_address="$slot_address" '$1 == slot_address && $3 == "R_X86_64_RELATIVE" { print $4 }')
            echo "slot $slot at 0x$slot_address -> 0x$function_address"
        done
    } > "$out_dir/$prefix-p6num-table.txt"
    set_num_address=$(sed -n 's/^slot 11 .* -> 0x//p' "$out_dir/$prefix-p6num-table.txt")
    objdump -d --no-show-raw-insn --start-address=0x$set_num_address --stop-address=$(printf '0x%x' $(( 0x$set_num_address + 0x40 ))) "$library" | grep '^ ' > "$out_dir/$prefix-p6num.txt"
    int_table_address=$(objdump -d --no-show-raw-insn --disassemble=MVMP6int_initialize "$library" | sed -n 's/.*lea .*# \([0-9a-f]*\) .*/\1/p' | head -1)
    {
        echo "table 0x$int_table_address (from the lea in MVMP6int_initialize)"
        for slot in 9 10 15 16; do
            slot_address=$(printf '%016x' $(( 0x$int_table_address + 8 * slot )))
            readelf -rW "$library" | awk -v slot_address="$slot_address" -v slot="$slot" '$1 == slot_address { print "slot " slot " at 0x" slot_address " -> 0x" $4 " " $3 " " $5 }'
        done
    } > "$out_dir/$prefix-p6int-table.txt"
    {
        for symbol in MVMP6int_set_int MVMP6int_get_int; do
            objdump -d --no-show-raw-insn --disassemble=$symbol "$library" | sed -n '/>:$/,/^$/p'
        done
        for slot in 15 16; do
            function_address=$(sed -n "s/^slot $slot .* -> 0x\([0-9a-f]*\) .*/\1/p" "$out_dir/$prefix-p6int-table.txt")
            echo "slot $slot, 0x$function_address:"
            objdump -d --no-show-raw-insn --start-address=0x$function_address --stop-address=$(printf '0x%x' $(( 0x$function_address + 0x28 ))) "$library" | grep '^ '
        done
    } > "$out_dir/$prefix-p6int.txt"
done
