#!/bin/sh
# stage2-build.sh NAME "FILE:BYTES:KIND ..." [ZIG BUILD OPTIONS]: a
# diagnostic build with a shifted layout, for the benchmark hunt. Nothing of
# it is committed. For every FILE:BYTES:KIND it adds one line, as line 2 of
# the C source FILE (after `#include "moar.h"`), and BYTES has to be a
# multiple of 16:
#   KIND function  a kept, never-called static function of BYTES - 1 bytes
#                  of nop and a ret. It is the first code of FILE: the code
#                  of FILE and of every C file behind it in
#                  build/sources.list moves up by BYTES. It also adds a
#                  frame description to .eh_frame, which sits before .text,
#                  so every function of the library moves up by a further
#                  0x20 per function pad.
#   KIND section   a file-scope assembly statement: BYTES bytes of nop in a
#                  section of their own with the "retain" flag. The linker
#                  puts such sections together between libuv's code and the
#                  Zig object's, whichever FILE they come from: everything
#                  behind libuv moves up by BYTES and nothing else changes.
#                  (In plain .text the linker's garbage collection drops the
#                  bytes.)
# Both behaviours were found by building (first-attempt/ has the three
# builds that showed them) and are checked for each build with deltas.sh.
# Then it builds the prefix <MoarVM>/.superpowers/p6/NAME with
# p6-prefixes-raw/build.sh (one build, MemoryMax=10G, load under 2), puts
# every file back from the copy it took, and prints the diff that was built
# and, after the build, `git status --short -- src build build.zig`, which
# has to be empty.
name=$1; pads=$2; shift 2
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
cd "$moarvm_dir" || exit 1
[ -z "$(git status --short -- src build build.zig)" ] || { echo "the tree is not clean" >&2; exit 1; }
backup_dir=$(mktemp -d /tmp/claude-1000/p6-hunt-pad.XXXXXX)
restore() {
    for pad in $pads; do
        source_file=${pad%%:*}
        backup=$backup_dir/$(echo "$source_file" | tr / _)
        [ -f "$backup" ] && command cp -p "$backup" "$source_file"
    done
    rm -rf "$backup_dir"
}
for pad in $pads; do
    source_file=${pad%%:*}; pad_rest=${pad#*:}; pad_bytes=${pad_rest%%:*}; pad_kind=${pad_rest#*:}
    [ "$(sed -n 1p "$source_file")" = '#include "moar.h"' ] || { echo "$source_file: line 1 is not the include" >&2; restore; exit 1; }
    case $pad_kind in
        function) pad_line="__attribute__((used, retain, noinline)) static void mvm_p6_hunt_layout_pad(void) { __asm__ volatile(\".skip $(( pad_bytes - 1 )), 0x90\"); } /* P6 hunt: diagnostic, never committed */" ;;
        section) pad_line="__asm__(\".pushsection .text.mvm_p6_hunt_pad,\\\"axR\\\",@progbits\\n.skip $pad_bytes, 0x90\\n.popsection\\n\"); /* P6 hunt: diagnostic, never committed */" ;;
        *) echo "$pad: KIND is function or section" >&2; restore; exit 64 ;;
    esac
    backup=$backup_dir/$(echo "$source_file" | tr / _)
    command cp -p "$source_file" "$backup"
    { sed -n 1p "$backup"; printf '%s\n' "$pad_line"; sed 1d "$backup"; } > "$source_file"
done
echo "== the change built into $name"
git diff -- src
sh traces/llm/bench/p6-prefixes-raw/build.sh "$name $*"
build_status=$?
restore
echo "== git status --short -- src build build.zig after the build (empty is right):"
git status --short -- src build build.zig
echo "== end of status; build exit $build_status"
exit $build_status
