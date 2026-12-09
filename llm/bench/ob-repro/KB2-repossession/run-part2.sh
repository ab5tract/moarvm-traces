#!/bin/sh
# run-part2.sh OUT_DIR PREFIX...: the reproductions of the second part of
# Task 2 of "the other known bugs" (OB53, OB54, OB68; record:
# kb-repossession-part2.md) on each prefix <MoarVM>/.superpowers/pb/PREFIX.
# A script beside run.sh, whose rows it does not touch: these rows need
# what run.sh has no form for (a second thread, a count of collections, the
# reports of LeakSanitizer).
#
# Per prefix and specialiser setting (on, and off with MVM_SPESH_DISABLE=1),
# in a work directory that is removed afterwards, the units of part2/ are
# compiled by the prefix's library and each case runs in a process of its
# own:
#   cont    part2/use-cont.nqp: a value_desc_cont container type is
#           repossessed (OB54). The control loads the unit whole; the other
#           row loads a copy whose row is damaged behind the container spec
#           (throw/damage-row.py attributes), catches the exception and
#           reads through a container made before
#   pair    part2/use-pair.nqp: a code_pair container type is repossessed
#           (OB54: the container data the type had; shown by LeakSanitizer)
#   demand  part2/use-lazy.nqp: a throw inside a demand that is not the
#           reader's own (OB53): P6int's "Unsupported int size" for a type
#           of the unit's own whose REPR data part2/damage-own.py damaged.
#           The program catches it and shows the thread's state, reads
#           another class of the same context, lets a second thread read a
#           third (it waits five seconds for it; exit status 3 when that
#           thread did not finish), loads another unit. With its control.
#           Added after the review of the second part (finding m5, the
#           reviewer's probe review-part2/): the same program with the row
#           damaged at its start (damage-own.py row-start), so that the
#           reader itself refuses it inside the demand, with the context's
#           mutex held. The refusal removes the reader, and the program's
#           next lookup in that context is the "fresh" case below.
#           Since the owner's rulings E1 and E2 (2026-12-09; kb-ewave.md)
#           both throws remove the reader, and the later lookups of thing
#           (caught) and other (on the second thread, not caught: exit 1)
#           throw "No object at index ... the context has no reader"; until
#           E1 the refusal's row ended with a segmentation fault (139), and
#           until E2 the REPR's throw left the reader to read on (exit 0)
#   load    part2/use-load.nqp: a load that fails and a program that goes on
#           (OB53; the row the re-review of Task 2 asked for, m3; OB68 under
#           LeakSanitizer). The control; a REPR's own throw inside
#           MVM_serialization_deserialize (damage-row.py repr-data); the
#           reader's refusal of a damaged row (who) and of another layout
#           (the unit compiled against another width of the type). Each
#           with every object slot of the failed load's context asked for
#           afterwards (KB2_DEMAND=1), and the two refusals also without.
#           Since E1 and E2 every failed load removes the reader, the REPR's
#           throw too (E2), and the first empty slot asked for throws "No
#           object at index 0 ... the context has no reader" (not caught by
#           the program: exit 1); until E1 the refusals' rows ended with a
#           segmentation fault (139), and until E2 the REPR's throw left the
#           reader to read the slots (exit 0)
#   fresh   part2/use-fresh.nqp: a slot that nothing was stored in, of a
#           context that was made by the program and never read (what a
#           demand does when the context has no reader). Since E1 the
#           program catches "No object at index 1 ... the context has no
#           reader"; until then a segmentation fault (139)
# With KB2_ONLY=<a word> only the cases whose name starts with that word
# run. KB2_EXTRA_ENV holds assignments that are given to every run.
# With KB2_LEAK_ASAN_OPTIONS=<options> every case runs a second time, named
# "leak ...", with ASAN_OPTIONS set to that value: for an AddressSanitizer
# prefix and "detect_leaks=1:allocator_may_return_null=1:exitcode=66" the
# blocks that nothing refers to any more are reported when the process ends.
#
# Writes OUT_DIR/<PREFIX>.<setting>.txt (every command's output and exit
# status) and appends to OUT_DIR/summary.tsv: prefix, setting, case, exit
# status, and the output's lines joined by " | ". Of a backtrace only the
# message is kept; of a report of AddressSanitizer or LeakSanitizer one
# line a block (part2/short-report.py), without addresses and line numbers,
# so that two runs and two commits can be compared. The 1-minute load is
# written to OUT_DIR/load.log before each prefix.
#
# The runner, the environment that is removed, KB2_NQP_BIN and the limits
# are run.sh's. Exit 0 when every program ran (whatever it did); 64 on
# misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
nqp_bin=${KB2_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
[ -x "$nqp_bin" ] || { echo "run-part2.sh: no runner $nqp_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run-part2.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run-part2.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
extra_environment=$KB2_EXTRA_ENV
only_cases=$KB2_ONLY
leak_asan_options=$KB2_LEAK_ASAN_OPTIONS
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|KB2_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary.tsv
[ -e "$summary_file" ] || printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"

# compile_unit UNIT [ASSIGNMENT...]: UNIT.nqp to UNIT.moarvm in the work
# directory, with the assignments in the compilation's environment.
compile_unit() {
    unit_name=$1; shift
    # shellcheck disable=SC2086
    ( cd "$work_dir" && env $scrub_options LD_LIBRARY_PATH="$library_dir" "$@" "$nqp_bin" --target=mbc --output="$unit_name.moarvm" "$unit_name.nqp" ) > "$work_dir/compile-output.txt" 2>&1 \
        || { echo "compile of $unit_name.nqp failed:"; head -5 "$work_dir/compile-output.txt"; } >> "$report_file"
}
# run_once CASE PROGRAM [ASSIGNMENT...]: PROGRAM in a process of its own.
run_once() {
    case_name=$1; program_name=$2; shift 2
    # The braces keep the shell's own report of a killed child out of the
    # caller's terminal.
    # shellcheck disable=SC2086
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment $extra_environment "$@" \
        timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
    exit_status=$?
    python3 "$script_dir/part2/short-report.py" < "$work_dir/case-output.txt" > "$work_dir/case-output-short.txt"
    { echo "--- $case_name: $* $program_name"; cat "$work_dir/case-output-short.txt"; echo "exit: $exit_status"; } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$case_name" "$exit_status" \
        "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
}
# run_case CASE PROGRAM [ASSIGNMENT...]: the case, and with
# KB2_LEAK_ASAN_OPTIONS the case again under those options.
run_case() {
    case $1 in "$only_cases"*) ;; *) return ;; esac
    run_once "$@"
    [ -n "$leak_asan_options" ] || return
    leak_case_name="leak $1"; shift
    run_once "$leak_case_name" "$@" ASAN_OPTIONS="$leak_asan_options"
}

for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    echo "$(date '+%F %T') $prefix_name load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/load.log"
    for setting in spesh nospesh; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        report_file=$out_dir/$prefix_name.$setting.txt
        work_dir=$out_dir/work-$prefix_name-$setting
        rm -rf "$work_dir"; mkdir -p "$work_dir"
        command cp -f "$script_dir"/part2/KBP2*.nqp "$work_dir/"
        # A program that says "#include kbp2-state.nqp" gets that text.
        for program_file in "$script_dir"/part2/use-*.nqp "$script_dir"/part2/print-handle.nqp; do
            sed -e '/^#include kbp2-state.nqp$/{r '"$script_dir"'/part2/kbp2-state.nqp' -e 'd}' "$program_file" > "$work_dir/$(basename "$program_file")"
        done
        : > "$report_file"

        for unit in KBP2A KBP2ContB KBP2PairB KBP2LazyB KBP2GoodB KBP2LoadB; do compile_unit $unit; done

        # cont
        command cp -f "$work_dir/KBP2ContB.moarvm" "$work_dir/KBP2ContLoaded.moarvm"
        run_case "cont: control, the unit undamaged" use-cont.nqp
        python3 "$script_dir/throw/damage-row.py" "$work_dir/KBP2ContLoaded.moarvm" attributes >> "$report_file" 2>&1
        run_case "cont: the row damaged behind the container spec" use-cont.nqp

        # pair
        run_case "pair: a code_pair container type is repossessed" use-pair.nqp

        # demand
        command cp -f "$work_dir/KBP2LazyB.moarvm" "$work_dir/KBP2LazyLoaded.moarvm"
        run_case "demand: control, the unit undamaged" use-lazy.nqp
        python3 "$script_dir/part2/damage-own.py" "$work_dir/KBP2LazyLoaded.moarvm" P6int repr-data >> "$report_file" 2>&1
        run_case "demand: a REPR's throw inside a demand" use-lazy.nqp
        command cp -f "$work_dir/KBP2LazyB.moarvm" "$work_dir/KBP2LazyLoaded.moarvm"
        python3 "$script_dir/part2/damage-own.py" "$work_dir/KBP2LazyLoaded.moarvm" P6int row-start >> "$report_file" 2>&1
        run_case "demand: the reader's own refusal inside a demand" use-lazy.nqp

        # load: the handle of KBP2LoadB's context, for the rows that ask
        # for its slots after the load failed.
        # shellcheck disable=SC2086
        context_handle=$( cd "$work_dir" && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment "$nqp_bin" print-handle.nqp 2>/dev/null | head -1 )
        echo "the handle of KBP2LoadB's context: $context_handle" >> "$report_file"
        command cp -f "$work_dir/KBP2LoadB.moarvm" "$work_dir/KBP2LoadLoaded.moarvm"
        run_case "load: control, the unit undamaged, then its slots" use-load.nqp KB2_DEMAND=1 KB2_SC_HANDLE="$context_handle"
        python3 "$script_dir/throw/damage-row.py" "$work_dir/KBP2LoadLoaded.moarvm" repr-data >> "$report_file" 2>&1
        run_case "load: a REPR's throw inside the load, then the context's slots" use-load.nqp KB2_DEMAND=1 KB2_SC_HANDLE="$context_handle"
        command cp -f "$work_dir/KBP2LoadB.moarvm" "$work_dir/KBP2LoadLoaded.moarvm"
        python3 "$script_dir/throw/damage-row.py" "$work_dir/KBP2LoadLoaded.moarvm" who >> "$report_file" 2>&1
        run_case "load: the reader refuses a damaged row" use-load.nqp
        run_case "load: the reader refuses a damaged row, then the context's slots" use-load.nqp KB2_DEMAND=1 KB2_SC_HANDLE="$context_handle"
        # The unit compiled against another width of the integer type.
        compile_unit KBP2A KB2_INT_BITS=16
        compile_unit KBP2LoadB
        command cp -f "$work_dir/KBP2LoadB.moarvm" "$work_dir/KBP2LoadLoaded.moarvm"
        compile_unit KBP2A
        run_case "load: the reader refuses another layout" use-load.nqp
        run_case "load: the reader refuses another layout, then the context's slots" use-load.nqp KB2_DEMAND=1 KB2_SC_HANDLE="$context_handle"

        # fresh
        run_case "fresh: an empty slot of a context that was never read" use-fresh.nqp

        # The damage scripts name the files by their paths: without the
        # work directory the report does not depend on where it was made.
        sed -i "s|$work_dir/||g" "$report_file"
        rm -rf "$work_dir"
    done
done
