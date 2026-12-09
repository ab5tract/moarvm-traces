#!/bin/zsh
# fix/run-raku.sh: a copy of ob-repro/KB5-spesh/run-raku.sh (Task 5's fixes) whose
# runner reads a private copy of NativeCall in the work directory (-I<work>/lib),
# so that no precompilation lands in the Rakudo checkout's lib/.precomp.
# run-raku.sh OUT_DIR PREFIX...: the Raku programs of Step 0 of Task 5 of
# "the other known bugs" (run.sh beside this file has the nqp ones, and its
# head says what the settings mean), on each prefix
# <MoarVM>/.superpowers/pb/PREFIX:
#   ob29      ob29-box-unbox-width.raku (with `use nqp`: no Raku program
#             without nqp:: ops boxes into a narrow native type)
#   d9        d9-box-u-identity.raku (no nqp:: ops)
#   ob63      make-big-raku.py 100 and 4,200 attributes (no nqp:: ops), and
#             KB3's big/make-big-class.py raku 4200 4150 (its row big-4200)
#   ob111     ob111-native-uint-return.raku (NativeCall; -I<rakudo>/lib)
# The runner is the Rakudo checkout's rakudo-m, or KB5_RAKUDO_BIN (the
# rakudo-m of kba-zz for an AddressSanitizer prefix), with LD_LIBRARY_PATH
# at the prefix's lib and -I<rakudo>/lib. Core dumps off, timeout 300 s, no
# systemd-run scope, ulimit -v 8 GB but for the AddressSanitizer prefixes
# (names ending in a4 or az). The caller's MVM_*, NQP_*, RAKU*, PERL6* and
# KB5_* variables are removed. Writes OUT_DIR/<PREFIX>.raku.txt and appends
# to OUT_DIR/summary-raku.tsv in the form of run.sh.
script_dir=${0:A:h:h:h}/ob-repro/KB5-spesh
moarvm_dir=${script_dir:h:h:h:h:h}
rakudo_dir=${moarvm_dir:h:h}
prefix_root=$moarvm_dir/.superpowers/pb
kb3_dir=$script_dir/../KB3-p6opaque
rakudo_bin=${KB5_RAKUDO_BIN:-$rakudo_dir/rakudo-m}
[[ -x $rakudo_bin ]] || { echo "run-raku.sh: no runner $rakudo_bin" >&2; exit 64 }
(( $# >= 2 )) || { echo "usage: run-raku.sh OUT_DIR PREFIX..." >&2; exit 64 }
out_dir=$1; shift
mkdir -p $out_dir || exit 64
out_dir=${out_dir:A}
for prefix_name in "$@"; do
    [[ -f $prefix_root/$prefix_name/lib/libmoar.so ]] || { echo "run-raku.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64 }
done
scrub_options=(-u LD_PRELOAD)
for variable_name in ${(f)"$(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|KB5_[A-Za-z0-9_]*\)=.*/\1/p')"}; do
    scrub_options+=(-u $variable_name)
done
summary_file=$out_dir/summary-raku.tsv
[[ -e $summary_file ]] || printf 'prefix\tsetting\tcase\texit\toutput\n' > $summary_file
typeset -A setting_variables
setting_variables=(
    spesh    ''
    blocking 'MVM_SPESH_BLOCKING=1'
    nojit    'MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1'
    nospesh  'MVM_SPESH_DISABLE=1'
)
run_case() {
    local settings=$1 case_name=$2 program_name=$3; shift 3
    local setting exit_status
    for setting in ${=settings}; do
        { ( cd $work_dir && ulimit -c 0 && { [[ -n $address_limit ]] && ulimit -v $address_limit; true } \
            && env $scrub_options LD_LIBRARY_PATH=$library_dir ${=setting_variables[$setting]} "$@" \
               timeout -k 5 300 $rakudo_bin -I$work_dir/lib $program_name ) > $work_dir/case-output.txt 2>&1 } 2>/dev/null
        exit_status=$?
        grep -v '^ *\(at\|from\|in\) \|^timeout: the monitored command dumped core\|^$' $work_dir/case-output.txt \
            | sed -e 's/^==[0-9]*==/==PID==/' -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" > $work_dir/case-output-short.txt
        { echo "--- [$setting] $case_name: $* $program_name"; cat $work_dir/case-output-short.txt; echo "exit: $exit_status" } >> $report_file
        printf '%s\t%s\t%s\t%s\t%s\n' $prefix_name $setting "$case_name: $* $program_name" $exit_status \
            "$(tr '\n' '|' < $work_dir/case-output-short.txt | sed 's/|$//; s/|/ | /g')" >> $summary_file
    done
}
for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    case $prefix_name in *a4|*az) address_limit= ;; *) address_limit=8000000 ;; esac
    report_file=$out_dir/$prefix_name.raku.txt
    work_dir=$out_dir/work-raku-$prefix_name
    rm -rf $work_dir; mkdir -p $work_dir
    command cp -f $script_dir/*.raku $work_dir/
    mkdir -p $work_dir/lib
    command cp -f $rakudo_dir/lib/NativeCall.rakumod $work_dir/lib/
    command cp -rf $rakudo_dir/lib/NativeCall $work_dir/lib/
    : > $report_file
    run_case "blocking nospesh" "ob29: box_i into int8 and unbox_i in one routine" ob29-box-unbox-width.raku
    run_case "blocking nospesh" "d9: two reads of 7 from a native int and a native uint array" d9-box-u-identity.raku
    for sizes in "100 50" "4200 4150"; do
        set -- ${=sizes}
        python3 $script_dir/make-big-raku.py $1 $2 > $work_dir/big-new-$1.raku
        run_case "spesh blocking nojit nospesh" "ob63: $1 attributes, slot $2 through .new and its accessor" big-new-$1.raku
    done
    python3 $kb3_dir/big/make-big-class.py raku 4200 4150 > $work_dir/big-attr-4200.raku
    run_case "spesh blocking nojit nospesh" "ob63: KB3's big row, 4200 attributes, slot 4150 read by a method" big-attr-4200.raku
    run_case "blocking nospesh" "ob111: a native sub's unsigned result as an object" ob111-native-uint-return.raku
    rm -rf $work_dir
done
exit 0
