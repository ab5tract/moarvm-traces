#!/bin/sh
# run-fix.sh OUT_DIR PREFIX...: run-raku.sh of Step 0 of Task 4 (beside the
# parent directory) for the fix: the same runner, filter and report, over
# three sets of programs copied into one work directory: ../raku/*.raku
# (Step 0's reproductions), ../review/rr-*.raku (the reviewers' probes) and
# fix/*.raku (the fix's tests; each prints "ok N - ..." or "not ok N - ...").
# A <name>.cases file in fix/ gives a program of any set its cases. With
# KB4_ONLY=<a word> only the programs whose name starts with that word run.
# Everything else is as run-raku.sh says (KB4_RAKUDO_BIN, KB4_SETTINGS,
# ASAN_OPTIONS left as the caller set it).
script_dir=$(cd "$(dirname "$0")" && pwd)
kb4_dir=$(cd "$script_dir/.." && pwd)
moarvm_dir=$(cd "$script_dir/../../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
rakudo_bin=${KB4_RAKUDO_BIN:-$rakudo_dir/rakudo-m}
settings=${KB4_SETTINGS:-spesh nospesh}
only_programs=$KB4_ONLY
[ -x "$rakudo_bin" ] || { echo "run-fix.sh: no runner $rakudo_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run-fix.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|KB4[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary.tsv
[ -e "$summary_file" ] || printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"
shorten() {
    sed -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e 's/^==[0-9]*==/==PID==/' -e 's/ thread T[0-9]*$//' \
        -e 's/^    #[0-9]* ADDRESS in \([A-Za-z_0-9.]*[A-Za-z_]\)[.0-9]* .*\/\(\(nativecall\|nativecall_dyncall\|CArray\|CStruct\|CPPStruct\|CUnion\|MultiDimArray\|NativeCall\|P6int\)\.c:[0-9]*\|int\.zig:[0-9]*\).*/    in \1 \2/' "$1" \
        | grep -v '^    #[0-9]\|^Shadow b\|^  \(0x\|=>\)\|^  [A-Z][A-Za-z ]*: *[0-9a-f][0-9a-f]$\|^  Shadow gap\|^  Addressable\|^  Partially\|^  Heap left\|^  Freed heap\|^  Stack \|^  Global \|^  Container \|^  Array cookie\|^  Intra object\|^  ASan internal\|^  Left alloca\|^  Right alloca\|^  Poisoned by\|^=*$\|^allocated by thread\|^freed by thread\|^previously allocated\|^ *r[a-z0-9][a-z0-9]* = \|^==PID==Register values\|^AddressSanitizer can not provide\|^==PID==HINT\|^  *ADDRESS: \|^=>ADDRESS: ' \
        | awk '/^(Direct|Indirect) leak of/ { held_leak_line = $0; next }
               /^    in / { if (held_leak_line != "") { print held_leak_line; held_leak_line = "" } print; next }
               { held_leak_line = ""; print }'
}

for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run-fix.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
    library_dir=$prefix_root/$prefix_name/lib
    for setting in $settings; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        report_file=$out_dir/$prefix_name.$setting.txt
        work_dir=$out_dir/work-$prefix_name-$setting
        rm -rf "$work_dir"; mkdir -p "$work_dir/lib"
        # a private NativeCall, so the precompilation stays in the work dir
        command cp -f "$rakudo_dir/lib/NativeCall.rakumod" "$work_dir/lib/"
        command cp -rf "$rakudo_dir/lib/NativeCall" "$work_dir/lib/"
        command cp -f "$kb4_dir"/raku/*.raku "$kb4_dir"/raku/*.cases "$kb4_dir"/review/rr-*.raku "$work_dir/"
        command cp -f "$script_dir"/*.raku "$work_dir/"
        for cases_path in "$script_dir"/*.cases; do [ -f "$cases_path" ] && command cp -f "$cases_path" "$work_dir/"; done
        command cp -rf "$kb4_dir/raku/modlib" "$work_dir/"
        [ -n "$only_programs" ] || : > "$report_file"
        for program_path in "$work_dir"/"$only_programs"*.raku; do
            program_name=$(basename "$program_path")
            cases_file=$work_dir/$(basename "$program_path" .raku).cases
            [ -f "$cases_file" ] || { cases_file=$work_dir/one-case; echo > "$cases_file"; }
            while IFS= read -r case_environment <&3; do
                case_name=$program_name
                [ -n "$case_environment" ] && case_name="$program_name $case_environment"
                # shellcheck disable=SC2086
                { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment $case_environment \
                    timeout -k 5 180 systemd-run --user --scope -q -p MemoryMax=4G "$rakudo_bin" -I"$work_dir/lib" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
                case_exit=$?
                shorten "$work_dir/case-output.txt" > "$work_dir/case-output-short.txt"
                { echo "--- $case_name"; cat "$work_dir/case-output-short.txt"; echo "exit: $case_exit"; } >> "$report_file"
                printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$case_name" "$case_exit" \
                    "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
            done 3< "$cases_file"
        done
        rm -rf "$work_dir"
    done
done
