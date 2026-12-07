#!/bin/sh
# run-rakudo.sh OUT_DIR PREFIX...: whether Rakudo reaches OB44, on each
# prefix <MoarVM>/.superpowers/pb/PREFIX, through ./rakudo-m of the Rakudo
# checkout with LD_LIBRARY_PATH at the prefix's libmoar (as
# pb-maketest-driver.sh runs the suite). Per prefix and specialiser setting,
# each in a process of its own, in a copy of rakudo/ that is removed
# afterwards (so the module's precompiled file is written by the prefix's
# library, under the copy's lib/.precomp):
#   use-narrow     rakudo/use-narrow.raku, twice (the first run precompiles
#                  lib/OB44Narrow.rakumod and loads the result, the second
#                  finds it): a role mixed into an object of a class that
#                  was declared in one file with its 8-bit native type.
#   inproc-narrow  the same declarations in the program itself.
#   use-narrow.no-attribute  use-narrow.raku with the role changed (sed) to
#                  one that has a method and no attribute (added 2026-12-07).
#   hyper          a role mixed into an object of the setting's Hyper (three
#                  int8 attributes; CORE declares int8 in the same unit).
#   sizes          the sizes a heap snapshot records for objects of Hyper,
#                  of the module's Holder and of their mixin types.
# Writes OUT_DIR/rakudo.<PREFIX>.<setting>.txt and appends to
# OUT_DIR/rakudo-summary.tsv (prefix, setting, case, exit status, output
# lines joined by " | "). Core dumps off, timeout 300 s, MemoryMax=4G; the
# caller's MVM_*, NQP_*, RAKU*, PERL6* and MIMALLOC_* variables are removed.
# Exit 0 when every program ran; 64 on misuse; 4 when rakudo-m does not map
# the prefix's libmoar.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
rakudo_bin=$(cd "$moarvm_dir/../.." && pwd)/rakudo-m
[ $# -ge 2 ] || { echo "usage: run-rakudo.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
raku_probe='say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]'
summary_file=$out_dir/rakudo-summary.tsv
[ -f "$summary_file" ] || printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"

run_case() {
    case_name=$1; shift
    case_output=$work_dir/case-output.txt
    # shellcheck disable=SC2086
    ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment \
        timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=4G "$@" ) > "$case_output" 2>&1
    exit_status=$?
    { echo "--- $case_name"; cat "$case_output"; echo "exit: $exit_status"; } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$case_name" "$exit_status" \
        "$(tr '\n' '|' < "$case_output" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
}

for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    [ -f "$library_dir/libmoar.so" ] || { echo "run-rakudo.sh: no $library_dir/libmoar.so" >&2; exit 64; }
    echo "$(date '+%F %T') rakudo $prefix_name; load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$out_dir/load.log"
    for setting in spesh nospesh; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        report_file=$out_dir/rakudo.$prefix_name.$setting.txt
        work_dir=$out_dir/rakudo-work-$prefix_name-$setting
        rm -rf "$work_dir"; mkdir -p "$work_dir"
        command cp -R "$script_dir/rakudo/." "$work_dir/"
        # shellcheck disable=SC2086
        mapped_library=$(env $scrub_options LD_LIBRARY_PATH="$library_dir" "$rakudo_bin" -e "$raku_probe" 2>&1)
        echo "probe: $mapped_library" > "$report_file"
        [ "$mapped_library" = "$library_dir/libmoar.so" ] || { echo "run-rakudo.sh: rakudo-m maps $mapped_library" >&2; exit 4; }
        run_case use-narrow.first "$rakudo_bin" use-narrow.raku
        run_case use-narrow.second "$rakudo_bin" use-narrow.raku
        run_case inproc-narrow "$rakudo_bin" inproc-narrow.raku
        sed 's/role Extra { has \$.extra }/role Extra { method marker() { 1 } }/' "$work_dir/use-narrow.raku" > "$work_dir/use-narrow-no-attribute.raku"
        grep -q 'role Extra { method marker() { 1 } }' "$work_dir/use-narrow-no-attribute.raku" \
            || echo "use-narrow.no-attribute: the role was not changed" >> "$report_file"
        run_case use-narrow.no-attribute "$rakudo_bin" use-narrow-no-attribute.raku
        run_case hyper "$rakudo_bin" hyper.raku
        run_case sizes sh -c "\"$rakudo_bin\" sizes.raku snapshot && python3 \"$script_dir/heap-snapshot-sizes.py\" snapshot Hyper 'Hyper+{Extra} mixin' Holder 'Holder+{Extra} mixin'"
        rm -rf "$work_dir"
    done
done
echo "$(date '+%F %T') rakudo done; load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$out_dir/load.log"
column -t -s "$(printf '\t')" "$summary_file"
