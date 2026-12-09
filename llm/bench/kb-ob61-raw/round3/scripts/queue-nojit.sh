#!/bin/sh
# queue-nojit.sh: after the spesh-off loop (PID in sh-nospesh.pid) ends, 4 runs of ob61-sh with MVM_JIT_DISABLE=1.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round3
while kill -0 $(cat $R/sh-nospesh.pid) 2>/dev/null; do timeout 60 tail -f /dev/null; done
[ -e $R/queue.stop ] && exit 0
$R/loop3.sh sh-nojit ../ob61-sh/lib 4 t/sub-17-18.rakutest MVM_JIT_DISABLE=1
