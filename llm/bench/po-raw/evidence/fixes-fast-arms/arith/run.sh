#!/bin/sh
# Runs arith.raku (Int + Int, Int - Int, Int * Int: sp_add_I, sp_sub_I, sp_mul_I
# once specialised) under po-c-base and po-o-base in four settings, and writes
# out-<label>/<prefix>-<setting>.out, .err and summary.txt. Rakudo is the
# checkout's rakudo-m with the prefix's library put first and precompilation
# off (nothing is written to a precompilation cache). A fifth run of the
# blocking setting with a spesh log counts the three ops in the specialised
# code and the specialisations with one of them that the JIT compiled; the log
# is not kept.
#   run.sh <label> [<scratch directory>]
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
P=$M/.superpowers/pb
rakudo_binary=/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m
here=$(cd "$(dirname "$0")" && pwd)
label=${1:?usage: run.sh <label> [<scratch directory>]}
scratch=${2:-/home/longwalker/.claude/jobs/141b3e12/tmp}
out=$here/out-$label
mkdir -p "$out"
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
spesh_log=$scratch/fixes-fast-arms-arith.spesh.log
status=0
{
    echo "$(date '+%F %T') arith.raku; HEAD $(git -C "$M" rev-parse --short HEAD)"
    for prefix in po-c-base po-o-base; do
        echo "$prefix: $("$P/$prefix/bin/moar" --version | head -1)"
        for setting in spesh spesh-async nojit nospesh; do
            case $setting in
                spesh)       setting_env="MVM_SPESH_BLOCKING=1" ;;
                spesh-async) setting_env="" ;;
                nojit)       setting_env="MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1" ;;
                nospesh)     setting_env="MVM_SPESH_DISABLE=1" ;;
            esac
            # shellcheck disable=SC2086
            (cd "$scratch" && env $scrub LD_LIBRARY_PATH=$P/$prefix/lib RAKUDO_NO_PRECOMPILATION=1 $setting_env systemd-run --user --scope -q -p MemoryMax=8G timeout 900 $rakudo_binary "$here/arith.raku" > "$out/$prefix-$setting.out" 2> "$out/$prefix-$setting.err")
            run_status=$?
            [ $run_status = 0 ] || status=1
            echo "$prefix $setting ($setting_env): exit $run_status; $(wc -l < "$out/$prefix-$setting.out") lines; lines not 'changed 0': $(grep -c 'changed [1-9]' "$out/$prefix-$setting.out"); stderr $(wc -c < "$out/$prefix-$setting.err") bytes; sha256 $(sha256sum < "$out/$prefix-$setting.out" | cut -c1-16)"
        done
        rm -f "$spesh_log"
        # shellcheck disable=SC2086
        (cd "$scratch" && env $scrub LD_LIBRARY_PATH=$P/$prefix/lib RAKUDO_NO_PRECOMPILATION=1 MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG=$spesh_log systemd-run --user --scope -q -p MemoryMax=8G timeout 900 $rakudo_binary "$here/arith.raku" > "$out/$prefix-spesh-logged.out" 2> "$out/$prefix-spesh-logged.err")
        echo "$prefix spesh with MVM_SPESH_LOG: exit $?; stdout $(cmp -s "$out/$prefix-spesh.out" "$out/$prefix-spesh-logged.out" && echo "as the spesh run's" || echo DIFFERS); in the log: sp_add_I $(grep -c '^ *sp_add_I ' "$spesh_log"), sp_sub_I $(grep -c '^ *sp_sub_I ' "$spesh_log"), sp_mul_I $(grep -c '^ *sp_mul_I ' "$spesh_log") instructions; 'JIT was successful' $(grep -c 'JIT was successful' "$spesh_log"), 'JIT was not successful' $(grep -c 'JIT was not successful' "$spesh_log"); specialisations that hold one of the three ops: $(awk '/^After:/ { in_after = 1; has_op = 0; getline; name = $3; next } in_after && /^ *sp_(add|sub|mul)_I / { has_op = 1 } /^JIT was successful/ { if (in_after && has_op) { compiled++; names[name] = 1 } in_after = 0 } /^JIT was not successful/ { if (in_after && has_op) { refused++; names[name] = 1 } in_after = 0 } END { printf "%d JIT-compiled, %d not; of the frames ", compiled, refused; for (name in names) printf "%s ", name }' "$spesh_log" | sed "s/''/(block)/g")"
        rm -f "$spesh_log"
    done
    reference=$out/po-c-base-spesh.out
    different=0
    for file in "$out"/po-*-base-*.out; do cmp -s "$reference" "$file" || { echo "DIFFERS from po-c-base-spesh.out: $(basename "$file")"; different=1; }; done
    [ $different = 0 ] && echo "all $(ls "$out"/po-*-base-*.out | wc -l) outputs identical ($(wc -l < "$reference") lines)"
    [ $different = 0 ] || status=1
    grep -q 'changed [1-9]' "$out"/*.out && status=1
    echo "exit $status"
} > "$out/summary.txt" 2>&1
exit $status
