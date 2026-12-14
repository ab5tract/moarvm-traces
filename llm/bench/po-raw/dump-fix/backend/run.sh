#!/bin/sh
# P6opaque campaign (po), Task 6's fix wave (OB232): what each of Zig's two
# backends puts in a Debug object for a function that is declared, never
# defined and named only in an unevaluated @sizeOf(@TypeOf(...)) (glibc's
# __assert_single_arg, as translate-c gives assert to the Zig files), and
# whether a definition exported with .visibility = .hidden is hidden.
#   run.sh <scratch directory>
# out.txt has, per backend (-fllvm, -fno-llvm) and file, the symbols of the
# object and the sections whose relocations name the symbol. The build
# goes to the scratch directory, which is removed.
here=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/po-raw/dump-fix/backend
scratch=${1:?usage: run.sh <scratch directory>}/backend
mkdir -p "$scratch" && cd "$scratch" || exit 1
{
    echo "zig: $(/usr/bin/zig version)"
    for backend in -fllvm -fno-llvm; do
        for file in refers defines-hidden; do
            echo
            echo "== zig build-obj -fPIC -ODebug $backend $file.zig"
            /usr/bin/zig build-obj -fPIC -ODebug $backend --cache-dir "$scratch/cache" --global-cache-dir "$scratch/global-cache" "$here/$file.zig" || exit 1
            echo "readelf -sW, the symbols declared_elsewhere and caller:"
            readelf -sW "$file.o" | grep ' declared_elsewhere$\| caller$'
            echo "sections whose relocations name declared_elsewhere:"
            readelf -rW "$file.o" | awk '/^Relocation section/ { section = $3 } /declared_elsewhere/ { print "  " section }' | sort | uniq -c
        done
    done
} > "$here/out.txt" 2>&1
cd / && rm -rf "$scratch"
cat "$here/out.txt"
