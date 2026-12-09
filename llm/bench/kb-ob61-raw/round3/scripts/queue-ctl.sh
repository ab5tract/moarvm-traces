#!/bin/sh
# queue-ctl.sh: after the JIT-off queue (PID in queue-nojit.pid) ends, 4 runs of ob61-sh with no option (the control for spesh-off and JIT-off under this round's load).
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round3
while kill -0 $(cat $R/queue-nojit.pid) 2>/dev/null; do timeout 60 tail -f /dev/null; done
[ -e $R/queue.stop ] && exit 0
$R/loop3.sh sh-ctl ../ob61-sh/lib 4 t/sub-17-18.rakutest
