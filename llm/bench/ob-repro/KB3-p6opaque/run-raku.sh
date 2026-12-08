#!/bin/sh
# run-raku.sh OUT_DIR PREFIX...: the reproductions of KB3 that are Raku
# programs without nqp:: ops (run.sh beside this file has the others), on
# each prefix <MoarVM>/.superpowers/pb/PREFIX, the specialiser on and off:
#   rebless    rebless/rebless-layouts.raku: Metamodel::Primitives.rebless
#              between hand-made types that lay one class out in two ways
#   delegates  delegates/two-delegates.raku: a class made through its
#              meta-object with two associative delegates (OB43)
#   big        big/make-big-class.py raku: classes of 4,200 (also with the
#              JIT off) and of 8,200 attributes (row 10, OB63)
# The runner is rakudo-m of the Rakudo checkout (KB3_RAKUDO_BIN names
# another) with LD_LIBRARY_PATH at the prefix's libmoar; an AddressSanitizer
# prefix cannot be run this way (its libmoar needs a runner linked with the
# runtime, and no such rakudo exists here). Core dumps off, timeout 120 s,
# MemoryMax=6G; the caller's MVM_*, NQP_*, RAKU*, PERL6* and KB3_* variables
# are removed. Writes OUT_DIR/<PREFIX>.<setting>.raku.txt and appends to
# OUT_DIR/summary-raku.tsv, in the form of run.sh.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
rakudo_bin=${KB3_RAKUDO_BIN:-$(cd "$moarvm_dir/../.." && pwd)/rakudo-m}
[ -x "$rakudo_bin" ] || { echo "run-raku.sh: no runner $rakudo_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run-raku.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run-raku.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|KB3_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary-raku.tsv
[ -e "$summary_file" ] || printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"
# run_case CASE PROGRAM [ASSIGNMENT...]: PROGRAM in a process of its own.
run_case() {
    case_name=$1; program_name=$2; shift 2
    # shellcheck disable=SC2086
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment "$@" \
        timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=6G "$rakudo_bin" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
    exit_status=$?
    grep -v '^ *\(at\|from\|in\) \|^timeout: the monitored command dumped core\|^$' "$work_dir/case-output.txt" > "$work_dir/case-output-short.txt"
    { echo "--- $case_name: $* $program_name"; cat "$work_dir/case-output-short.txt"; echo "exit: $exit_status"; } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$case_name: $* $program_name" "$exit_status" \
        "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
}
for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    for setting in spesh nospesh; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        report_file=$out_dir/$prefix_name.$setting.raku.txt
        work_dir=$out_dir/work-raku-$prefix_name-$setting
        rm -rf "$work_dir"; mkdir -p "$work_dir"
        command cp -f "$script_dir"/rebless/*.raku "$script_dir"/delegates/*.raku "$work_dir/"
        : > "$report_file"
        for layouts in control object-as-int int-as-object; do
            run_case "rebless" rebless-layouts.raku KB3_REBLESS="$layouts"
        done
        run_case "delegates" two-delegates.raku
        for sizes in "4200 4150" "8200 8191"; do
            # shellcheck disable=SC2086
            set -- $sizes
            python3 "$script_dir/big/make-big-class.py" raku "$1" "$2" > "$work_dir/big-$1.raku"
            run_case "big: $1 object attributes, slot $2 probed" "big-$1.raku"
            [ "$1" = 4200 ] && [ "$setting" = spesh ] && run_case "big: $1 object attributes, slot $2 probed, the JIT off" "big-$1.raku" MVM_JIT_DISABLE=1
        done
        rm -rf "$work_dir"
    done
done
