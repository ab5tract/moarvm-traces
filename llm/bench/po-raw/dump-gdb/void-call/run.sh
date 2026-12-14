#!/bin/sh
# P6opaque campaign (po), Task 6: gdb's `call` of exported Zig functions,
# with and without a cast. exports.zig is compiled with debug info to an
# object, which gcc links into a shared library (as the Perl build links
# the Zig object into libmoar.so); main.c is linked against it and stopped
# in stop_here. out.txt has gdb's answers and the DWARF of one function's
# return type. The build goes to a scratch directory that is removed.
#   run.sh <scratch directory>
here=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/po-raw/dump-gdb/void-call
scratch=${1:?usage: run.sh <scratch directory>}/void-call
mkdir -p "$scratch" && cd "$scratch" || exit 1
/usr/bin/zig build-obj -fPIC -ODebug -lc --cache-dir "$scratch/cache" --global-cache-dir "$scratch/global-cache" "$here/exports.zig" || exit 1
gcc -shared -o libexports.so exports.o || exit 1
gcc -g -O0 -o main "$here/main.c" -L. -Wl,-rpath,"$scratch" -lexports || exit 1
{
    echo "zig: $(/usr/bin/zig version)"
    echo "gdb: $(gdb --version | head -1)"
    echo
    for call in 'call void_other_name(1)' 'call void_same_name(2)' 'call void_export_fn(3)' 'call int_export_fn(4)' \
                'call (void)void_other_name(5)' 'call (void)void_same_name(6)' 'call (void)void_export_fn(7)'; do
        echo "(gdb) $call"
        gdb -batch -iex "set auto-load off" -iex "set debuginfod enabled off" -ex "break stop_here" -ex run -ex "$call" ./main 2>&1 |
            sed -n '/^Breakpoint 1, /,$p' | sed 1,2d
    done
    echo
    echo "readelf --debug-dump=info libexports.so: the entry of void_export_fn and the type its DW_AT_type names"
    readelf --debug-dump=info libexports.so > info.txt 2>/dev/null
    type_offset=$(grep -A2 'DW_AT_name.*: void_export_fn$' info.txt | sed -n 's/.*DW_AT_type *: <0x\([0-9a-f]*\)>.*/\1/p' | head -1)
    grep -B1 -A4 'DW_AT_name.*: void_export_fn$' info.txt | head -8
    grep -A1 "<$type_offset>: Abbrev" info.txt
} > "$here/out.txt" 2>&1
cd / && rm -rf "$scratch"
cat "$here/out.txt"
