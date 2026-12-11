#!/bin/sh
# P6opaque campaign, Task 2: what follows a fix's commit, one step after
# the other: po-r-base built at the commit (the fix), compare.sh <name>
# against po-r-prnt (its parent), the probes named (probe.sh, on both), and
# po-r-prnt built again at the commit, as the parent of the next fix.
#   cycle.sh <name> [<probe item>...]
# Each step's start goes to po-raw/t2/<name>/cycle.log.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
script_dir=$moarvm_dir/traces/llm/bench/po-raw/t2
name=$1; shift
mkdir -p "$script_dir/$name"
log=$script_dir/$name/cycle.log
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$log"; }
step "build po-r-base at $(git -C "$moarvm_dir" rev-parse --short HEAD)"
PB_BUILD_MAX_LOAD=12 sh "$moarvm_dir/traces/llm/bench/po-raw/build.sh" po-r-base >> "$log" 2>&1 || { step "build failed"; exit 1; }
step compare
sh "$script_dir/compare.sh" "$name" >> "$log" 2>&1
for probe_item in "$@"; do
    step "probe $probe_item"
    sh "$script_dir/probe.sh" "$probe_item" "$name" >> "$log" 2>&1
done
step "build po-r-prnt at $(git -C "$moarvm_dir" rev-parse --short HEAD)"
PB_BUILD_MAX_LOAD=12 sh "$moarvm_dir/traces/llm/bench/po-raw/build.sh" po-r-prnt >> "$log" 2>&1 || { step "build failed"; exit 1; }
step done
