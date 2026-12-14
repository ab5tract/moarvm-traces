#!/bin/sh
# P6opaque campaign (po), Task 6's fix wave: the Perl `--debug --zig` build
# after OB232's fix, in a copy of the source (source-copy.sh), so that
# nothing is built or cleaned in the checkout.
#   perl-debug-zig.sh <scratch directory> <output directory>
# 1. The Zig object in the fast mode, with build/zig/zigimpl.zig as it is
#    and with OB232's fix taken out of the copy (`.use_llvm = true`, and
#    the stack check left to the mode): the two objects compared (the fix
#    must not change a mode that used LLVM already).
# 2. perl Configure.pl --debug --zig=/usr/bin/zig --prefix=<scratch prefix>
#    and make -j12 install, with nothing added to the link.
# 3. The gdb session of ../dump-gdb/run.sh on that prefix (the Zig dump,
#    the call cast), compared with the fixed C's session.
# 4. The same session with the plain call.
# Then the copy, the prefix and the objects are removed.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/po-raw/dump-fix
gdb_dir=$moarvm_dir/traces/llm/bench/po-raw/dump-gdb
stage0=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/src/vm/moar/stage0
scratch=${1:?usage: perl-debug-zig.sh <scratch directory> <output directory>}
out=${2:?usage: perl-debug-zig.sh <scratch directory> <output directory>}
copy=$scratch/src-z
prefix=$scratch/po-dump-zfix
mkdir -p "$out" || exit 1
limited() { systemd-run --user --scope -q -p MemoryMax=10G "$@"; }
{
    sh "$here/source-copy.sh" "$copy" || exit 1
    cd "$copy" || exit 1
    echo
    echo "== 1. the fast object, with and without OB232's fix (.use_llvm = true, no stack check in Debug)"
    limited /usr/bin/zig build zig-objects --prefix "$scratch/obj-with" -Doptimize=fast > "$out/object-with.log" 2>&1
    echo "with: exit $?, $(sha256sum < "$scratch/obj-with/lib/moar_zig.o" | cut -c1-16), $(wc -c < "$scratch/obj-with/lib/moar_zig.o") bytes, $(file -b "$scratch/obj-with/lib/moar_zig.o")"
    sed -i 's/, \.use_llvm = true })/ })/; s/= if (opts.optimize == .debug) false else null;/= null;/' build/zig/zigimpl.zig
    grep -n 'b.addObject\|const object_stack_check' build/zig/zigimpl.zig
    limited /usr/bin/zig build zig-objects --prefix "$scratch/obj-without" -Doptimize=fast > "$out/object-without.log" 2>&1
    echo "without: exit $?, $(sha256sum < "$scratch/obj-without/lib/moar_zig.o" | cut -c1-16), $(wc -c < "$scratch/obj-without/lib/moar_zig.o") bytes"
    cmp "$scratch/obj-with/lib/moar_zig.o" "$scratch/obj-without/lib/moar_zig.o" && echo "the two objects: the same bytes"
    command cp -f "$moarvm_dir/build/zig/zigimpl.zig" build/zig/zigimpl.zig
    rm -rf zig-out .zig-cache "$scratch/obj-with" "$scratch/obj-without"
    echo
    echo "== 2. perl Configure.pl --debug --zig=/usr/bin/zig --prefix=<scratch>/po-dump-zfix && make -j12 install"
    limited sh -c "ulimit -c 0; perl Configure.pl --debug --zig=/usr/bin/zig --prefix=$prefix > $out/configure.log 2>&1 && make -j12 install > $out/make.log 2>&1"
    echo "exit $?"
    grep -n '^ZIG_BUILD_FLAGS' Makefile
    grep -m1 '^LDFLAGS' Makefile
    grep -n 'linking libmoar\|linking moar\|undefined\|collect2\|Error ' "$out/make.log"
    echo "nm zig-out/lib/moar_zig.o | grep assert_single:"
    nm zig-out/lib/moar_zig.o | grep assert_single
    echo "nm -D <prefix>/lib/libmoar.so | grep assert_single:"
    nm -D "$prefix/lib/libmoar.so" | grep assert_single
    echo "nm -D --defined-only <prefix>/lib/libmoar.so | grep -i dump_p6opaque:"
    nm -D --defined-only "$prefix/lib/libmoar.so" | grep -i dump_p6opaque
    echo "moar --version: $("$prefix/bin/moar" --version 2>&1)"
    echo "moar nqp.moarvm -e 'say(6*7)' (nqp's stage0): $("$prefix/bin/moar" --libpath="$stage0" "$stage0/nqp.moarvm" -e 'say(6*7)' 2>&1)"
    echo
    echo "== 3. gdb on that build (dump-gdb/run.sh, the call cast), and against the fixed C's session"
    DUMP_BUILD_DIR=$copy DUMP_GDB_SCRIPT=dump-void.gdb sh "$gdb_dir/run.sh" "$prefix" out-zig-fixed
    sh "$gdb_dir/compare-outs.sh" out-zig-fixed out-c-fixed
    echo
    echo "== 4. the same with the plain call (dump.gdb), and against the fixed C's session"
    DUMP_BUILD_DIR=$copy sh "$gdb_dir/run.sh" "$prefix" out-zig-fixed-plain-call
    sh "$gdb_dir/compare-outs.sh" out-zig-fixed-plain-call out-c-fixed
    grep -h 'unknown return type' "$gdb_dir"/out-zig-fixed-plain-call/*.gdb | sort | uniq -c
    cd / && rm -rf "$copy" "$prefix"
    echo
    echo "removed: the copy and the prefix"
} 2>&1 | sed "s|$scratch|<scratch>|g" > "$out/perl-debug-zig.txt"
sed -i "s|$scratch|<scratch>|g" "$out/configure.log" "$out/make.log" "$out/object-with.log" "$out/object-without.log" 2>/dev/null
