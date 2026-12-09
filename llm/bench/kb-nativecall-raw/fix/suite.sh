#!/bin/sh
# suite.sh PREFIX OUT [RAKUDO_BIN] [FILES...]: Rakudo's t/04-nativecall, copied into a work dir
prefix=$1; out=$2; shift 2
rakudo_dir=<home>/code/raku/x.core/zmoarz/rakudo
rakudo_bin=${KBN_RAKUDO_BIN:-$rakudo_dir/rakudo-m}
moarvm_dir=$rakudo_dir/nqp/MoarVM
work=$(mktemp -d /tmp/kbn-suite.XXXXXX)
mkdir -p "$work/lib" "$work/t"
command cp -rf "$rakudo_dir"/lib/* "$work/lib/"
command cp -rf "$rakudo_dir/t/04-nativecall" "$rakudo_dir/t/packages" "$work/t/"
cd "$work" || exit 1
files="$*"; [ -n "$files" ] || files=$(ls t/04-nativecall/*.t)
ulimit -c 0
env RAKULIB="$work/lib" LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$prefix/lib" timeout 1200 prove -e "$rakudo_bin -Ilib" $files > "$out" 2>&1
echo "prove exit $?" >> "$out"
cd / && rm -rf "$work"
