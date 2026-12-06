#!/bin/sh
# run-survey.sh LIBMOAR_DIR WORK_DIR [STAGE...]: the compose survey of the
# ported-bugs interlude (plan Task 1 Step 4): the nqp build, nqp's `make
# test`, the Rakudo build, Rakudo's `make test` and one spectest, each run
# against the instrumented libmoar of LIBMOAR_DIR (apply-instrumentation.py)
# with MVM_PB_COMPOSE_LOG naming a log of its own.
#
#   LIBMOAR_DIR  the lib directory of the scratch prefix
#                (<MoarVM>/.superpowers/pb/pbt-in/lib)
#   WORK_DIR     an absolute directory outside every git repository
#   STAGE        nqp-build nqp-test rakudo-build rakudo-test spectest
#                (default: all five, in that order)
#
# Nothing is installed and neither checkout is written to: nqp and Rakudo
# are built in plain copies (WORK_DIR/nqp: every top-level entry of the nqp
# checkout but MoarVM and .git; WORK_DIR/rakudo: every top-level entry of
# the Rakudo checkout but nqp and .git, with t/spec copied without its
# .git), configured as the checkouts are (the runner's prefix
# /tmp/claude-1000/tune-zig-prefix, read only: its moar and its installed
# nqp), and every process maps the instrumented libmoar through
# LD_LIBRARY_PATH. Each build is `make clean` then `make`.
#
# Per stage: WORK_DIR/log/<stage>.tsv (the compose log), <stage>.out (the
# stage's output) and a line in WORK_DIR/log/stages.log (start, end, exit
# status, the 1-minute load before, which libmoar the stage's runner maps).
# Before each stage the 1-minute load must be under 2.0. Builds run under
# MemoryMax=10G, the spectest under MemoryMax=24G with TEST_JOBS=24.
# Stops at the first stage that fails.
library_dir=$1; work_dir=$2
[ $# -ge 2 ] || { echo "usage: run-survey.sh LIBMOAR_DIR WORK_DIR [STAGE...]" >&2; exit 64; }
shift 2
stages=${*:-nqp-build nqp-test rakudo-build rakudo-test spectest}
[ -f "$library_dir/libmoar.so" ] || { echo "run-survey.sh: no $library_dir/libmoar.so" >&2; exit 64; }
case $work_dir in /*) ;; *) echo "WORK_DIR must be an absolute path" >&2; exit 64 ;; esac
runner_prefix=/tmp/claude-1000/tune-zig-prefix
nqp_checkout=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
rakudo_checkout=/home/longwalker/code/raku/x.core/zmoarz/rakudo
log_dir=$work_dir/log
mkdir -p "$log_dir"
scrub_options="-u RAKULIB -u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|RAKUDO_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU_[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
wait_for_load() { until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
note() { echo "$(date '+%F %T') $*" >> "$log_dir/stages.log"; }
# with_library COMMAND...: COMMAND with the instrumented libmoar and no
# compose log (configure, clean, probes).
with_library() {
    # shellcheck disable=SC2086
    env $scrub_options LD_LIBRARY_PATH="$library_dir" "$@"
}
# logged STAGE MEMORY COMMAND...: COMMAND with the instrumented libmoar and
# the stage's compose log, under the memory limit.
logged() {
    stage_name=$1; memory_limit=$2; shift 2
    # shellcheck disable=SC2086
    env $scrub_options LD_LIBRARY_PATH="$library_dir" MVM_PB_COMPOSE_LOG="$log_dir/$stage_name.tsv" \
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

for stage in $stages; do
    wait_for_load
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    rm -f "$log_dir/$stage.tsv"
    case $stage in
        nqp-build)
            copy_checkout "$nqp_checkout" "$work_dir/nqp" MoarVM .git
            cd "$work_dir/nqp" || exit 1
            { with_library perl Configure.pl --backends=moar --with-moar="$runner_prefix/bin/moar" --prefix="$runner_prefix" \
                && with_library make clean; } > "$log_dir/$stage.configure.out" 2>&1 || { note "$stage configure failed"; exit 1; }
            note "$stage start; load $load_before; nqp checkout $(git -C "$nqp_checkout" rev-parse --short HEAD)"
            logged "$stage" 10G make > "$log_dir/$stage.out" 2>&1; exit_status=$?
            mapped=$(with_library ./nqp-m -e 'for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }' 2>&1) ;;
        nqp-test)
            cd "$work_dir/nqp" || exit 1
            note "$stage start; load $load_before"
            logged "$stage" 10G make test > "$log_dir/$stage.out" 2>&1; exit_status=$?
            mapped=- ;;
        rakudo-build)
            copy_checkout "$rakudo_checkout" "$work_dir/rakudo" nqp .git
            rm -rf "$work_dir/rakudo/t/spec"; mkdir -p "$work_dir/rakudo/t/spec"
            copy_checkout "$rakudo_checkout/t/spec" "$work_dir/rakudo/t/spec" .git
            find "$work_dir/rakudo" -type d -name .precomp -prune -exec rm -rf {} +
            cd "$work_dir/rakudo" || exit 1
            { with_library perl Configure.pl --backends=moar --with-nqp="$runner_prefix/bin/nqp" --prefix="$runner_prefix" \
                && with_library make clean; } > "$log_dir/$stage.configure.out" 2>&1 || { note "$stage configure failed"; exit 1; }
            note "$stage start; load $load_before; rakudo checkout $(git -C "$rakudo_checkout" rev-parse --short HEAD), roast $(git -C "$rakudo_checkout/t/spec" rev-parse --short HEAD)"
            logged "$stage" 10G make > "$log_dir/$stage.out" 2>&1; exit_status=$?
            mapped=$(with_library ./rakudo-m -e 'say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]' 2>&1) ;;
        rakudo-test)
            cd "$work_dir/rakudo" || exit 1
            note "$stage start; load $load_before"
            logged "$stage" 10G make test > "$log_dir/$stage.out" 2>&1; exit_status=$?
            mapped=- ;;
        spectest)
            cd "$work_dir/rakudo" || exit 1
            note "$stage start; load $load_before"
            TEST_JOBS=24; export TEST_JOBS
            logged "$stage" 24G make -o spectest_update spectest > "$log_dir/$stage.out" 2>&1; exit_status=$?
            mapped=- ;;
        *) echo "run-survey.sh: unknown stage $stage" >&2; exit 64 ;;
    esac
    log_lines=0; [ -f "$log_dir/$stage.tsv" ] && log_lines=$(wc -l < "$log_dir/$stage.tsv")
    note "$stage end exit $exit_status; maps $mapped; log lines $log_lines"
    [ "$exit_status" = 0 ] || exit 1
done
note "done"
