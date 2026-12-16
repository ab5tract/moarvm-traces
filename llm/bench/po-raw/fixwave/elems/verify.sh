#!/bin/sh
# OB240 (MVMContinuation's elems slot): the checks at the checked-out
# commit, one heavy job at a time, modelled on po-raw/fixwave/verify.sh.
# Everything is written under this directory; nothing is written in the
# traces submodule (its scripts are run, or, for build.sh, run from a copy
# whose only change is the log directory).
#   verify.sh <stage>...
# Stages:
#   builds     po-c-base, po-o-base and po-f-base through build.sh
#              (builds/build.sh: po-raw/build.sh with log_dir here)
#   repro      continuation-elems.nqp on the three prefixes (after.tsv)
#   exports    nm -D --defined-only of the three, against the fix wave's
#              lists (po-raw/fixwave/exports)
#   maketest   po-raw/maketest-driver.sh: nqp on po-c-base and po-o-base
#   unit       po-raw/unit.sh, the four selections
#   diff       diff.sh --programs=p6opaque, then --programs=all, both with
#              --settings="spesh nospesh spesh-async nojit", po-c-base
#              against po-o-base; census-check.sh against the fix wave's
#   gcc        gcc -Werror -Wall -Wextra on MVMContinuation.o in a copy of
#              the source, under libatomic_ops and under C11 atomics
#   fmt        zig fmt --check
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
evidence_dir=/home/longwalker/.claude/jobs/141b3e12/tmp/elems-fix
prefix_root=$moarvm_dir/.superpowers/pb
# unit.sh takes a directory under po-raw; this climbs out of it to here.
evidence_dir_from_po_raw=../../../../../../../../../../../../..$evidence_dir
settings="spesh nospesh spesh-async nojit"
fix_wave=$bench_dir/po-raw/fixwave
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
            sed "s|^log_dir=.*|log_dir=$stage_dir; mkdir -p \"\$log_dir\"|" "$bench_dir/po-raw/build.sh" > "$stage_dir/build.sh"
            diff "$bench_dir/po-raw/build.sh" "$stage_dir/build.sh" > "$stage_dir/build.sh.diff"
            sh "$stage_dir/build.sh" "po-c-base -Dzig-reprs=VMArray,P6int,P6num,P6str" "po-o-base" "po-f-base -Dzig-reprs=false" > "$stage_dir/builds.out" 2>&1 < /dev/null
            stage_status=$?
            ;;
        repro)
            sh "$evidence_dir/run-repro.sh" after.tsv po-o-base po-c-base po-f-base > "$stage_dir/repro.out" 2>&1 < /dev/null
            # Every run must exit 0 and no line may lack a result.
            grep -v '^#' "$evidence_dir/after.tsv" | awk -F'\t' '$4 != "exit 0"' > "$stage_dir/not-exit-0.txt"
            [ -s "$stage_dir/not-exit-0.txt" ] && stage_status=1
            [ "$(grep -vc '^#' "$evidence_dir/after.tsv")" = 48 ] || stage_status=1
            ;;
        exports)
            for prefix_name in po-c-base po-o-base po-f-base; do
                nm -D --defined-only "$prefix_root/$prefix_name/lib/libmoar.so" | awk '{print $3}' | sort > "$stage_dir/exports-$prefix_name.txt"
                name_count=$(wc -l < "$stage_dir/exports-$prefix_name.txt")
                if cmp -s "$stage_dir/exports-$prefix_name.txt" "$fix_wave/exports/exports-$prefix_name.txt"; then echo "$prefix_name ($name_count names) against the fix wave's: equal"; else echo "$prefix_name ($name_count names) against the fix wave's: DIFFERS"; stage_status=1; fi
                [ "$name_count" = 3050 ] || stage_status=1
            done > "$stage_dir/exports.txt" 2>&1
            ;;
        maketest)
            sh "$bench_dir/po-raw/maketest-driver.sh" "$stage_dir" nqp:po-c-base nqp:po-o-base > "$stage_dir/maketest.out" 2>&1 < /dev/null
            stage_status=$?
            ;;
        unit)
            sh "$bench_dir/po-raw/unit.sh" "$evidence_dir_from_po_raw/unit/four" > "$stage_dir/four.out" 2>&1 < /dev/null
            stage_status=$?
            ;;
        diff)
            sh tools/bench/repr/diff.sh --base="$prefix_root/po-c-base" --head="$prefix_root/po-o-base" --out="$stage_dir/diff-p6opaque" --programs=p6opaque --settings="$settings" > "$stage_dir/diff-p6opaque.log" 2>&1 < /dev/null
            diff_p6opaque_status=$?
            note "diff-p6opaque exit $diff_p6opaque_status"
            sh tools/bench/repr/diff.sh --base="$prefix_root/po-c-base" --head="$prefix_root/po-o-base" --out="$stage_dir/diff-all" --programs=all --settings="$settings" > "$stage_dir/diff-all.log" 2>&1 < /dev/null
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
