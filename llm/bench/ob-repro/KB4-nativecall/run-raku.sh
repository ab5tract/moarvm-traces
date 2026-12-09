#!/bin/sh
# run-raku.sh OUT_DIR PREFIX...: the Raku reproductions of Step 0 of Task 4,
# the ones reachable without nqp:: ops, on each prefix
# <MoarVM>/.superpowers/pb/PREFIX. The form is that of
# ob-repro/KB3-p6opaque/run-raku.sh, with a private copy of NativeCall so the
# `use NativeCall` precompilation lands in the work directory and not in the
# Rakudo checkout.
#
# Step 0 (the first proposal):
#   variadic-unsigned   OB34: a uint8 box of 255, passed as a variadic
#                       argument, read by the signed getter (%lu prints
#                       18446744073709551615)
#   nativesizeof        D12: nativesizeof of a 1/2/4-bit native type is 0, so
#                       Pointer arithmetic over it moves by 0 bytes
#   nativecast-subbyte  OB83: nativecast to a 1/2/4-bit native type that is an
#                       Int reads the source at 64 bits (the P6opaque arm)
#   carray-recompose    OB58: a second compose of CArray[int64] with int8
#                       elements, through Metamodel::Primitives.compose_type,
#                       changes an existing array's reading
#
# The revision after the review (2026-12-09). The review's ten probes, as
# they are in review/:
#   inline-small-array-new, inline-union-bind, has-array-construct,
#   inline-carray-bind   C1: what CStruct's bind_attribute does with an
#                       inlined array, union or C++ struct member
#   inline-bind-alias   C2: the bound value aliases the member's room
#   stub-native-member  I1: OB39 from Raku, a native type stubbed, used in a
#                       struct, then declared
#   stub-struct-sizeof  I2: nativesizeof / nativecast (KB4R_CASE=cast) of a
#                       struct type that is not composed
#   inline-array-negative, inline-array-overflow
#                       I3: an inlined array's dimension, negative or wrapping
#   carray-negative-index  m7 (OB91)
# and the revision's own:
#   inline-members      what an inlined member is today: KB4_OUTER (CStruct,
#                       CPPStruct, CUnion) x KB4_INNER (CStruct, CPPStruct,
#                       CUnion, CArray), twelve cases
#   has-array-grow, has-array-collect
#                       C1's interior pointer, by run: realloc() and free() of
#                       a pointer into the struct's block
#   embedded-after-call what t/04-nativecall/25-embedded.t's member answers
#                       after the struct was passed to a native function
#   inline-bind-wider   OB84 as registered (m8: the program was not kept)
#   inline-bind-refused a refused bind leaves the refused value as the member
#   inline-layout       an inlined array's room in the three REPRs
#   inline-struct-array an inlined array of structs is read as pointers
#   inline-array-zero   I3: dimension 0
#   stub-native-p6opaque  I1: the same order of declarations with a P6opaque
#                       class (refused since Task 1)
#   stub-struct-new, stub-struct-array-member
#                       I2, widened: an object of a struct type that is not
#                       composed; a compose that inlines an array of one
#   big-offset          a member's offset in the 16-bit operand of CStruct's
#                       spesh hook (KB4_PAD, with and without the JIT)
#   nativecast-subbyte-p6int  OB83, the P6int arm
#   variadic-throw      m6 (OB90): a native call that throws while its
#                       arguments are marshalled leaks its call VM
#   precomp-native      I4: a body read from a precompiled module is built
#                       again by Rakudo (with modlib/KB4Native.rakumod)
#   union-pointer-bind  CUnion's bind_attribute writes NULL for a CUnion or
#                       CPPStruct value bound to a pointer member
#
# A program with a file <name>.cases beside it runs once per line of that
# file, the line being the environment settings of the case (an empty line
# is the case with none); a program without one runs once.
#
# The runner is the Rakudo checkout's rakudo-m with LD_LIBRARY_PATH at the
# prefix's libmoar; with KB4_RAKUDO_BIN=<path> that rakudo is used instead
# (an AddressSanitizer prefix needs the rakudo-m of kba-zz). ASAN_OPTIONS is
# left as the caller set it. Both specialiser settings run (spesh, and
# nospesh with MVM_SPESH_DISABLE=1); with KB4_SETTINGS="spesh" only that one.
# With KB4_ONLY=<a word> only the programs whose name starts with that word
# run, and their output is appended to the report of an earlier run.
# Core dumps off, timeout 180 s, MemoryMax=4G; the caller's MVM_*, NQP_*,
# RAKU*, PERL6*, MIMALLOC_*, MALLOC_* and KB4_* variables are removed (not
# ASAN_OPTIONS). Writes OUT_DIR/<PREFIX>.<setting>.txt and appends to
# OUT_DIR/summary.tsv. Of a sanitizer report the shortened output keeps the
# frames in the native-call files (and in the two P6int files), and of a
# leak report the blocks that have such a frame. Exit 0 when every program
# ran; 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
rakudo_bin=${KB4_RAKUDO_BIN:-$rakudo_dir/rakudo-m}
settings=${KB4_SETTINGS:-spesh nospesh}
only_programs=$KB4_ONLY
[ -x "$rakudo_bin" ] || { echo "run-raku.sh: no runner $rakudo_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run-raku.sh OUT_DIR PREFIX..." >&2; exit 64; }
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
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run-raku.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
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
        command cp -f "$script_dir"/raku/*.raku "$script_dir"/raku/*.cases "$work_dir/"
        command cp -rf "$script_dir/raku/modlib" "$work_dir/"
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
