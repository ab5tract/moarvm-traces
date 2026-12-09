#!/bin/zsh
# run-backtrace.sh OUT_FILE PREFIX...: backtrace.raku with the Rakudo checkout's
# rakudo-m and backtrace.nqp with nqp-m, LD_LIBRARY_PATH at
# <MoarVM>/.superpowers/pb/PREFIX/lib (nqp-m: KB_NQP_BIN or the read-only
# tune-zig-prefix runner run.sh uses), from /tmp, core dumps off, spesh on and off.
here=${0:A:h}
moarvm_dir=${here:h:h:h:h:h:h}
nqp_dir=${moarvm_dir:h}; rakudo_dir=${nqp_dir:h}
nqp_bin=${KB_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
out_file=${1:A}; shift
for prefix_name in "$@"; do
  for setting in spesh nospesh; do
    extra=(); [[ $setting == nospesh ]] && extra=(MVM_SPESH_DISABLE=1)
    print "== $prefix_name $setting raku" >> $out_file
    ( cd /tmp && ulimit -c 0 && env -u MVM_SPESH_DISABLE -u MVM_JIT_DISABLE $extra LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
        timeout -k 5 300 $rakudo_dir/rakudo-m $here/backtrace.raku ) >> $out_file 2>&1
    print "exit=$?" >> $out_file
    print "== $prefix_name $setting nqp" >> $out_file
    ( cd /tmp && ulimit -c 0 && env -u MVM_SPESH_DISABLE -u MVM_JIT_DISABLE $extra LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
        timeout -k 5 300 $nqp_bin $here/backtrace.nqp ) >> $out_file 2>&1
    print "exit=$?" >> $out_file
  done
done
