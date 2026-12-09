#!/bin/bash
# kbv-rows.sh OUT_NAME SCRIPT PREFIX_NAME...: a reproduction script of
# ob-repro/ in the form of KB2-repossession/run.sh (its own runner variable,
# systemd-run, timeout) under valgrind in the container, as kbv-kb2.sh does
# for KB2-repossession/run.sh, which it generalises (record: kb-valgrind.md;
# first used for kb-p6opaque.md section 11.3).
#
#   OUT_NAME     the outputs go to $KBV_ROOT/work/rows/OUT_NAME/ (the
#                script's files: <prefix>.<setting>.txt, summary.tsv,
#                load.log; and times.tsv, milliseconds per case)
#   SCRIPT       the script, relative to llm/bench/ob-repro of traces, e.g.
#                KB2-repossession/run-part2.sh or KB3-p6opaque/run.sh; its
#                whole directory is exported
#   PREFIX_NAME  one container run per prefix, one after the other
#
# The script is not started from the traces working tree: `git -C traces
# archive $KBV_TRACES_COMMIT` (default HEAD) of its directory is unpacked
# into $KBV_ROOT/repro/<commit>/traces/, and
# $KBV_ROOT/repro/<commit>/.superpowers/pb is a link to $KBV_ROOT, which is
# where the script looks for its prefixes.
#
# Inside the container the script gets:
#   KB2_NQP_BIN, KB3_NQP_BIN
#                 kb2-shims/nqp-under-valgrind (a case under valgrind with -q,
#                 a compilation plain; KBV_KB2_TIMES is set to times.tsv)
#   systemd-run   kb2-shims/systemd-run, first in PATH (the script's
#                 `timeout -k 5 120` stays)
#   KB2_EXTRA_ENV, KB3_EXTRA_ENV
#                 $KBV_ROWS_EXTRA_ENV, e.g. MVM_SPESH_BLOCKING=1
#   KB2_ONLY, KB3_ONLY
#                 $KBV_ROWS_ONLY
#   KBV_KB2_SPESH_ONLY
#                 the caller's: with 1 the cases of the setting without the
#                 specialiser are not run (their rows say so)
#   KBV_CASE_TIMEOUT
#                 the caller's: with <seconds>, kb2-shims-timeout/ comes first
#                 in PATH and its `timeout` gives each case that limit in
#                 place of the script's 120 s (under valgrind the big rows of
#                 KB3-p6opaque take longer than that)
# and KBV_VALGRIND_EXTRA reaches valgrind through kbv-run.sh. The script is
# started with `bash --posix` (kbv-kb2.sh says why). The 1-minute load must
# be under 2.0 before each prefix.
set -u
script_dir=$(cd "$(dirname "$0")" && pwd)
. "$script_dir/kbv-settings.sh"
[ $# -ge 3 ] || { echo "usage: kbv-rows.sh OUT_NAME SCRIPT PREFIX_NAME..." >&2; exit 64; }
out_name=$1; script_path=$2; shift 2
case $script_path in /*|*..*) echo "kbv-rows.sh: SCRIPT is relative to ob-repro/" >&2; exit 64 ;; esac
script_subdir=$(dirname "$script_path")
traces_dir=$moarvm_dir/traces
traces_commit=$(git -C "$traces_dir" rev-parse --short "${KBV_TRACES_COMMIT:-HEAD}") || exit 64
repro_root=$kbv_root/repro/$traces_commit
reproduction_script=$repro_root/traces/llm/bench/ob-repro/$script_path
if [ ! -f "$reproduction_script" ]; then
    mkdir -p "$repro_root/traces" "$repro_root/.superpowers" || exit 1
    git -C "$traces_dir" archive "$traces_commit" "llm/bench/ob-repro/$script_subdir" | tar -x -C "$repro_root/traces" || exit 1
    ln -sfn "$kbv_root" "$repro_root/.superpowers/pb"
fi
[ -f "$reproduction_script" ] || { echo "kbv-rows.sh: no $script_path at traces $traces_commit" >&2; exit 64; }
out_dir=$kbv_root/work/rows/$out_name
mkdir -p "$out_dir" || exit 1
echo "traces commit $traces_commit; script $script_path; extra environment: ${KBV_ROWS_EXTRA_ENV:-none}; only: ${KBV_ROWS_ONLY:-none}; spesh only: ${KBV_KB2_SPESH_ONLY:-no}; case limit: ${KBV_CASE_TIMEOUT:-120 s, the script default}; valgrind extra: ${KBV_VALGRIND_EXTRA:-none}" >> "$out_dir/kbv-rows.log"
shim_path=$script_dir/kb2-shims
[ -n "${KBV_CASE_TIMEOUT:-}" ] && shim_path=$script_dir/kb2-shims-timeout:$shim_path
for prefix_name in "$@"; do
    wait_for_load
    start_seconds=$(date +%s)
    KBV_PLAIN=1 KBV_TIMEOUT=${KBV_TIMEOUT:-28800} "$script_dir/kbv-run.sh" "$prefix_name" \
        env PATH="$shim_path:$kbv_root/$prefix_name/bin:/usr/local/bin:/usr/bin:/bin" KBV_CASE_TIMEOUT="${KBV_CASE_TIMEOUT:-}" \
            KB2_NQP_BIN="$script_dir/kb2-shims/nqp-under-valgrind" \
            KB3_NQP_BIN="$script_dir/kb2-shims/nqp-under-valgrind" \
            KB2_EXTRA_ENV="${KBV_ROWS_EXTRA_ENV:-}" KB3_EXTRA_ENV="${KBV_ROWS_EXTRA_ENV:-}" \
            KB2_ONLY="${KBV_ROWS_ONLY:-}" KB3_ONLY="${KBV_ROWS_ONLY:-}" \
            KBV_KB2_TIMES="$out_dir/times.tsv" KBV_KB2_SPESH_ONLY="${KBV_KB2_SPESH_ONLY:-}" \
            bash --posix "$reproduction_script" "$out_dir" "$prefix_name"
    run_exit_status=$?
    echo "$(date '+%F %T') $prefix_name: $script_path exit $run_exit_status, $(( $(date +%s) - start_seconds )) s" >> "$out_dir/kbv-rows.log"
done
