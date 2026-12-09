#!/bin/sh
# Task 4, Q1g (i-b). q1g.sh WRITER READER: precompile KBNTail with the
# libmoar of prefix WRITER (.superpowers/pb/WRITER), then load it with that
# of READER, in a fresh directory each time. A fixed writer and reader give
# the declared dimensions (3, 5); a row without a tail gives the room's
# length; an old reader loads a row with a tail.
# NativeCall is copied into the work directory (as ../../run-raku.sh does),
# so that its precompilation lands there and not in the Rakudo checkout's
# lib/.precomp (the review of Task 4's fix, m6).
src_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$src_dir/../../../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_dir=$moarvm_dir/.superpowers/pb
work_dir=$(mktemp -d /tmp/kbn-q1g.XXXXXX)
command cp -f "$src_dir/KBNTail.rakumod" "$src_dir/q1g-tail.raku" "$work_dir/"
mkdir -p "$work_dir/lib"
command cp -f "$rakudo_dir/lib/NativeCall.rakumod" "$work_dir/lib/"
command cp -rf "$rakudo_dir/lib/NativeCall" "$work_dir/lib/"
cd "$work_dir" || exit 1
ulimit -c 0
echo "== written by $1, read by $2"
env LD_LIBRARY_PATH="$prefix_dir/$1/lib" timeout 300 "$rakudo_dir/rakudo-m" -I"$work_dir/lib" q1g-tail.raku > first.txt 2>&1
echo "first run (precompiles) exit $?"
env LD_LIBRARY_PATH="$prefix_dir/$2/lib" timeout 300 "$rakudo_dir/rakudo-m" -I"$work_dir/lib" q1g-tail.raku 2>&1
echo "second run exit $?"
cd / && rm -rf "$work_dir"
