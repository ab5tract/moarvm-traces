#!/bin/bash
# kbx builds: the two prefixes at b367d1693 (code of 240095695), as kbw-* were built.
set -u
r=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/kb-valgrind-raw
cd "$r" || exit 1
./kbv-build.sh kbx-zz b367d1693; echo "build kbx-zz exit $?"
./kbv-nqp.sh kbx-zz; echo "nqp kbx-zz exit $?"
./kbv-build.sh kbx-c4 b367d1693 -Dzig-reprs=false; echo "build kbx-c4 exit $?"
./kbv-nqp.sh kbx-c4; echo "nqp kbx-c4 exit $?"
echo done
