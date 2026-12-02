#!/bin/bash
# prt-build.sh: run the Linux steps of upstream's azure-pipelines.yml on one
# MoarVM revision, in a tree laid out as CI lays it out
# (MoarVM/, nqp/, rakudo/, install/ side by side).
#
# usage: prt-build.sh TREE_NAME MOAR_REV 'MOAR_OPTIONS' [LAST_STEP]
#   TREE_NAME     directory under $PRT_WORK/t/ (created if missing)
#   MOAR_REV      a commit known to $PRT_WORK/src/MoarVM
#   MOAR_OPTIONS  the matrix entry's MOAR_OPTIONS, e.g. '--cc=gcc --debug=3'
#   LAST_STEP     stop after this step: moar | nqp | rakudo | test-nqp | test-rakudo
#                 (default test-rakudo)
#
# The commands are those of azure-pipelines.yml at upstream 19fc0d8d9, with
# three differences: `make -j8` for MoarVM where CI uses `-j2`; no catchsegv
# (not installed here); each test step runs under `timeout` (CI's limit is 180
# minutes for the whole job). nqp and rakudo are copies of the source clones
# in $PRT_WORK/src, so every tree of one session uses the same two commits.
#
# Each step's output goes to logs/<step>.log; logs/steps.tsv gets one line per
# step: step, exit code, seconds. A failed step ends the run, as in CI.

set -u
PRT_WORK=${PRT_WORK:-/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/prt-work}
tree_name=$1
moar_rev=$2
moar_options=$3
last_step=${4:-test-rakudo}
test_timeout=${PRT_TEST_TIMEOUT:-3600}

tree_dir=$PRT_WORK/t/$tree_name
log_dir=$tree_dir/logs
mkdir -p "$log_dir"
cd "$tree_dir" || exit 2

for repo in MoarVM nqp rakudo; do
    [ -d "$repo" ] || cp -a --reflink=auto "$PRT_WORK/src/$repo" "$repo" || exit 2
done

git -C MoarVM checkout -q -- src/gc/collect.h src/gc/debug.h 2>/dev/null
git -C MoarVM fetch -q "$PRT_WORK/src/MoarVM" "$moar_rev" 2>/dev/null
git -C MoarVM checkout -q --detach "$moar_rev" || exit 2
git -C MoarVM submodule update -q --init --recursive || exit 2

# PRT_STRESS=1: the collector settings of the port's "stress" prefixes, a
# 512 KiB nursery and MVM_GC_DEBUG 1. Upstream sets both with plain #defines
# (no #ifndef), so the two headers are edited in this tree only. The edit is
# recorded in shas.txt and undone by the checkout above on the next use.
stress_note="no"
if [ "${PRT_STRESS:-}" = 1 ]; then
    sed -i 's/^#define MVM_NURSERY_SIZE 16777216$/#define MVM_NURSERY_SIZE 524288/' MoarVM/src/gc/collect.h
    sed -i 's/^#define MVM_GC_DEBUG 0$/#define MVM_GC_DEBUG 1/' MoarVM/src/gc/debug.h
    grep -q '^#define MVM_NURSERY_SIZE 524288$' MoarVM/src/gc/collect.h || exit 2
    grep -q '^#define MVM_GC_DEBUG 1$' MoarVM/src/gc/debug.h || exit 2
    stress_note="yes (MVM_NURSERY_SIZE 524288, MVM_GC_DEBUG 1)"
fi

{
    echo "tree          $tree_name"
    echo "started       $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "moar_options  $moar_options"
    echo "stress        $stress_note"
    echo "moar          $(git -C MoarVM rev-parse HEAD) $(git -C MoarVM describe)"
    echo "moar_tree     $(git -C MoarVM rev-parse 'HEAD^{tree}')"
    echo "nqp           $(git -C nqp rev-parse HEAD)"
    echo "rakudo        $(git -C rakudo rev-parse HEAD)"
    echo "cc            $(gcc --version | head -1) / $(clang --version | head -1)"
} > "$log_dir/shas.txt"
: > "$log_dir/steps.tsv"

run_step() {
    local step_name=$1 step_dir=$2
    shift 2
    local start_seconds=$SECONDS
    ( cd "$step_dir" && "$@" ) > "$log_dir/$step_name.log" 2>&1
    local exit_code=$?
    printf '%s\t%s\t%s\n' "$step_name" "$exit_code" "$((SECONDS - start_seconds))" >> "$log_dir/steps.tsv"
    if [ "$exit_code" -ne 0 ]; then
        echo "FAILED at $step_name (exit $exit_code)" > "$log_dir/result.txt"
        exit 1
    fi
    if [ "$step_name" = "$last_step" ]; then
        echo "PASSED through $step_name" > "$log_dir/result.txt"
        exit 0
    fi
}

nqp_test_dirs="t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization t/nativecall t/concurrency"

# shellcheck disable=SC2086
run_step moar MoarVM bash -c "perl Configure.pl --prefix=../install $moar_options && make -j8 install"
run_step nqp nqp perl Configure.pl --prefix=../install --backends=moar --make-install
run_step rakudo rakudo perl Configure.pl --prefix=../install --make-install
# shellcheck disable=SC2086
run_step test-nqp nqp timeout "$test_timeout" prove -j2 -r -e ../install/bin/nqp $nqp_test_dirs
run_step test-rakudo rakudo timeout "$test_timeout" prove -j2 -e ../install/bin/raku -vlr t
