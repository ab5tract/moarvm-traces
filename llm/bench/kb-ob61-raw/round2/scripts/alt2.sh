#!/bin/sh
# alt2.sh N FILE TAG1 LIB1 WRAP1 TAG2 LIB2 WRAP2 ...: as alt.sh, with a wrapper
# program per pair (WRAP "-" is none; nothp/nothp runs with THP off). N rounds; each round runs FILE once
# with each (TAG, LIBDIR) pair in turn (kba-zz's rakudo-m, LIBDIR's libmoar,
# the ASan options of rate.sh). Waits for a 1-minute load under 2.0 (at most
# 20 minutes) before each run; 10G memory scope. Rows in runs/TAG/rate.tsv
# (ob61 = number of OB61 lines); outputs of runs that did not exit 0 kept.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
n=$1; file=$2; shift 2
cd $R
round=1
while [ $round -le $n ]; do
  set -- "$@"
  args="$*"
  set -- $args
  while [ $# -ge 3 ]; do
    tag=$1; lib=$2; wrap=$3; shift 3; [ "$wrap" = - ] && wrap=
    mkdir -p $R/runs/$tag
    [ -e $R/alt.stop ] && exit 0
    [ $round = 1 ] && printf '# %s file=%s lib=%s wrap=%s asan_extra=%s\n' "$(date '+%F %T')" "$file" "$lib" "$wrap" "${OB61_ASAN_EXTRA:-}" >> $R/runs/$tag/rate.tsv
    w=0; while ! awk '{ exit !($1 < 2.0) }' /proc/loadavg && [ $w -lt 20 ]; do timeout 60 tail -f /dev/null; w=$((w+1)); done
    lb=$(cut -d' ' -f1 /proc/loadavg); s=$(date +%s)
    env ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1${OB61_ASAN_EXTRA:+:$OB61_ASAN_EXTRA} LD_LIBRARY_PATH=$lib \
      systemd-run --user --scope -q -p MemoryMax=10G timeout -k 5 1800 $wrap $R/../../pb/kba-zz/bin/rakudo-m $file > $R/runs/$tag/out-$round.txt 2>&1
    st=$?
    printf '%s\t%s\texit %s\t%ss\tload %s/%s\tob61 %s\n' $tag $round $st $(( $(date +%s) - s )) $lb "$(cut -d' ' -f1 /proc/loadavg)" "$(grep -c '^OB61' $R/runs/$tag/out-$round.txt)" >> $R/runs/$tag/rate.tsv
    [ $st = 0 ] && rm -f $R/runs/$tag/out-$round.txt
  done
  set -- $args
  round=$((round + 1))
done
for t in $args; do [ -d $R/runs/$t ] && echo done >> $R/runs/$t/rate.tsv; done
