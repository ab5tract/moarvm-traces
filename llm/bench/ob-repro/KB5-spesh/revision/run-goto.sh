#!/bin/zsh
# run-goto.sh PREFIX...: ob56-goto-then-rethrow.nqp with the nqp-m of
# /tmp/claude-1000/tune-zig-prefix on each prefix's libmoar, the specialiser
# on and off; core dumps off, timeout 60 s.
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h:h}
for prefix_name in "$@"; do
    for setting in spesh nospesh; do
        extra=KB5_NONE=1; [[ $setting == nospesh ]] && extra=MVM_SPESH_DISABLE=1
        output=$( (ulimit -c 0; env -u LD_PRELOAD $extra LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
            timeout 60 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m $script_dir/ob56-goto-then-rethrow.nqp 2>&1 | head -5) )
        print -r -- "$prefix_name $setting: ${output//$'\n'/ | }"
    done
done
