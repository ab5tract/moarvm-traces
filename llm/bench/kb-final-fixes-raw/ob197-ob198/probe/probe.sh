#!/bin/sh
# probe.sh TAG PREFIX...: the probes of "OB197 and OB198" (kb-final-fixes.md),
# one block per prefix and probe in report-TAG.txt next to this script, the
# exits in exits-TAG.txt (home replaced by <home>):
#   ob197 HOLD   the review's ob-repro/KB-final-review/ob193-review/ob197.nqp
#                with ob78-review/full-gc.nqp spliced in (as its run-ob197.sh
#                does), ROB_HOLD=HOLD at write (str, or code: the hash holds
#                the closure), ROB_WHAT=demand at read: object 1 demanded,
#                then full collections
#   ob198 MODE   disclaim.nqp: refused-sc / refused-code (a.ser damaged by
#                ob193-ob194/probe/damage-closure.py context-sc /
#                context-code, ROB_WHAT=refused), lazy (undamaged), never
# The plain prefixes run the probe's nqp (/tmp/claude-1000/tune-zig-prefix);
# a prefix *-a4 runs kba-zz's nqp under ASan with
#   ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66
# The default settings (spesh on). Work in
# <MoarVM>/.superpowers/pb/kbm2-work/probe/TAG-PREFIX-PROBE.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob197-ob198/probe
review=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review
damage=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob193-ob194/probe/damage-closure.py
tag=$1; shift
report=$here/report-$tag.txt; exits=$here/exits-$tag.txt
: > "$report"; : > "$exits"
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; asan_env=
  case $prefix in *-a4) nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m; asan_env=ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 ;; esac
  for probe in ob197-str ob197-code ob198-refused-sc ob198-refused-code ob198-lazy ob198-never; do
    work=$moarvm_dir/.superpowers/pb/kbm2-work/probe/$tag-$prefix-$probe; rm -rf "$work"; mkdir -p "$work"
    case $probe in
      ob197-*)
        python3 -c "import sys; u=open(sys.argv[1]).read(); g=open(sys.argv[2]).read(); open(sys.argv[3],'w').write(u.replace('#FULLGC', g))" "$review/ob193-review/ob197.nqp" "$review/ob78-review/full-gc.nqp" "$work/use.nqp"
        write_env="ROB_HOLD=${probe#ob197-}"; read_env="ROB_WHAT=demand" ;;
      ob198-*)
        command cp -f "$here/disclaim.nqp" "$work/use.nqp"
        write_env=; mode=${probe#ob198-}
        case $mode in refused-*) read_env="ROB_WHAT=refused" ;; *) read_env="ROB_WHAT=$mode" ;; esac ;;
    esac
    : > "$work/write.txt"
    if [ "$probe" != ob198-never ]; then
      # shellcheck disable=SC2086
      ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=write $write_env $asan_env timeout -k 5 120 "$nqp_bin" use.nqp ) >> "$work/write.txt" 2>&1
      case $probe in
        ob198-refused-sc) python3 "$damage" "$work/a.ser" context-sc >> "$work/write.txt" 2>&1 ;;
        ob198-refused-code) python3 "$damage" "$work/a.ser" context-code >> "$work/write.txt" 2>&1 ;;
      esac
    fi
    # shellcheck disable=SC2086
    ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=read $read_env $asan_env timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=3G "$nqp_bin" use.nqp ) > "$work/out.txt" 2>&1
    status=$?
    printf '%s\t%s\texit %s\n' "$prefix" "$probe" $status >> "$exits"
    { echo "--- $tag: $probe $prefix ${asan_env:+$asan_env }$write_env $read_env: exit $status"
      cat "$work/write.txt"
      grep -v '^\s*$' "$work/out.txt" | head -30; } | sed -e "s|$HOME|<home>|g" >> "$report"
  done
done
cat "$exits"
