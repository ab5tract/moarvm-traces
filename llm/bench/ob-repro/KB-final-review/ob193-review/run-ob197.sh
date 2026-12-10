#!/bin/sh
# run-ob197.sh PREFIX WHAT [WRITE_ENV...]: ob197.nqp on PREFIX's libmoar with
# the probe's nqp (/tmp/claude-1000/tune-zig-prefix), as kb-final-fixes-raw
# ob193-ob194/probe/probe.sh runs clos-sc.nqp. WRITE_ENV (e.g. ROB_NOCODEOBJ=1)
# is given to the write step. Work in .superpowers/pb/kbn2-work/ob197-review/
# PREFIX-WHAT-TAG (TAG from $OB197_TAG, default "plain"); prints the exit and
# the output. RUN_ENV is given to the read step (e.g. MVM_SPESH_DISABLE=1);
# RUN_WRAP wraps it (e.g. "gdb -batch -x cmds --args").
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
here=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob193-review
full=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob78-review/full-gc.nqp
prefix=$1; what=$2; shift 2
lib=$moarvm_dir/.superpowers/pb/$prefix/lib
nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
work=$moarvm_dir/.superpowers/pb/kbn2-work/ob197-review/$prefix-$what-${OB197_TAG:-plain}
rm -rf "$work"; mkdir -p "$work"
python3 -c "import sys; u=open(sys.argv[1]).read(); g=open(sys.argv[2]).read(); open(sys.argv[3],'w').write(u.replace('#FULLGC', g))" "$here/ob197.nqp" "$full" "$work/use.nqp"
( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=write "$@" timeout -k 5 120 "$nqp_bin" use.nqp ) > "$work/write.txt" 2>&1
( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" ROB_STEP=read ROB_WHAT=$what ${RUN_ENV:-} timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=3G ${RUN_WRAP:-} "$nqp_bin" use.nqp ) > "$work/out.txt" 2>&1
status=$?
echo "--- $prefix $what ${OB197_TAG:-plain} $* ${RUN_ENV:-}: exit $status"
cat "$work/write.txt"
grep -v '^\s*$' "$work/out.txt" | sed -e "s|$HOME|<home>|g" | head -25
