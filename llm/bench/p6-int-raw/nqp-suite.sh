#!/bin/sh
# nqp-suite.sh OUT_DIR PREFIX_NAME...: nqp's test suite with CI's command
# (nqp's azure-pipelines.yml: prove -j0 -r -e <nqp> t/nqp t/hll t/qregex
# t/p5regex t/qast t/moar t/serialization t/nativecall t/concurrency), in
# the nqp checkout, through its ./nqp-m, on the libmoar of
# <MoarVM>/.superpowers/p6/PREFIX_NAME (LD_LIBRARY_PATH). The caller's
# MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and RAKULIB are removed.
# Before each run the 1-minute load must be under 2.0 (polled every 60 s),
# and a probe prints the libmoar.so the process maps
# (OUT_DIR/nqp-<name>.probe); one outside the prefix stops the driver (exit
# 4). Writes OUT_DIR/nqp-<name>.out, the sorted per-file verdict list
# OUT_DIR/nqp-<name>.list and one row per run to OUT_DIR/nqp-suite.tsv.
out_dir=$1; shift
[ -n "$out_dir" ] && [ $# -gt 0 ] || { echo "usage: nqp-suite.sh OUT_DIR PREFIX_NAME..." >&2; exit 64; }
mkdir -p "$out_dir"
nqp_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
prefix_root=$nqp_dir/MoarVM/.superpowers/p6
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
for name in "$@"; do
  lib=$prefix_root/$name/lib
  [ -e "$lib/libmoar.so" ] || { echo "$lib/libmoar.so missing" >&2; exit 64; }
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
  load_before=$(cut -d' ' -f1 /proc/loadavg)
  # shellcheck disable=SC2086
  (cd "$nqp_dir" && env $scrub LD_LIBRARY_PATH="$lib" ./nqp-m -e "$probe") > "$out_dir/nqp-$name.probe" 2>&1
  case $(cat "$out_dir/nqp-$name.probe") in "$lib"/libmoar.so) ;; *) echo "nqp $name maps $(cat "$out_dir/nqp-$name.probe"), not $lib/libmoar.so" | tee -a "$out_dir/nqp-suite.tsv"; exit 4 ;; esac
  start_seconds=$(date +%s)
  # shellcheck disable=SC2086
  (cd "$nqp_dir" && env $scrub LD_LIBRARY_PATH="$lib" systemd-run --user --scope -q -p MemoryMax=8G prove -j0 -r -e ./nqp-m t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization t/nativecall t/concurrency) > "$out_dir/nqp-$name.out" 2>&1
  exit_status=$?
  grep -E '^t/.* \.\.' "$out_dir/nqp-$name.out" | sed -E 's/ \.+ / /; s/ +[0-9]+\/[0-9]+ *$//' | awk '{print $1, ($NF=="ok" ? "ok" : ($2=="skipped:" ? "skipped" : "notok"))}' | sort > "$out_dir/nqp-$name.list"
  printf '%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' "$name" $exit_status $(( $(date +%s) - start_seconds )) "$load_before" "$(date '+%F %T %Z')" "$(grep -E '^Files=' "$out_dir/nqp-$name.out")" "$(grep -E '^Result' "$out_dir/nqp-$name.out")" | tee -a "$out_dir/nqp-suite.tsv"
done
