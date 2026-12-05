#!/bin/sh
# p6-bench-driver.sh BASE HEAD ROUNDS: the boxing benchmark of the P6 family
# campaign (tools/bench/repr/p6-box-bench.nqp) on two prefixes, interleaved.
#   BASE and HEAD name prefixes under <MoarVM>/.superpowers/p6/ (Task 2:
#   p6-c-base against itself; Task 5: p6-c-base against p6-n-base).
# Two settings, one after the other: nospesh (MVM_SPESH_DISABLE=1) and spesh
# (MVM_SPESH_BLOCKING=1). In each, ROUNDS rounds; a round is RUNS runs of the
# program per side (environment, default 5), the sides alternating run by run
# and the side that goes first alternating round by round. Before every run
# the 1-minute load has to be under 2.0 (polled every 10 s); it is logged.
# Every run is under `systemd-run --user --scope -q -p MemoryMax=10G` and
# `timeout 900`, with LD_LIBRARY_PATH=<prefix>/lib and none of the caller's
# MVM_*, RAKUDO_*, NQP_*, RAKU_* and PERL6* variables.
# Every run is pinned to one logical CPU with `taskset -c $PIN_CPU`
# (environment, default 1; PIN_CPU=none runs unpinned). The cores of this
# machine do not have the same top speed (amd_pstate_prefcore_ranking 216 for
# CPU 1 down to 166), and an unpinned run lands on whichever is free: the
# same kind then ranged over 10 to 26 percent from run to run, pinned over 5
# to 10 percent (p6-bench-control.md; p6-bench-raw/pin-try). The pin is in
# settings.log.
# Output, under OUT_ROOT (environment; default p6-bench-raw/<BASE>-<HEAD>
# beside this script; must not exist):
#   <setting>-r<round>-<side>-<run>.out   the program's lines, "<kind> <seconds>"
#   load.log                              the load before each run
#   settings.log                          the arguments, RUNS, PIN_CPU, the
#                                         prefixes' libmoar checksums
#   summary.tsv                           per setting and kind:
#       setting kind base_median base_min base_max base_spread
#                    head_median head_min head_max head_spread ratio
#     A round's value for a side is the median of its RUNS runs; median, min
#     and max are over the rounds' values; spread is (max - min) / median;
#     ratio is head_median / base_median.
# SETTINGS (environment, default "nospesh spesh") and KINDS (default all)
# narrow a run; NQP names the runner's nqp-m.
# BASE equal to HEAD is refused (exit 64) unless P6_ALLOW_SAME_SIDE=1 is in the
# environment: a control run against itself is asked for, never an accident.
# p6-bench-driver.sh --summarize OUT_ROOT writes summary.tsv again from the
# .out files of a finished run and prints it.
# Exit 0 when every run exits 0 and prints every kind, 1 otherwise, 64 misuse.
case $1 in --help|-h) sed -n '2,/^# Exit/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;; esac

summarize() {
    python3 - "$1" <<'EOF'
import glob, os, re, statistics, sys
out_root = sys.argv[1]
# values[setting][kind][side][round] = [seconds of each run]
values = {}
kind_order = []
for path in sorted(glob.glob(os.path.join(out_root, '*-r*-*-*.out'))):
    name_match = re.match(r'(\w+)-r(\d+)-(base|head)-(\d+)\.out$', os.path.basename(path))
    if not name_match:
        continue
    setting, round_number, side = name_match.group(1), int(name_match.group(2)), name_match.group(3)
    for line in open(path):
        fields = line.split()
        if len(fields) != 2:
            continue
        kind, seconds = fields[0], float(fields[1])
        if kind not in kind_order:
            kind_order.append(kind)
        values.setdefault(setting, {}).setdefault(kind, {}).setdefault(side, {}).setdefault(round_number, []).append(seconds)
header = ['setting', 'kind', 'base_median', 'base_min', 'base_max', 'base_spread',
          'head_median', 'head_min', 'head_max', 'head_spread', 'ratio']
rows = ['\t'.join(header)]
for setting in ('nospesh', 'spesh'):
    for kind in kind_order:
        sides = values.get(setting, {}).get(kind)
        if not sides or 'base' not in sides or 'head' not in sides:
            continue
        cells = [setting, kind]
        side_medians = {}
        for side in ('base', 'head'):
            round_medians = [statistics.median(runs) for _, runs in sorted(sides[side].items())]
            side_median = statistics.median(round_medians)
            side_medians[side] = side_median
            cells += ['%.4f' % side_median, '%.4f' % min(round_medians), '%.4f' % max(round_medians),
                      '%.4f' % ((max(round_medians) - min(round_medians)) / side_median)]
        cells.append('%.4f' % (side_medians['head'] / side_medians['base']))
        rows.append('\t'.join(cells))
open(os.path.join(out_root, 'summary.tsv'), 'w').write('\n'.join(rows) + '\n')
print('\n'.join(rows))
EOF
}

if [ "$1" = --summarize ]; then
    [ -d "$2" ] || { echo "usage: p6-bench-driver.sh --summarize OUT_ROOT" >&2; exit 64; }
    summarize "$2"
    exit $?
fi

base_name=$1; head_name=$2; rounds=$3
{ [ -n "$base_name" ] && [ -n "$head_name" ] && [ -n "$rounds" ]; } || { echo "usage: p6-bench-driver.sh BASE HEAD ROUNDS" >&2; exit 64; }
case $rounds in *[!0-9]*|0) echo "ROUNDS must be a positive number, not $rounds" >&2; exit 64 ;; esac
runs_per_round=${RUNS:-5}
case $runs_per_round in ''|*[!0-9]*|0) echo "RUNS must be a positive number, not $runs_per_round" >&2; exit 64 ;; esac
[ "$base_name" != "$head_name" ] || [ "${P6_ALLOW_SAME_SIDE:-}" = 1 ] || { echo "BASE and HEAD are both $base_name; set P6_ALLOW_SAME_SIDE=1 for a control run against itself" >&2; exit 64; }
script_dir=$(cd "$(dirname "$0")" && pwd)
out_root=${OUT_ROOT:-$script_dir/p6-bench-raw/$base_name-$head_name}
[ -e "$out_root" ] && { echo "$out_root exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
base_prefix=$moarvm_dir/.superpowers/p6/$base_name; head_prefix=$moarvm_dir/.superpowers/p6/$head_name
for prefix in "$base_prefix" "$head_prefix"; do
    [ -f "$prefix/lib/libmoar.so" ] || { echo "no $prefix/lib/libmoar.so" >&2; exit 64; }
done
nqp=${NQP:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
[ -x "$nqp" ] || { echo "$nqp is not executable" >&2; exit 64; }
settings=${SETTINGS:-nospesh spesh}
pin_cpu=${PIN_CPU:-1}
if [ "$pin_cpu" = none ]; then
    pin_command=""
else
    case $pin_cpu in ''|*[!0-9]*) echo "PIN_CPU must be a CPU number or none, not $pin_cpu" >&2; exit 64 ;; esac
    taskset -c "$pin_cpu" true 2>/dev/null || { echo "cannot pin to CPU $pin_cpu" >&2; exit 64; }
    pin_command="taskset -c $pin_cpu"
fi
for setting in $settings; do
    case $setting in nospesh|spesh) ;; *) echo "SETTINGS holds $setting; the settings are nospesh and spesh" >&2; exit 64 ;; esac
done
mkdir -p "$out_root"
cd "$moarvm_dir" || exit 1
{
    echo "base $base_name head $head_name rounds $rounds runs_per_round $runs_per_round settings $settings kinds ${KINDS:-all}"
    echo "pin_cpu $pin_cpu"
    echo "started $(date -Iseconds)"
    sha256sum "$base_prefix/lib/libmoar.so" "$head_prefix/lib/libmoar.so"
} > "$out_root/settings.log"

# The caller's variables that could change what a run does, as `-u NAME`
# arguments for env.
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')

failed_runs=0
kind_count=
for setting in $settings; do
    if [ "$setting" = nospesh ]; then spesh_variable="MVM_SPESH_DISABLE=1"; else spesh_variable="MVM_SPESH_BLOCKING=1"; fi
    round=1
    while [ "$round" -le "$rounds" ]; do
        if [ $((round % 2)) = 1 ]; then side_order="base head"; else side_order="head base"; fi
        run=1
        while [ "$run" -le "$runs_per_round" ]; do
            for side in $side_order; do
                if [ "$side" = base ]; then prefix=$base_prefix; else prefix=$head_prefix; fi
                until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 10; done
                stem=$out_root/$setting-r$round-$side-$run
                echo "$(basename "$stem") load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_root/load.log"
                # shellcheck disable=SC2086
                env $scrub LD_LIBRARY_PATH="$prefix/lib" "$spesh_variable" $pin_command \
                    systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
                    "$nqp" tools/bench/repr/p6-box-bench.nqp $KINDS > "$stem.out" 2> "$stem.err"
                exit_status=$?
                line_count=$(wc -l < "$stem.out" | tr -d ' ')
                [ -n "$kind_count" ] || kind_count=$line_count
                if [ "$exit_status" != 0 ] || [ -s "$stem.err" ] || [ "$line_count" != "$kind_count" ] || [ "$line_count" = 0 ]; then
                    echo "$(basename "$stem"): exit $exit_status, $line_count lines (the first run printed $kind_count); see $stem.err" >&2
                    failed_runs=$((failed_runs + 1))
                fi
            done
            run=$((run + 1))
        done
        echo "p6-bench-driver.sh: $setting round $round of $rounds done" >&2
        round=$((round + 1))
    done
done
[ "$failed_runs" = 0 ] || { echo "$failed_runs run(s) failed; no summary" >&2; exit 1; }
summarize "$out_root"
