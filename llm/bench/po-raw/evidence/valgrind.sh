#!/bin/bash
# valgrind.sh OUT_DIR STEP...: the gate's valgrind row (spec 4.1: "-Doptimize=safe
# head under valgrind (in podman) on the p6opaque programs: no invalid read
# or write; leaks as the control's"), with the container recipe of
# kb-valgrind.md (kb-valgrind-raw/kbv-*.sh, unchanged).
# The host's po-o-safe links against the host's C library and has mimalloc,
# so it cannot be what valgrind runs in the container: the two prefixes are
# built in the container by kbv-build.sh from the commit, with the held-back
# line applied as a patch (KBV_PATCHES), -Doptimize=safe, and kbv-build.sh's
# -Dmimalloc=false -Dstrip=false:
#   po-c-vsaf  -Dzig-reprs=VMArray,P6int,P6num,P6str            (the control)
#   po-o-vsaf  -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque   (the head)
# Steps (in order, each named on the command line):
#   build      kbv-build.sh of the two prefixes
#   nqp        KBV_RAKUDO=<rakudo HEAD> kbv-nqp.sh of each (nqp and Rakudo
#              built and installed in the container against the prefix)
#   run        every p6opaque program on each prefix, with the specialiser
#              (MVM_SPESH_BLOCKING=1) and without it (MVM_SPESH_DISABLE=1),
#              through kbv-run.sh, the runner given --full-cleanup and
#              valgrind --leak-check=full: OUT_DIR/<prefix>-<program>-<setting>.vg
#              (valgrind's report, --log-file), .out (the program's stdout),
#              .err, .exit; summary.tsv one line per run: prefix, program,
#              setting, exit, seconds, ERROR SUMMARY, the leak summary's
#              definitely/indirectly/possibly lost and still reachable
#              bytes, and whether stdout equals the gate's diff output
#              (evidence/diff/diff-p6opaque/base-<program>-<setting>-1.out)
# The 1-minute load must be under 2.0 before every build and run.
set -u
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
B=$M/traces/llm/bench
K=$B/kb-valgrind-raw
E=$B/po-raw/${PO_EVIDENCE_NAME:-evidence}
kbv_root=$M/.superpowers/kbv
out_dir=${1:?usage: valgrind.sh OUT_DIR STEP...}
shift
mkdir -p "$out_dir" || exit 1
control="-Dzig-reprs=VMArray,P6int,P6num,P6str"
head="$control,P6opaque"
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
note() { echo "$(date '+%F %T') $*" >> "$out_dir/valgrind.log"; }
patch_file=$out_dir/held-back-line.patch
overall=0
for step in "$@"; do
    case $step in
        build)
            git -C "$M" diff -- build/sources.list > "$patch_file"
            for side in c o; do
                if [ $side = c ]; then options=$control; else options=$head; fi
                note "build po-$side-vsaf $options start"
                KBV_PATCHES=$patch_file bash "$K/kbv-build.sh" po-$side-vsaf HEAD -Doptimize=safe $options > "$out_dir/build-po-$side-vsaf.txt" 2>&1
                build_status=$?
                note "build po-$side-vsaf exit $build_status"
                command cp -f "$kbv_root/builds/po-$side-vsaf.out" "$out_dir/build-po-$side-vsaf.out"
                [ $build_status = 0 ] || exit 1
            done
            ;;
        nqp)
            rakudo_head=$(git -C "$M/../.." rev-parse --short HEAD)
            for side in c o; do
                note "nqp+rakudo po-$side-vsaf start (rakudo $rakudo_head)"
                KBV_RAKUDO=$rakudo_head bash "$K/kbv-nqp.sh" po-$side-vsaf > "$out_dir/nqp-po-$side-vsaf.txt" 2>&1
                nqp_status=$?
                note "nqp+rakudo po-$side-vsaf exit $nqp_status"
                for project in nqp rakudo; do command cp -f "$kbv_root/builds/po-$side-vsaf.$project.out" "$out_dir/$project-po-$side-vsaf.out" 2>/dev/null; done
                [ $nqp_status = 0 ] || exit 1
            done
            grep -h 'po-.-vsaf' "$kbv_root/builds/builds.tsv" > "$out_dir/builds.tsv"
            ;;
        run)
            printf 'prefix\tprogram\tsetting\texit\tseconds\terror_summary\tdefinitely\tindirectly\tpossibly\treachable\tstdout\n' > "$out_dir/summary.tsv"
            for program in p6opaque-attrs p6opaque-autoviv p6opaque-box p6opaque-mixin p6opaque-serial p6opaque-errors; do
                for setting in spesh nospesh; do
                    if [ $setting = spesh ]; then setting_env="MVM_SPESH_BLOCKING=1"; else setting_env="MVM_SPESH_DISABLE=1"; fi
                    for side in c o; do
                        prefix=po-$side-vsaf
                        stem=$out_dir/$prefix-$program-$setting
                        case $program in
                            p6opaque-mixin) set -- rakudo-m --full-cleanup "$M/tools/bench/repr/$program.raku" ;;
                            *) set -- nqp-m --full-cleanup "$M/tools/bench/repr/$program.nqp" ;;
                        esac
                        wait_for_load
                        note "run $prefix $program $setting start; load $(cut -d' ' -f1 /proc/loadavg)"
                        start_seconds=$(date +%s)
                        KBV_ENV="$setting_env RAKUDO_NO_PRECOMPILATION=1" KBV_MOUNTS="$M/tools/bench/repr" \
                            KBV_VALGRIND_EXTRA="--leak-check=full --log-file=$kbv_root/work/vg-current.log" \
                            bash "$K/kbv-run.sh" "$prefix" "$@" > "$stem.out" 2> "$stem.err"
                        run_status=$?
                        elapsed_seconds=$(( $(date +%s) - start_seconds ))
                        mv -f "$kbv_root/work/vg-current.log" "$stem.vg" 2>/dev/null
                        echo "$run_status" > "$stem.exit"
                        error_summary=$(grep -m1 'ERROR SUMMARY' "$stem.vg" | sed 's/^==[0-9]*== //')
                        leak() { grep -m1 "$1" "$stem.vg" | sed 's/^==[0-9]*== *//; s/ in .*//; s/.*: *//'; }
                        reference=$E/diff/diff-p6opaque/base-$program-$setting-1.out
                        if cmp -s "$stem.out" "$reference"; then stdout_state=same; else stdout_state=DIFFERS; fi
                        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$prefix" "$program" "$setting" "$run_status" "$elapsed_seconds" \
                            "${error_summary:-none}" "$(leak 'definitely lost:')" "$(leak 'indirectly lost:')" "$(leak 'possibly lost:')" "$(leak 'still reachable:')" "$stdout_state" >> "$out_dir/summary.tsv"
                        note "run $prefix $program $setting exit $run_status, $elapsed_seconds s"
                        [ "$run_status" = 0 ] || overall=1
                    done
                done
            done
            ;;
        *) echo "valgrind.sh: unknown step $step" >&2; exit 64 ;;
    esac
done
exit $overall
