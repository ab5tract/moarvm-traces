#!/bin/bash
# kbv-suite.sh PREFIX_NAME OUT_NAME [TEST_PATH...]: nqp's test files under
# valgrind in the container, one at a time, with the nqp-m installed in the
# prefix $KBV_ROOT/PREFIX_NAME by kbv-nqp.sh (record: kb-valgrind.md).
# With KBV_SUITE_PROJECT=rakudo: Rakudo's test files instead, with the
# rakudo-m installed in the prefix (KBV_RAKUDO of kbv-nqp.sh), in the Rakudo
# export, and prove's --ignore-exit, as Rakudo's t/harness5 runs them
# (ignore_exit => 1); a valgrind report is then seen in the logs only.
# There is no default list of Rakudo's files: TEST_PATH is required.
#
#   OUT_NAME   the outputs go to $KBV_ROOT/work/suite/OUT_NAME/
#   TEST_PATH  files or directories under the nqp export, as prove takes
#              them (default: those of nqp's `make test`:
#              t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization
#              t/nativecall t/concurrency)
#
# The working directory is the nqp (or Rakudo) export of the prefix
# ($KBV_ROOT/src/PREFIX_NAME/nqp, where kbv-nqp.sh built it): the tests name
# their files relative to it and some write there. The command is nqp's own,
# with valgrind in front of the runner and one job:
#   prove -r --exec '<valgrind command line of kbv-run.sh> --trace-children=yes
#       --trace-children-skip=/bin/*,/usr/bin/* --log-file=<out>/vg/vg.%p.log
#       <prefix>/bin/nqp-m' TEST_PATH...
# --trace-children: a test that starts another nqp-m or moar has that
# process under valgrind too; the shell and its tools are not.
# --log-file: valgrind's reports do not mix with the test's own standard
# error; every process has a log vg.<pid>.log, whose "Command:" line names
# the test file.
#
# Outputs: prove.out (prove's output), verdicts.list (file, then ok, skipped
# or notok, sorted, as kb-asan-raw/run-suites.sh makes it), vg/ (the logs),
# reports.txt (the logs whose ERROR SUMMARY is not 0, whole), suite.log
# (start, end, seconds, exit status). The 1-minute load must be under 2.0
# before the start. KBV_ENV and KBV_VALGRIND_EXTRA as for kbv-run.sh;
# KBV_TIMEOUT defaults to 14400 seconds here.
set -u
script_dir=$(cd "$(dirname "$0")" && pwd)
. "$script_dir/kbv-settings.sh"
[ $# -ge 2 ] || { echo "usage: kbv-suite.sh PREFIX_NAME OUT_NAME [TEST_PATH...]" >&2; exit 64; }
prefix_name=$1; out_name=$2; shift 2
prefix_dir=$kbv_root/$prefix_name
project_name=${KBV_SUITE_PROJECT:-nqp}
case $project_name in
    nqp) runner_name=nqp-m; prove_extra= ;;
    rakudo) runner_name=rakudo-m; prove_extra=--ignore-exit
        [ $# -gt 0 ] || { echo "kbv-suite.sh: name Rakudo's test files or directories" >&2; exit 64; } ;;
    *) echo "kbv-suite.sh: KBV_SUITE_PROJECT is nqp or rakudo" >&2; exit 64 ;;
esac
project_export=$kbv_root/src/$prefix_name/$project_name
[ -x "$prefix_dir/bin/$runner_name" ] && [ -d "$project_export/t" ] || { echo "kbv-suite.sh: no $project_name for $prefix_name (kbv-nqp.sh makes it)" >&2; exit 64; }
[ $# -gt 0 ] || set -- t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization t/nativecall t/concurrency
out_dir=$kbv_root/work/suite/$out_name
rm -rf "$out_dir/vg"; mkdir -p "$out_dir/vg" || exit 1

wait_for_load
start_seconds=$(date +%s)
echo "$(date '+%F %T') start: $prefix_name, $project_name; tests: $*; environment: ${KBV_ENV:-none}; valgrind extra: ${KBV_VALGRIND_EXTRA:-none}; load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/suite.log"
# shellcheck disable=SC2016
KBV_PLAIN=1 KBV_WORK_DIR=$project_export KBV_TIMEOUT=${KBV_TIMEOUT:-14400} "$script_dir/kbv-run.sh" "$prefix_name" \
    bash -c 'log_dir=$1; runner_name=$2; prove_extra=$3; shift 3; exec prove -r $prove_extra --exec "$KBV_VALGRIND_COMMAND --trace-children=yes --trace-children-skip=/bin/*,/usr/bin/* --log-file=$log_dir/vg.%p.log $KBV_PREFIX/bin/$runner_name" "$@"' \
    kbv-suite "$out_dir/vg" "$runner_name" "$prove_extra" "$@" > "$out_dir/prove.out" 2>&1
exit_status=$?
grep -E '^t/.* \.\.' "$out_dir/prove.out" | sed -E 's/ \.+ / /; s/ +[0-9]+\/[0-9]+ *$//' \
    | awk '{print $1, ($NF=="ok" ? "ok" : ($2=="skipped:" ? "skipped" : "notok"))}' | sort > "$out_dir/verdicts.list"
: > "$out_dir/reports.txt"
for valgrind_log in "$out_dir"/vg/vg.*.log; do
    [ -f "$valgrind_log" ] || continue
    grep -q 'ERROR SUMMARY: 0 errors' "$valgrind_log" && continue
    { echo "##### $(basename "$valgrind_log")"; cat "$valgrind_log"; } >> "$out_dir/reports.txt"
done
echo "$(date '+%F %T') end: exit $exit_status, $(( $(date +%s) - start_seconds )) s, $(find "$out_dir/vg" -name 'vg.*.log' | wc -l) logs, $(grep -c '^##### ' "$out_dir/reports.txt") with a report or without a summary" >> "$out_dir/suite.log"
exit "$exit_status"
