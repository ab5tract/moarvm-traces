#!/bin/sh
# sh-loop.sh TAG N FILE: N runs of FILE with the ob61-sh build, stops at the first OB61 report.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
O=$R/..
tag=$1; n=$2; file=$3
mkdir -p $R/runs/$tag; cd $R
i=1
while [ $i -le $n ]; do
  [ -e $R/runs/$tag/stop ] && break
  w=0; while ! awk '{ exit !($1 < 2.0) }' /proc/loadavg && [ $w -lt 20 ]; do timeout 60 tail -f /dev/null; w=$((w+1)); done
  lb=$(cut -d' ' -f1 /proc/loadavg); s=$(date +%s)
  env ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1${OB61_ASAN_EXTRA:+:$OB61_ASAN_EXTRA} LD_LIBRARY_PATH=$O/ob61-sh/lib \
    systemd-run --user --scope -q -p MemoryMax=10G timeout -k 5 1800 $O/../pb/kba-zz/bin/rakudo-m $file > $R/runs/$tag/out-$i.txt 2>&1
  st=$?
  printf '%s\t%s\texit %s\t%ss\tload %s/%s\tob61 %s\n' $tag $i $st $(( $(date +%s) - s )) $lb "$(cut -d' ' -f1 /proc/loadavg)" "$(grep -c '^OB61' $R/runs/$tag/out-$i.txt)" >> $R/runs/$tag/rate.tsv
  grep -q '^OB61\|ERROR: AddressSanitizer' $R/runs/$tag/out-$i.txt && break
  [ $st = 0 ] && rm -f $R/runs/$tag/out-$i.txt
  i=$((i+1))
done
echo done >> $R/runs/$tag/rate.tsv
