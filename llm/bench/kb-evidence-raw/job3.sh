#!/bin/sh
# job3.sh WAIT_PID: after the process WAIT_PID ends, the spectest of the start
# (pb2-zz) and the tip (kbt-zz) on the latest roast, then master.sh's stages
# suites builds-under cleanup asan-suites instructions cost.
# Roast: git fetch origin in <Rakudo>/t/spec, git checkout --detach
# origin/master, the commit recorded in spectest/roast.txt; then
# pb-spectest-driver.sh (one run a side, one after the other, MemoryMax=24G).
ulimit -c 0
wait_pid=$1
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
bench_dir=$moarvm_dir/traces/llm/bench
root=$moarvm_dir/.superpowers/pb/kbt
while kill -0 "$wait_pid" 2>/dev/null; do timeout 30 tail -f /dev/null; done
mkdir -p "$root/spectest"
{
  echo "before: $(git -C "$rakudo_dir/t/spec" rev-parse HEAD) $(date '+%F %T')"
  git -C "$rakudo_dir/t/spec" fetch origin 2>&1
  git -C "$rakudo_dir/t/spec" checkout --detach origin/master 2>&1
  echo "after: $(git -C "$rakudo_dir/t/spec" rev-parse HEAD) $(git -C "$rakudo_dir/t/spec" log -1 --format='%ci %s')"
  git -C "$rakudo_dir/t/spec" log --oneline 9d4a9873ce59181809ab05b9b60995bbcb9d1430..HEAD 2>&1
  git -C "$rakudo_dir/t/spec" status --short 2>&1
} > "$root/spectest/roast.txt" 2>&1
echo "$(date '+%F %T') spectest start" >> "$root/master.log"
sh "$bench_dir/pb-spectest-driver.sh" "$root/spectest" pb2-zz kbt-zz > "$root/spectest/driver.out" 2>&1
echo "$(date '+%F %T') spectest end exit $?" >> "$root/master.log"
KBA_TEST_MEMORY=16G sh "$bench_dir/kb-evidence-raw/master.sh" /tmp/claude-1000/kbt-work suites builds-under cleanup asan-suites instructions cost
