#!/bin/sh
# P6opaque campaign, Task 2, rows 5 and 6 of the amendment (OB116, X4): the
# crafted routes of P6O-OB116 and P6O-X4 are refused at load since X5's fix
# (1c478d35e), so their probes run on po-r-nox5: the commit checked out,
# with X5's hunk of P6opaque.c reverted in the working tree for the build
# only (git apply -R, then git apply again; never committed).
#   nox5.sh <name> <probe item>...
# The build's row is in po-raw/builds.tsv; the probes' outputs go to
# ob-repro/P6O-<item>/out-t2-<name>/ (probe.sh). The tree must equal HEAD
# in P6opaque.c before and after (exit 1 otherwise).
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
script_dir=$moarvm_dir/traces/llm/bench/po-raw/t2
name=$1; shift
mkdir -p "$script_dir/$name"
log=$script_dir/$name/nox5.log
x5_diff=$moarvm_dir/.superpowers/pb/po-t2/patches/x5-hunk.diff
git -C "$moarvm_dir" diff --quiet -- src/6model/reprs/P6opaque.c || { echo "P6opaque.c differs from HEAD before the revert" >> "$log"; exit 1; }
git -C "$moarvm_dir" show 1c478d35e -- src/6model/reprs/P6opaque.c > "$x5_diff"
git -C "$moarvm_dir" apply -R "$x5_diff" >> "$log" 2>&1 || { echo "revert of X5 failed" >> "$log"; exit 1; }
echo "$(date '+%F %T') build po-r-nox5 at $(git -C "$moarvm_dir" rev-parse --short HEAD) with X5 reverted" >> "$log"
PB_BUILD_MAX_LOAD=12 sh "$moarvm_dir/traces/llm/bench/po-raw/build.sh" "po-r-nox5 " >> "$log" 2>&1
build_status=$?
git -C "$moarvm_dir" apply "$x5_diff" >> "$log" 2>&1
git -C "$moarvm_dir" diff --quiet -- src/6model/reprs/P6opaque.c || { echo "P6opaque.c differs from HEAD after the build" >> "$log"; exit 1; }
[ $build_status = 0 ] || { echo "build failed" >> "$log"; exit 1; }
for probe_item in "$@"; do
    echo "$(date '+%F %T') probe $probe_item" >> "$log"
    sh "$script_dir/probe.sh" "$probe_item" "$name-nox5" po-r-nox5 >> "$log" 2>&1
done
echo "$(date '+%F %T') done" >> "$log"
