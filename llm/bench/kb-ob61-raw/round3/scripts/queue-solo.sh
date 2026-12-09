#!/bin/sh
# queue-solo.sh: after the control loop (PID in queue-ctl.pid) ends, ob61-sh (v4) with no option, one job at a time, each run started at a 1-minute load under 2.0 (round 2's conditions).
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round3
while kill -0 $(cat $R/queue-ctl.pid) 2>/dev/null; do timeout 30 tail -f /dev/null; done
[ -e $R/queue.stop ] && exit 0
OB61_MAXLOAD=2.0 $R/loop3.sh sh-solo ../ob61-sh/lib 6 t/sub-17-18.rakutest
