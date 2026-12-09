#!/bin/zsh
# spesh-check.sh PROGRAM ROUTINE PREFIX... [-- ASSIGNMENT...]: runs PROGRAM
# on each prefix with MVM_SPESH_BLOCKING=1 and MVM_SPESH_LOG, and prints the
# last specialisation of ROUTINE in the log: the block "Spesh of 'ROUTINE'"
# that follows an "After:" line (the graph after the specialiser, not the
# one before it or an inlined copy), without the line-number annotations
# and the BB bookkeeping, with the facts of the registers that have usages
# (KnTyp, Concr, TyObj). Core dumps off, timeout
# 120 s, ulimit -v 8 GB unless the prefix ends in a4 or az; runner as in
# run-probe.sh. The log is removed afterwards.
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h}
program=${1:A}; routine=$2; shift 2
prefixes=()
while (( $# )) && [[ $1 != -- ]]; do prefixes+=$1; shift; done
[[ $1 == -- ]] && shift
assignments=("$@")
work_dir=$(mktemp -d /tmp/kbw-spesh.XXXXXX)
for prefix_name in $prefixes; do
    nqp_bin=${KBW_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
    [[ -z $KBW_NQP_BIN && ( $prefix_name == *a4 || $prefix_name == *az ) ]] && nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
    output=$( cd $work_dir; ulimit -c 0; [[ $prefix_name == *a4 || $prefix_name == *az ]] || ulimit -v 8000000
        env -u LD_PRELOAD -u MVM_JIT_DISABLE -u MVM_SPESH_DISABLE MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG=$work_dir/spesh.log $assignments \
            LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib timeout 120 $nqp_bin $program 2>&1 )
    print -r -- "== $prefix_name${assignments:+ $assignments}: ${output//$'\n'/ | }"
    awk -v header="Spesh of '$routine' " '
        previous == "After:" && index($0, header) == 1 { collecting = 1; block = ""; previous = $0; next }
        collecting && /^(========|Before:|After:|Spesh of )/ { collecting = 0; last = block }
        collecting { block = block $0 "\n" }
        { previous = $0 }
        END { printf "%s", last }' $work_dir/spesh.log \
        | grep -v 'Annotation: Line Number\|^ *line: \|Successors\|Predecessors\|Dominance children\|^Callsite\|^Positional flags\|^Frame size\|^Specialization took\|^ *Bytecode size\|^ *r[0-9]*([0-9]*): usages=0\|^$' \
        | sed -e 's/(0x[0-9a-f]*)//' -e 's/^/    /'
    rm -f $work_dir/spesh.log
done
rm -rf $work_dir
