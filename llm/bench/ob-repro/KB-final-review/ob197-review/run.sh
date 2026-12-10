#!/bin/sh
# run.sh: the review of OB197 and OB198 (kb-reviews.md, "OB197 and OB198,
# reviewed 2026-12-10"). At a8fae9b6d's prefixes:
#   ob197.nqp (ob193-review, full-gc.nqp spliced in), ROB_HOLD=str and code,
#   ROB_WHAT=demand, 5 runs each on kbm2-c4 and kbm2-gs;
#   disclaim.nqp (kb-final-fixes-raw/ob197-ob198/probe) in its four modes on
#   kbm2-a4 under ASan with detect_leaks=1.
# Work in /tmp/claude-1000/kb-ob197-review; report.txt and exits.txt here
# (home replaced by <home>).
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob197-review
review=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review
probe=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob197-ob198/probe
damage=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob193-ob194/probe/damage-closure.py
work_root=/tmp/claude-1000/kb-ob197-review
report=$here/report.txt; exits=$here/exits.txt
: > "$report"; : > "$exits"

run_one() { # name prefix nqp asan_env write_env read_env damage_mode use_src
  name=$1 prefix=$2 nqp_bin=$3 asan_env=$4 write_env=$5 read_env=$6 dmode=$7 src=$8
  lib=$moarvm_dir/.superpowers/pb/$prefix/lib
  work=$work_root/$name; rm -rf "$work"; mkdir -p "$work"
  command cp -f "$src" "$work/use.nqp"
  : > "$work/write.txt"
  if [ "$read_env" != ROB_WHAT=never ]; then
    # shellcheck disable=SC2086
    ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=write $write_env $asan_env timeout -k 5 120 "$nqp_bin" use.nqp ) >> "$work/write.txt" 2>&1
    [ -n "$dmode" ] && python3 "$damage" "$work/a.ser" "$dmode" >> "$work/write.txt" 2>&1
  fi
  # shellcheck disable=SC2086
  ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=read $read_env $asan_env timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=3G "$nqp_bin" use.nqp ) > "$work/out.txt" 2>&1
  status=$?
  printf '%s\texit %s\n' "$name" $status >> "$exits"
  { echo "--- $name: $prefix ${asan_env:+$asan_env }$write_env $read_env: exit $status"
    cat "$work/write.txt"
    grep -v '^\s*$' "$work/out.txt" | head -30; } | sed -e "s|$HOME|<home>|g" >> "$report"
}

mkdir -p "$work_root"
python3 -c "import sys; u=open(sys.argv[1]).read(); g=open(sys.argv[2]).read(); open(sys.argv[3],'w').write(u.replace('#FULLGC', g))" \
  "$review/ob193-review/ob197.nqp" "$review/ob78-review/full-gc.nqp" "$work_root/ob197-full.nqp"
plain_nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
for prefix in kbm2-c4 kbm2-gs; do
  for hold in str code; do
    for n in 1 2 3 4 5; do
      run_one "ob197-$hold-$prefix-$n" $prefix $plain_nqp "" "ROB_HOLD=$hold" "ROB_WHAT=demand" "" "$work_root/ob197-full.nqp"
    done
  done
done
asan_nqp=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
asan=ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66
run_one ob198-refused-sc-kbm2-a4 kbm2-a4 $asan_nqp $asan "" ROB_WHAT=refused context-sc "$probe/disclaim.nqp"
run_one ob198-refused-code-kbm2-a4 kbm2-a4 $asan_nqp $asan "" ROB_WHAT=refused context-code "$probe/disclaim.nqp"
run_one ob198-lazy-kbm2-a4 kbm2-a4 $asan_nqp $asan "" ROB_WHAT=lazy "" "$probe/disclaim.nqp"
run_one ob198-never-kbm2-a4 kbm2-a4 $asan_nqp $asan "" ROB_WHAT=never "" "$probe/disclaim.nqp"
cat "$exits"
