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
# Added with the fix (kb-repossession.md), so that every REPR that reads REPR
# data has a row with another layout, and OB51 has rows:
#   width     also: only the integer type's width differs, only the num
#             type's, only the integer type's signedness (use-sign.nqp)
#   layout    also: the attributes' names differ (P6opaque's name map); the
#             type flattened into the attributes differs, the offsets and
#             sizes being the same (use-flat.nqp)
#   struct    struct/: a CStruct, CPPStruct or CUnion class with other
#             members in the repossession; for CStruct also members of
#             another type of the same size, members of other names, and
#             the same names the other way round
#   carray    carray/: a CArray type with another element size, or another
#             element type of the same size and kind
#   multidim  multidim/: a MultiDimArray type with another number of
#             dimensions, another element kind, or no REPR data at all in
#             the repossession
#   nativeref nativeref/: a NativeRef type with another primitive kind or
#             reference kind
#   repr      repr/: the repossessing unit's row names another REPR than
#             the STable has; its slot is outside its STables table
#             (damage-row.py slot) (OB51)
# Added after the fix's review (finding I1):
#   repr      also: the row's REPR name is a string that is no REPR, no
#             string, or an index outside the string heap (damage-row.py
#             repr-name, repr-name-none, repr-name-outside)
# Added with the answer to review finding M4:
#   width     also: the control's units, where the repossession makes the
#             type check cache of each type shorter and not empty (two
#             entries to one); istype is asked before, after, and after a
#             collection (use-typecheck.nqp)
# Added with P9 of Task 3 (kb-p6opaque.md, "P9, done in the wave"):
#   first     a repossession that gives a type its first layout, the type
#             having no REPR data in the process. first/: a P6opaque type
#             that was never composed, in two contexts made by hand
#             (write-first.nqp writes the repossessing context's data,
#             use-first.nqp reads it); its control, the type composed with
#             the row's three attributes. multidim/use-multidim-first.nqp:
#             a MultiDimArray type that is not composed, whose objects have
#             one size whatever the row says
# With KB2_ONLY=<a word> only the cases whose name starts with that word
# run (the units are compiled all the same).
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
only_cases=$KB2_ONLY
scrub_options="-u LD_PRELOAD -u KB2_EXTRA_ENV -u KB2_GC_HOOK -u KB2_NQP_BIN -u KB2_ONLY"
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
    case $case_name in "$only_cases"*) ;; *) return ;; esac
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
            "$script_dir"/window/*.nqp "$script_dir"/body/*.nqp "$script_dir"/struct/*.nqp "$script_dir"/carray/*.nqp \
            "$script_dir"/multidim/*.nqp "$script_dir"/nativeref/*.nqp "$script_dir"/repr/*.nqp "$script_dir"/first/*.nqp "$work_dir/"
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
        # One type at a time, and the signedness: "<int bits> <num bits>
        # <int unsigned>" of the repossession; the process has 8, 32, signed.
        for widths in "16 32 0" "8 64 0"; do
            # shellcheck disable=SC2086
            set -- $widths
            compile_unit KBWidthA KB2_INT_BITS="$1" KB2_NUM_BITS="$2"
            compile_unit KBWidthB
            compile_unit KBWidthA KB2_INT_BITS=8 KB2_NUM_BITS=32
            run_case "width: process int 8 num 32, repossession int $1 num $2" use-width.nqp
        done
        for unsigned in 0 1; do
            compile_unit KBWidthA KB2_INT_BITS=8 KB2_NUM_BITS=32 KB2_INT_UNSIGNED="$unsigned"
            compile_unit KBWidthB
            compile_unit KBWidthA KB2_INT_BITS=8 KB2_NUM_BITS=32 KB2_INT_UNSIGNED=0
            run_case "width: process int 8 signed, repossession int 8 unsigned $unsigned" use-sign.nqp
        done
        # The files of the control stay for throw/.
        compile_unit KBWidthA KB2_INT_BITS=8 KB2_NUM_BITS=32
        compile_unit KBWidthB
        # The control again, asking istype: the repossession makes each
        # type's type check cache shorter, two entries to one.
        run_case "width: control, the type check cache from 2 entries to 1, istype" use-typecheck.nqp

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

        # layout, the names: two attributes '$!slot0', '$!slot1' in the
        # process, '$!other0', '$!other1' in the repossession.
        compile_unit KBLayoutA KB2_SLOTS=2 KB2_SLOT_STEM=other
        compile_unit KBLayoutB
        compile_unit KBLayoutA KB2_SLOTS=2
        run_case "layout: process attributes slot0 slot1, repossession other0 other1" use-layout.nqp KB2_SLOTS=2
        # layout, the flattened type: "<type in the repossession>"; the
        # process has two attributes of the 64-bit integer type.
        for slot_type in int64 num64; do
            compile_unit KBLayoutA KB2_SLOTS=2 KB2_SLOT_TYPE="$slot_type"
            compile_unit KBLayoutB
            compile_unit KBLayoutA KB2_SLOTS=2 KB2_SLOT_TYPE=int64
            run_case "layout: process two int64 attributes, repossession two $slot_type" use-flat.nqp
        done

        # struct: per REPR, "<members in the process> <members in the
        # repossession>"; the program binds and reads a, b and c.
        for struct_repr in CStruct CPPStruct CUnion; do
            for members in "a:int32,b:int32 a:int32,b:int32" "a:int32,b:int32 a:int64,b:int64,c:int64" "a:int64,b:int64,c:int64 a:int32,b:int32"; do
                # shellcheck disable=SC2086
                set -- $members
                compile_unit KBStructA KB2_STRUCT_REPR="$struct_repr" KB2_STRUCT_MEMBERS="$2"
                compile_unit KBStructB
                compile_unit KBStructA KB2_STRUCT_REPR="$struct_repr" KB2_STRUCT_MEMBERS="$1"
                run_case "struct: $struct_repr, process $1, repossession $2" use-struct.nqp KB2_STRUCT_NAMES=a,b,c
            done
        done
        compile_unit KBStructA KB2_STRUCT_REPR=CStruct KB2_STRUCT_MEMBERS=a:num64,b:num64
        compile_unit KBStructB
        compile_unit KBStructA KB2_STRUCT_REPR=CStruct KB2_STRUCT_MEMBERS=a:int64,b:int64
        run_case "struct: CStruct, process a:int64,b:int64, repossession a:num64,b:num64" use-struct.nqp KB2_STRUCT_NAMES=a,b,c
        # Only the names differ: other names, and the same names the other
        # way round (the name map: the names, and the slot of each).
        for members in "c:int32,d:int32" "b:int32,a:int32"; do
            compile_unit KBStructA KB2_STRUCT_REPR=CStruct KB2_STRUCT_MEMBERS="$members"
            compile_unit KBStructB
            compile_unit KBStructA KB2_STRUCT_REPR=CStruct KB2_STRUCT_MEMBERS=a:int32,b:int32
            run_case "struct: CStruct, process a:int32,b:int32, repossession $members" use-struct.nqp KB2_STRUCT_NAMES=a,b,c
        done

        # carray: "<elements in the process> <elements in the repossession>"
        for kinds in "int8 int8" "int8 int64" "int64 int8" "int64 num64"; do
            # shellcheck disable=SC2086
            set -- $kinds
            compile_unit KBCArrA KB2_ELEMENTS="$2"
            compile_unit KBCArrB
            compile_unit KBCArrA KB2_ELEMENTS="$1"
            run_case "carray: process $1, repossession $2" use-carray.nqp KB2_ELEMENTS="$1"
        done

        # multidim: "<dimensions and elements in the process> <dimensions
        # and elements in the repossession>"
        for shapes in "2 int8 2 int8" "1 int8 2 int8" "2 int8 1 int8" "2 int8 2 int64" "2 int64 2 int8" "2 int8 none int8"; do
            # shellcheck disable=SC2086
            set -- $shapes
            compile_unit KBMultiA KB2_DIMENSIONS="$3" KB2_ELEMENTS="$4"
            compile_unit KBMultiB
            compile_unit KBMultiA KB2_DIMENSIONS="$1" KB2_ELEMENTS="$2"
            run_case "multidim: process $1 dimensions of $2, repossession $3 of $4" use-multidim.nqp KB2_DIMENSIONS="$1"
        done

        # nativeref: "<primitive and reference kind in the process> <the
        # same in the repossession>"
        for references in "int lexical int lexical" "int lexical num lexical" "int lexical int attribute" "int lexical uint lexical"; do
            # shellcheck disable=SC2086
            set -- $references
            compile_unit KBRefA KB2_REF_PRIMITIVE="$3" KB2_REF_KIND="$4"
            compile_unit KBRefB
            compile_unit KBRefA KB2_REF_PRIMITIVE="$1" KB2_REF_KIND="$2"
            run_case "nativeref: process $1 $2, repossession $3 $4" use-nativeref.nqp
        done

        # repr: "<REPR in the process> <REPR in the repossession>", then a
        # slot outside the table in the file of the control.
        for reprs in "P6int P6int" "P6opaque P6int" "P6int P6opaque" "P6int P6num" "P6num P6int"; do
            # shellcheck disable=SC2086
            set -- $reprs
            compile_unit KBReprA KB2_REPR="$2"
            compile_unit KBReprB
            compile_unit KBReprA KB2_REPR="$1"
            command cp -f "$work_dir/KBReprB.moarvm" "$work_dir/KBReprLoaded.moarvm"
            run_case "repr: process $1, repossession $2" use-repr.nqp KB2_REPR="$1"
        done
        compile_unit KBReprA KB2_REPR=P6int
        compile_unit KBReprB
        command cp -f "$work_dir/KBReprB.moarvm" "$work_dir/KBReprLoaded.moarvm"
        python3 "$script_dir/throw/damage-row.py" "$work_dir/KBReprLoaded.moarvm" slot >> "$report_file" 2>&1
        run_case "repr: process P6int, a slot outside the table" use-repr.nqp KB2_REPR=P6int
        # The row's REPR name: a string that is no REPR, no string, an
        # index outside the string heap (damage-row.py repr-name*).
        for damage in repr-name repr-name-none repr-name-outside; do
            command cp -f "$work_dir/KBReprB.moarvm" "$work_dir/KBReprLoaded.moarvm"
            python3 "$script_dir/throw/damage-row.py" "$work_dir/KBReprLoaded.moarvm" "$damage" >> "$report_file" 2>&1
            run_case "repr: process P6int, damage $damage" use-repr.nqp KB2_REPR=P6int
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

        # first: the P6opaque contexts are made by hand; write-first.nqp
        # leaves KBFirstB.serialized in the work directory.
        # shellcheck disable=SC2086
        ( cd "$work_dir" && env $scrub_options LD_LIBRARY_PATH="$library_dir" "$nqp_bin" write-first.nqp ) > "$work_dir/compile-output.txt" 2>&1 \
            || { echo "write-first.nqp failed:"; head -5 "$work_dir/compile-output.txt"; } >> "$report_file"
        run_case "first: P6opaque, process not composed, repossession 3 attributes" use-first.nqp KB2_SLOTS=none
        run_case "first: P6opaque, control, process 3 attributes, repossession 3" use-first.nqp KB2_SLOTS=3
        compile_unit KBMultiA KB2_DIMENSIONS=2 KB2_ELEMENTS=int8
        compile_unit KBMultiB
        compile_unit KBMultiA KB2_DIMENSIONS=none KB2_ELEMENTS=int8
        run_case "first: MultiDimArray, process not composed, repossession 2 dimensions of int8" use-multidim-first.nqp

        rm -rf "$work_dir"
    done
done
