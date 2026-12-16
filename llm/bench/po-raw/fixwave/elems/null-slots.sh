#!/bin/sh
# Lists, for every C REPR table under src/ (a `static const MVMREPROps ... = {`
# initializer), the lines that put NULL in a slot. A slot's name is the
# comment the table writes beside the NULL. Slots that reprs.c has a default
# function for are `elems` and the members of the four *_funcs groups; the
# rest (initialize, copy_to, change_type, the serialization and gc slots,
# spesh, unmanaged_size, describe_refs) have no default and callers test
# them or the REPR is never asked.
#   null-slots.sh <MoarVM checkout>
cd "$1" || exit 1
grep -rl --include='*.c' 'MVMREPROps .*= {' src | sort | while read -r repr_file; do
    awk -v repr_file="$repr_file" '
        /MVMREPROps .*= \{/ { in_table = 1; next }
        in_table && /^};/   { in_table = 0 }
        in_table && /NULL/  { sub(/^[ \t]+/, ""); print repr_file ":" FNR ": " $0 }
    ' "$repr_file"
done
