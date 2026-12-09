#!/bin/sh
# percore.sh SECONDS: tools/mvbk pinned to each logical CPU in turn (one thread, 4 KiB faults, header page, sizes 40 KiB..12 MiB in 80-byte multiples), one CPU at a time.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round3
s=${1:-20}
for cpu in $(seq 0 23); do
  printf 'cpu %s: ' $cpu
  systemd-run --user --scope -q -p MemoryMax=4G taskset -c $cpu $R/tools/mvbk $s 1 40 12288 0 1 1
done
