#!/bin/sh
# P6opaque campaign (po), Task 8 Step 4, the code fix wave: the checks of
# the fix wave at the checked-out commit, one heavy job at a time, from
# po-raw/evidence/stage.sh (the gate's stages diff, unit, maketest and
# exports, cut down to what the fix wave asks for).
#   verify.sh <stage>
# Records under po-raw/fixwave/<stage>/; master.log gets the start, the
# end, the exit status and the load of every stage.
# Stages:
#   diff       diff.sh --programs=p6opaque, then --programs=all, both with
#              --settings="spesh nospesh spesh-async nojit", po-c-base
#              against po-o-base; census-check.sh against the gate's second
#              pass (po-raw/evidence2/diff)
#   unit       po-raw/unit.sh in the four selections; then the head
#              selection with -Doptimize=safe -Dstrip=false; then the head
#              selection with -Ddebug-helpers=true
#   maketest   po-raw/maketest-driver.sh: nqp on po-c-base and po-o-base
#              (Rakudo's make test is not run: the fix wave writes into no
#              precompilation cache)
#   exports    nm -D --defined-only of po-c-base, po-o-base and po-f-base,
#              compared with the lists of po-raw/evidence2/exports
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
B=$M/traces/llm/bench
E=$B/po-raw/fixwave
P=$M/.superpowers/pb
stage=${1:?usage: verify.sh <stage>}
settings="spesh nospesh spesh-async nojit"
gate=$B/po-raw/evidence2
R=$E/$stage
mkdir -p "$R" || exit 1
cd "$M" || exit 1
log=$E/master.log
note() { echo "$(date '+%F %T') $*" >> "$log"; }
note "$stage start; load $(cut -d' ' -f1-3 /proc/loadavg); HEAD $(git rev-parse --short HEAD); diff: $(git diff --stat | tail -1)"
status=0
case $stage in
    diff)
        sh tools/bench/repr/diff.sh --base=$P/po-c-base --head=$P/po-o-base --out=$R/diff-p6opaque --programs=p6opaque --settings="$settings" > $R/diff-p6opaque.log 2>&1 < /dev/null
        diff_p6opaque=$?
        note "diff-p6opaque exit $diff_p6opaque"
        sh tools/bench/repr/diff.sh --base=$P/po-c-base --head=$P/po-o-base --out=$R/diff-all --programs=all --settings="$settings" > $R/diff-all.log 2>&1 < /dev/null
        diff_all=$?
        note "diff-all exit $diff_all"
        { sh $B/po-raw/dump-fix/census-check.sh $R diff-p6opaque $gate/diff/diff-p6opaque; sh $B/po-raw/dump-fix/census-check.sh $R diff-all $gate/diff/diff-all; } > $R/census.txt 2>&1
        [ $diff_p6opaque = 0 ] && [ $diff_all = 0 ] || status=1
        grep -q 'DIFFER\|NOT AS BEFORE' $R/census.txt && status=1
        ;;
    unit)
        sh $B/po-raw/unit.sh fixwave/unit/four > $R/four.out 2>&1 < /dev/null
        unit_four=$?
        note "unit four selections exit $unit_four"
        PO_UNIT_SELECTIONS="VMArray,P6int,P6num,P6str,P6opaque" sh $B/po-raw/unit.sh fixwave/unit/safe -Doptimize=safe -Dstrip=false > $R/safe.out 2>&1 < /dev/null
        unit_safe=$?
        note "unit safe exit $unit_safe"
        PO_UNIT_SELECTIONS="VMArray,P6int,P6num,P6str,P6opaque" sh $B/po-raw/unit.sh fixwave/unit/dbgh -Ddebug-helpers=true > $R/dbgh.out 2>&1 < /dev/null
        unit_dbgh=$?
        note "unit dbgh exit $unit_dbgh"
        [ $unit_four = 0 ] && [ $unit_safe = 0 ] && [ $unit_dbgh = 0 ] || status=1
        ;;
    maketest)
        sh $B/po-raw/maketest-driver.sh $R nqp:po-c-base nqp:po-o-base > $R/maketest.out 2>&1 < /dev/null
        status=$?
        ;;
    exports)
        for prefix in po-c-base po-o-base po-f-base; do
            nm -D --defined-only "$P/$prefix/lib/libmoar.so" | awk '{print $3}' | sort > "$R/exports-$prefix.txt"
            if cmp -s "$R/exports-$prefix.txt" "$gate/exports/exports-$prefix.txt"; then echo "$prefix ($(wc -l < "$R/exports-$prefix.txt") names) against the gate's second pass: equal"; else echo "$prefix ($(wc -l < "$R/exports-$prefix.txt") names) against the gate's second pass: DIFFERS"; status=1; fi
        done > "$R/exports.txt" 2>&1
        ;;
    *) echo "unknown stage $stage" >&2; exit 2 ;;
esac
note "$stage end; exit $status; load $(cut -d' ' -f1-3 /proc/loadavg)"
exit $status
