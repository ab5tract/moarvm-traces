#!/bin/sh
# run.sh OUT_DIR PREFIX...: the reproductions of Step 0 of Task 3 of "the
# other known bugs" (the defects of P6opaque.c: OB43, OB22, rows 2 to 5, 7
# and 9 to 12 of the P6opaque table, the check ruled in for change_type,
# and what was met on the way; record: kb-p6opaque-proposal.md) on each
# prefix <MoarVM>/.superpowers/pb/PREFIX. The form is that of
# ob-repro/KB2-repossession/run.sh.
#
# Per prefix and specialiser setting (on, and off with MVM_SPESH_DISABLE=1),
# in a work directory that is removed afterwards, every unit is compiled by
# the prefix's library and each case runs in a process of its own:
#   delegates  delegates/two-delegates.nqp: classes with two delegates of
#              one kind; the message of the refusal (OB43, row 1)
#   slice      slice/oslice-delegate.nqp: nqp::slice of an object with a
#              positional delegate (OB22, row 13)
#   rebless    rebless/rebless-layouts.nqp: nqp::rebless between hand-made
#              types that lay one class out in two ways (the check ruled in
#              for change_type)
#   container  container/container-offsets.nqp: a container spec that names
#              an attribute the class does not have, a type that is not
#              composed, a type of another REPR (row 3, OB62)
#   inited     inited/attribute-initialized.nqp: nqp::attrinited of
#              flattened attributes (row 7)
#   compose    compose/compose-throws.nqp: composes that throw, by compose
#              itself and by what it calls (row 5)
#   big        big/make-big-class.py: classes of 100, 4,200, 8,187, 8,188
#              and 8,200 object attributes (row 10; OB63 for 4,200, also run
#              with the JIT off); big/many-slots.nqp: 32,767 and 32,768
#              attributes of 8 bits and a str attribute (row 10)
#   unbox      unbox/: the unbox list as written and as written again after
#              a round trip (p6opaque-row.py show); a slot equal to the
#              number of attributes, and one more (row 2)
#   throw      unbox/: a damaged row of a new STable and of a repossessed
#              one, whose read throws inside deserialize_repr_data (row 4,
#              OB55)
#   slots      unbox/: a box slot, a name's slot and a delegate slot past
#              the attributes, which nothing checks (OB64)
#   barrier    barrier/rebless-old-object.nqp: an old object with pointers
#              to young ones gets a replaced body (row 12)
# Added with the fix (kb-p6opaque.md), after the cases above:
#   mixin      rebless/rebless-mixin-type.nqp: nqp::rebless to a mixin type
#              that adds a P6bigint attribute (OB69) and to one that is not
#              composed (OB70)
#   flattened  delegates/flattened-delegate.nqp: a delegate attribute of a
#              flattened type that is no box (OB71)
#   classes    big/many-classes.nqp: types of 65,535 and 65,536 classes
#              (the third limit, review finding m2)
# Added after the review of the fix (kb-reviews.md, "Task 3, the fix",
# findings m1 and m7; the program is the reviewer's):
#   review     review-fix/rebless-replaced-body.nqp: nqp::rebless of an
#              object whose body an earlier rebless replaced, to a type that
#              adds a P6bigint attribute (twice-bigint); the same where the
#              earlier one added a P6bigint that was bound since
#              (bigint-twice); where the earlier one kept the size
#              (same-size-bigint); nqp::composetype with an attribute name
#              that is a box of a null string (null-name) or a type object
#              of the VM's string type (type-object-name)
# With KB3_ONLY=<a word> only the cases whose name starts with that word
# run (the units are compiled all the same).
# With KB3_LEAK_ASAN_OPTIONS=<options> the cases of compose and throw run a
# second time, named "leak ...", with ASAN_OPTIONS set to that value: for an
# AddressSanitizer prefix and "detect_leaks=1:exitcode=66" the blocks that
# a throw left behind are reported when the process ends.
# KB3_EXTRA_ENV holds assignments that are given to every run.
#
# Writes OUT_DIR/<PREFIX>.<setting>.txt (every command's output and exit
# status) and appends to OUT_DIR/summary.tsv: prefix, setting, case, exit
# status, and the output's lines joined by " | ". The 1-minute load is
# written to OUT_DIR/load.log before each prefix. Of a backtrace only the
# message is kept, and of a report of AddressSanitizer or LeakSanitizer the
# lines that say what and where (of the frames those in P6opaque.c, as
# "in <function> P6opaque.c:<line>"), with process numbers and addresses
# replaced, so that two runs of one case can be compared.
#
# The runner is nqp-m of /tmp/claude-1000/tune-zig-prefix (read only) with
# LD_LIBRARY_PATH at the prefix's libmoar: core dumps off, timeout 120 s (exit 124: the case with 8,188 attributes does not end),
# systemd-run --user --scope -p MemoryMax=4G; the caller's MVM_*, NQP_*,
# RAKU*, PERL6*, MIMALLOC_*, MALLOC_* and KB3_* variables are removed.
# With KB3_NQP_BIN=<path of an nqp-m> in the environment that runner is used
# instead. An AddressSanitizer prefix (-Dasan, kb-asan.md) needs it: its
# libmoar starts only under a runner that is linked with the runtime, such
# as the nqp-m installed in kba-zz. ASAN_OPTIONS is not removed, so the
# caller's value reaches the compilations and the cases alike.
# Exit 0 when every program ran (whatever it did); 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
nqp_bin=${KB3_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
[ -x "$nqp_bin" ] || { echo "run.sh: no runner $nqp_bin" >&2; exit 64; }
[ $# -ge 2 ] || { echo "usage: run.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
extra_environment=$KB3_EXTRA_ENV
leak_asan_options=$KB3_LEAK_ASAN_OPTIONS
only_cases=$KB3_ONLY
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|KB3_[A-Za-z0-9_]*\)=.*/\1/p'); do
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
# shorten FILE: the lines of a case's output that are kept.
shorten() {
    grep -v '^ *\(at\|from\) ' "$1" \
        | sed -e 's/^    #[0-9]* 0x[0-9a-f]* in \([A-Za-z_0-9]*\)[.0-9]* .*\/\(P6opaque\.c:[0-9]*\).*/    in \1 \2/' \
        | grep -v '^    #[0-9]\|^Shadow b\|^  \(0x\|=>\)\|^  [A-Z][A-Za-z ]*: *[0-9a-f][0-9a-f]$\|^  Shadow gap\|^  Addressable\|^  Partially\|^  Heap left\|^  Freed heap\|^  Stack \|^  Global \|^  Container \|^  Array cookie\|^  Intra object\|^  ASan internal\|^  Left alloca\|^  Right alloca\|^  Poisoned by\|^==[0-9]*==ABORTING\|^=*$\|^allocated by thread\|^freed by thread\|^previously allocated\|^timeout: the monitored command dumped core' \
        | sed -e 's/^==[0-9]*==/==PID==/' -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e 's/ thread T[0-9]*$//' -e 's/ in [A-Za-z_][A-Za-z0-9_.]* \/[^ ]*\/src\// in src\//' -e 's/ \/[^ ]*\/src\// src\//'
}
# record CASE EXIT FILE: one case's lines in the report and the summary.
record() {
    shorten "$3" > "$work_dir/case-output-short.txt"
    { echo "--- $1"; cat "$work_dir/case-output-short.txt"; echo "exit: $2"; } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$1" "$2" \
        "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
}
# run_case CASE PROGRAM [ASSIGNMENT...]: PROGRAM in a process of its own.
run_case() {
    case_name=$1; program_name=$2; shift 2
    case $case_name in "$only_cases"*) ;; *) return ;; esac
    # The braces keep the shell's own report of a killed child out of the
    # caller's terminal.
    # shellcheck disable=SC2086
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment $extra_environment "$@" \
        timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
    record "$case_name: $* $program_name" $? "$work_dir/case-output.txt"
}
# run_leak_case CASE PROGRAM [ASSIGNMENT...]: the case, and with
# KB3_LEAK_ASAN_OPTIONS the case again under those options.
run_leak_case() {
    run_case "$@"
    [ -n "$leak_asan_options" ] || return
    case_name=$1; shift
    run_case "leak $case_name" "$@" ASAN_OPTIONS="$leak_asan_options"
}
# show_row CASE UNIT ATTRIBUTES: p6opaque-row.py show as a case.
show_row() {
    case $1 in "$only_cases"*) ;; *) return ;; esac
    python3 "$script_dir/p6opaque-row.py" "$work_dir/$2.moarvm" "$3" show > "$work_dir/case-output.txt" 2>&1
    exit_status=$?
    sed -i -e 's/^[^:]*\/\([A-Za-z]*\.moarvm\): /\1: /' -e 's/STable [0-9]* of [0-9]* is/an STable is/' -e 's/; REPR data at byte [0-9]* of the serialized data, [0-9]* bytes//' "$work_dir/case-output.txt"
    record "$1" "$exit_status" "$work_dir/case-output.txt"
}
# damaged_copy UNIT ATTRIBUTES MODE: KBUnboxLoaded.moarvm is UNIT.moarvm,
# damaged unless MODE is none.
damaged_copy() {
    command cp -f "$work_dir/$1.moarvm" "$work_dir/KBUnboxLoaded.moarvm"
    [ "$3" = none ] || python3 "$script_dir/p6opaque-row.py" "$work_dir/KBUnboxLoaded.moarvm" "$2" "$3" 2>&1 | tail -1 >> "$report_file"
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
        command cp -f "$script_dir"/delegates/*.nqp "$script_dir"/slice/*.nqp "$script_dir"/rebless/*.nqp "$script_dir"/container/*.nqp \
            "$script_dir"/inited/*.nqp "$script_dir"/compose/*.nqp "$script_dir"/big/*.nqp "$script_dir"/unbox/*.nqp \
            "$script_dir"/barrier/*.nqp "$script_dir"/review-fix/*.nqp "$work_dir/"
        : > "$report_file"

        # delegates: the attributes in order (o ordinary, p positional
        # delegate, a associative delegate).
        for letters in opa aa paa oaa pp; do
            run_case "delegates: $letters" two-delegates.nqp KB3_DELEGATES="$letters"
        done

        run_case "slice: an object with a positional delegate" oslice-delegate.nqp

        for layouts in control object-as-int int-as-object fewer exchanged moved; do
            run_case "rebless: $layouts" rebless-layouts.nqp KB3_REBLESS="$layouts"
        done

        for container in control missing-value missing-descriptor not-composed not-p6opaque; do
            run_case "container: $container" container-offsets.nqp KB3_CONTAINER="$container"
        done

        for inited in values narrow end; do
            run_case "inited: $inited" attribute-initialized.nqp KB3_INITED="$inited"
        done

        for compose in control own-duplicate own-missing-name name-not-a-string attribute-not-a-hash class-entry-short later-entry-short; do
            run_leak_case "compose: $compose, 100 times" compose-throws.nqp KB3_COMPOSE="$compose" KB3_COMPOSE_ROUNDS=100
        done

        # big: "<attributes> <probed slot>"
        for sizes in "100 50" "4200 4150" "8187 8186" "8188 8187" "8200 8191"; do
            # shellcheck disable=SC2086
            set -- $sizes
            python3 "$script_dir/big/make-big-class.py" nqp "$1" "$2" > "$work_dir/big-$1.nqp"
            run_case "big: $1 object attributes, slot $2 probed" "big-$1.nqp"
            [ "$1" = 4200 ] && [ "$setting" = spesh ] && run_case "big: $1 object attributes, slot $2 probed, the JIT off" "big-$1.nqp" MVM_JIT_DISABLE=1
        done
        for narrow_slots in 32767 32768; do
            run_case "big: $narrow_slots attributes of 8 bits, then a str attribute" many-slots.nqp KB3_NARROW_SLOTS="$narrow_slots"
        done

        # unbox, throw and slots share the units of unbox/.
        compile_unit KBUnboxA
        compile_unit KBUnboxB
        show_row "unbox: the list of the boxing class in the unit's own file" KBUnboxA 3
        show_row "unbox: the list of the boxing class in the file of the unit that repossesses it" KBUnboxB 3
        for damage in none unbox-slot-equal unbox-slot-past; do
            damaged_copy KBUnboxA 3 "$damage"
            run_case "unbox: damage $damage, then box" use-unbox.nqp KB3_AFTER=box
        done

        for damage in none auto-viv-ref name-count count-negative; do
            damaged_copy KBUnboxA 3 "$damage"
            run_leak_case "throw: a new STable, damage $damage" use-unbox.nqp KB3_AFTER=nothing
        done
        for damage in none auto-viv-ref name-count; do
            damaged_copy KBUnboxB 3 "$damage"
            run_leak_case "throw: a repossessed STable, damage $damage" use-unbox.nqp KB3_AFTER=box KB3_LOAD=repossessed
        done

        damaged_copy KBUnboxA 3 box-slot-past
        run_case "slots: damage box-slot-past, then box" use-unbox.nqp KB3_AFTER=box
        damaged_copy KBUnboxA 3 name-slot-past
        run_case "slots: damage name-slot-past, then attribute" use-unbox.nqp KB3_AFTER=attribute
        damaged_copy KBUnboxA 4 delegate-past
        run_case "slots: damage delegate-past, then delegate" use-unbox.nqp KB3_AFTER=delegate

        run_case "barrier: an old object with young pointers is reblessed" rebless-old-object.nqp

        for mixin in control added-bigint not-composed; do
            run_case "mixin: $mixin" rebless-mixin-type.nqp KB3_MIXIN="$mixin"
        done
        for delegate in "p object" "p nativecall" "a nativecall" "p int"; do
            # shellcheck disable=SC2086
            set -- $delegate
            run_case "flattened: delegate $1, type $2" flattened-delegate.nqp KB3_DELEGATE="$1" KB3_TYPE="$2"
        done
        for classes in 65535 65536; do
            run_case "classes: $classes" many-classes.nqp KB3_CLASSES="$classes"
        done
        for review_case in twice-bigint bigint-twice same-size-bigint null-name type-object-name; do
            run_case "review: $review_case" rebless-replaced-body.nqp KB3R="$review_case"
        done

        rm -rf "$work_dir"
    done
done
