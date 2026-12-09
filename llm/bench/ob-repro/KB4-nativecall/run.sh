#!/bin/sh
# run.sh OUT_DIR PREFIX...: the reproductions of Step 0 of Task 4 of "the
# other known bugs" (the defects of the native-call REPRs and nativecall.c:
# OB41/D12, OB39, OB58, row 8 of the B3 table, OB48, OB57) on each prefix
# <MoarVM>/.superpowers/pb/PREFIX. The form is that of
# ob-repro/KB3-p6opaque/run.sh.
#
# Per prefix and specialiser setting (spesh, and nospesh with
# MVM_SPESH_DISABLE=1), in a work directory removed afterwards, each case in
# a process of its own:
#   subbyte    subbyte/subbyte-members.nqp: an integer member of 1, 2, 4 or
#              8 bits in CStruct and CUnion, and nqp::nativecallsizeof of a
#              P6int type of 1, 2, 4, 8, 16 bits and a P6num of 32 (OB41, D12)
#   layout     layout/late-compose.nqp: a member or element type composed to
#              8 bits after the struct or array laid storage out from it at
#              64 (OB39), for CStruct, CPPStruct, CUnion and CArray
#   recompose  recompose/recompose.nqp: a second compose, giving another
#              layout, the same layout, or one the REPR itself refuses, of
#              CArray, MultiDimArray, NativeRef, CStruct, CPPStruct and
#              CUnion while an object of the type exists (OB58)
#   dimensions dimensions/dimensions-objects.nqp: CStruct's and CPPStruct's
#              compose reading the REPR data of the object under an
#              attribute's "dimensions" key as P6opaque's (row 8)
#   rows       rows/: KBStructA.moarvm damaged by struct-row.py (count
#              -negative: an unchecked number of attributes; member-ref
#              -throw: a read that throws after the arrays were allocated),
#              then used (OB48); since the review of Task 4's fix also
#              second-member-ref-throw (m1) and one damage for each of
#              P4's texts that a one-number change of the file reaches
#              (struct-row.py lists them)
#   leaks      leaks/: setdimensions twice, clone of a MultiDimArray, and
#              three builds of one native-call body (OB57); only under
#              KB4_LEAK_ASAN_OPTIONS (an AddressSanitizer prefix with leak
#              detection on), where each runs with --full-cleanup
#   variadic   variadic/variadic-unsigned.raku is a Raku program; it is in
#              run-raku.sh beside this file, not here
# With KB4_ONLY=<a word> only the cases whose name starts with that word run.
#
# The rows cases need KBStructA.moarvm compiled by the prefix's own nqp (an
# AddressSanitizer file compiled by another nqp fails its dependency check):
# compile_unit uses the runner that runs the cases.
# With KB4_LEAK_ASAN_OPTIONS=<options> the leaks cases run with ASAN_OPTIONS
# set to that value and --full-cleanup, so the blocks a leak leaves are
# reported when the process ends.
#
# The runner is nqp-m of /tmp/claude-1000/tune-zig-prefix (read only) with
# LD_LIBRARY_PATH at the prefix's libmoar; with KB4_NQP_BIN=<path> that nqp
# is used instead (an AddressSanitizer prefix needs the nqp-m of kba-zz, as
# in KB3). Core dumps off, timeout 120 s, MemoryMax=4G; the caller's MVM_*,
# NQP_*, RAKU*, PERL6*, MIMALLOC_* and MALLOC_* and KB4_* variables are
# removed (ASAN_OPTIONS is not, so it reaches the compilations and cases).
# Writes OUT_DIR/<PREFIX>.<setting>.txt and appends to OUT_DIR/summary.tsv,
# in the form of KB3's run.sh (the P6opaque filter of the shortener is kept
# as the CStruct/CArray/MultiDimArray filter, and a line in a source file is
# shown as "in <function> <file>:<line>").
# Exit 0 when every program ran; 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
nqp_bin=${KB4_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
[ -x "$nqp_bin" ] || { echo "run.sh: no runner $nqp_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
leak_asan_options=$KB4_LEAK_ASAN_OPTIONS
only_cases=$KB4_ONLY
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|KB4_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary.tsv
[ -e "$summary_file" ] || printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"

compile_unit() {
    unit_name=$1; shift
    # shellcheck disable=SC2086
    ( cd "$work_dir" && env $scrub_options LD_LIBRARY_PATH="$library_dir" "$@" "$nqp_bin" --target=mbc --output="$unit_name.moarvm" "$unit_name.nqp" ) > "$work_dir/compile-output.txt" 2>&1 \
        || { echo "compile of $unit_name.nqp failed:"; head -5 "$work_dir/compile-output.txt"; } >> "$report_file"
}
shorten() {
    grep -v '^ *\(at\|from\) ' "$1" \
        | sed -e 's/^    #[0-9]* 0x[0-9a-f]* in \([A-Za-z_0-9]*\)[.0-9]* .*\/\(CStruct\.c:[0-9]*\|CPPStruct\.c:[0-9]*\|CUnion\.c:[0-9]*\|CArray\.c:[0-9]*\|MultiDimArray\.c:[0-9]*\|nativecall\.c:[0-9]*\).*/    in \1 \2/' \
        | grep -v '^    #[0-9]\|^Shadow b\|^  \(0x\|=>\)\|^  [A-Z][A-Za-z ]*: *[0-9a-f][0-9a-f]$\|^  Shadow gap\|^  Addressable\|^  Partially\|^  Heap left\|^  Freed heap\|^  Stack \|^  Global \|^  Container \|^  Array cookie\|^  Intra object\|^  ASan internal\|^  Left alloca\|^  Right alloca\|^  Poisoned by\|^==[0-9]*==ABORTING\|^=*$\|^allocated by thread\|^freed by thread\|^previously allocated\|^timeout: the monitored command dumped core' \
        | sed -e 's/^==[0-9]*==/==PID==/' -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e 's/ thread T[0-9]*$//' -e 's/ in [A-Za-z_][A-Za-z0-9_.]* \/[^ ]*\/src\// in src\//' -e 's/ \/[^ ]*\/src\// src\//'
}
record() {
    shorten "$3" > "$work_dir/case-output-short.txt"
    { echo "--- $1"; cat "$work_dir/case-output-short.txt"; echo "exit: $2"; } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$1" "$2" \
        "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
}
run_case() {
    case_name=$1; program_name=$2; shift 2
    case $case_name in "$only_cases"*) ;; *) return ;; esac
    # shellcheck disable=SC2086
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment "$@" \
        timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
    record "$case_name: $* $program_name" $? "$work_dir/case-output.txt"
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
        command cp -f "$script_dir"/subbyte/*.nqp "$script_dir"/layout/*.nqp "$script_dir"/recompose/*.nqp \
            "$script_dir"/dimensions/*.nqp "$script_dir"/rows/*.nqp "$script_dir"/leaks/*.nqp "$work_dir/"
        : > "$report_file"

        for repr in CStruct CUnion sizeof; do
            run_case "subbyte: $repr" subbyte-members.nqp KB4_SUBBYTE="$repr"
        done
        for repr in CStruct CPPStruct CUnion CArray; do
            run_case "layout: $repr" late-compose.nqp KB4_LATE="$repr"
        done
        for repr in CArray MultiDimArray NativeRef CStruct CPPStruct CUnion; do
            for second in other same fails; do
                run_case "recompose: $repr $second" recompose.nqp KB4_RECOMPOSE="$repr" KB4_SECOND="$second"
            done
        done
        for repr in CStruct CPPStruct; do
            for object in absent list_i list delegate opaque int-box num-box hash multidim; do
                run_case "dimensions: $repr $object" dimensions-objects.nqp KB4_DIMENSIONS_REPR="$repr" KB4_DIMENSIONS="$object"
            done
        done

        # rows: OB48. The file is compiled by the prefix's own runner; a
        # damaged copy is loaded through KBStructLoaded? no: the module is
        # damaged in place and `use`d, as KB2 does.
        case "rows" in "$only_cases"*)
            for damage in none count-negative member-ref-throw second-member-ref-throw \
                    struct-size-negative align-negative child-count-negative child-count-short \
                    kind-unknown inlined-string child-slot width offset-outside offset-before; do
                compile_unit KBStructA
                [ "$damage" = none ] || python3 "$script_dir/rows/struct-row.py" "$work_dir/KBStructA.moarvm" "$damage" > /dev/null 2>&1
                run_case "rows: damage $damage, then use the type" use-struct.nqp
            done ;;
        esac

        # leaks: OB57. Only under an AddressSanitizer prefix with leak
        # detection on; each runs with --full-cleanup so a surviving-object
        # explanation is ruled out.
        if [ -n "$leak_asan_options" ]; then
            for leak_program in setdimensions-twice clone-multidim build-twice; do
                case "leaks" in "$only_cases"*) ;; *) continue ;; esac
                # shellcheck disable=SC2086
                { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment ASAN_OPTIONS="$leak_asan_options" \
                    timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" --full-cleanup "$leak_program.nqp" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
                record "leaks: $leak_program" $? "$work_dir/case-output.txt"
            done
        fi

        rm -rf "$work_dir"
    done
done
