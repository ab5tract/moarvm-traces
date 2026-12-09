#!/bin/sh
# status.sh: load, rate rows, progress of in-flight runs.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round3
uptime
for f in $R/runs/*/rate.tsv; do echo "== $f"; grep -v '^#' $f; done
for f in $R/runs/*/out-*.txt; do [ -e "$f" ] && echo "$f: $(grep -c '^ *ok' $f) oks, $(grep -c 'OB61: ====' $f) reports, $(grep -c 'WATCHPOINT' $f) wp"; done
