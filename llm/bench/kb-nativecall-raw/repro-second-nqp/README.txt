The one nqp program of the second revision of the KB4 proposal,
ob-repro/KB4-nativecall/second/str-arg-at-int-parameter.nqp, run by hand
(run.sh has fixed cases and was not changed): per prefix and setting, in an
empty directory,
  LD_LIBRARY_PATH=<MoarVM>/.superpowers/pb/<prefix>/lib \
    /tmp/claude-1000/tune-zig-prefix/bin/nqp-m <program>
with core dumps off, ulimit -v 4000000 and timeout 60; nospesh is
MVM_SPESH_DISABLE=1. The backtrace's "from" lines are cut.
