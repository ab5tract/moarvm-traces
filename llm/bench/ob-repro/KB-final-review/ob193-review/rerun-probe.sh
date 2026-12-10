#!/bin/sh
# rerun-probe.sh TAG (kb-final-fixes-raw ob193-ob194/probe/probe.sh with its reports here and its work in kbn2-work/ob193-review-probe; the units and scripts are the record's)
# probe.sh TAG KIND ARGS... -- PREFIX...: the probes of "OB193 and OB194"
# (kb-final-fixes.md). Per prefix and setting (spesh, nospesh) one block of
# report-TAG.txt next to this script (home replaced by <home>):
#   rob UNIT SLOT MODE FULL  OB193: the review's ob78-review run-rob.sh (its
#                            units, use-rob.nqp, full-gc.nqp, list-stables.py,
#                            not changed but for the heap profiler's path in
#                            the copy of use-rob.nqp), with this script's work
#                            directory
#   clos MODE                OB194: clos-sc.nqp run
#                            with ROB_STEP=write, a.ser damaged by
#                            damage-closure.py MODE (or not: "none"), then run
#                            with ROB_STEP=read
# The plain prefixes run the probe's nqp (/tmp/claude-1000/tune-zig-prefix);
# a prefix *-a4 runs kba-zz's nqp under ASan with
#   ASAN_OPTIONS=${PROBE_ASAN:-detect_leaks=0}:allocator_may_return_null=1:exitcode=66
# and PROBE_FLAGS (e.g. --full-cleanup) given to nqp-m. ROB_FULL is the FULL
# argument (rob) or alloc (clos). Work in <MoarVM>/.superpowers/pb/kbn2-work/probe.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob193-review
record=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob193-ob194/probe
review=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob78-review
tag=$1; kind=$2; shift 2
case $kind in
  rob) unit=$1; slot=$2; mode=$3; full=$4; shift 4 ;;
  clos) unit=clos-sc; slot=-; mode=$1; full=alloc; shift 1 ;;
  *) echo "unknown kind $kind"; exit 2 ;;
esac
[ "$1" = -- ] && shift
report=$here/report-$tag.txt
: > "$report"
for prefix in "$@"; do
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; asan_env=
  case $prefix in *-a4) nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m; asan_env=ASAN_OPTIONS=${PROBE_ASAN:-detect_leaks=0}:allocator_may_return_null=1:exitcode=66 ;; esac
  for setting in spesh nospesh; do
    env_set=; [ $setting = nospesh ] && env_set=MVM_SPESH_DISABLE=1
    work=$moarvm_dir/.superpowers/pb/kbn2-work/ob193-review-probe/$tag-$prefix-$setting; rm -rf "$work"; mkdir -p "$work"
    command cp -f "$review/../KBP2A.nqp" "$work/"
    if [ $kind = rob ]; then
      command cp -f "$review/$unit.nqp" "$work/"
      # The heap profiler needs a path (profile.c): given here, in the copy.
      python3 -c "import sys; u=open(sys.argv[1]).read(); g=open(sys.argv[2]).read(); open(sys.argv[3],'w').write(u.replace('#FULLGC', g).replace(\"nqp::hash('kind', 'heap')\", \"nqp::hash('kind', 'heap', 'path', 'heap.mvmheap')\"))" "$review/use-rob.nqp" "$review/full-gc.nqp" "$work/use.nqp"
      units="KBP2A $unit"
    else
      python3 -c "import sys; u=open(sys.argv[1]).read(); g=open(sys.argv[2]).read(); open(sys.argv[3],'w').write(u.replace('#FULLGC', g))" "$record/clos-sc.nqp" "$review/full-gc.nqp" "$work/use.nqp"
      units=
    fi
    : > "$work/compile.txt"
    for u in $units; do
      ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ASAN_OPTIONS=detect_leaks=0 timeout 120 "$nqp_bin" --target=mbc --output=$u.moarvm $u.nqp ) >> "$work/compile.txt" 2>&1 || echo "compile $u failed" >> "$work/compile.txt"
    done
    : > "$work/damage.txt"
    if [ $kind = rob ]; then
      command cp -f "$work/$unit.moarvm" "$work/ROBLoaded.moarvm"
      [ "$mode" = none ] || python3 "$review/list-stables.py" "$work/ROBLoaded.moarvm" "$slot" "$mode" > "$work/damage.txt" 2>&1
    else
      ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=write $env_set $asan_env timeout -k 5 120 "$nqp_bin" use.nqp ) >> "$work/damage.txt" 2>&1
      python3 "$record/damage-closure.py" "$work/a.ser" >> "$work/damage.txt" 2>&1
      [ "$mode" = none ] || python3 "$record/damage-closure.py" "$work/a.ser" "$mode" >> "$work/damage.txt" 2>&1
    fi
    # shellcheck disable=SC2086
    ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_FULL=$full ROB_STEP=read $env_set $asan_env timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=3G "$nqp_bin" ${PROBE_FLAGS:-} use.nqp ) > "$work/out.txt" 2>&1
    status=$?
    { echo "--- $tag: $kind $unit slot $slot $mode $full ${PROBE_FLAGS:-} ${asan_env:+$asan_env }$prefix $setting: exit $status"
      grep -i 'fail' "$work/compile.txt"
      cat "$work/damage.txt"
      grep -v '^\s*$' "$work/out.txt" | head -40; } | sed -e "s|$HOME|<home>|g" >> "$report"
  done
done
grep '^---' "$report"
