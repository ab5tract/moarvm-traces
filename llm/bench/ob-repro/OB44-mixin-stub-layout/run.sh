#!/bin/sh
# run.sh OUT_DIR PREFIX...: the programs of OB44 (cfix-open-bugs.md: a class
# read from a precompiled file with its attribute types still stubs is laid
# out with eight bytes per native attribute; a mixin type composed in the
# process has the real widths; the rebless copies the old body into the
# smaller new one) on each prefix <MoarVM>/.superpowers/pb/PREFIX.
#
# Per prefix and specialiser setting (on, and off with MVM_SPESH_DISABLE=1),
# each program in a process of its own, in a work directory that is removed
# afterwards:
#   same-file   MixOne.nqp (the native type and the class in one file) is
#               compiled to MixOne.moarvm; usemix.nqp loads it, makes an
#               object, mixes a role in and reads the attributes. inproc.nqp
#               is the same in one process, nothing read from a file.
#   own-file    the native type in MixTypes.nqp, the class in MixOne.nqp,
#               both compiled; the same usemix.nqp.
#   sizes       sizes.nqp in each of the two directories and as one process:
#               the sizes a heap snapshot records for the objects of MixBase
#               and of the mixin type (heap-snapshot-sizes.py).
#   values      values/MixTwo.nqp and usemixtwo.nqp: two 8-bit attributes
#               and no other, where the two layouts have one size, so that
#               nothing is copied and the attribute is only read elsewhere;
#               and the same in one process.
#   widths      same-file's two sources with the native type changed (sed)
#               to P6int of 1, 2, 4, 16, 32 and 64 bits and to P6num of 32
#               and 64 bits; usemix.nqp across the file, and inproc.nqp.
#               (1, 2 and 4 bits were added 2026-12-07, with the fix: such
#               an attribute has one byte, as one of 8 bits.)
#   no-attribute  same-file's sources with the role changed (sed) to one that
#               has a method and no attribute, so that the mixin type holds
#               the class's attributes and nothing more: usemix.nqp across
#               the file, inproc.nqp, and the sizes (added 2026-12-07).
# Writes OUT_DIR/<PREFIX>.<setting>.txt (every command's output and exit
# status) and OUT_DIR/summary.tsv: prefix, setting, case, exit status, and
# the output's lines joined by " | ". The 1-minute load is written to
# OUT_DIR/load.log before each prefix.
#
# The runner is nqp-m of /tmp/claude-1000/tune-zig-prefix (read only) with
# LD_LIBRARY_PATH at the prefix's libmoar, as PB-run.sh: core dumps off,
# timeout 120 s, systemd-run --user --scope -p MemoryMax=4G; the caller's
# MVM_*, NQP_*, RAKU*, PERL6* and MIMALLOC_* variables are removed.
# Exit 0 when every program ran (whatever it did); 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
[ $# -ge 2 ] || { echo "usage: run.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
probe_program='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
summary_file=$out_dir/summary.tsv
printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"

# run_case CASE_NAME DIRECTORY COMMAND...: runs COMMAND in DIRECTORY under
# the limits, with the current prefix's libmoar and the current setting.
run_case() {
    case_name=$1; case_dir=$2; shift 2
    case_output=$work_dir/case-output.txt
    # shellcheck disable=SC2086
    ( cd "$case_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment \
        timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$@" ) > "$case_output" 2>&1
    exit_status=$?
    {
        echo "--- $case_name: (in ${case_dir#"$work_dir"/}) ${*#"$nqp_bin" }"
        cat "$case_output"
        echo "exit: $exit_status"
    } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$case_name" "$exit_status" \
        "$(tr '\n' '|' < "$case_output" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
}
# compile DIRECTORY MODULE: MODULE.nqp to MODULE.moarvm, by the prefix's library.
compile() {
    # shellcheck disable=SC2086
    ( cd "$1" && env $scrub_options LD_LIBRARY_PATH="$library_dir" "$nqp_bin" --target=mbc --output="$2.moarvm" "$2.nqp" ) >> "$report_file" 2>&1 \
        || echo "compile of $2.nqp failed" >> "$report_file"
}
# one_process_form OUTPUT SOURCE...: the sources joined, without `use` lines.
one_process_form() { one_process_output=$1; shift; cat "$@" | grep -v '^use ' > "$one_process_output"; }

for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    echo "$(date '+%F %T') $prefix_name; load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$out_dir/load.log"
    for setting in spesh nospesh; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        report_file=$out_dir/$prefix_name.$setting.txt
        work_dir=$out_dir/work-$prefix_name-$setting
        rm -rf "$work_dir"; mkdir -p "$work_dir"
        # shellcheck disable=SC2086
        echo "probe: $(env $scrub_options LD_LIBRARY_PATH="$library_dir" "$nqp_bin" -e "$probe_program" 2>&1)" > "$report_file"
        command cp -R "$script_dir/same-file" "$script_dir/own-file" "$script_dir/values" "$work_dir/"

        compile "$work_dir/same-file" MixOne
        run_case same-file.usemix "$work_dir/same-file" "$nqp_bin" usemix.nqp
        run_case same-file.inproc "$work_dir/same-file" "$nqp_bin" inproc.nqp
        compile "$work_dir/own-file" MixTypes
        compile "$work_dir/own-file" MixOne
        run_case own-file.usemix "$work_dir/own-file" "$nqp_bin" usemix.nqp

        for layout in same-file own-file; do
            command cp "$script_dir/sizes.nqp" "$work_dir/$layout/"
            run_case "sizes.$layout" "$work_dir/$layout" sh -c \
                "\"$nqp_bin\" sizes.nqp snapshot && python3 \"$script_dir/heap-snapshot-sizes.py\" snapshot MixBase 'MixBase+{Extra}'"
        done
        mkdir "$work_dir/sizes-one-process"
        one_process_form "$work_dir/sizes-one-process/sizes.nqp" "$script_dir/same-file/MixOne.nqp" "$script_dir/sizes.nqp"
        run_case sizes.one-process "$work_dir/sizes-one-process" sh -c \
            "\"$nqp_bin\" sizes.nqp snapshot && python3 \"$script_dir/heap-snapshot-sizes.py\" snapshot MixBase 'MixBase+{Extra}'"

        compile "$work_dir/values" MixTwo
        run_case values.usemixtwo "$work_dir/values" "$nqp_bin" usemixtwo.nqp
        one_process_form "$work_dir/values/inproc.nqp" "$script_dir/values/MixTwo.nqp" "$script_dir/values/usemixtwo.nqp"
        run_case values.inproc "$work_dir/values" "$nqp_bin" inproc.nqp

        for width in P6int:1 P6int:2 P6int:4 P6int:16 P6int:32 P6int:64 P6num:32 P6num:64; do
            repr_name=${width%%:*}; bits=${width#*:}
            width_dir=$work_dir/widths-$repr_name-$bits
            mkdir "$width_dir"
            for source_name in MixOne.nqp usemix.nqp inproc.nqp; do
                if [ "$repr_name" = P6num ]; then
                    sed "s/repr('P6int') is nativesize(8)/repr('P6num') is nativesize($bits)/; s/attr_i(/attr_n(/g; s/', \([1-4]\))/', \1e0)/g" \
                        "$script_dir/same-file/$source_name" > "$width_dir/$source_name"
                else
                    sed "s/nativesize(8)/nativesize($bits)/" "$script_dir/same-file/$source_name" > "$width_dir/$source_name"
                fi
            done
            compile "$width_dir" MixOne
            run_case "widths.$repr_name.$bits.usemix" "$width_dir" "$nqp_bin" usemix.nqp
            run_case "widths.$repr_name.$bits.inproc" "$width_dir" "$nqp_bin" inproc.nqp
        done

        no_attribute_dir=$work_dir/no-attribute
        mkdir "$no_attribute_dir"
        command cp "$script_dir/same-file/MixOne.nqp" "$no_attribute_dir/"
        for source_name in usemix.nqp inproc.nqp sizes.nqp; do
            source_path=$script_dir/same-file/$source_name
            [ "$source_name" = sizes.nqp ] && source_path=$script_dir/sizes.nqp
            sed 's/role Extra { has \$!extra; }/role Extra { method marker() { 1 } }/' "$source_path" > "$no_attribute_dir/$source_name"
            grep -q 'role Extra { method marker() { 1 } }' "$no_attribute_dir/$source_name" \
                || echo "no-attribute: the role of $source_name was not changed" >> "$report_file"
        done
        compile "$no_attribute_dir" MixOne
        run_case no-attribute.usemix "$no_attribute_dir" "$nqp_bin" usemix.nqp
        run_case no-attribute.inproc "$no_attribute_dir" "$nqp_bin" inproc.nqp
        run_case sizes.no-attribute "$no_attribute_dir" sh -c \
            "\"$nqp_bin\" sizes.nqp snapshot && python3 \"$script_dir/heap-snapshot-sizes.py\" snapshot MixBase 'MixBase+{Extra}'"
        rm -rf "$work_dir"
    done
done
echo "$(date '+%F %T') done; load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$out_dir/load.log"
column -t -s "$(printf '\t')" "$summary_file"
