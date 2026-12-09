#!/bin/sh
# OB27 without MoarVM: a C shared library defines a _Thread_local pointer
# (tlsvar.c), a Zig executable writes it through `extern threadlocal var`
# and reads it back through the library (main.zig), on the main thread and
# on a std.Thread. Built with -O Debug in four backend/linker choices.
#   run.sh <work dir>   (the sources are copied there; output on stdout)
set -u
ulimit -c 0
source_dir=$(cd "$(dirname "$0")" && pwd)
work_dir=$1
mkdir -p "$work_dir" && cd "$work_dir" || exit 1
command cp -f "$source_dir/tlsvar.c" "$source_dir/main.zig" .
zig version
zig build-lib -dynamic -lc -O ReleaseFast tlsvar.c -femit-bin=libtlsvar.so || exit 1
for flags in "" "-fno-llvm -fno-lld" "-fllvm -fno-lld" "-fllvm -flld"; do
    binary_name=main_$(echo "x$flags" | tr -d ' -')
    # shellcheck disable=SC2086
    zig build-exe -O Debug -lc $flags main.zig -L. -ltlsvar -rpath . -femit-bin=$binary_name > $binary_name.build.txt 2>&1
    build_status=$?
    ./$binary_name > $binary_name.run.txt 2>&1
    run_status=$?
    echo "-O Debug ${flags:-(default)}: build exit $build_status, run exit $run_status, $(head -1 $binary_name.run.txt)"
done
echo "objdump of main.main with the default backend (the write of line 10):"
objdump -d --no-show-raw-insn main_x | awk '/<main.main>:/ { on = 1 } on { print; if (++n > 12) exit }'
echo "dynamic relocations against shared_thread_local, -fllvm -flld:"
readelf -rW main_xfllvmflld | grep shared_thread_local
echo "dynamic relocations against shared_thread_local, default:"
readelf -rW main_x | grep shared_thread_local || echo "(none)"
