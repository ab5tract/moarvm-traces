#!/bin/bash
# build2.sh: export 3b7c7aca3 twice, build ob61-tz (ASan, Zig collector) then ob61-tc (ASan, C collector).
O=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61
export PB_BUILD_MAX_LOAD=12
$O/scripts/export.sh ob61-tz 3b7c7aca3 && $O/scripts/build.sh ob61-tz -Dasan=true
$O/scripts/export.sh ob61-tc 3b7c7aca3 && $O/scripts/build.sh ob61-tc -Dasan=true -Dzig-gc=false
echo built > $O/round2/build2.done
