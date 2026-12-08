#!/bin/sh
# run-suites.sh PREFIX_NAME WORK_DIR [STAGE...]: nqp and Rakudo built, tested
# and installed against an AddressSanitizer prefix of the port
# (<MoarVM>/.superpowers/pb/PREFIX_NAME, built with -Dasan=true; record:
# kb-asan.md).
#
#   PREFIX_NAME  the prefix nqp and Rakudo are configured for and installed
#                into (kba-zz)
#   WORK_DIR     an absolute directory outside every git repository
#   STAGE        nqp-build nqp-test nqp-install rakudo-build rakudo-test
#                rakudo-install (default: all six, in that order)
#
# Neither checkout is written to: nqp and Rakudo are built in plain copies
# (WORK_DIR/nqp, WORK_DIR/rakudo, as kb-repossession-raw/run-census.sh
# makes them), configured with --prefix and --with-moar / --with-nqp of the
# prefix, so their runners are compiled with the prefix's `cflags`
# (instrumented) and linked with its `ldflags` (the AddressSanitizer
# runtime first). A copy has no .git, so its VERSION file is given what
# `git describe --tags` prints in the checkout: nqp then reports the
# version the checkout's own build reports, which Rakudo's Configure.pl
# compares with the one it wants. Each build is `make clean` then
# `make`; the tests are `make test` with TEST_JOBS (default 4).
#
# With KBA_SWAP_LIBRARY=<another prefix name> in the environment the test
# stages map that prefix's libmoar through LD_LIBRARY_PATH instead (the
# trees stay the ones built for PREFIX_NAME), and their logs are named
# <stage>-<that name>. With KBA_RUN_LABEL=<word> the logs of every stage are
# named <stage>...-<word>, so that a second run with other options does not
# write over the first.
#
# Every stage runs with
#   ASAN_OPTIONS=$KBA_ASAN_OPTIONS:log_path=WORK_DIR/log/asan/<stage>/report
# (KBA_ASAN_OPTIONS defaults to
# detect_leaks=0:allocator_may_return_null=1:exitcode=66), so each report
# of the runtime is a file report.<pid> of its own whatever the test does
# with the standard error of the process. The caller's MVM_*, RAKUDO_*,
# NQP_*, RAKU_*, PERL6* variables, RAKULIB and LD_PRELOAD are removed.
#
# Per stage: WORK_DIR/log/<stage>.out, the sorted per-file verdict list
# <stage>.list for the test stages (ok, skipped or notok, as
# pb-maketest-driver.sh makes it), the reports under log/asan/<stage>/, and
# a line in WORK_DIR/log/stages.log with the exit status, the seconds, the
# number of reports and the libmoar a probe mapped. Before each stage the
# 1-minute load must be under 2.0. The builds and installs run under
# MemoryMax=$KBA_BUILD_MEMORY (default 10G), the tests under
# MemoryMax=$KBA_TEST_MEMORY (default 24G). A build or install that fails
# stops the script; a test stage that fails does not.
prefix_name=$1; work_dir=$2
[ $# -ge 2 ] || { echo "usage: run-suites.sh PREFIX_NAME WORK_DIR [STAGE...]" >&2; exit 64; }
shift 2
stages=${*:-nqp-build nqp-test nqp-install rakudo-build rakudo-test rakudo-install}
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=${KBA_MOARVM_DIR:-/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM}
prefix_root=$moarvm_dir/.superpowers/pb
prefix=$prefix_root/$prefix_name
[ -f "$prefix/lib/libmoar.so" ] || { echo "run-suites.sh: no $prefix/lib/libmoar.so" >&2; exit 64; }
case $work_dir in /*) ;; *) echo "WORK_DIR must be an absolute path" >&2; exit 64 ;; esac
nqp_checkout=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
rakudo_checkout=/home/longwalker/code/raku/x.core/zmoarz/rakudo
asan_options=${KBA_ASAN_OPTIONS:-detect_leaks=0:allocator_may_return_null=1:exitcode=66}
build_memory=${KBA_BUILD_MEMORY:-10G}
test_memory=${KBA_TEST_MEMORY:-24G}
test_jobs=${TEST_JOBS:-4}
swap_name=$KBA_SWAP_LIBRARY
run_label=$KBA_RUN_LABEL
library_dir=$prefix/lib
if [ -n "$swap_name" ]; then
    library_dir=$prefix_root/$swap_name/lib
    [ -f "$library_dir/libmoar.so" ] || { echo "run-suites.sh: no $library_dir/libmoar.so" >&2; exit 64; }
fi
log_dir=$work_dir/log
mkdir -p "$log_dir"
scrub_options="-u RAKULIB -u LD_PRELOAD -u KBA_SWAP_LIBRARY -u KBA_RUN_LABEL -u KBA_ASAN_OPTIONS -u TEST_JOBS"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|RAKUDO_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU_[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
note() { echo "$(date '+%F %T') $*" >> "$log_dir/stages.log"; }
# in_stage MEMORY COMMAND...: COMMAND with the stage's report directory,
# under the memory limit. The test stages add LD_LIBRARY_PATH themselves.
in_stage() {
    memory_limit=$1; shift
    # shellcheck disable=SC2086
    env $scrub_options ASAN_OPTIONS="$asan_options:log_path=$report_dir/report" \
        systemd-run --user --scope -q -p MemoryMax="$memory_limit" "$@"
}
copy_checkout() { # SOURCE DESTINATION EXCLUDED_NAME...
    source_dir=$1; destination_dir=$2; shift 2
    rm -rf "$destination_dir"; mkdir -p "$destination_dir"
    for entry in "$source_dir"/* "$source_dir"/.[!.]*; do
        [ -e "$entry" ] || continue
        entry_name=$(basename "$entry"); skip=
        for excluded_name in "$@"; do [ "$entry_name" = "$excluded_name" ] && skip=1; done
        [ -n "$skip" ] || command cp -a "$entry" "$destination_dir/"
    done
}
verdict_list() { # OUT_FILE LIST_FILE
    grep -E '^t/.* \.\.' "$1" | sed -E 's/ \.+ / /; s/ +[0-9]+\/[0-9]+ *$//' \
        | awk '{print $1, ($NF=="ok" ? "ok" : ($2=="skipped:" ? "skipped" : "notok"))}' | sort > "$2"
}
nqp_probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
raku_probe='say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]'

for stage in $stages; do
    wait_for_load
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    stage_label=$stage
    case $stage in *-test) [ -n "$swap_name" ] && stage_label=$stage-$swap_name ;; esac
    [ -n "$run_label" ] && stage_label=$stage_label-$run_label
    report_dir=$log_dir/asan/$stage_label
    rm -rf "$report_dir"; mkdir -p "$report_dir"
    stage_out=$log_dir/$stage_label.out
    start_seconds=$(date +%s)
    mapped=-
    case $stage in
        nqp-build)
            copy_checkout "$nqp_checkout" "$work_dir/nqp" MoarVM .git
            git -C "$nqp_checkout" describe --tags > "$work_dir/nqp/VERSION"
            cd "$work_dir/nqp" || exit 1
            { in_stage "$build_memory" perl Configure.pl --backends=moar --with-moar="$prefix/bin/moar" --prefix="$prefix" \
                && in_stage "$build_memory" make clean; } > "$log_dir/$stage.configure.out" 2>&1 || { note "$stage configure failed"; exit 1; }
            note "$stage start; load $load_before; nqp checkout $(git -C "$nqp_checkout" rev-parse --short HEAD); moar $("$prefix/bin/moar" --version)"
            in_stage "$build_memory" make > "$stage_out" 2>&1; exit_status=$?
            mapped=$(in_stage 4G ./nqp-m -e "$nqp_probe" 2>&1) ;;
        nqp-test)
            cd "$work_dir/nqp" || exit 1
            note "$stage_label start; load $load_before; jobs $test_jobs"
            mapped=$(in_stage 4G env LD_LIBRARY_PATH="$library_dir" ./nqp-m -e "$nqp_probe" 2>&1)
            in_stage "$test_memory" env LD_LIBRARY_PATH="$library_dir" TEST_JOBS="$test_jobs" make test > "$stage_out" 2>&1; exit_status=$?
            verdict_list "$stage_out" "$log_dir/$stage_label.list" ;;
        nqp-install)
            cd "$work_dir/nqp" || exit 1
            note "$stage start; load $load_before"
            in_stage "$build_memory" make install > "$stage_out" 2>&1; exit_status=$?
            mapped=$(in_stage 4G "$prefix/bin/nqp-m" -e "$nqp_probe" 2>&1) ;;
        rakudo-build)
            copy_checkout "$rakudo_checkout" "$work_dir/rakudo" nqp .git
            rm -rf "$work_dir/rakudo/t/spec"; mkdir -p "$work_dir/rakudo/t/spec"
            copy_checkout "$rakudo_checkout/t/spec" "$work_dir/rakudo/t/spec" .git
            find "$work_dir/rakudo" -type d -name .precomp -prune -exec rm -rf {} +
            git -C "$rakudo_checkout" describe --tags > "$work_dir/rakudo/VERSION"
            cd "$work_dir/rakudo" || exit 1
            { in_stage "$build_memory" perl Configure.pl --backends=moar --with-nqp="$prefix/bin/nqp" --prefix="$prefix" \
                && in_stage "$build_memory" make clean; } > "$log_dir/$stage.configure.out" 2>&1 || { note "$stage configure failed"; exit 1; }
            note "$stage start; load $load_before; rakudo checkout $(git -C "$rakudo_checkout" rev-parse --short HEAD), roast $(git -C "$rakudo_checkout/t/spec" rev-parse --short HEAD)"
            in_stage "$build_memory" make > "$stage_out" 2>&1; exit_status=$?
            mapped=$(in_stage 4G ./rakudo-m -e "$raku_probe" 2>&1) ;;
        rakudo-test)
            cd "$work_dir/rakudo" || exit 1
            note "$stage_label start; load $load_before; jobs $test_jobs"
            mapped=$(in_stage 4G env LD_LIBRARY_PATH="$library_dir" ./rakudo-m -e "$raku_probe" 2>&1)
            in_stage "$test_memory" env LD_LIBRARY_PATH="$library_dir" TEST_JOBS="$test_jobs" make test > "$stage_out" 2>&1; exit_status=$?
            verdict_list "$stage_out" "$log_dir/$stage_label.list" ;;
        rakudo-install)
            cd "$work_dir/rakudo" || exit 1
            note "$stage start; load $load_before"
            in_stage "$build_memory" make install > "$stage_out" 2>&1; exit_status=$?
            mapped=$(in_stage 4G "$prefix/bin/rakudo-m" -e "$raku_probe" 2>&1) ;;
        *) echo "run-suites.sh: unknown stage $stage" >&2; exit 64 ;;
    esac
    report_count=$(find "$report_dir" -type f | wc -l)
    note "$stage_label end exit $exit_status; $(( $(date +%s) - start_seconds )) s; reports $report_count; maps $(echo "$mapped" | tail -1); $(grep -E '^Files=' "$stage_out" | tail -1) $(grep -E '^Result' "$stage_out" | tail -1)"
    case $stage in *-test) ;; *) [ "$exit_status" = 0 ] || exit 1 ;; esac
done
note "done"
