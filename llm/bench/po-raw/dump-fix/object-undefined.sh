#!/bin/sh
# P6opaque campaign (po), Task 6's fix wave (OB232): what the Zig object
# leaves undefined that is not the VM's or an ordinary libc function, per
# build mode, built as the Perl Makefile builds it (zig build zig-objects,
# -Dlto=false, so that the object is ELF and not bitcode). gcc links that
# object into libmoar.so: a symbol of Zig's compiler-rt in the list is one
# that link cannot resolve.
#   object-undefined.sh <scratch directory>
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/po-raw/dump-fix
scratch=${1:?usage: object-undefined.sh <scratch directory>}
cd "$moarvm_dir" || exit 1
{
    echo "MoarVM $(git rev-parse --short HEAD) + the held-back line"
    for options in "-Doptimize=debug" "-Doptimize=safe -Dstrip=false" "-Doptimize=fast"; do
        # shellcheck disable=SC2086
        systemd-run --user --scope -q -p MemoryMax=10G /usr/bin/zig build zig-objects --prefix "$scratch/object-undefined" $options -Dlto=false -Ddebug-helpers=true > "$scratch/object-undefined.log" 2>&1
        echo
        echo "== zig build zig-objects $options -Dlto=false -Ddebug-helpers=true: exit $?"
        echo "undefined symbols whose name starts with __ or has zig in it:"
        nm -u "$scratch/object-undefined/lib/moar_zig.o" | awk '{print $2}' | grep '^__\|zig' | tr '\n' ' '
        echo
        rm -rf "$scratch/object-undefined" "$scratch/object-undefined.log"
    done
} > "$here/object-undefined.txt" 2>&1
cat "$here/object-undefined.txt"
