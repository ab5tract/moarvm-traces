#!/bin/zsh
# run.sh OUT_DIR PREFIX...: the nqp reproductions of Step 0 of Task 5 of "the
# other known bugs" (the specialiser, the dispatcher, the interpreter, the
# JIT: OB29, OB46, OB31, OB32, OB33, D9, OB23, OB63 and what was met on the
# way; record: kb-spesh-proposal.md) on each prefix
# <MoarVM>/.superpowers/pb/PREFIX. The form is that of
# ob-repro/KB3-p6opaque/run.sh. run-raku.sh beside this file has the Raku
# programs and OB56.
#
# Each case runs in a process of its own, in a work directory that is removed
# afterwards, under the settings named in its row:
#   spesh     the specialiser and the JIT as they come (no variable)
#   blocking  MVM_SPESH_BLOCKING=1 (the specialiser's work is waited for, so
#             the specialised code runs from the first call it is ready for)
#   nojit     MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1
#   expr      MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1 (the expression JIT,
#             which is off unless this variable is set)
#   nopea     MVM_SPESH_BLOCKING=1 MVM_SPESH_PEA_DISABLE=1
#   nospesh   MVM_SPESH_DISABLE=1
# The cases:
#   ob29      ob29-box-unbox-width.nqp (a copy of ob-repro/OB29-...)
#   ob46      ob46-objprimspec.nqp (a copy of OB46-objprimspec-fold/primspec.nqp)
#   ob31, ob32, ob33   copies of ob-repro/OB31-, OB32-, OB33-...
#   d9        d9-box-u-identity.nqp
#   ob23      ob23-typeobj-repr-ops.nqp with KB5_OP=<op>, 15 ops
#   ob63      big/: KB3's big/make-big-class.py (nqp, a method reads an
#             attribute; rows big-100 and big-4200 of KB3) and
#             make-big-spesh.py alloc, pea and create, each for 100 and 4,200
#             attributes
# With KB5_ONLY=<a word> only the cases whose name starts with that word run.
#
# Writes OUT_DIR/<PREFIX>.txt (every case's kept output and exit status) and
# appends to OUT_DIR/summary.tsv: prefix, setting, case, exit status, and the
# kept lines joined by " | ". Of a backtrace only the message is kept, and of
# a report of AddressSanitizer the lines that say what and where and the
# first three frames outside the sanitizer's runtime (as "in <function> <file>:<line>"), with process numbers
# and addresses replaced. The 1-minute load goes to OUT_DIR/load.log before
# each prefix.
#
# The runner is nqp-m of /tmp/claude-1000/tune-zig-prefix (read only), or
# KB5_NQP_BIN; an AddressSanitizer prefix needs the nqp-m of kba-zz
# (kb-asan.md). LD_LIBRARY_PATH is the prefix's lib. Core dumps off; timeout
# 120 s; for a prefix whose name does not end in a4 or az (the
# AddressSanitizer ones, whose runtime reserves more address space than any
# limit would allow) the address space is limited to 8 GB with ulimit -v. No
# systemd-run scope (a scope does not inherit the core limit). The caller's
# MVM_*, NQP_*, RAKU*, PERL6*, MIMALLOC_*, MALLOC_* and KB5_* variables are
# removed from what the cases see; ASAN_OPTIONS is kept.
# Exit 0 when every program ran (whatever it did); 64 on misuse.
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h}
prefix_root=$moarvm_dir/.superpowers/pb
kb3_dir=$script_dir/../KB3-p6opaque
nqp_bin=${KB5_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
[[ -x $nqp_bin ]] || { echo "run.sh: no runner $nqp_bin" >&2; exit 64 }
(( $# >= 2 )) || { echo "usage: run.sh OUT_DIR PREFIX..." >&2; exit 64 }
out_dir=$1; shift
mkdir -p $out_dir || exit 64
out_dir=${out_dir:A}
for prefix_name in "$@"; do
    [[ -f $prefix_root/$prefix_name/lib/libmoar.so ]] || { echo "run.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64 }
done
only_cases=$KB5_ONLY
scrub_options=(-u LD_PRELOAD)
for variable_name in ${(f)"$(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|KB5_[A-Za-z0-9_]*\)=.*/\1/p')"}; do
    scrub_options+=(-u $variable_name)
done
summary_file=$out_dir/summary.tsv
[[ -e $summary_file ]] || printf 'prefix\tsetting\tcase\texit\toutput\n' > $summary_file
typeset -A setting_variables
setting_variables=(
    spesh    ''
    blocking 'MVM_SPESH_BLOCKING=1'
    nojit    'MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1'
    expr     'MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1'
    nopea    'MVM_SPESH_BLOCKING=1 MVM_SPESH_PEA_DISABLE=1'
    nospesh  'MVM_SPESH_DISABLE=1'
)

# shorten FILE: the lines of a case's output that are kept.
shorten() {
    awk '
        /^ *(at|from) / { next }
        /^    #[0-9]+ .*compiler-rt/ { next }
        /^    #[0-9]+ / { if (frames < 3) { frames++; print } ; next }
        { print }' "$1" \
        | sed -e 's/^    #[0-9]* 0x[0-9a-f]* in \([A-Za-z_0-9.]*\) .*\/\(src\/[^ ]*\)$/    in \1 \2/' \
              -e 's/^    #[0-9]* 0x[0-9a-f]* in \([A-Za-z_0-9.]*\) .*\/\([^\/ ]*\)$/    in \1 \2/' \
              -e 's/^    #[0-9]* 0x[0-9a-f]*  *(<unknown module>)$/    in <unknown module> (JIT-compiled code)/' \
        | grep -v '^Shadow b\|^  \(0x\|=>\)\|^  [A-Z][A-Za-z ]*: *[0-9a-f][0-9a-f]$\|^  Shadow gap\|^  Addressable\|^  Partially\|^  Heap left\|^  Freed heap\|^  Stack \|^  Global \|^  Container \|^  Array cookie\|^  Intra object\|^  ASan internal\|^  Left alloca\|^  Right alloca\|^  Poisoned by\|^==[0-9]*==ABORTING\|^=*$\|^allocated by thread\|^freed by thread\|^previously allocated\|^timeout: the monitored command dumped core\|^ *r[a-z0-9][a-z0-9]* = \|^==[0-9]*==Register values\|^AddressSanitizer can not provide\|^==[0-9]*==HINT\|^$' \
        | sed -e 's/^==[0-9]*==/==PID==/' -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e 's/ thread T[0-9]*$//' -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g"
}
# run_case SETTINGS CASE PROGRAM [ASSIGNMENT...]: PROGRAM in a process of its
# own under each setting of SETTINGS (a space-separated list).
run_case() {
    local settings=$1 case_name=$2 program_name=$3; shift 3
    [[ $case_name == ${only_cases}* ]] || return
    local setting exit_status
    for setting in ${=settings}; do
        { ( cd $work_dir && ulimit -c 0 && { [[ -n $address_limit ]] && ulimit -v $address_limit; true } \
            && env $scrub_options LD_LIBRARY_PATH=$library_dir ${=setting_variables[$setting]} "$@" \
               timeout -k 5 120 $nqp_bin $program_name ) > $work_dir/case-output.txt 2>&1 } 2>/dev/null
        exit_status=$?
        shorten $work_dir/case-output.txt > $work_dir/case-output-short.txt
        { echo "--- [$setting] $case_name: $* $program_name"; cat $work_dir/case-output-short.txt; echo "exit: $exit_status" } >> $report_file
        printf '%s\t%s\t%s\t%s\t%s\n' $prefix_name $setting "$case_name: $* $program_name" $exit_status \
            "$(tr '\n' '|' < $work_dir/case-output-short.txt | sed 's/|$//; s/|/ | /g')" >> $summary_file
    done
}

ob23_ops=(atpos_i bindpos_i push_i pop_i shift_i unshift_i elems existspos setelems splice atpos_o bindkey_o existskey deletekey atkey_o)
for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    case $prefix_name in *a4|*az) address_limit= ;; *) address_limit=8000000 ;; esac
    echo "$(date '+%F %T') $prefix_name load $(cut -d' ' -f1 /proc/loadavg)" >> $out_dir/load.log
    report_file=$out_dir/$prefix_name.txt
    work_dir=$out_dir/work-$prefix_name
    rm -rf $work_dir; mkdir -p $work_dir
    command cp -f $script_dir/*.nqp $work_dir/
    : > $report_file

    run_case "blocking nojit nospesh" "ob29: box/unbox pair of narrow types" ob29-box-unbox-width.nqp
    run_case "blocking nospesh" "ob46: objprimspec folded, then the first compose" ob46-objprimspec.nqp
    run_case "blocking nospesh" "ob31: a tracked 8-bit attribute" ob31-track-attr.nqp
    run_case "blocking nospesh" "ob32: a value outcome of kind uint" ob32-uint-outcome.nqp
    run_case "blocking nospesh" "ob33: captureposarg_u of a uint and an int argument" ob33-captureposarg-u.nqp
    run_case "blocking nojit nospesh" "d9: two boxes of one value into BOOTInt" d9-box-u-identity.nqp

    for op_name in $ob23_ops; do
        run_case "blocking nojit expr nospesh" "ob23: $op_name on a type object" ob23-typeobj-repr-ops.nqp KB5_OP=$op_name
    done

    for sizes in "100 50" "4200 4150"; do
        set -- ${=sizes}
        python3 $kb3_dir/big/make-big-class.py nqp $1 $2 > $work_dir/big-attr-$1.nqp
        run_case "blocking nojit nopea nospesh" "ob63: KB3's big row, $1 object attributes, slot $2 read by a method" big-attr-$1.nqp
        for big_case in alloc pea create; do
            python3 $script_dir/make-big-spesh.py $big_case $1 $2 > $work_dir/big-$big_case-$1.nqp
        done
        run_case "blocking expr nospesh" "ob63: $1 object attributes, objects made by a hot routine (sp_fastcreate)" big-alloc-$1.nqp
        run_case "blocking nojit nopea nospesh" "ob63: $1 object attributes, slot $2 bound and read on an object that does not escape" big-pea-$1.nqp
        run_case "blocking nopea" "ob63: $1 object attributes, slot $2 bound on objects made by a hot routine" big-create-$1.nqp
    done

    rm -rf $work_dir
done
exit 0
