#!/bin/sh
# probe.sh PREFIX PROGRAM [ENV=VALUE...]: run one review probe (a .raku or
# .nqp file beside this script) on <MoarVM>/.superpowers/pb/PREFIX, in a
# work directory under /tmp/kb4-review-probe-<PREFIX> that holds a private
# copy of NativeCall (so precompilation never lands in the Rakudo checkout).
# The runner is the Rakudo checkout's rakudo-m for .raku and
# /tmp/claude-1000/tune-zig-prefix/bin/nqp-m for .nqp (as run.sh), with
# LD_LIBRARY_PATH at the prefix's libmoar; on an AddressSanitizer prefix set
# PROBE_RAKUDO_BIN / PROBE_NQP_BIN to kba-zz's runners, as run-raku.sh says.
# Core dumps off, timeout 60 s, MemoryMax=4G. Prints the output and the exit.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_name=$1; program_name=$2; shift 2
library_dir=$moarvm_dir/.superpowers/pb/$prefix_name/lib
work_dir=/tmp/kb4-review-probe-$prefix_name
mkdir -p "$work_dir/lib"
[ -f "$work_dir/lib/NativeCall.rakumod" ] || { cp -f "$rakudo_dir/lib/NativeCall.rakumod" "$work_dir/lib/"; cp -rf "$rakudo_dir/lib/NativeCall" "$work_dir/lib/"; }
cp -f "$script_dir/$program_name" "$work_dir/"
case $program_name in
    *.raku) runner="${PROBE_RAKUDO_BIN:-$rakudo_dir/rakudo-m} -I$work_dir/lib" ;;
    *.nqp)  runner=${PROBE_NQP_BIN:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m} ;;
esac
( cd "$work_dir" && ulimit -c 0 && env -u LD_PRELOAD LD_LIBRARY_PATH="$library_dir" "$@" \
    timeout -k 5 60 systemd-run --user --scope -q -p MemoryMax=4G $runner "$program_name" ) 2>&1
echo "exit: $?"
