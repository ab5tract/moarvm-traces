#!/bin/zsh
# run-raku-review.sh PROGRAM PREFIX...: runs a Raku review probe with the
# Rakudo checkout's rakudo-m on each prefix <MoarVM>/.superpowers/pb/PREFIX
# (LD_LIBRARY_PATH at its lib), with the specialiser on and with
# MVM_SPESH_DISABLE=1; core dumps off, ulimit -v 8 GB, timeout 120 s.
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h:h}
rakudo_dir=${moarvm_dir:h:h}
program=${1:A}; shift
for prefix_name in "$@"; do
    for setting in spesh nospesh; do
        extra=KB5_REVIEW_NONE=1
        [[ $setting == nospesh ]] && extra=MVM_SPESH_DISABLE=1
        output=$( (ulimit -c 0; ulimit -v 8000000
            env -u LD_PRELOAD $extra LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
                timeout 120 $rakudo_dir/rakudo-m -I$rakudo_dir/lib $program 2>&1) )
        exit_status=$?
        print -r -- "$prefix_name $setting $exit_status: ${output//$'\n'/ | }"
    done
done
