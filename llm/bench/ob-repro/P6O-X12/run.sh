#!/bin/sh
# P6O-X12/run.sh: X12 (unbox-u-negative.nqp), and whether Rakudo relies
# on the wrap. Expected: -1 and -5 unbox to 18446744073709551615 and
# 18446744073709551611; -2**70 is refused. Setting default.
#
# The reliance: roast t/spec/S02-types/signed-unsigned-native.t (lines
# 60-70) assigns -1 to a uint and expects 18446744073709551615. The second
# part runs minus-one-into-uint.raku (the same assignments) with rakudo-m
# against po-r-dbug's libmoar under gdb (get-uint.gdb: a breakpoint on
# P6bigint's get_uint that prints the small value and three frames), and
# writes out/gdb-rakudo-reliance.txt. It loads only CORE (no module, so no
# precompilation is written).
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() { p6o_run "x12" unbox-u-negative.nqp; }
p6o_run_all
rakudo_dir=$(dirname "$(dirname "$moarvm_dir")")
roast_file=$rakudo_dir/t/spec/S02-types/signed-unsigned-native.t
{
    echo "roast $(git -C "$rakudo_dir/t/spec" rev-parse --short HEAD) <rakudo>/t/spec/S02-types/signed-unsigned-native.t lines 60-70:"
    sed -n 60,70p "$roast_file"
    echo "--- gdb, rakudo-m on po-r-dbug:"
    # shellcheck disable=SC2086
    ( cd "$probe_dir" && env $scrub_options LD_LIBRARY_PATH="$prefix_root/po-r-dbug/lib" \
        timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=4G \
        gdb -batch -x get-uint.gdb --args "$rakudo_dir/rakudo-m" minus-one-into-uint.raku 2>&1 ) \
        | grep -v '^\[\|^Using host\|^warning\|^Download\|^This GDB\|^Enable debuginfod\|^Debuginfod\|^(No debugging\|debuginfod\|^To make this\|^To enable execution\|add-auto-load-safe-path\|^line to your\|^To completely disable\|set auto-load safe-path\|^For more information\|Auto-loading safe path\|info "(gdb)\|^$' \
        | sed -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e "s|$HOME|<home>|g"
} > "$out_dir/gdb-rakudo-reliance.txt"
