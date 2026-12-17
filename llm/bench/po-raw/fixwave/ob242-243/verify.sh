#!/bin/sh
# OB242 and OB243 (repossess: change_type before the clear; no type object
# in the slot or in the row): the checks at the checked-out commit, one
# heavy job at a time, modelled on ob241/verify.sh. Everything is written
# under this directory; nothing is written in the traces submodule (its
# scripts are run, or, for build.sh, run from a copy whose only change is
# the log directory).
#   verify.sh <stage>...
# Stages:
#   builds     po-c-o241 (-Dzig-reprs=VMArray,P6int,P6num,P6str) and
#              po-o-o241 (default) through builds/build.sh
#   repro      OB241's repossess-change-type.nqp on the two (ob241-after.tsv)
#   probes     after-clear-probe.nqp (OB242) and type-object-in-slot.nqp
#              (OB243) on the two (after.tsv)
#   mixin      mixin-taken.nqp on the two (mixin-after.tsv), against
#              mixin-before.tsv
#   exports    nm -D --defined-only of the two, against the fix wave's
#              lists of po-c-base and po-o-base (po-raw/fixwave/exports)
#   maketest   po-raw/maketest-driver.sh: nqp on po-c-o241 and po-o-o241
#   unit       po-raw/unit.sh, the four selections
#   diff       diff.sh --programs=p6opaque, then --programs=all, both with
#              --settings="spesh nospesh spesh-async nojit", po-c-o241
#              against po-o-o241; census-check.sh against the fix wave's
#   gcc        gcc -Werror -Wall -Wextra on serialization.o in a copy of
#              the source, under libatomic_ops and under C11 atomics
#   fmt        zig fmt --check
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
evidence_dir=/home/longwalker/.claude/jobs/141b3e12/tmp/ob242-243
prefix_root=$moarvm_dir/.superpowers/pb
# unit.sh takes a directory under po-raw; this climbs out of it to here.
evidence_dir_from_po_raw=../../../../../../../../../../../../..$evidence_dir
fix_wave=$bench_dir/po-raw/fixwave
settings="spesh nospesh spesh-async nojit"
master_log=$evidence_dir/master.log
note() { echo "$(date '+%F %T') $*" >> "$master_log"; }
cd "$moarvm_dir" || exit 1
overall_status=0
for stage in "$@"; do
    stage_dir=$evidence_dir/$stage
    mkdir -p "$stage_dir" || exit 1
    note "$stage start; load $(cut -d' ' -f1-3 /proc/loadavg); HEAD $(git rev-parse --short HEAD); diff: $(git diff --stat -- src build tools build.zig | tail -1)"
    stage_status=0
    case $stage in
        builds)
            sed -e "s|^log_dir=.*|log_dir=$stage_dir; mkdir -p \"\$log_dir\"|" "$bench_dir/po-raw/build.sh" > "$stage_dir/build.sh"
            diff "$bench_dir/po-raw/build.sh" "$stage_dir/build.sh" > "$stage_dir/build.sh.diff"
            sh "$stage_dir/build.sh" "po-c-o241 -Dzig-reprs=VMArray,P6int,P6num,P6str" "po-o-o241" > "$stage_dir/builds.out" 2>&1 < /dev/null
            stage_status=$?
            ;;
        repro)
            sh "$evidence_dir/run-repro.sh" ob241-after.tsv po-c-o241 po-o-o241 > "$stage_dir/repro.out" 2>&1 < /dev/null
            # No run may die of a signal or time out; the unmutated case
            # exits 0 and every other one throws (exit 1).
            grep -v '^#' "$evidence_dir/ob241-after.tsv" | awk -F'\t' '($3 == "unmutated" && $4 != "exit 0") || ($3 != "unmutated" && $4 != "exit 1")' > "$stage_dir/unexpected-exit.txt"
            [ -s "$stage_dir/unexpected-exit.txt" ] && stage_status=1
            [ "$(grep -vc '^#' "$evidence_dir/ob241-after.tsv")" = 36 ] || stage_status=1
            ;;
        probes)
            sh "$evidence_dir/run-probes.sh" after.tsv po-c-o241 po-o-o241 > "$stage_dir/probes.out" 2>&1 < /dev/null
            # OB242's holder and bigint targets must be refused and then end
            # with exit 0, read or not; a read must give the value back.
            # OB243's cases must all be refused (exit 1). The later-row
            # target is what remains after the fix and is not judged.
            grep -v '^#' "$evidence_dir/after.tsv" | awk -F'\t' '
                $2 == "ob242" && ($3 == "holder" || $3 == "bigint") && ($5 != "exit 0" || $6 !~ /refused: /) { print; next }
                $2 == "ob242" && ($3 == "holder" || $3 == "bigint") && $4 == "read" && $6 !~ /slot object after the refusal: 123456789012345678901234567890/ { print; next }
                $2 == "ob243" && ($5 != "exit 1" || $6 !~ /Object type conflict detected during deserialization: repossession slot 0 targets a type object/) { print }' > "$stage_dir/unexpected.txt"
            [ -s "$stage_dir/unexpected.txt" ] && stage_status=1
            [ "$(grep -vc '^#' "$evidence_dir/after.tsv")" = 32 ] || stage_status=1
            ;;
        mixin)
            sh "$evidence_dir/run-mixin.sh" mixin-after.tsv po-c-o241 po-o-o241 > "$stage_dir/mixin.out" 2>&1 < /dev/null
            # The same lines as before the change, the version lines apart.
            grep -v '^#' "$evidence_dir/mixin-before.tsv" > "$stage_dir/before-runs.txt"
            grep -v '^#' "$evidence_dir/mixin-after.tsv" > "$stage_dir/after-runs.txt"
            cmp "$stage_dir/before-runs.txt" "$stage_dir/after-runs.txt" > "$stage_dir/cmp.txt" 2>&1 || stage_status=1
            [ "$(grep -c 'exit 0' "$stage_dir/after-runs.txt")" = 4 ] || stage_status=1
            ;;
        exports)
            for pair in po-c-o241:po-c-base po-o-o241:po-o-base; do
                prefix_name=${pair%%:*}; reference_name=${pair#*:}
                nm -D --defined-only "$prefix_root/$prefix_name/lib/libmoar.so" | awk '{print $3}' | sort > "$stage_dir/exports-$prefix_name.txt"
                name_count=$(wc -l < "$stage_dir/exports-$prefix_name.txt")
                if cmp -s "$stage_dir/exports-$prefix_name.txt" "$fix_wave/exports/exports-$reference_name.txt"; then echo "$prefix_name ($name_count names) against the fix wave's $reference_name: equal"; else echo "$prefix_name ($name_count names) against the fix wave's $reference_name: DIFFERS"; stage_status=1; fi
                [ "$name_count" = 3050 ] || stage_status=1
            done > "$stage_dir/exports.txt" 2>&1
            ;;
        maketest)
            sh "$bench_dir/po-raw/maketest-driver.sh" "$stage_dir" nqp:po-c-o241 nqp:po-o-o241 > "$stage_dir/maketest.out" 2>&1 < /dev/null
            stage_status=$?
            ;;
        unit)
            sh "$bench_dir/po-raw/unit.sh" "$evidence_dir_from_po_raw/unit/four" > "$stage_dir/four.out" 2>&1 < /dev/null
            stage_status=$?
            ;;
        diff)
            sh tools/bench/repr/diff.sh --base="$prefix_root/po-c-o241" --head="$prefix_root/po-o-o241" --out="$stage_dir/diff-p6opaque" --programs=p6opaque --settings="$settings" > "$stage_dir/diff-p6opaque.log" 2>&1 < /dev/null
            diff_p6opaque_status=$?
            note "diff-p6opaque exit $diff_p6opaque_status"
            sh tools/bench/repr/diff.sh --base="$prefix_root/po-c-o241" --head="$prefix_root/po-o-o241" --out="$stage_dir/diff-all" --programs=all --settings="$settings" > "$stage_dir/diff-all.log" 2>&1 < /dev/null
            diff_all_status=$?
            note "diff-all exit $diff_all_status"
            { sh "$bench_dir/po-raw/dump-fix/census-check.sh" "$stage_dir" diff-p6opaque "$fix_wave/diff/diff-p6opaque"; sh "$bench_dir/po-raw/dump-fix/census-check.sh" "$stage_dir" diff-all "$fix_wave/diff/diff-all"; } > "$stage_dir/census.txt" 2>&1
            [ $diff_p6opaque_status = 0 ] && [ $diff_all_status = 0 ] || stage_status=1
            grep -q 'DIFFER\|NOT AS BEFORE' "$stage_dir/census.txt" && stage_status=1
            ;;
        gcc)
            sh "$evidence_dir/gcc-compile.sh" "$stage_dir/src" "$stage_dir/out" > "$stage_dir/gcc.out" 2>&1 < /dev/null
            stage_status=$?
            ;;
        fmt)
            zig fmt --check src/zig build.zig build/zig tools/zig > "$stage_dir/fmt.out" 2>&1
            stage_status=$?
            echo "zig $(zig version); zig fmt --check src/zig build.zig build/zig tools/zig: exit $stage_status" >> "$stage_dir/fmt.out"
            ;;
        *) echo "unknown stage $stage" >&2; exit 2 ;;
    esac
    note "$stage end; exit $stage_status; load $(cut -d' ' -f1-3 /proc/loadavg)"
    [ $stage_status = 0 ] || overall_status=1
done
note "verify.sh $* exit $overall_status"
exit $overall_status
