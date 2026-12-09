#!/bin/sh
# maketest-driver.sh: a copy of ../pb-maketest-driver.sh for the last wave
# whose load limit is ${KBW_MAX_LOAD:-2.0} (the suites are not timed here).
# pb-maketest-driver.sh OUTDIR [project:prefix ...]: the suites of the
# ported-bugs interlude (p6-maketest-driver.sh re-pointed at the prefixes
# under <MoarVM>/.superpowers/pb/). Each project:prefix pair runs one suite
# with LD_LIBRARY_PATH=<MoarVM>/.superpowers/pb/<prefix>/lib:
#   nqp:<prefix>     CI's command in the nqp checkout (nqp's
#                    azure-pipelines.yml): prove -j0 -r -e ./nqp-m t/nqp t/hll
#                    t/qregex t/p5regex t/qast t/moar t/serialization
#                    t/nativecall t/concurrency
#   rakudo:<prefix>  `make test` in the rakudo checkout
# Default: nqp:pb0-zz rakudo:pb0-zz.
# The caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and RAKULIB are
# removed (as diff.sh). Before each run the 1-minute load must be under 2.0
# (polled every 60 s), and a probe through the checkout's ./nqp-m or
# ./rakudo-m prints the libmoar.so it maps (OUTDIR/<project>-<prefix>.probe);
# a probe outside the prefix stops the driver (exit 4). Each run is under
# MemoryMax=10G.
# Writes OUTDIR/<project>-<prefix>.out, the sorted per-file verdict list
# OUTDIR/<project>-<prefix>.list (ok, skipped or notok) and one row per run to
# OUTDIR/summary.tsv:
#   project prefix exit seconds load-before end-time Files-line Result-line
# Exit 0 when every run was started; a suite's own exit status is in its row.
out_dir=$1; [ $# -gt 0 ] && shift
case $out_dir in /*) ;; *) echo "usage: pb-maketest-driver.sh ABSOLUTE-OUTDIR [project:prefix ...]" >&2; exit 64 ;; esac
specs=${*:-nqp:pb0-zz rakudo:pb0-zz}
mkdir -p "$out_dir"
nqp_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
prefix_root=$nqp_dir/MoarVM/.superpowers/pb
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
nqp_probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
raku_probe='say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]'
for spec in $specs; do
  project=${spec%%:*}; prefix_name=${spec#*:}
  case $project in nqp) checkout_dir=$nqp_dir ;; rakudo) checkout_dir=$rakudo_dir ;; *) echo "unknown project $project" >&2; exit 64 ;; esac
  lib_dir=$prefix_root/$prefix_name/lib
  [ -e "$lib_dir/libmoar.so" ] || { echo "$lib_dir/libmoar.so missing" >&2; exit 64; }
  until awk -v max_load="${KBW_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
  load_before=$(cut -d' ' -f1 /proc/loadavg)
  stem=$out_dir/$project-$prefix_name
  # shellcheck disable=SC2086
  if [ $project = nqp ]; then
    (cd $checkout_dir && env $scrub LD_LIBRARY_PATH=$lib_dir ./nqp-m -e "$nqp_probe") > "$stem.probe" 2>&1
  else
    (cd $checkout_dir && env $scrub LD_LIBRARY_PATH=$lib_dir ./rakudo-m -e "$raku_probe") > "$stem.probe" 2>&1
  fi
  case $(cat "$stem.probe") in "$lib_dir"/libmoar.so) ;; *) echo "$project $prefix_name maps $(cat "$stem.probe"), not $lib_dir/libmoar.so" | tee -a "$out_dir/summary.tsv"; exit 4 ;; esac
  start_seconds=$(date +%s)
  # shellcheck disable=SC2086
  if [ $project = nqp ]; then
    (cd $checkout_dir && env $scrub LD_LIBRARY_PATH=$lib_dir systemd-run --user --scope -q -p MemoryMax=10G prove -j0 -r -e ./nqp-m t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization t/nativecall t/concurrency) > "$stem.out" 2>&1
  else
    (cd $checkout_dir && env $scrub LD_LIBRARY_PATH=$lib_dir systemd-run --user --scope -q -p MemoryMax=10G make test) > "$stem.out" 2>&1
  fi
  exit_status=$?
  grep -E '^t/.* \.\.' "$stem.out" | sed -E 's/ \.+ / /; s/ +[0-9]+\/[0-9]+ *$//' | awk '{print $1, ($NF=="ok" ? "ok" : ($2=="skipped:" ? "skipped" : "notok"))}' | sort > "$stem.list"
  printf '%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' $project "$prefix_name" $exit_status $(( $(date +%s) - start_seconds )) "$load_before" "$(date '+%F %T')" "$(grep -E '^Files=' "$stem.out")" "$(grep -E '^Result' "$stem.out")" | tee -a "$out_dir/summary.tsv"
done
