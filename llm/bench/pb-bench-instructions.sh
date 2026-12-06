#!/bin/sh
# pb-bench-instructions.sh OUT_DIR RUNS PREFIX...: user-space instruction
# counts of the boxing benchmark (tools/bench/repr/p6-box-bench.nqp), one
# process per kind, on each named prefix of the ported-bugs interlude
# (p6-bench-instructions.sh with any number of prefixes; the plan's Task 1
# Step 2 measures the start alone, Task 5 Step 7 the start and the tip).
#   PREFIX names a directory under <MoarVM>/.superpowers/pb/.
# Per setting (nospesh: MVM_SPESH_DISABLE=1; spesh: MVM_SPESH_BLOCKING=1), per
# kind, RUNS runs a prefix; within a run number the prefixes go in the order
# given for odd run numbers and in reverse for even ones:
#     taskset -c $PIN_CPU systemd-run --user --scope -q -p MemoryMax=10G \
#         timeout 900 perf stat -x, -e instructions:u,cycles:u -o <stem>.txt \
#         <nqp-m> tools/bench/repr/p6-box-bench.nqp <kind>
# with LD_LIBRARY_PATH=<prefix>/lib and none of the caller's MVM_*, RAKUDO_*,
# NQP_*, RAKU_*, PERL6* variables. The count is of the whole process: nqp's
# start, the kind's set-up and its loops; the "kind" `startup` is `nqp-m -e
# ''` measured the same way. Before every run the 1-minute load must be
# under 2.0 (polled every 10 s; logged in load.log). PIN_CPU (environment)
# defaults to 1, SETTINGS to "nospesh spesh".
# Output: <setting>-<kind>-<prefix>-<run>.txt (perf's lines), .out (the
# program's line), .err; settings.log; and instructions.tsv:
#   setting kind prefix median min max
# pb-bench-instructions.sh --summarize OUT_DIR writes instructions.tsv again.
# Exit 0 when every run exits 0, 1 otherwise, 64 misuse.
summarize() {
    python3 - "$1" <<'PYTHON'
import glob, os, re, statistics, sys
out_dir = sys.argv[1]
counts = {}
kind_order, prefix_order = [], []
for path in sorted(glob.glob(os.path.join(out_dir, '*.txt'))):
    name_match = re.match(r'(nospesh|spesh)-(\w+)-(pb[\w]+-[\w]+)-(\d+)\.txt$', os.path.basename(path))
    if not name_match:
        continue
    setting, kind, prefix_name = name_match.group(1), name_match.group(2), name_match.group(3)
    for line in open(path):
        fields = line.split(',')
        if len(fields) > 2 and fields[2] == 'instructions:u':
            counts.setdefault((setting, kind, prefix_name), []).append(int(fields[0]))
            if kind not in kind_order:
                kind_order.append(kind)
            if prefix_name not in prefix_order:
                prefix_order.append(prefix_name)
rows = ['\t'.join(['setting', 'kind', 'prefix', 'median', 'min', 'max', 'runs'])]
for setting in ('nospesh', 'spesh'):
    for kind in kind_order:
        for prefix_name in prefix_order:
            run_counts = counts.get((setting, kind, prefix_name))
            if not run_counts:
                continue
            rows.append('\t'.join([setting, kind, prefix_name, '%d' % statistics.median(run_counts), '%d' % min(run_counts), '%d' % max(run_counts), '%d' % len(run_counts)]))
open(os.path.join(out_dir, 'instructions.tsv'), 'w').write('\n'.join(rows) + '\n')
print('\n'.join(rows))
PYTHON
}
if [ "$1" = --summarize ]; then
    [ -d "$2" ] || { echo "usage: pb-bench-instructions.sh --summarize OUT_DIR" >&2; exit 64; }
    summarize "$2"; exit $?
fi
out_dir=$1; runs_per_prefix=$2
[ $# -ge 3 ] || { echo "usage: pb-bench-instructions.sh ABSOLUTE-OUT_DIR RUNS PREFIX..." >&2; exit 64; }
shift 2
case $out_dir in /*) ;; *) echo "usage: pb-bench-instructions.sh ABSOLUTE-OUT_DIR RUNS PREFIX..." >&2; exit 64 ;; esac
case $runs_per_prefix in ''|*[!0-9]*|0) echo "RUNS must be a positive number" >&2; exit 64 ;; esac
[ -e "$out_dir" ] && { echo "$out_dir exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
forward_order=$*
reverse_order=
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
    reverse_order="$prefix_name $reverse_order"
done
nqp=${NQP:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
[ -x "$nqp" ] || { echo "$nqp is not executable" >&2; exit 64; }
pin_cpu=${PIN_CPU:-1}
settings=${SETTINGS:-nospesh spesh}
kinds="startup box_i unbox_i box_u unbox_u box_n unbox_n box_s unbox_s"
for attribute_type in i8 i16 i32 i64 u8 u16 u32 u64 n32 n64 s; do kinds="$kinds attr_${attribute_type}_bind attr_${attribute_type}_read"; done
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
{
    echo "prefixes $forward_order runs_per_prefix $runs_per_prefix settings $settings"
    echo "pin_cpu $pin_cpu"
    echo "started $(date -Iseconds)"
    perf --version
    for prefix_name in "$@"; do sha256sum "$prefix_root/$prefix_name/lib/libmoar.so"; done
} > "$out_dir/settings.log"
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
failed_runs=0
for setting in $settings; do
    if [ "$setting" = nospesh ]; then spesh_variable="MVM_SPESH_DISABLE=1"; else spesh_variable="MVM_SPESH_BLOCKING=1"; fi
    for kind in $kinds; do
        run=1
        while [ "$run" -le "$runs_per_prefix" ]; do
            if [ $((run % 2)) = 1 ]; then prefix_order=$forward_order; else prefix_order=$reverse_order; fi
            for prefix_name in $prefix_order; do
                until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 10 tail -f /dev/null; done
                stem=$out_dir/$setting-$kind-$prefix_name-$run
                echo "$(basename "$stem") load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/load.log"
                if [ "$kind" = startup ]; then
                    # shellcheck disable=SC2086
                    env $scrub LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" "$spesh_variable" taskset -c "$pin_cpu" \
                        systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
                        perf stat -x, -e instructions:u,cycles:u -o "$stem.txt" "$nqp" -e '' > "$stem.out" 2> "$stem.err"
                else
                    # shellcheck disable=SC2086
                    env $scrub LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" "$spesh_variable" taskset -c "$pin_cpu" \
                        systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
                        perf stat -x, -e instructions:u,cycles:u -o "$stem.txt" "$nqp" tools/bench/repr/p6-box-bench.nqp "$kind" > "$stem.out" 2> "$stem.err"
                fi
                exit_status=$?
                if [ "$exit_status" != 0 ] || [ -s "$stem.err" ]; then
                    echo "$(basename "$stem"): exit $exit_status; see $stem.err" >&2
                    failed_runs=$((failed_runs + 1))
                fi
            done
            run=$((run + 1))
        done
    done
    echo "pb-bench-instructions.sh: $setting done" >&2
done
[ "$failed_runs" = 0 ] || { echo "$failed_runs run(s) failed; no summary" >&2; exit 1; }
summarize "$out_dir"
