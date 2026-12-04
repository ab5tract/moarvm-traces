#!/bin/sh
# master.sh ROOT: the base gates of the P6 family campaign (Task 1, Step 4;
# spec 8.1), one stage at a time, control b-cc-* (C collector, C REPRs)
# against head b-zz-* (the port's default build):
#   1 oracle-self  oracle.sh --base=b-cc-orcl --head=b-cc-orcl --volume=10000
#   2 oracle       p6-oracle-driver.sh ROOT/oracle b-cc-orcl b-zz-orcl
#   3 crc-ab       p6-crc-ab-driver.sh ROOT/crc-ab b-cc-base b-zz-base
#   4 spectest     p6-spectest-driver.sh ROOT/spectest b-cc-base b-zz-base
# STAGES (environment) narrows or reorders them. Each stage's start, end and
# exit go to ROOT/master.log; each stage waits for a 1-minute load under 2.0
# (polled every 60 s) before every run. A stage that exits non-zero stops the
# run: the later stages are not started and ROOT/done is not written. ROOT/done
# is written when every stage has exited 0.
root=$1
[ -n "$root" ] || { echo "usage: master.sh ROOT" >&2; exit 64; }
mkdir -p "$root"
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
prefix_root=$moarvm_dir/.superpowers/p6
stages=${STAGES:-oracle-self oracle crc-ab spectest}
log() { echo "$(date '+%F %T') $*" | tee -a "$root/master.log"; }
for stage in $stages; do
  log "$stage start; raku: $(pgrep -x raku | wc -l) moar: $(pgrep -x moar | wc -l); load $(cut -d' ' -f1-3 /proc/loadavg)"
  case $stage in
    oracle-self)
      until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 60; done
      (cd $moarvm_dir && systemd-run --user --scope -q -p MemoryMax=10G sh tools/bench/gc/oracle.sh --base=$prefix_root/b-cc-orcl --head=$prefix_root/b-cc-orcl --volume=10000 --out="$root/oracle-self") > "$root/oracle-self.log" 2>&1; exit_status=$? ;;
    oracle)   sh $bench_dir/p6-oracle-driver.sh "$root/oracle" b-cc-orcl b-zz-orcl > "$root/oracle.log" 2>&1; exit_status=$? ;;
    crc-ab)   sh $bench_dir/p6-crc-ab-driver.sh "$root/crc-ab" b-cc-base b-zz-base > "$root/crc-ab.log" 2>&1; exit_status=$? ;;
    spectest) sh $bench_dir/p6-spectest-driver.sh "$root/spectest" b-cc-base b-zz-base > "$root/spectest.log" 2>&1; exit_status=$? ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
  [ $exit_status = 0 ] || { log "stopped: $stage exited $exit_status; the later stages were not run"; exit 1; }
done
log "all done"
touch "$root/done"
