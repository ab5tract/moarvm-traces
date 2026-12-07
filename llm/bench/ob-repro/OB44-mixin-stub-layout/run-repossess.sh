#!/bin/sh
# run-repossess.sh OUT_DIR PREFIX...: OB44 without a mixin (added 2026-12-07
# by the task that fixed OB44, from its survey: kb-ob44.md section 7). The
# class of same-file/MixOne.nqp is read from its file with its attribute
# type a stub, an object of it is made and bound, and then a second file is
# loaded whose compilation changed the class's STable (repossess/
# MixLater.nqp sets its type check cache in a BEGIN block), so that the
# STable is repossessed: serialization.c reads its REPR data again, and
# P6opaque works the offsets out again, from attribute types that are whole
# by then, while the STable keeps the size it had. Without the fix the
# offsets move under the object that exists (eight bytes an attribute
# before, one after), the attributes are read elsewhere and the collector
# takes integer bytes for the object attribute.
# Per prefix <MoarVM>/.superpowers/pb/PREFIX and specialiser setting, in a
# work directory that is removed afterwards: MixOne.nqp and MixLater.nqp
# are compiled by the prefix's library, then repossess/userepossess.nqp
# runs. Appends to OUT_DIR/repossess-summary.tsv (prefix, setting, exit
# status, the output's lines joined by " | ") and writes
# OUT_DIR/repossess.<PREFIX>.<setting>.txt. The runner and the limits are
# run.sh's. Exit 0 when every program ran; 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
[ $# -ge 2 ] || { echo "usage: run-repossess.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options=$(env | sed -n 's/^\(\(MVM_\|NQP_\|RAKU\|PERL6\|MIMALLOC_\)[A-Za-z0-9_]*\)=.*/-u \1/p')
summary_file=$out_dir/repossess-summary.tsv
[ -e "$summary_file" ] || printf 'prefix\tsetting\texit\toutput\n' > "$summary_file"
for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    [ -e "$library_dir/libmoar.so" ] || { echo "$library_dir/libmoar.so missing" >&2; exit 64; }
    for setting in spesh nospesh; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        report_file=$out_dir/repossess.$prefix_name.$setting.txt
        work_dir=$out_dir/work-repossess-$prefix_name-$setting
        rm -rf "$work_dir"; mkdir -p "$work_dir"
        command cp -f "$script_dir/same-file/MixOne.nqp" "$script_dir/repossess/MixLater.nqp" "$script_dir/repossess/userepossess.nqp" "$work_dir/"
        : > "$report_file"
        for module in MixOne MixLater; do
            # shellcheck disable=SC2086
            ( cd "$work_dir" && env $scrub_options LD_LIBRARY_PATH="$library_dir" "$nqp_bin" --target=mbc --output="$module.moarvm" "$module.nqp" ) >> "$report_file" 2>&1 \
                || echo "compile of $module.nqp failed" >> "$report_file"
        done
        # shellcheck disable=SC2086
        ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment \
            timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" userepossess.nqp ) > "$work_dir/case-output.txt" 2>&1
        exit_status=$?
        { echo "--- userepossess.nqp"; cat "$work_dir/case-output.txt"; echo "exit: $exit_status"; } >> "$report_file"
        printf '%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$exit_status" "$(tr '\n' '|' < "$work_dir/case-output.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
        rm -rf "$work_dir"
    done
done
