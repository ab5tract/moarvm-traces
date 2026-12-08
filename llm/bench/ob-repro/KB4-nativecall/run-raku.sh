#!/bin/sh
# run-raku.sh OUT_DIR PREFIX...: the Raku reproductions of Step 0 of Task 4,
# the ones reachable without nqp:: ops, on each prefix
# <MoarVM>/.superpowers/pb/PREFIX. The form is that of
# ob-repro/KB3-p6opaque/run-raku.sh, with a private copy of NativeCall so the
# `use NativeCall` precompilation lands in the work directory and not in the
# Rakudo checkout.
#   variadic-unsigned   OB34: a uint8 box of 255, passed as a variadic
#                       argument, read by the signed getter (%lu prints
#                       18446744073709551615)
#   nativesizeof        D12: nativesizeof of a 1/2/4-bit native type is 0, so
#                       Pointer arithmetic over it moves by 0 bytes
#   nativecast-subbyte  new: nativecast to a 1/2/4-bit native type reads the
#                       source at 64 bits (a heap read out of bounds on an
#                       AddressSanitizer build)
#   carray-recompose    OB58: a second compose of CArray[int64] with int8
#                       elements, through Metamodel::Primitives.compose_type,
#                       changes an existing array's reading
#
# The runner is the Rakudo checkout's rakudo-m with LD_LIBRARY_PATH at the
# prefix's libmoar; with KB4_RAKUDO_BIN=<path> that rakudo is used instead
# (an AddressSanitizer prefix needs the rakudo-m of kba-zz). ASAN_OPTIONS is
# left as the caller set it. Core dumps off, timeout 180 s, MemoryMax=4G; the
# caller's MVM_*, NQP_*, RAKU*, PERL6*, MIMALLOC_*, MALLOC_* and KB4_*
# variables are removed (not ASAN_OPTIONS). Writes OUT_DIR/<PREFIX>.<setting>.txt
# and appends to OUT_DIR/summary.tsv. Exit 0 when every program ran; 64 on
# misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
rakudo_bin=${KB4_RAKUDO_BIN:-$rakudo_dir/rakudo-m}
[ -x "$rakudo_bin" ] || { echo "run-raku.sh: no runner $rakudo_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run-raku.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|KB4_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary.tsv
[ -e "$summary_file" ] || printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"
shorten() {
    sed -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e 's/^==[0-9]*==/==PID==/' -e 's/ thread T[0-9]*$//' \
        -e 's/^    #[0-9]* ADDRESS in \([A-Za-z_0-9]*\)[.0-9]* .*\/\(nativecall\.c:[0-9]*\|CArray\.c:[0-9]*\|P6int.c:[0-9]*\).*/    in \1 \2/' "$1" \
        | grep -v '^    #[0-9]\|^Shadow b\|^  \(0x\|=>\)\|^  [A-Z][A-Za-z ]*: *[0-9a-f][0-9a-f]$\|^  Shadow gap\|^  Addressable\|^  Partially\|^  Heap left\|^  Freed heap\|^  Stack \|^  Global \|^  Container \|^  Array cookie\|^  Intra object\|^  ASan internal\|^  Left alloca\|^  Right alloca\|^  Poisoned by\|^=*$\|^allocated by thread\|^freed by thread\|^previously allocated'
}

for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run-raku.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
    library_dir=$prefix_root/$prefix_name/lib
    for setting in spesh nospesh; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        report_file=$out_dir/$prefix_name.$setting.txt
        work_dir=$out_dir/work-$prefix_name-$setting
        rm -rf "$work_dir"; mkdir -p "$work_dir/lib"
        # a private NativeCall, so the precompilation stays in the work dir
        command cp -f "$rakudo_dir/lib/NativeCall.rakumod" "$work_dir/lib/"
        command cp -rf "$rakudo_dir/lib/NativeCall" "$work_dir/lib/"
        command cp -f "$script_dir"/raku/*.raku "$work_dir/"
        : > "$report_file"
        for program_path in "$work_dir"/*.raku; do
            program_name=$(basename "$program_path")
            # shellcheck disable=SC2086
            { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment \
                timeout -k 5 180 systemd-run --user --scope -q -p MemoryMax=4G "$rakudo_bin" -I"$work_dir/lib" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
            case_exit=$?
            shorten "$work_dir/case-output.txt" > "$work_dir/case-output-short.txt"
            { echo "--- $program_name"; cat "$work_dir/case-output-short.txt"; echo "exit: $case_exit"; } >> "$report_file"
            printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$program_name" "$case_exit" \
                "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
        done
        rm -rf "$work_dir"
    done
done
