#!/bin/sh
# sh-loop2.sh TAG N FILE [VAR=VALUE...]: N runs of FILE with the ob61-sh
# build (kba-zz's rakudo-m, ob61-sh's libmoar), continuing after a report;
# extra VAR=VALUE go to the environment. Waits for a 1-minute load under
# 2.0 (at most 20 minutes) before each run; 10G memory scope. Rows in
# runs/TAG/rate.tsv (column ob61 = number of OB61 lines); outputs of runs
# that did not exit 0 are kept.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
O=$R/..
tag=$1; n=$2; file=$3; shift 3
mkdir -p $R/runs/$tag; cd $R
printf '# %s file=%s env=%s asan_extra=%s lib=%s\n' "$(date '+%F %T')" "$file" "$*" "${OB61_ASAN_EXTRA:-}" "${OB61_LIB:-$O/ob61-sh/lib}" >> $R/runs/$tag/rate.tsv
i=1
while [ $i -le $n ]; do
  [ -e $R/runs/$tag/stop ] && break
  w=0; while ! awk '{ exit !($1 < 2.0) }' /proc/loadavg && [ $w -lt 20 ]; do timeout 60 tail -f /dev/null; w=$((w+1)); done
  lb=$(cut -d' ' -f1 /proc/loadavg); s=$(date +%s)
  env "$@" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1${OB61_ASAN_EXTRA:+:$OB61_ASAN_EXTRA} LD_LIBRARY_PATH=${OB61_LIB:-$O/ob61-sh/lib} \
    systemd-run --user --scope -q -p MemoryMax=10G timeout -k 5 1800 $O/../pb/kba-zz/bin/rakudo-m $file > $R/runs/$tag/out-$i.txt 2>&1
  st=$?
  printf '%s\t%s\texit %s\t%ss\tload %s/%s\tob61 %s\n' $tag $i $st $(( $(date +%s) - s )) $lb "$(cut -d' ' -f1 /proc/loadavg)" "$(grep -c '^OB61' $R/runs/$tag/out-$i.txt)" >> $R/runs/$tag/rate.tsv
  [ $st = 0 ] && rm -f $R/runs/$tag/out-$i.txt
  i=$((i+1))
done
echo done >> $R/runs/$tag/rate.tsv
