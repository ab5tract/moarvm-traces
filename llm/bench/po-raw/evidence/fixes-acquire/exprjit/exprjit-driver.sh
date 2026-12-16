#!/bin/sh
# po-raw/maketest-driver.sh OUTDIR [project:prefix ...]: ob-repro/maketest-driver.sh re-pointed at the po prefixes (P6opaque campaign, Task 2 Step 6: the C reference po-r-base against po-b-base, 0db6c385c); was: the open-bugs fixes (Task 2 Step 10), the cfix campaign's Task 6, the VMArray campaign's suites.
# Each project:prefix pair runs `make test` in the nqp or rakudo
# checkout with LD_LIBRARY_PATH=<MoarVM>/.superpowers/pb/<prefix>/lib.
# Default: nqp:po-b-base nqp:po-r-base rakudo:po-b-base rakudo:po-r-base.
# The caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables and RAKULIB are
# removed (as diff.sh), and before each run a probe through the checkout's
# ./nqp-m or ./rakudo-m prints the libmoar.so it maps (OUTDIR/<project>-<prefix>.probe);
# a probe outside the prefix stops the driver (exit 4).
# Each run waits for the 1-minute load under 2.0 and runs under MemoryMax=10G.
# Writes OUTDIR/<project>-<prefix>.out, the sorted per-file verdict list
# OUTDIR/<project>-<prefix>.list and a line per run to OUTDIR/summary.tsv.
ulimit -c 0
O=$1; [ $# -gt 0 ] && shift
[ -n "$O" ] || { echo "usage: maketest-driver.sh OUTDIR [project:prefix ...]" >&2; exit 64; }
specs=${*:-nqp:po-b-base nqp:po-r-base rakudo:po-b-base rakudo:po-r-base}
mkdir -p $O
NQP=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
RAK=/home/longwalker/code/raku/x.core/zmoarz/rakudo
PREFIX_ROOT=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/pb
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
nqp_probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
raku_probe='say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]'
for spec in $specs; do
  proj=${spec%%:*}; p=${spec#*:}
  case $proj in nqp) dir=$NQP ;; rakudo) dir=$RAK ;; *) echo "unknown project $proj" >&2; exit 64 ;; esac
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
  l=$(cut -d' ' -f1 /proc/loadavg)
  lib=$PREFIX_ROOT/$p/lib
  [ -e $lib/libmoar.so ] || { echo "$lib/libmoar.so missing" >&2; exit 64; }
  # shellcheck disable=SC2086
  if [ $proj = nqp ]; then
    (cd $dir && env $scrub LD_LIBRARY_PATH=$lib ./nqp-m -e "$nqp_probe") > $O/$proj-$p.probe 2>&1
  else
    (cd $dir && env $scrub LD_LIBRARY_PATH=$lib ./rakudo-m -e "$raku_probe") > $O/$proj-$p.probe 2>&1
  fi
  case $(cat $O/$proj-$p.probe) in "$lib"/libmoar.so) ;; *) echo "$proj $p maps $(cat $O/$proj-$p.probe), not $lib/libmoar.so" | tee -a $O/summary.tsv; exit 4 ;; esac
  s=$(date +%s)
  # shellcheck disable=SC2086
  (cd $dir && env $scrub MVM_JIT_EXPR_ENABLE=1 LD_LIBRARY_PATH=$lib systemd-run --user --scope -q -p MemoryMax=10G make test) > $O/$proj-$p.out 2>&1
  rc=$?
  grep -E '^t/.* \.\.' $O/$proj-$p.out | sed -E 's/ \.+ / /; s/ +[0-9]+\/[0-9]+ *$//' | awk '{print $1, ($NF=="ok" ? "ok" : "notok")}' | sort > $O/$proj-$p.list
  printf '%s\t%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' $proj $p $rc $(( $(date +%s)-s )) $l "$(date '+%F %T')" "$(grep -E '^Files=' $O/$proj-$p.out)" "$(grep -E '^Result' $O/$proj-$p.out)" | tee -a $O/summary.tsv
done
