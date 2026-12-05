#!/bin/sh
# spesh-census.sh PREFIX SCRATCH: which rewrites of the spesh hooks of P6int,
# P6num and P6str the four differential programs reach. Each program is run
# once with MVM_SPESH_BLOCKING=1 and MVM_SPESH_LOG; from the log it counts
#   * the comments the hooks leave on a rewritten instruction
#     ("box_i into a <type>", "unbox_n from a <type>", ...), per operation
#     and type name. P6opaque's hook writes the same words for a box into a
#     class with a box target (Int, Num and Str in the Raku run); every other
#     line is from P6int.c, P6num.c or P6str.c. The whole process is counted,
#     nqp's and Rakudo's own code included (most BOOTInt and BOOTStr lines).
#   * the instructions the rewrites produce (sp_fastbox_i, sp_get_i8, ...),
#     as the number of log lines that hold the name.
# Output: spesh-census-<program>.txt beside this script. The logs go to
# SCRATCH and are deleted (the Raku one is large).
# Run from the MoarVM checkout, with the 1-minute load under 2.0.
prefix=$1; scratch=$2
{ [ -f "$prefix/lib/libmoar.so" ] && [ -d "$scratch" ]; } || { echo "usage: spesh-census.sh PREFIX SCRATCH" >&2; exit 64; }
script_dir=$(cd "$(dirname "$0")" && pwd)
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
rakudo=/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m
for program in p6int p6num p6str p6-raku; do
    case $program in
        p6-raku) command_line="$rakudo -I$(dirname "$rakudo")/lib tools/bench/repr/p6-diff.raku" ;;
        *)       command_line="$nqp tools/bench/repr/$program-diff.nqp" ;;
    esac
    spesh_log=$scratch/census-$program.spesh.log
    echo "$program load $(cut -d' ' -f1 /proc/loadavg)"
    # shellcheck disable=SC2086
    LD_LIBRARY_PATH=$prefix/lib RAKUDO_NO_PRECOMPILATION=1 MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG=$spesh_log \
        systemd-run --user --scope -q -p MemoryMax=10G timeout 900 $command_line > "$scratch/census-$program.out" 2>&1 || { echo "$program failed" >&2; exit 1; }
    {
        echo "# $program: comments of the box and unbox rewrites (count, operation, direction, type)"
        grep -o '# \[[0-9]*\] \(box\|unbox\|decont\)_[iuns] \(into\|from\) a .*$' "$spesh_log" |
            sed 's/^# \[[0-9]*\] //' | sort | uniq -c
        echo "# $program: log lines that hold each instruction the rewrites produce"
        for instruction in sp_fastbox_i sp_fastbox_i_ic sp_fastbox_u sp_fastbox_u_ic \
            sp_get_i64 sp_get_i32 sp_get_i16 sp_get_i8 sp_get_u64 sp_get_u32 sp_get_u16 sp_get_u8 \
            sp_get_n sp_bind_n sp_get_s sp_bind_s_nowb; do
            printf '%8d %s\n' "$(grep -c "^ *$instruction " "$spesh_log")" "$instruction"
        done
    } > "$script_dir/spesh-census-$program.txt"
    rm -f "$spesh_log"
done
