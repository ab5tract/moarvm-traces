#!/bin/sh
# queue-r2.sh: v4 instrument on subtests 17-18: 10 runs as is, then 10 with MVM_SPESH_DISABLE=1.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
$R/sh-loop2.sh sh4b-1718 10 t/sub-17-18.rakutest
[ -e $R/queue.stop ] && exit 0
$R/sh-loop2.sh sh4ns-1718 10 t/sub-17-18.rakutest MVM_SPESH_DISABLE=1
