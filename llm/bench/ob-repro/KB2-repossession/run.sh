#!/bin/sh
# run.sh OUT_DIR PREFIX...: the reproductions of Step 0 of Task 2 of "the
# other known bugs" (the repossession of an STable: OB38, OB40, OB45, OB47,
# row 6 of the P6opaque table, and what was met on the way; record:
# kb-repossession-proposal.md) on each prefix <MoarVM>/.superpowers/pb/PREFIX.
#
# No serialized file is written by hand. Where a repossession has to store
# another shape than the type has, the unit that owns the type takes the
# shape from its environment when it is compiled (its text, and so its
# serialization context's handle, stays the same), it is compiled once with
# the shape the later unit is to see and again with the shape the reading
# process is to have: a unit built again in another configuration under a
# later unit that was not built again. Only throw/ changes a byte of a
# compiled file (damage-row.py), because OB38 is about data that cannot be
# read.
#
# Per prefix and specialiser setting (on, and off with MVM_SPESH_DISABLE=1),
# in a work directory that is removed afterwards, every unit is compiled by
# the prefix's library and each case runs in a process of its own:
#   width     width/: P6int and P6num types of one width in the process,
#             another in the repossession (OB40); the control has the same
#   kind      kind/: a VMArray type of one element kind in the process,
#             another in the repossession (OB45); the control has the same
#   layout    layout/: a P6opaque class with one number of attributes in
#             the process, another in the repossession; the control has the
#             same
#   throw     throw/: the row of the repossessed STable is damaged so that
#             its read throws after the free of the old REPR data (OB38);
#             the control loads the file undamaged
#   window    window/: an object of the repossessed class is read inside the
#             window, one thread (OB47), with its control; a class stubbed
#             inside the window of a narrow native type (review finding M4)
#   body      body/: an object repossessed twice, the second time as a
#             mixin whose replaced body the repossession has just freed
#             (row 6)
# With KB2_GC_HOOK=1 in the environment, for a scratch build that has the
# hook of kb-repossession-raw/census-instrumentation.py:
#   window-gc window/use-window-gc.nqp with MVM_KB2_WINDOW_GC=KBWinBase: a
#             collection started by a second thread runs inside the window
# KB2_EXTRA_ENV holds assignments that are given to every run (for a
# scratch build: MVM_KB2_WINDOW_NOTE=1; for a build with the C library's
# allocator: MALLOC_PERTURB_=221, which fills freed memory).
#
# Writes OUT_DIR/<PREFIX>.<setting>.txt (every command's output and exit
# status) and appends to OUT_DIR/summary.tsv: prefix, setting, case, exit
# status, and the output's lines joined by " | ". The 1-minute load is
# written to OUT_DIR/load.log before each prefix.
#
# The runner is nqp-m of /tmp/claude-1000/tune-zig-prefix (read only) with
# LD_LIBRARY_PATH at the prefix's libmoar: core dumps off, timeout 120 s,
# systemd-run --user --scope -p MemoryMax=4G; the caller's MVM_*, NQP_*,
# RAKU*, PERL6*, MIMALLOC_* and MALLOC_* variables are removed.
# With KB2_NQP_BIN=<path of an nqp-m> in the environment that runner is used
# instead. An AddressSanitizer prefix (-Dasan, kb-asan.md) needs it: its
# libmoar starts only under a runner that is linked with the runtime, such
# as the nqp-m installed in kba-zz. ASAN_OPTIONS is not removed, so the
# caller's value reaches the compilations and the cases alike.
# Exit 0 when every program ran (whatever it did); 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
nqp_bin=${KB2_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
[ -x "$nqp_bin" ] || { echo "run.sh: no runner $nqp_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
extra_environment=$KB2_EXTRA_ENV
gc_hook=$KB2_GC_HOOK
scrub_options="-u LD_PRELOAD -u KB2_EXTRA_ENV -u KB2_GC_HOOK -u KB2_NQP_BIN"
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
# run_case CASE PROGRAM [ASSIGNMENT...]: PROGRAM in a process of its own.
run_case() {
    case_name=$1; program_name=$2; shift 2
    # shellcheck disable=SC2086
    # The braces keep the shell's own report of a killed child out of the
    # caller's terminal.
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment $extra_environment "$@" \
        timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
    exit_status=$?
    # A backtrace's lines name files of the runner; only the message is kept.
    grep -v '^ *\(at\|from\) ' "$work_dir/case-output.txt" > "$work_dir/case-output-short.txt"
    { echo "--- $case_name: $* $program_name"; cat "$work_dir/case-output-short.txt"; echo "exit: $exit_status"; } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$case_name" "$exit_status" \
        "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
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
        command cp -f "$script_dir"/width/*.nqp "$script_dir"/kind/*.nqp "$script_dir"/layout/*.nqp "$script_dir"/throw/*.nqp \
            "$script_dir"/window/*.nqp "$script_dir"/body/*.nqp "$work_dir/"
        : > "$report_file"

        # width: "<int bits in the process> <num bits in the process> <int
        # bits in the repossession> <num bits in the repossession>"
        for widths in "8 32 8 32" "8 32 16 64" "8 32 32 64" "8 32 64 64" "64 64 8 32"; do
            # shellcheck disable=SC2086
            set -- $widths
            compile_unit KBWidthA KB2_INT_BITS="$3" KB2_NUM_BITS="$4"
            compile_unit KBWidthB
            compile_unit KBWidthA KB2_INT_BITS="$1" KB2_NUM_BITS="$2"
            run_case "width: process int $1 num $2, repossession int $3 num $4" use-width.nqp
        done
        # The files of the control stay for throw/.
        compile_unit KBWidthA KB2_INT_BITS=8 KB2_NUM_BITS=32
        compile_unit KBWidthB

        # kind: "<elements in the process> <elements in the repossession>"
        for kinds in "int8 int8" "int64 int8" "obj int8" "str int8" "int8 int64" "int8 obj" "num obj"; do
            # shellcheck disable=SC2086
            set -- $kinds
            compile_unit KBKindA KB2_ELEMENTS="$2"
            compile_unit KBKindB
            compile_unit KBKindA KB2_ELEMENTS="$1"
            run_case "kind: process $1, repossession $2" use-kind.nqp KB2_ELEMENTS="$1"
        done

        # layout: "<attributes in the process> <attributes in the repossession>"
        for slots in "2 2" "4 1" "1 4"; do
            # shellcheck disable=SC2086
            set -- $slots
            compile_unit KBLayoutA KB2_SLOTS="$2"
            compile_unit KBLayoutB
            compile_unit KBLayoutA KB2_SLOTS="$1"
            run_case "layout: process $1 attributes, repossession $2" use-layout.nqp KB2_SLOTS="$1"
        done

        # window and throw share KBWinA.
        for unit in KBWinA KBWinD KBWinB KBWinPlainB KBStubA KBStubB; do compile_unit $unit; done
        run_case "window: an object of the class is read in the window" use-window.nqp
        run_case "window: control, the object is read before" use-window.nqp KB2_READ_KEPT_FIRST=1
        run_case "window: a class stubbed in the window of a narrow type, then a mixin" use-stub.nqp
        run_case "window: a class stubbed in the window of a narrow type, no mixin" use-stub.nqp KB2_NO_MIXIN=1
        if [ -n "$gc_hook" ]; then
            run_case "window-gc: a collection from a second thread in the window" use-window-gc.nqp MVM_KB2_WINDOW_GC=KBWinBase
        fi

        command cp -f "$work_dir/KBWinPlainB.moarvm" "$work_dir/KBWinDamaged.moarvm"
        for after in attributes typecheck collect; do
            run_case "throw: control, the file undamaged, then $after" use-throw-class.nqp KB2_AFTER="$after"
        done
        for damage in who attributes; do
            command cp -f "$work_dir/KBWinPlainB.moarvm" "$work_dir/KBWinDamaged.moarvm"
            python3 "$script_dir/throw/damage-row.py" "$work_dir/KBWinDamaged.moarvm" "$damage" >> "$report_file" 2>&1
            for after in attributes typecheck collect; do
                run_case "throw: class, damage $damage, then $after" use-throw-class.nqp KB2_AFTER="$after"
            done
        done
        command cp -f "$work_dir/KBWidthB.moarvm" "$work_dir/KBWidthDamaged.moarvm"
        for after in width collect; do
            run_case "throw: control, the file undamaged, P6int, then $after" use-throw-int.nqp KB2_AFTER="$after"
        done
        for damage in who repr-data; do
            command cp -f "$work_dir/KBWidthB.moarvm" "$work_dir/KBWidthDamaged.moarvm"
            python3 "$script_dir/throw/damage-row.py" "$work_dir/KBWidthDamaged.moarvm" "$damage" >> "$report_file" 2>&1
            for after in width collect; do
                run_case "throw: P6int, damage $damage, then $after" use-throw-int.nqp KB2_AFTER="$after"
            done
        done

        for unit in KBBodyA KBBodyB1 KBBodyB2; do compile_unit $unit; done
        run_case "body: an object repossessed again as a mixin" use-body.nqp

        rm -rf "$work_dir"
    done
done
