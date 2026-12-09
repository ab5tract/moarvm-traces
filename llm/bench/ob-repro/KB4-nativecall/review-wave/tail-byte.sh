#!/bin/sh
# tail-byte.sh "READER...": the review of the fix wave of Task 4. The
# review's sc-tail.nqp (../review-fix) written by kbm-zz with KBR_PAD=1 (a
# CStruct of an inlined int8 array of room 3 declared 3, then one int8; the
# STables data ends in 7 zero bytes of padding), its tail byte (0x84,
# dimension 3) replaced by tail-byte.py, then read by each READER prefix.
# The tail byte forms: 82 (1), 1001 (1 in the 2-byte form), 85 (4, more
# than the room), 00 and 05 (first bytes of the 9-byte form), 00 followed by
# 8 bytes of a 9-byte integer 1 (not room enough: 7 bytes follow), 20 (a
# 3-byte form cut by the end of the row is not possible here: the padding
# is zero, so 20 0000 is 0). Core dumps off, timeout 60 s.
here=$(cd "$(dirname "$0")" && pwd)
probe_dir=$(cd "$here/../review-fix" && pwd)
pb=$(cd "$here/../../../../../.." && pwd)/.superpowers/pb
nqp_bin=${KB4_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
readers=${1:-kbn-zz kbm-c4 kbm-zz}
work_dir=$(mktemp -d /tmp/kbr-tail.XXXXXX)
command cp -f "$probe_dir/sc-tail.nqp" "$work_dir/"; cd "$work_dir" || exit 1
ulimit -c 0
KBR_MODE=write KBR_PAD=1 LD_LIBRARY_PATH=$pb/kbm-zz/lib timeout 60 "$nqp_bin" sc-tail.nqp > /dev/null 2>&1
command cp -f sc-tail.blob sound.blob
for form in 84 82 1001 85 00 05 0f 20; do
  python3 "$here/tail-byte.py" sound.blob sc-tail.blob $form || { echo "form $form: not made"; continue; }
  echo "tail $form:"
  for reader in $readers; do
    echo "    read by $reader: $(KBR_MODE=read LD_LIBRARY_PATH=$pb/$reader/lib timeout 60 "$nqp_bin" sc-tail.nqp 2>&1 | tr '\n' ' ')"
  done
done
cd / && rm -rf "$work_dir"
