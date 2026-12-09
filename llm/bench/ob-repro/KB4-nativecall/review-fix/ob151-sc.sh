#!/bin/sh
# ob151-sc.sh: sc-tail.nqp written by kbe-zz (no tail) and by kbn-zz (a tail),
# KBR_PAD 0..7, each read by kbe-zz and kbn-zz.
here=$(cd "$(dirname "$0")" && pwd)
pb=$(cd "$here/../../../../../.." && pwd)/.superpowers/pb
nqp_bin=${KB4_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
work_dir=$(mktemp -d /tmp/kbr-sc.XXXXXX)
command cp -f "$here/sc-tail.nqp" "$work_dir/"; cd "$work_dir" || exit 1
ulimit -c 0
for writer in kbe-zz kbn-zz; do
  for pad in 0 1 2 3 4 5 6 7; do
    KBR_MODE=write KBR_PAD=$pad LD_LIBRARY_PATH=$pb/$writer/lib timeout 60 "$nqp_bin" sc-tail.nqp > /dev/null 2>&1
    echo "written by $writer, pad $pad: $(python3 "$here/blob-last-row.py" sc-tail.blob sc-tail.heap)"
    for reader in kbe-zz kbn-zz; do
      echo "    read by $reader: $(KBR_MODE=read LD_LIBRARY_PATH=$pb/$reader/lib timeout 60 "$nqp_bin" sc-tail.nqp 2>&1 | tr '\n' ' ')"
    done
  done
done
cd / && rm -rf "$work_dir"
