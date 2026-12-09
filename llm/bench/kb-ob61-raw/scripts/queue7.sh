#!/bin/sh
# queue7.sh: one process at a time. Stops cgc-full after 15 runs; then
# kba-zz's library on the full file again (base rate, quieter machine).
O=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61
until [ "$(grep -c '^cgc-full' $O/runs/cgc-full/rate.tsv)" -ge 14 ]; do sleep 15; done
touch $O/runs/cgc-full/stop
until grep -q '^done' $O/runs/cgc-full/rate.tsv 2>/dev/null; do sleep 15; done
$O/scripts/rate.sh kba-full2 <home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/pb/kba-zz/lib 15 t/12-rakuast/sub.rakutest
