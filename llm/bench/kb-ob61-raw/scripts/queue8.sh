#!/bin/sh
# queue8.sh: one process at a time. After the cgc-full loop ends: the
# all-C AddressSanitizer build (allc, -Dzig-impl=false) on the full file.
O=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61
until grep -q '^done' $O/runs/cgc-full/rate.tsv 2>/dev/null; do sleep 15; done
$O/scripts/rate.sh allc-full $O/allc/lib 30 t/12-rakuast/sub.rakutest
