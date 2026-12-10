#!/bin/sh
# before.sh / after.sh (one file, the prefix set and tag from its name or
# arguments): the probes of "OB193 and OB194" (kb-final-fixes.md) on the
# prefixes given, tagged TAG:
#   OB193: ROBOpaque, STable 3 row-start, ROB_FULL=alloc (the review's run)
#          and ROB_FULL=heap; ROBArray, STable 3 row-start, ROB_FULL=heap
#          (VMArray's describe_refs and unmanaged_size, which the heap
#          snapshot calls); the undamaged ROBOpaque as the control
#   OB194: clos-sc.nqp none (control), context-sc, context-code; on the ASan
#          prefix with detect_leaks=1, and context-sc once more with
#          --full-cleanup
#   before.sh TAG PLAIN_PREFIX... -- ASAN_PREFIX
ulimit -c 0
here=$(cd "$(dirname "$0")" && pwd)
tag=$1; shift
plain=; while [ $# -gt 0 ] && [ "$1" != -- ]; do plain="$plain $1"; shift; done
[ "$1" = -- ] && shift
asan=$1
# shellcheck disable=SC2086
{
sh "$here/probe.sh" $tag-opaque-none rob ROBOpaque 3 none alloc -- $plain $asan
sh "$here/probe.sh" $tag-opaque-alloc rob ROBOpaque 3 row-start alloc -- $plain $asan
sh "$here/probe.sh" $tag-opaque-heap rob ROBOpaque 3 row-start heap -- $plain $asan
sh "$here/probe.sh" $tag-array-heap rob ROBArray 3 row-start heap -- $plain $asan
for mode in none context-sc context-code; do
  sh "$here/probe.sh" $tag-clos-$mode clos $mode -- $plain
  PROBE_ASAN=detect_leaks=1 sh "$here/probe.sh" $tag-clos-$mode-asan clos $mode -- $asan
done
PROBE_ASAN=detect_leaks=1 PROBE_FLAGS=--full-cleanup sh "$here/probe.sh" $tag-clos-context-sc-asan-cleanup clos context-sc -- $asan
} > "$here/exits-$tag.txt" 2>&1
