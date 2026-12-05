#!/bin/sh
# p6-bench-instructions.sh OUT_DIR BASE HEAD RUNS: user-space instruction
# counts of the boxing benchmark (tools/bench/repr/p6-box-bench.nqp), one
# process per kind, on two prefixes (plan
# traces/llm/plans/2026-12-04-zig-p6-family-reprs.md, Global Constraints,
# "Boxing benchmark"; the method of p6-bench-control.md, section 4).
#   BASE and HEAD name prefixes under <MoarVM>/.superpowers/p6/.
# Per setting (nospesh: MVM_SPESH_DISABLE=1; spesh: MVM_SPESH_BLOCKING=1), per
# kind, RUNS runs a side, the sides alternating run by run:
#     taskset -c $PIN_CPU systemd-run --user --scope -q -p MemoryMax=10G \
#         timeout 900 perf stat -x, -e instructions:u,cycles:u -o <stem>.txt \
#         <nqp-m> tools/bench/repr/p6-box-bench.nqp <kind>
# with LD_LIBRARY_PATH=<prefix>/lib and none of the caller's MVM_*, RAKUDO_*,
# NQP_*, RAKU_*, PERL6* variables. The count is of the whole process: nqp's
# start, the kind's set-up and its loops. To show how much of it is the
# start, the "kind" `startup` is `nqp-m -e ''` measured the same way.
# Before every run the 1-minute load must be under 2.0 (polled every 10 s;
# logged in load.log). PIN_CPU (environment) defaults to 1, SETTINGS to
# "nospesh spesh".
# Output: <setting>-<kind>-<side>-<run>.txt (perf's lines), .out (the
# program's line), .err; settings.log; and instructions.tsv:
#   setting kind base_median base_min base_max head_median head_min head_max ratio
# over the RUNS counts of a side (ratio = head_median / base_median).
# p6-bench-instructions.sh --summarize OUT_DIR writes instructions.tsv again.
# Exit 0 when every run exits 0, 1 otherwise, 64 misuse.
summarize() {
    python3 - "$1" <<'PYTHON'
import glob, os, re, statistics, sys
out_dir = sys.argv[1]
counts = {}
kind_order = []
for path in sorted(glob.glob(os.path.join(out_dir, '*-*-*-*.txt'))):
    name_match = re.match(r'(nospesh|spesh)-(\w+)-(base|head)-(\d+)\.txt$', os.path.basename(path))
    if not name_match:
        continue
    setting, kind, side = name_match.group(1), name_match.group(2), name_match.group(3)
    for line in open(path):
        fields = line.split(',')
        if len(fields) > 2 and fields[2] == 'instructions:u':
            counts.setdefault((setting, kind), {}).setdefault(side, []).append(int(fields[0]))
            if kind not in kind_order:
                kind_order.append(kind)
rows = ['\t'.join(['setting', 'kind', 'base_median', 'base_min', 'base_max', 'head_median', 'head_min', 'head_max', 'ratio'])]
for setting in ('nospesh', 'spesh'):
    for kind in kind_order:
        sides = counts.get((setting, kind))
        if not sides or 'base' not in sides or 'head' not in sides:
            continue
        cells = [setting, kind]
        medians = {}
        for side in ('base', 'head'):
            medians[side] = statistics.median(sides[side])
            cells += ['%d' % medians[side], '%d' % min(sides[side]), '%d' % max(sides[side])]
        cells.append('%.5f' % (medians['head'] / medians['base']))
        rows.append('\t'.join(cells))
open(os.path.join(out_dir, 'instructions.tsv'), 'w').write('\n'.join(rows) + '\n')
print('\n'.join(rows))
PYTHON
}
if [ "$1" = --summarize ]; then
    [ -d "$2" ] || { echo "usage: p6-bench-instructions.sh --summarize OUT_DIR" >&2; exit 64; }
    summarize "$2"; exit $?
fi
out_dir=$1; base_name=$2; head_name=$3; runs_per_side=$4
case $out_dir in /*) ;; *) echo "usage: p6-bench-instructions.sh ABSOLUTE-OUT_DIR BASE HEAD RUNS" >&2; exit 64 ;; esac
case $runs_per_side in ''|*[!0-9]*|0) echo "RUNS must be a positive number" >&2; exit 64 ;; esac
[ "$base_name" != "$head_name" ] || [ "${P6_ALLOW_SAME_SIDE:-}" = 1 ] || { echo "BASE and HEAD are both $base_name; set P6_ALLOW_SAME_SIDE=1 for a control run against itself" >&2; exit 64; }
[ -e "$out_dir" ] && { echo "$out_dir exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
base_prefix=$moarvm_dir/.superpowers/p6/$base_name; head_prefix=$moarvm_dir/.superpowers/p6/$head_name
for prefix in "$base_prefix" "$head_prefix"; do
    [ -f "$prefix/lib/libmoar.so" ] || { echo "no $prefix/lib/libmoar.so" >&2; exit 64; }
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
    echo "base $base_name head $head_name runs_per_side $runs_per_side settings $settings"
    echo "pin_cpu $pin_cpu"
    echo "started $(date -Iseconds)"
    perf --version
    sha256sum "$base_prefix/lib/libmoar.so" "$head_prefix/lib/libmoar.so"
} > "$out_dir/settings.log"
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
failed_runs=0
for setting in $settings; do
    if [ "$setting" = nospesh ]; then spesh_variable="MVM_SPESH_DISABLE=1"; else spesh_variable="MVM_SPESH_BLOCKING=1"; fi
    for kind in $kinds; do
        run=1
        while [ "$run" -le "$runs_per_side" ]; do
            if [ $((run % 2)) = 1 ]; then side_order="base head"; else side_order="head base"; fi
            for side in $side_order; do
                if [ "$side" = base ]; then prefix=$base_prefix; else prefix=$head_prefix; fi
                until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 10 tail -f /dev/null; done
                stem=$out_dir/$setting-$kind-$side-$run
                echo "$(basename "$stem") load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/load.log"
                if [ "$kind" = startup ]; then
                    # shellcheck disable=SC2086
                    env $scrub LD_LIBRARY_PATH="$prefix/lib" "$spesh_variable" taskset -c "$pin_cpu" \
                        systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
                        perf stat -x, -e instructions:u,cycles:u -o "$stem.txt" "$nqp" -e '' > "$stem.out" 2> "$stem.err"
                else
                    # shellcheck disable=SC2086
                    env $scrub LD_LIBRARY_PATH="$prefix/lib" "$spesh_variable" taskset -c "$pin_cpu" \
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
    echo "p6-bench-instructions.sh: $setting done" >&2
done
[ "$failed_runs" = 0 ] || { echo "$failed_runs run(s) failed; no summary" >&2; exit 1; }
summarize "$out_dir"
