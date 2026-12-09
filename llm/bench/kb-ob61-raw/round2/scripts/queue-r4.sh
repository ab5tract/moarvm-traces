#!/bin/sh
# queue-r4.sh: after alt.sh (s5b/sa) ends, alternate the v4 instrument with
# the Zig hash engine (ob61-sh, -Dzig-gc=false) and without any Zig
# (ob61-sa, -Dzig-impl=false), 8 rounds, subtests 17-18.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
while kill -0 3566879 2>/dev/null; do timeout 30 tail -f /dev/null; done
rm -f $R/alt.stop
$R/alt.sh 8 t/sub-17-18.rakutest sh4c-1718 $R/../ob61-sh/lib sa2-1718 $R/../ob61-sa/lib
