#!/bin/zsh
# run-review.sh PROGRAM PREFIX...: runs an nqp review probe on each prefix
# <MoarVM>/.superpowers/pb/PREFIX under the settings of ../run.sh (spesh,
# blocking, nojit, expr, nopea, nospesh); core dumps off, timeout 120 s,
# ulimit -v 8 GB unless the prefix name ends in a4 or az. Runner: KB5_NQP_BIN
# or the default of ../run.sh. Prints "prefix setting exit: output".
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h:h}
nqp_bin=${KB5_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
program=$1; shift
typeset -A setting_variables
setting_variables=(
    spesh    ''
    blocking 'MVM_SPESH_BLOCKING=1'
    nojit    'MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1'
    expr     'MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1'
    nopea    'MVM_SPESH_BLOCKING=1 MVM_SPESH_PEA_DISABLE=1'
    nospesh  'MVM_SPESH_DISABLE=1'
)
for prefix_name in "$@"; do
    for setting in spesh blocking nojit expr nopea nospesh; do
        output=$( (ulimit -c 0; [[ $prefix_name == *a4 || $prefix_name == *az ]] || ulimit -v 8000000
            env -u LD_PRELOAD ${=setting_variables[$setting]} LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
                timeout 120 $nqp_bin $program 2>&1) )
        exit_status=$?
        print -r -- "$prefix_name $setting $exit_status: ${output//$'\n'/ | }"
    done
done
