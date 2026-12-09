#!/bin/sh
# queue-r1.sh: step 0 at the tip 3b7c7aca3: the Zig-collector ASan build, then the C-collector one; 25 runs each of the full file.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
O=$R/..
$R/rate2.sh tz-full $O/ob61-tz/lib 25 t/sub.rakutest
[ -e $R/queue.stop ] && exit 0
$R/rate2.sh tc-full $O/ob61-tc/lib 25 t/sub.rakutest
