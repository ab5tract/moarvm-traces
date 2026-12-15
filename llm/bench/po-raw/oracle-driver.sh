#!/bin/sh
# po-raw/oracle-driver.sh OUTROOT BASE HEAD: the collector oracle of the
# P6opaque campaign (Task 7, the gate), p6-oracle-driver.sh re-pointed at the
# po prefixes, group a:
#   BASE and HEAD name -Dgc-debug=1 prefixes under <MoarVM>/.superpowers/pb/
#   (po-c-orcl against po-o-orcl; equal-length names).
# Changes from the template: the prefix root; the wait for a 1-minute load
# under 2.0 polls every 60 s with `timeout 60 tail -f /dev/null` (no sleep)
# and logs each value it waits on in OUTROOT/loads.log; ulimit -c 0.
# VOLUMES (environment, default "10000 100000") narrows the volumes.
# Volumes x {plain, --bad-packages} x tier {1,2}: 8 cells at both volumes.
# One line per cell to OUTROOT/matrix.tsv:
#   group volume set tier exit seconds load_before lines raw_cmp
# raw_cmp is "same" when cmp of the raw base-1.log and head-1.log is empty, else "differ".
# BASE equal to HEAD is refused (exit 64) unless P6_ALLOW_SAME_SIDE=1 is in the
# environment: a control run against itself is asked for, never an accident.
# Exit 0 when every cell exits 0 with identical raw logs, 1 otherwise.
case $1 in --help|-h) sed -n '2,/^# Exit/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;; esac
ulimit -c 0
out_root=$1; base_name=$2; head_name=$3
{ [ -n "$out_root" ] && [ -n "$base_name" ] && [ -n "$head_name" ]; } || { echo "usage: oracle-driver.sh OUTROOT BASE HEAD" >&2; exit 64; }
[ "$base_name" != "$head_name" ] || [ "${P6_ALLOW_SAME_SIDE:-}" = 1 ] || { echo "BASE and HEAD are both $base_name; set P6_ALLOW_SAME_SIDE=1 for a control run against itself" >&2; exit 64; }
[ -e "$out_root" ] && { echo "$out_root exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
base_prefix=$moarvm_dir/.superpowers/pb/$base_name; head_prefix=$moarvm_dir/.superpowers/pb/$head_name
for prefix in "$base_prefix" "$head_prefix"; do
  [ -f "$prefix/lib/libmoar.so" ] || { echo "no $prefix/lib/libmoar.so" >&2; exit 64; }
done
mkdir -p "$out_root"
cd $moarvm_dir || exit 1
bad_cells=0
group=a
for volume in ${VOLUMES:-10000 100000}; do
  for package_set in plain bad; do
    for tier in 1 2; do
      until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do echo "$(date '+%T') load $(cut -d' ' -f1 /proc/loadavg), waiting" >> "$out_root/loads.log"; timeout 60 tail -f /dev/null; done
      load_before=$(cut -d' ' -f1 /proc/loadavg)
      if [ $package_set = bad ]; then flag=--bad-packages; else flag=; fi
      cell=$group-v$volume-$package_set-t$tier
      start_seconds=$(date +%s)
      systemd-run --user --scope -q -p MemoryMax=10G sh tools/bench/gc/oracle.sh --base="$base_prefix" --head="$head_prefix" --volume="$volume" $flag --tier=$tier --out="$out_root/$cell" > "$out_root/$cell.stderr" 2>&1
      exit_status=$?
      end_seconds=$(date +%s)
      line_count=$(wc -l < "$out_root/$cell/base-1.log" 2>/dev/null || echo 0)
      if cmp -s "$out_root/$cell/base-1.log" "$out_root/$cell/head-1.log"; then raw_cmp=same; else raw_cmp=differ; fi
      printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' $group "$volume" $package_set $tier $exit_status $((end_seconds - start_seconds)) "$load_before" "$line_count" $raw_cmp | tee -a "$out_root/matrix.tsv"
      { [ $exit_status = 0 ] && [ $raw_cmp = same ]; } || bad_cells=$((bad_cells + 1))
    done
  done
done
[ $bad_cells = 0 ] || { echo "$bad_cells cell(s) not identical" | tee -a "$out_root/matrix.tsv"; exit 1; }
