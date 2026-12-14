#!/bin/sh
# P6opaque campaign (po), Task 6: MVM_dump_p6opaque under gdb, on the
# objects of the dump's unit tests.
#   run.sh <prefix of a `perl Configure.pl --debug` build of the checkout> [<out dir name>]
# Without --zig the prefix's libmoar is C with DEBUG_HELPERS and the dump is
# the C's (out/, the default); with --zig and P6opaque's line in
# [zig-reprs] it is the Zig one (out-zig/). The checkout still has that
# build's src/gen/config.h, which the harness is compiled against with the
# Makefile's own include paths. DUMP_HARNESS_LDFLAGS is added to the
# harness's link (a --debug --zig libmoar has an undefined
# __assert_single_arg, which the link of an executable refuses without
# -Wl,--allow-shlib-undefined; po-dump.md section 4). DUMP_GDB_SCRIPT names
# the gdb script: dump.gdb (the default) calls the dump plainly, which gdb
# refuses for the Zig one; dump-void.gdb casts the call. DUMP_BUILD_DIR is
# the directory the prefix was built in (its Makefile and src/gen/config.h
# are read), the checkout by default; a copy made by
# ../dump-fix/source-copy.sh otherwise. Per scenario of
# dump-harness.c, under the out dir:
#   <scenario>.stdout  the harness's own lines (the addresses the dump prints)
#   <scenario>.stderr  what the dump printed
#   <scenario>.gdb     gdb's own output (a signal in the called function)
# (of the scenario wide, wide.stderr.head and wide.stderr.tail only)
# check.txt has the checks of the build: the flag, the symbols. compare.txt
# has compare.py's answer: main.stderr against the text the unit test
# expects.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/po-raw/dump-gdb
prefix=${1:?usage: run.sh <prefix>}
out_dir=$here/${2:-out}
mkdir -p "$out_dir" || exit 1
build_dir=${DUMP_BUILD_DIR:-$moarvm_dir}
cd "$build_dir" || exit 1
{
    echo "commit: $(git -C "$moarvm_dir" rev-parse --short HEAD)"
    echo "build directory: $build_dir"
    [ -f source-copy.txt ] && cat source-copy.txt
    echo "moar --version: $("$prefix/bin/moar" --version)"
    echo "Makefile CFLAGS: $(grep -m1 '^CFLAGS' Makefile)"
    echo "Makefile ZIG_BUILD_FLAGS: $(grep -m1 '^ZIG_BUILD_FLAGS' Makefile)"
    echo "DEBUG_HELPERS in CFLAGS: $(grep -m1 '^CFLAGS' Makefile | grep -c -- -DDEBUG_HELPERS)"
    echo "dynamic symbols of libmoar.so with dump_p6opaque in the name:"
    nm -D --defined-only "$prefix/lib/libmoar.so" | grep -i dump_p6opaque
    echo "gdb: $(gdb --version | head -1)"
    echo "DUMP_HARNESS_LDFLAGS: ${DUMP_HARNESS_LDFLAGS:-}"
    echo "gdb script: ${DUMP_GDB_SCRIPT:-dump.gdb}"
} > "$out_dir/check.txt"
include_paths=$(sed -n '/^CINCLUDES/,/[^\\]$/p' Makefile | sed 's/^CINCLUDES *= *//; s/\\$//' | tr '\n' ' ')
# shellcheck disable=SC2086
gcc -std=gnu99 -O0 -g -D_GNU_SOURCE -DDEBUG_HELPERS $include_paths -o "$out_dir/dump-harness" "$here/dump-harness.c" \
    -L"$prefix/lib" -Wl,-rpath,"$prefix/lib" -lmoar ${DUMP_HARNESS_LDFLAGS:-} || exit 1
for scenario in main code-type frameless unsigned wide; do
    timeout 300 gdb -batch -iex "set auto-load off" -x "$here/${DUMP_GDB_SCRIPT:-dump.gdb}" \
        -ex "run $scenario > $out_dir/$scenario.stdout 2> $out_dir/$scenario.stderr" \
        "$out_dir/dump-harness" > "$out_dir/$scenario.gdb" 2>&1
    echo "$scenario: gdb exit $?" >> "$out_dir/check.txt"
done
rm -f "$out_dir/dump-harness"
# The wide dump is 32,768 times the same attribute: its size, its count of
# ", " and its two ends are kept, not the file.
{
    echo "wide.stderr: $(wc -c < "$out_dir/wide.stderr") bytes, $(grep -o ', ' "$out_dir/wide.stderr" | wc -l) times \", \", $(grep -o '\$!a=0' "$out_dir/wide.stderr" | wc -l) times \"\$!a=0\""
} >> "$out_dir/check.txt"
head -c 120 "$out_dir/wide.stderr" > "$out_dir/wide.stderr.head"
tail -c 60 "$out_dir/wide.stderr" > "$out_dir/wide.stderr.tail"
rm -f "$out_dir/wide.stderr"
python3 "$here/compare.py" "$moarvm_dir/src/zig/6model/test/p6opaque_test.zig" "$out_dir" > "$out_dir/compare.txt" 2>&1
echo "compare.py exit $?" >> "$out_dir/compare.txt"
cat "$out_dir/compare.txt"
