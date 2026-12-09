#!/bin/sh
# ob151.sh WRITER READER: compiles KBRTail.nqp with KBR_PAD 0..8 on prefix
# WRITER and loads it with READER (.superpowers/pb/<name>), printing the
# last row and what the load did. The nqp runner is run.sh's.
here=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$here/../../../../../.." && pwd)
nqp_bin=${KB4_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
work_dir=$(mktemp -d /tmp/kbr-ob151.XXXXXX)
cp "$here/KBRTail.nqp" "$here/use-tail.nqp" "$work_dir/"
cd "$work_dir" || exit 1
ulimit -c 0
for pad in 0 1 2 3 4 5 6 7 8; do
    rm -f KBRTail.moarvm
    env LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$1/lib" KBR_PAD=$pad timeout 120 "$nqp_bin" --target=mbc --output=KBRTail.moarvm KBRTail.nqp > compile.txt 2>&1 || { echo "pad $pad: compile failed"; head -3 compile.txt; continue; }
    echo "pad $pad: $(python3 "$here/last-row.py" KBRTail.moarvm)"
    env LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$2/lib" timeout 120 "$nqp_bin" use-tail.nqp 2>&1 | grep -v '^ *at \|^ *from ' | sed 's/^/    /'
done
cd / && rm -rf "$work_dir"
