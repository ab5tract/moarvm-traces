#!/bin/sh
S=$1; root=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM; kept=$root/.superpowers/pb
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
cd $root
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
run() { name=$1 prefix=$2 prog=$3
  env $scrub LD_LIBRARY_PATH="$prefix/lib" MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$S/$name.log" \
    systemd-run --user --scope -q -p MemoryMax=8G timeout 900 "$nqp" "$prog" > "$S/$name.out" 2> "$S/$name.err"; echo "$name exit $?"
  python3 tools/bench/repr/spesh-census.py "$S/$name.log" p6int-diff.nqp > "$S/$name.census"; wc -l < "$S/$name.census"
  grep -m1 -o '/[^ ]*libmoar.so' /proc/self/maps >/dev/null 2>&1
}
run new-pb2zz $kept/pb2-zz tools/bench/repr/p6int-diff.nqp
run old-pb2zz $kept/pb2-zz $S/old/p6int-diff.nqp
run new-pb1zz $kept/pb1-zz tools/bench/repr/p6int-diff.nqp
rm -f $S/new-pb1zz.log
