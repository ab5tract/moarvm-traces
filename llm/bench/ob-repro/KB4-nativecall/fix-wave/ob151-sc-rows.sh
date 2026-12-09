#!/bin/sh
# ob151-sc-rows.sh "WRITER..." "READER...": the review's OB151 probe
# (../review-fix/sc-tail.nqp through nqp::serialize: an SC whose last STable
# is a CStruct with one inlined CArray of 3, then KBR_PAD int8 members, pads
# 0 to 7) as rows: each file written by each WRITER prefix is read by each
# READER prefix (.superpowers/pb/<name>), in a work directory removed
# afterwards. ../review-fix/blob-last-row.py shows the last row and the
# padding after it. A file written without the tail (kbe-zz, before Task 4)
# whose padding is not 0 failed to load on Task 4's reader (kbn-zz: "Read
# past end of serialization data buffer"); the fix wave's reader loads it
# with elems 3 (the room: the array is followed by the pads, so its room is
# its 3 bytes). Core dumps off, timeout 60 s.
here=$(cd "$(dirname "$0")" && pwd)
probe_dir=$(cd "$here/../review-fix" && pwd)
pb=$(cd "$here/../../../../../.." && pwd)/.superpowers/pb
nqp_bin=${KB4_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
writers=${1:-kbe-zz kbm-zz}
readers=${2:-kbe-zz kbn-zz kbm-zz}
work_dir=$(mktemp -d /tmp/kbm-sc.XXXXXX)
command cp -f "$probe_dir/sc-tail.nqp" "$work_dir/"; cd "$work_dir" || exit 1
ulimit -c 0
for writer in $writers; do
  for pad in 0 1 2 3 4 5 6 7; do
    KBR_MODE=write KBR_PAD=$pad LD_LIBRARY_PATH=$pb/$writer/lib timeout 60 "$nqp_bin" sc-tail.nqp > /dev/null 2>&1
    echo "written by $writer, pad $pad: $(python3 "$probe_dir/blob-last-row.py" sc-tail.blob sc-tail.heap)"
    for reader in $readers; do
      echo "    read by $reader: $(KBR_MODE=read LD_LIBRARY_PATH=$pb/$reader/lib timeout 60 "$nqp_bin" sc-tail.nqp 2>&1 | tr '\n' ' ')"
    done
  done
done
cd / && rm -rf "$work_dir"
