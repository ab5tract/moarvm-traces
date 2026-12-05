#!/bin/sh
# counters.sh OUT_DIR BASE HEAD RUNS KIND...: more hardware counters for a few
# kinds of the boxing benchmark without the specialiser, to say what kind of
# difference a wall-time difference between two builds is (more work, or the
# same work running slower). One process per kind and run, pinned to one CPU
# and interleaved as p6-bench-instructions.sh does it, under
#   perf stat -x, -e instructions:u,cycles:u,branches:u,branch-misses:u,
#       stalled-cycles-frontend:u,L1-icache-load-misses:u,iTLB-load-misses:u
# BASE and HEAD name prefixes under <MoarVM>/.superpowers/p6/. Before every
# run the 1-minute load has to be under 2.0. Writes
# OUT_DIR/<kind>-<side>-<run>.txt (perf's lines), .out, .err, load.log and
# counters.tsv: kind event base_median head_median ratio (medians over RUNS).
out_dir=$1; base_name=$2; head_name=$3; runs_per_side=$4
[ $# -ge 5 ] || { echo "usage: counters.sh ABSOLUTE-OUT_DIR BASE HEAD RUNS KIND..." >&2; exit 64; }
shift 4
case $out_dir in /*) ;; *) echo "OUT_DIR must be absolute" >&2; exit 64 ;; esac
[ -e "$out_dir" ] && { echo "$out_dir exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
nqp=${NQP:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
pin_cpu=${PIN_CPU:-1}
events=instructions:u,cycles:u,branches:u,branch-misses:u,stalled-cycles-frontend:u,L1-icache-load-misses:u,iTLB-load-misses:u
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
failed_runs=0
for kind in "$@"; do
    run=1
    while [ "$run" -le "$runs_per_side" ]; do
        if [ $((run % 2)) = 1 ]; then side_order="$base_name $head_name"; else side_order="$head_name $base_name"; fi
        for side_name in $side_order; do
            if [ "$side_name" = "$base_name" ]; then side=base; else side=head; fi
            until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 10 tail -f /dev/null; done
            stem=$out_dir/$kind-$side-$run
            echo "$(basename "$stem") load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/load.log"
            # shellcheck disable=SC2086
            env $scrub LD_LIBRARY_PATH="$moarvm_dir/.superpowers/p6/$side_name/lib" MVM_SPESH_DISABLE=1 taskset -c "$pin_cpu" \
                systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
                perf stat -x, -e $events -o "$stem.txt" "$nqp" tools/bench/repr/p6-box-bench.nqp "$kind" > "$stem.out" 2> "$stem.err"
            exit_status=$?
            if [ "$exit_status" != 0 ] || [ -s "$stem.err" ]; then echo "$(basename "$stem"): exit $exit_status" >&2; failed_runs=$((failed_runs + 1)); fi
        done
        run=$((run + 1))
    done
done
python3 - "$out_dir" <<'PYTHON'
import glob, os, re, statistics, sys
out_dir = sys.argv[1]
values = {}
for path in glob.glob(os.path.join(out_dir, '*-*-*.txt')):
    name_match = re.match(r'(.+)-(base|head)-(\d+)\.txt$', os.path.basename(path))
    if not name_match:
        continue
    for line in open(path):
        fields = line.strip().split(',')
        if len(fields) > 2 and fields[0].isdigit():
            values.setdefault((name_match.group(1), fields[2]), {}).setdefault(name_match.group(2), []).append(int(fields[0]))
rows = ['kind\tevent\tbase_median\thead_median\tratio']
for (kind, event), sides in sorted(values.items()):
    if 'base' in sides and 'head' in sides:
        base_median, head_median = statistics.median(sides['base']), statistics.median(sides['head'])
        rows.append('%s\t%s\t%d\t%d\t%s' % (kind, event, base_median, head_median, '%.4f' % (head_median / base_median) if base_median else 'n/a'))
open(os.path.join(out_dir, 'counters.tsv'), 'w').write('\n'.join(rows) + '\n')
print('\n'.join(rows))
PYTHON
[ "$failed_runs" = 0 ]
