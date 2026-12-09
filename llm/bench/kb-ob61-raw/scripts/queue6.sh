#!/bin/sh
# queue6.sh: one process at a time. Stops the ins2kba-full loop after its
# 10th run; then kba-zz's uninstrumented AddressSanitizer libmoar on the
# full file; then the ordinary gc-debug builds; then the C-collector ASan.
O=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61
until [ "$(grep -c '^ins2kba-full' $O/runs/ins2kba-full/rate.tsv)" -ge 9 ]; do sleep 15; done
touch $O/runs/ins2kba-full/stop
until grep -q '^done' $O/runs/ins2kba-full/rate.tsv 2>/dev/null; do sleep 15; done
$O/scripts/rate.sh kba-full <home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/pb/kba-zz/lib 15 t/12-rakuast/sub.rakutest
[ -e $O/queue.stop ] && exit 0
$O/scripts/orate.sh gdz-full $O/gdz/lib 40 t/12-rakuast/sub.rakutest
$O/scripts/orate.sh gdc-full $O/gdc/lib 40 t/12-rakuast/sub.rakutest
[ -e $O/queue.stop ] && exit 0
$O/scripts/rate.sh cgc-full $O/cgc/lib 25 t/12-rakuast/sub.rakutest
