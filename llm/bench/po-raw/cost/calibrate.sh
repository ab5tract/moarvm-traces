#!/bin/sh
# po-raw/cost/calibrate.sh OUT_FILE: one run of each kind of p6opaque-bench.nqp
# and p6opaque-bench.raku on po-c-base without the specialiser
# (MVM_SPESH_DISABLE=1), pinned to CPU 1, the load under 2.0 before each;
# the kind's own seconds, to set the iteration counts so that a kind lasts
# about 1 to 3 seconds (the cost row's method, po-evidence.md 3.C).
ulimit -c 0
out_file=${1:?usage: calibrate.sh OUT_FILE}
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
cost_dir=$moarvm_dir/traces/llm/bench/po-raw/cost
prefix=$moarvm_dir/.superpowers/pb/po-c-base
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
rakudo=/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
cd "$moarvm_dir" || exit 1
{
    echo "calibration $(date -Iseconds); MoarVM $(git rev-parse --short HEAD) + $(git diff --stat -- build | tail -1); po-c-base; MVM_SPESH_DISABLE=1; CPU 1"
    grep -n "'attr_o_bind', \|'autoviv_type', " "$cost_dir/p6opaque-bench.nqp"
    grep -n '^my %counts' "$cost_dir/p6opaque-bench.raku"
} > "$out_file"
for kind in attr_o_bind attr_o_read autoviv_type autoviv_obj alloc does but; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 10 tail -f /dev/null; done
    case $kind in
        does|but) set -- "$rakudo" "$cost_dir/p6opaque-bench.raku" "$kind" ;;
        *) set -- "$nqp" "$cost_dir/p6opaque-bench.nqp" "$kind" ;;
    esac
    # shellcheck disable=SC2086
    result=$(env $scrub LD_LIBRARY_PATH="$prefix/lib" MVM_SPESH_DISABLE=1 RAKUDO_NO_PRECOMPILATION=1 taskset -c 1 \
        systemd-run --user --scope -q -p MemoryMax=10G timeout 600 "$@" 2>&1)
    echo "$kind: exit $?; $result" >> "$out_file"
done
