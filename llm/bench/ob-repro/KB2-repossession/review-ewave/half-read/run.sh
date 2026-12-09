#!/bin/sh
# run.sh PREFIX [RUNNER]: compiles part2's KBP2A and KBP2LazyB with the
# prefix's library in a scratch directory, damages the integer type's REPR
# data as run-part2.sh's "demand" row does, and runs use-lazy-twice.nqp
# (core dumps off, 60 s). Prints the output and the exit status.
here=$(cd "$(dirname "$0")" && pwd)
part2_dir=$here/../../part2
moarvm_dir=$(cd "$here/../../../../../../.." && pwd)
prefix_name=$1
runner=${2:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
library_dir=$moarvm_dir/.superpowers/pb/$prefix_name/lib
work_dir=$(mktemp -d /tmp/claude-half-read.XXXXXX)
cp "$part2_dir"/KBP2A.nqp "$part2_dir"/KBP2LazyB.nqp "$here/use-lazy-twice.nqp" "$work_dir/"
cd "$work_dir" || exit 64
for unit in KBP2A KBP2LazyB; do
    env -u LD_PRELOAD LD_LIBRARY_PATH="$library_dir" "$runner" --target=mbc --output=$unit.moarvm $unit.nqp || exit 65
done
cp KBP2LazyB.moarvm KBP2LazyLoaded.moarvm
python3 "$part2_dir/damage-own.py" KBP2LazyLoaded.moarvm P6int repr-data
( ulimit -c 0; env -u LD_PRELOAD LD_LIBRARY_PATH="$library_dir" timeout -k 5 60 "$runner" use-lazy-twice.nqp 2>&1 | grep -v '^ *at \|^ *from ' | head -20 )
echo "exit status of the program: $(cd "$work_dir" && ulimit -c 0 && env -u LD_PRELOAD LD_LIBRARY_PATH="$library_dir" timeout -k 5 60 "$runner" use-lazy-twice.nqp > /dev/null 2>&1; echo $?)"
cd /; rm -rf "$work_dir"
