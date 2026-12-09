#!/bin/zsh
# run-probe.sh PROGRAM PREFIX... [-- ASSIGNMENT...]: runs an nqp probe of the
# last wave (OB182, OB183 and its siblings) on each prefix
# <MoarVM>/.superpowers/pb/PREFIX under four settings, as KB5's run.sh names
# them: nospesh (MVM_SPESH_DISABLE=1), blocking (MVM_SPESH_BLOCKING=1),
# nojit (blocking and MVM_JIT_DISABLE=1), expr (blocking and
# MVM_JIT_EXPR_ENABLE=1). The ASSIGNMENTs after -- go to every run. Core
# dumps off, timeout 120 s, ulimit -v 8 GB unless the prefix name ends in a4
# or az. Runner: KBW_NQP_BIN, else nqp-m of /tmp/claude-1000/tune-zig-prefix
# (read only), and for a prefix ending in a4 or az the nqp-m of kba-zz
# (kb-asan.md). The caller's MVM_* variables are removed. Prints
# "prefix setting exit: output" with the lines joined by " | ".
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h}
program=${1:A}; shift
prefixes=()
while (( $# )) && [[ $1 != -- ]]; do prefixes+=$1; shift; done
[[ $1 == -- ]] && shift
assignments=("$@")
scrub_options=(-u LD_PRELOAD)
for variable_name in ${(f)"$(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\)=.*/\1/p')"}; do
    scrub_options+=(-u $variable_name)
done
typeset -A setting_variables
setting_variables=(
    nospesh  'MVM_SPESH_DISABLE=1'
    blocking 'MVM_SPESH_BLOCKING=1'
    nojit    'MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1'
    expr     'MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1'
)
work_dir=$(mktemp -d /tmp/kbw-probe.XXXXXX)
for prefix_name in $prefixes; do
    nqp_bin=${KBW_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
    [[ -z $KBW_NQP_BIN && ( $prefix_name == *a4 || $prefix_name == *az ) ]] && nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
    for setting in nospesh blocking nojit expr; do
        output=$( cd $work_dir; ulimit -c 0; [[ $prefix_name == *a4 || $prefix_name == *az ]] || ulimit -v 8000000
            env $scrub_options ${=setting_variables[$setting]} $assignments LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
                timeout 120 $nqp_bin $program 2>&1 | grep -v '^ *\(at\|from\) ' ; exit ${pipestatus[1]} )
        exit_status=$?
        print -r -- "$prefix_name $setting${assignments:+ $assignments} $exit_status: ${output//$'\n'/ | }"
    done
done
rm -rf $work_dir
