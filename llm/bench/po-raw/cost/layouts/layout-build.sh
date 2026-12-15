#!/bin/sh
# layout-build.sh NAME "FILE:BYTES:KIND ..." [ZIG BUILD OPTIONS]: one padded
# build of the P6opaque campaign's cost row (Task 7), the P6 family's
# p6-bench-hunt-raw/stage2-build.sh with three changes: the tree it starts
# from is the gate's (the commit + the held-back line of build/sources.list,
# R11), not a clean one; the prefix is under <MoarVM>/.superpowers/pb/ and
# is built by po-raw/build.sh; the pads' comment names this campaign. Nothing
# of it is committed. For every FILE:BYTES:KIND it adds one line, as line 2
# of the C source FILE (after `#include "moar.h"`), BYTES a multiple of 16:
#   KIND function  a kept, never-called static function of BYTES - 1 bytes
#                  of nop and a ret: the code of FILE and of every C file
#                  behind it moves up by BYTES (and the frame description
#                  moves the whole of .text a little more)
#   KIND section   BYTES bytes of nop in a retained section of their own,
#                  which the linker puts between libuv's code and the Zig
#                  object's: everything behind libuv moves up by BYTES
# Before and after: `git status --short -- src build build.zig` must be
# exactly " M build/sources.list" and `git diff -- build/sources.list` the
# one held-back line; every file is put back from the copy taken.
name=$1; pads=$2; shift 2
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
cd "$moarvm_dir" || exit 1
tree_is_the_gates() {
    [ "$(git status --short -- src build build.zig)" = " M build/sources.list" ] \
        && [ "$(git diff -- build/sources.list | grep '^[-+]' | grep -v '^+++\|^---')" = "+src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c" ]
}
tree_is_the_gates || { echo "the tree is not the gate's (the held-back line alone)" >&2; git status --short -- src build build.zig >&2; exit 1; }
backup_dir=$(mktemp -d /home/longwalker/.claude/jobs/141b3e12/tmp/po-layout-pad.XXXXXX)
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
        function) pad_line="__attribute__((used, retain, noinline)) static void mvm_po_cost_layout_pad(void) { __asm__ volatile(\".skip $(( pad_bytes - 1 )), 0x90\"); } /* po cost: diagnostic, never committed */" ;;
        section) pad_line="__asm__(\".pushsection .text.mvm_po_cost_pad,\\\"axR\\\",@progbits\\n.skip $pad_bytes, 0x90\\n.popsection\\n\"); /* po cost: diagnostic, never committed */" ;;
        *) echo "$pad: KIND is function or section" >&2; restore; exit 64 ;;
    esac
    backup=$backup_dir/$(echo "$source_file" | tr / _)
    command cp -p "$source_file" "$backup"
    { sed -n 1p "$backup"; printf '%s\n' "$pad_line"; sed 1d "$backup"; } > "$source_file"
done
echo "== the change built into $name"
git diff -- src
sh traces/llm/bench/po-raw/build.sh "$name $*"
build_status=$?
restore
echo "== git status --short -- src build build.zig after the build (the held-back line alone is right):"
git status --short -- src build build.zig
tree_is_the_gates || { echo "the tree is NOT the gate's after the build" >&2; exit 1; }
echo "== end of status; build exit $build_status"
exit $build_status
