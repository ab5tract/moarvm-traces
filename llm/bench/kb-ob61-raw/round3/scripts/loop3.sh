#!/bin/sh
# loop3.sh TAG LIBDIR N FILE [VAR=VALUE...]: N runs of FILE (a copy under
# round3/t, cwd round3) with kba-zz's installed rakudo-m and LIBDIR's
# libmoar first in LD_LIBRARY_PATH; extra VAR=VALUE go to the environment.
# Each run waits for a 1-minute load under OB61_MAXLOAD (default 4.0) (at most 30 minutes), runs
# under a 10G memory scope and an OB61_TIMEOUT (default 1800 s) timeout. Rows in runs/TAG/rate.tsv
# (ob61 = number of OB61 lines); outputs of runs that did not exit 0 kept.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round3
O=$R/..
tag=$1; lib_dir=$2; n=$3; file=$4; shift 4
out_dir=$R/runs/$tag
mkdir -p $out_dir; cd $R || exit 1
printf '# %s lib=%s file=%s env=%s asan_extra=%s\n' "$(date '+%F %T')" "$lib_dir" "$file" "$*" "${OB61_ASAN_EXTRA:-}" >> $out_dir/rate.tsv
i=1
while [ $i -le $n ]; do
  [ -e $out_dir/stop ] && break
  w=0; while ! awk -v m=${OB61_MAXLOAD:-4.0} '{ exit !($1 < m) }' /proc/loadavg && [ $w -lt 30 ]; do timeout 60 tail -f /dev/null; w=$((w+1)); done
  lb=$(cut -d' ' -f1 /proc/loadavg); s=$(date +%s)
  env "$@" ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1:disable_coredump=1${OB61_ASAN_EXTRA:+:$OB61_ASAN_EXTRA} LD_LIBRARY_PATH=$lib_dir \
    systemd-run --user --scope -q -p MemoryMax=10G timeout -k 5 ${OB61_TIMEOUT:-1800} $O/../pb/kba-zz/bin/rakudo-m $file > $out_dir/out-$i.txt 2>&1
  st=$?
  printf '%s\t%s\texit %s\t%ss\tload %s/%s\tob61 %s\n' $tag $i $st $(( $(date +%s) - s )) $lb "$(cut -d' ' -f1 /proc/loadavg)" "$(grep -c '^OB61' $out_dir/out-$i.txt)" >> $out_dir/rate.tsv
  [ $st = 0 ] && grep -q '^ok 2 ' $out_dir/out-$i.txt && rm -f $out_dir/out-$i.txt
  i=$((i+1))
done
echo done >> $out_dir/rate.tsv
