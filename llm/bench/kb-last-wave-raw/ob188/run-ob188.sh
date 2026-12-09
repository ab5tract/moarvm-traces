#!/bin/zsh
# run-ob188.sh PREFIX...: OB188's reproduction on each prefix
# <MoarVM>/.superpowers/pb/PREFIX, under MVM_SPESH_DISABLE=1 (the path is
# the REPR's, not the specialiser's). In a work directory of its own (removed
# afterwards): KBStructA.nqp compiled by the runner (nqp-m of
# /tmp/claude-1000/tune-zig-prefix, or kba-zz's for a prefix ending in a4 or
# az), struct-row.py's inlined-array-string damage applied in place (its
# output is printed), then use-inlined.nqp with KBW_WHAT=get and =bind, each
# in a process of its own. Core dumps off, timeout 120 s, ulimit -v 8 GB
# unless an AddressSanitizer prefix. Prints "prefix what exit: output".
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h}
for prefix_name in "$@"; do
    nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
    [[ $prefix_name == *a4 || $prefix_name == *az ]] && nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m
    library_dir=$moarvm_dir/.superpowers/pb/$prefix_name/lib
    work_dir=$(mktemp -d /tmp/kbw-ob188.XXXXXX)
    command cp -f $script_dir/KBStructA.nqp $script_dir/use-inlined.nqp $work_dir/
    ( cd $work_dir && env -u LD_PRELOAD MVM_SPESH_DISABLE=1 LD_LIBRARY_PATH=$library_dir $nqp_bin --target=mbc --output=KBStructA.moarvm KBStructA.nqp ) \
        || { print -r -- "$prefix_name: compile failed"; continue }
    print -r -- "$prefix_name damage: $(python3 $script_dir/struct-row.py $work_dir/KBStructA.moarvm inlined-array-string | tail -1 | sed "s|$work_dir/||")"
    for what in get bind; do
        output=$( cd $work_dir; ulimit -c 0; [[ $prefix_name == *a4 || $prefix_name == *az ]] || ulimit -v 8000000
            env -u LD_PRELOAD MVM_SPESH_DISABLE=1 KBW_WHAT=$what LD_LIBRARY_PATH=$library_dir timeout 120 $nqp_bin use-inlined.nqp 2>&1 \
                | grep -v '^ *\(at\|from\) ' | sed -e 's/^==[0-9]*==/==PID==/' -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' | grep -v '^    #[1-9][0-9]\|^    #[4-9] \|^Shadow\|^  0x\|^=>\|^  [A-Z]' | head -20; exit ${pipestatus[1]} )
        exit_status=$?
        print -r -- "$prefix_name $what $exit_status: ${output//$'\n'/ | }"
    done
    rm -rf $work_dir
done
