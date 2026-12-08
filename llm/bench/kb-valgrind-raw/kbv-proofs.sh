#!/bin/bash
# kbv-proofs.sh OUT_NAME PREFIX_NAME...: the small proof runs of
# kb-valgrind.md on each prefix, through kbv-run.sh with its default
# valgrind command line. Outputs: $KBV_ROOT/work/proofs/OUT_NAME/.
#
#   clean   clean/small.nqp (arrays, a hash, a class, a loop of 2000) with
#           the specialiser as it comes, with MVM_SPESH_BLOCKING=1, with
#           MVM_SPESH_DISABLE=1; and with the runner's --full-cleanup under
#           --leak-check=full
#   OB23    typeobj-bindpos-jit.nqp write (the JIT's bindpos_i on a type
#           object; taken from the traces commit $KBV_TRACES_COMMIT, default
#           HEAD): the specialiser as it comes, with MVM_SPESH_BLOCKING=1 and
#           --exit-on-first-error=yes, with MVM_SPESH_BLOCKING=1 alone (the
#           whole run of reports), with MVM_SPESH_DISABLE=1
#   OB22    oslice-delegate.nqp, with MVM_SPESH_BLOCKING=1
#   times   five starts of `nqp-m -e 'say(1)'` and five runs of small.nqp,
#           plain and under valgrind, in one container each (so the
#           container's start is not in the numbers): seconds of each
#
# Per run a file <prefix>.<name>.txt: the command, the output with
# valgrind's report, "exit: <n>" and the wall seconds of kbv-run.sh (which
# include the container's start). summary.tsv has a line per run. The
# 1-minute load must be under 2.0 before each prefix.
set -u
script_dir=$(cd "$(dirname "$0")" && pwd)
. "$script_dir/kbv-settings.sh"
[ $# -ge 2 ] || { echo "usage: kbv-proofs.sh OUT_NAME PREFIX_NAME..." >&2; exit 64; }
out_name=$1; shift
traces_dir=$moarvm_dir/traces
traces_commit=$(git -C "$traces_dir" rev-parse --short "${KBV_TRACES_COMMIT:-HEAD}") || exit 64
out_dir=$kbv_root/work/proofs/$out_name
program_dir=$out_dir/programs
mkdir -p "$program_dir" || exit 1
command cp -f "$script_dir/clean/small.nqp" "$program_dir/" || exit 1
git -C "$traces_dir" show "$traces_commit:llm/bench/ob-fixes-raw/adhoc-t6-ob3/probes/typeobj-bindpos-jit.nqp" > "$program_dir/typeobj-bindpos-jit.nqp" || exit 1
git -C "$traces_dir" show "$traces_commit:llm/bench/ob-fixes-raw/gate-t7/probes/oslice-delegate.nqp" > "$program_dir/oslice-delegate.nqp" || exit 1
[ -e "$out_dir/summary.tsv" ] || printf 'prefix\trun\texit\tseconds\tvalgrind errors\tfirst lines\n' > "$out_dir/summary.tsv"

# error_summary_of REPORT_FILE: the column "valgrind errors": valgrind's own
# count from its ERROR SUMMARY line ("6 (suppressed 6)"), or, when there is
# none, the number of error blocks and why there is no summary. A wild
# write without --exit-on-first-error breaks valgrind's heap: valgrind
# stops with an assertion, prints no summary and exits 1, not 99
# (correction of 2026-12-08: the column was a count of report lines, and
# read 6 for such a run as for a finished one).
error_summary_of() {
    summary_line=$(grep -o 'ERROR SUMMARY: [0-9]* errors from [0-9]* contexts (suppressed: [0-9]*' "$1" | tail -1)
    if [ -n "$summary_line" ]; then
        echo "$summary_line" | awk '{ print $3 " (suppressed " $NF ")" }'
        return
    fi
    block_count=$(grep -c -E '^==[0-9]+== (Invalid|Conditional|Use of|Process terminating|realloc\(\)|Syscall|Source and|Mismatched|Argument)' "$1")
    if grep -q 'Exit program on first error' "$1"; then
        echo "$block_count (stopped at the first error, no summary)"
    elif grep -q '^valgrind: .*Assertion' "$1"; then
        echo "$block_count (valgrind's own assertion failed, no summary)"
    else
        echo "$block_count (no summary)"
    fi
}

# proof_run NAME ENVIRONMENT VALGRIND_EXTRA COMMAND...
proof_run() {
    run_name=$1; run_environment=$2; valgrind_extra=$3; shift 3
    report_file=$out_dir/$prefix_name.$run_name.txt
    start_nanoseconds=$(date +%s%N)
    {
        echo "run: KBV_ENV=\"$run_environment\" KBV_VALGRIND_EXTRA=\"$valgrind_extra\" kbv-run.sh $prefix_name $*"
        echo "----"
        KBV_ENV="$run_environment" KBV_VALGRIND_EXTRA="$valgrind_extra" KBV_WORK_DIR="$program_dir" KBV_TIMEOUT=600 \
            "$script_dir/kbv-run.sh" "$prefix_name" "$@" 2>&1
        exit_status=$?
        echo "----"
        echo "exit: $exit_status"
    } > "$report_file" 2>&1
    elapsed_milliseconds=$(( ($(date +%s%N) - start_nanoseconds) / 1000000 ))
    echo "seconds: $(awk -v ms="$elapsed_milliseconds" 'BEGIN { printf "%.1f", ms / 1000 }')" >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$run_name" "$(sed -n 's/^exit: //p' "$report_file" | tail -1)" \
        "$(sed -n 's/^seconds: //p' "$report_file")" \
        "$(error_summary_of "$report_file")" \
        "$(sed -n '/^----$/,/^----$/p' "$report_file" | grep -v -e '^----$' -e '^==[0-9]*== *$' -e 'Memcheck, a memory' -e 'Copyright (C)' -e 'Using Valgrind' -e '== Command:' | head -3 | cut -c1-150 | tr '\n' '|' | sed 's/|$//; s/|/ | /g')" \
        >> "$out_dir/summary.tsv"
}

for prefix_name in "$@"; do
    wait_for_load
    proof_run clean.spesh "" "" nqp-m small.nqp
    proof_run clean.blocking "MVM_SPESH_BLOCKING=1" "" nqp-m small.nqp
    proof_run clean.nospesh "MVM_SPESH_DISABLE=1" "" nqp-m small.nqp
    proof_run clean.full-cleanup-leak-check "MVM_SPESH_BLOCKING=1" "--leak-check=full" nqp-m --full-cleanup small.nqp
    proof_run OB23.spesh "" "" nqp-m typeobj-bindpos-jit.nqp write
    proof_run OB23.blocking-first-error "MVM_SPESH_BLOCKING=1" "--exit-on-first-error=yes" nqp-m typeobj-bindpos-jit.nqp write
    proof_run OB23.blocking "MVM_SPESH_BLOCKING=1" "" nqp-m typeobj-bindpos-jit.nqp write
    proof_run OB23.nospesh "MVM_SPESH_DISABLE=1" "" nqp-m typeobj-bindpos-jit.nqp write
    proof_run OB22.blocking "MVM_SPESH_BLOCKING=1" "" nqp-m oslice-delegate.nqp
    # shellcheck disable=SC2016
    KBV_PLAIN=1 KBV_WORK_DIR="$program_dir" "$script_dir/kbv-run.sh" "$prefix_name" bash -c '
        time_command() { # LABEL COMMAND...
            label=$1; shift
            for repeat in 1 2 3 4 5; do
                start_nanoseconds=$(date +%s%N)
                "$@" > /dev/null 2>&1
                exit_status=$?
                printf "%s\t%s\t%s\texit %s\n" "$label" "$repeat" "$(( ($(date +%s%N) - start_nanoseconds) / 1000000 )) ms" "$exit_status"
            done
        }
        time_command "plain: nqp-m -e say(1)" nqp-m -e "say(1)"
        time_command "valgrind: nqp-m -e say(1)" $KBV_VALGRIND_COMMAND -q nqp-m -e "say(1)"
        time_command "plain: nqp-m small.nqp" nqp-m small.nqp
        time_command "valgrind: nqp-m small.nqp" $KBV_VALGRIND_COMMAND -q nqp-m small.nqp
        time_command "valgrind, MVM_SPESH_BLOCKING=1: nqp-m small.nqp" env MVM_SPESH_BLOCKING=1 $KBV_VALGRIND_COMMAND -q nqp-m small.nqp
        time_command "plain: moar --version" moar --version
        time_command "valgrind: moar --version" $KBV_VALGRIND_COMMAND -q moar --version
    ' > "$out_dir/$prefix_name.times.tsv" 2>&1
done
