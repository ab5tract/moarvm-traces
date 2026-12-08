#!/bin/bash
# kbv-kb2.sh OUT_NAME PREFIX_NAME...: the reproductions of
# ob-repro/KB2-repossession (its run.sh, unchanged) under valgrind in the
# container, on prefixes of kbv-build.sh that have nqp (kbv-nqp.sh). Record:
# kb-valgrind.md.
#
#   OUT_NAME     the outputs go to $KBV_ROOT/work/kb2/OUT_NAME/ (run.sh's
#                files: <prefix>.<setting>.txt, summary.tsv, load.log; and
#                times.tsv, milliseconds per case)
#   PREFIX_NAME  one container run per prefix, one after the other
#
# run.sh is not started from the traces working tree (it may be edited
# there): `git -C traces archive $KBV_TRACES_COMMIT` (default HEAD) of the
# reproduction is unpacked into $KBV_ROOT/repro/<commit>/traces/, and
# $KBV_ROOT/repro/<commit>/.superpowers/pb is a link to $KBV_ROOT, which is
# where that run.sh looks for its prefixes.
#
# Inside the container run.sh gets:
#   KB2_NQP_BIN   kb2-shims/nqp-under-valgrind: the prefix's nqp-m, under the
#                 valgrind command line of kbv-run.sh with -q for a case,
#                 plain for a compilation
#   systemd-run   kb2-shims/systemd-run, first in PATH: drops the options
#                 and starts the command (run.sh's `timeout -k 5 120` stays)
#   KB2_EXTRA_ENV $KBV_KB2_EXTRA_ENV: assignments for every case, e.g.
#                 MVM_SPESH_BLOCKING=1 (under valgrind the specialiser's
#                 thread is otherwise too late for short programs)
#   KB2_ONLY      the caller's, if set
#   KBV_KB2_SPESH_ONLY
#                 the caller's: with 1 the cases of the setting without the
#                 specialiser are not run (their rows say so)
# and KBV_VALGRIND_EXTRA reaches valgrind through kbv-run.sh.
# run.sh is started with `bash --posix`, which is what `sh` is on the
# machine it was written on. The container's sh is dash, and under dash
# run.sh's `{ ( ... ) > file 2>&1; } 2>/dev/null` leaves the case's output
# on the standard output and writes no file.
# The 1-minute load must be under 2.0 before each prefix.
set -u
script_dir=$(cd "$(dirname "$0")" && pwd)
. "$script_dir/kbv-settings.sh"
[ $# -ge 2 ] || { echo "usage: kbv-kb2.sh OUT_NAME PREFIX_NAME..." >&2; exit 64; }
out_name=$1; shift
traces_dir=$moarvm_dir/traces
traces_commit=$(git -C "$traces_dir" rev-parse --short "${KBV_TRACES_COMMIT:-HEAD}") || exit 64
repro_root=$kbv_root/repro/$traces_commit
reproduction_dir=$repro_root/traces/llm/bench/ob-repro/KB2-repossession
if [ ! -f "$reproduction_dir/run.sh" ]; then
    mkdir -p "$repro_root/traces" "$repro_root/.superpowers" || exit 1
    git -C "$traces_dir" archive "$traces_commit" llm/bench/ob-repro/KB2-repossession | tar -x -C "$repro_root/traces" || exit 1
    ln -sfn "$kbv_root" "$repro_root/.superpowers/pb"
fi
out_dir=$kbv_root/work/kb2/$out_name
mkdir -p "$out_dir" || exit 1
echo "traces commit $traces_commit; extra environment: ${KBV_KB2_EXTRA_ENV:-none}; KB2_ONLY: ${KB2_ONLY:-none}; valgrind extra: ${KBV_VALGRIND_EXTRA:-none}" >> "$out_dir/kbv-kb2.log"
for prefix_name in "$@"; do
    wait_for_load
    start_seconds=$(date +%s)
    KBV_PLAIN=1 KBV_TIMEOUT=${KBV_TIMEOUT:-14400} "$script_dir/kbv-run.sh" "$prefix_name" \
        env PATH="$script_dir/kb2-shims:$kbv_root/$prefix_name/bin:/usr/local/bin:/usr/bin:/bin" \
            KB2_NQP_BIN="$script_dir/kb2-shims/nqp-under-valgrind" \
            KB2_EXTRA_ENV="${KBV_KB2_EXTRA_ENV:-}" KB2_ONLY="${KB2_ONLY:-}" \
            KBV_KB2_TIMES="$out_dir/times.tsv" KBV_KB2_SPESH_ONLY="${KBV_KB2_SPESH_ONLY:-}" \
            bash --posix "$reproduction_dir/run.sh" "$out_dir" "$prefix_name"
    # run.sh's status is kept before the line is written: a $? inside the
    # line would be that of its own $(date) (correction of 2026-12-08).
    run_exit_status=$?
    echo "$(date '+%F %T') $prefix_name: run.sh exit $run_exit_status, $(( $(date +%s) - start_seconds )) s" >> "$out_dir/kbv-kb2.log"
done
