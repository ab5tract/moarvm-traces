#!/bin/sh
# probe.sh TAG PREFIX...: the probes of "OB141, after the review of OB198"
# (kb-final-fixes.md), one block per prefix and probe in report-TAG.txt next
# to this script, the exits in exits-TAG.txt (home replaced by <home>):
#   disclaim-hole          ob-repro/KB2-repossession/review-ewave/disclaim-hole.nqp
#                          (a context disclaimed, then disclaimed again on a
#                          second thread: OB141)
#   disclaim-object-hole   the same directory's disclaim-object-hole.nqp (OB142)
#   ob198 MODE             ob197-ob198/probe/disclaim.nqp in its four modes, run
#                          as ob197-ob198/probe/probe.sh runs them: refused-sc /
#                          refused-code (a.ser damaged by
#                          ob193-ob194/probe/damage-closure.py context-sc /
#                          context-code, ROB_WHAT=refused), lazy, never
# The plain prefixes run the probe's nqp (/tmp/claude-1000/tune-zig-prefix);
# a prefix *-a4 runs kba-zz's nqp under ASan with
#   ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66
# The default settings (spesh on). Work in
# <MoarVM>/.superpowers/pb/kbl-work/probe/TAG-PREFIX-PROBE.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob141/probe
ewave=$moarvm_dir/traces/llm/bench/ob-repro/KB2-repossession/review-ewave
disclaim=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob197-ob198/probe/disclaim.nqp
damage=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob193-ob194/probe/damage-closure.py
tag=$1; shift
report=$here/report-$tag.txt; exits=$here/exits-$tag.txt
: > "$report"; : > "$exits"
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; asan_env=
  case $prefix in *-a4) nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m; asan_env=ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 ;; esac
  for probe in disclaim-hole disclaim-object-hole ob198-refused-sc ob198-refused-code ob198-lazy ob198-never; do
    work=$moarvm_dir/.superpowers/pb/kbl-work/probe/$tag-$prefix-$probe; rm -rf "$work"; mkdir -p "$work"
    : > "$work/write.txt"
    read_env=
    case $probe in
      disclaim-*)
        command cp -f "$ewave/$probe.nqp" "$work/use.nqp" ;;
      ob198-*)
        command cp -f "$disclaim" "$work/use.nqp"
        mode=${probe#ob198-}
        case $mode in refused-*) read_env="ROB_STEP=read ROB_WHAT=refused" ;; *) read_env="ROB_STEP=read ROB_WHAT=$mode" ;; esac
        if [ "$probe" != ob198-never ]; then
          # shellcheck disable=SC2086
          ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=write $asan_env timeout -k 5 120 "$nqp_bin" use.nqp ) >> "$work/write.txt" 2>&1
          case $probe in
            ob198-refused-sc) python3 "$damage" "$work/a.ser" context-sc >> "$work/write.txt" 2>&1 ;;
            ob198-refused-code) python3 "$damage" "$work/a.ser" context-code >> "$work/write.txt" 2>&1 ;;
          esac
        fi ;;
    esac
    # shellcheck disable=SC2086
    ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" $read_env $asan_env timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=3G "$nqp_bin" use.nqp ) > "$work/out.txt" 2>&1 < /dev/null
    status=$?
    printf '%s\t%s\texit %s\n' "$prefix" "$probe" $status >> "$exits"
    { echo "--- $tag: $probe $prefix ${asan_env:+$asan_env }$read_env: exit $status"
      cat "$work/write.txt"
      grep -v '^\s*$' "$work/out.txt" | head -30; } | sed -e "s|$HOME|<home>|g" >> "$report"
  done
done
cat "$exits"
