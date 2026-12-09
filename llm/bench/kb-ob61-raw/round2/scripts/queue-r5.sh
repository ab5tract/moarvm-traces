#!/bin/sh
# queue-r5.sh: step 0 resumed: 23 more runs of the Zig-collector ASan build (tz-full had 2), then 25 of the C-collector one, full file.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
O=$R/..
$R/rate2.sh tz-full $O/ob61-tz/lib 23 t/sub.rakutest
[ -e $R/queue.stop ] && exit 0
$R/rate2.sh tc-full $O/ob61-tc/lib 25 t/sub.rakutest
