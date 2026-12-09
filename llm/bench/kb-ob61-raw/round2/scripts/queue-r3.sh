#!/bin/sh
# queue-r3.sh: v5 instrument (ob61-s5) on subtests 17-18, 8 runs; then v4 (ob61-sh) with MVM_SPESH_DISABLE=1, 8 runs.
R=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61/round2
OB61_LIB=$R/../ob61-s5/lib $R/sh-loop2.sh s5-1718 8 t/sub-17-18.rakutest
[ -e $R/queue3.stop ] && exit 0
$R/sh-loop2.sh sh4ns-1718 8 t/sub-17-18.rakutest MVM_SPESH_DISABLE=1
