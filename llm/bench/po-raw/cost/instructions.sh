#!/bin/sh
# po-raw/cost/instructions.sh OUT_DIR RUNS: user-space instruction counts per
# kind of the P6opaque campaign's cost row (plan Task 7 Step 2; spec 4.1),
# from p6-bench-instructions.sh (the P6 family's driver): one process per
# kind, the control and the head alternating run by run, spesh off and on.
#   control po-c-base  -Dzig-reprs=VMArray,P6int,P6num,P6str (P6opaque in C)
#   head    po-o-base  the same plus P6opaque (Zig)
# and for the kind alloc_small the pair po-c-nsml / po-o-nsml, the same two
# selections with -Dnursery-size=524288 ("short-lived allocation on a small
# nursery").
# Kinds:
#   startup_nqp          nqp-m -e ''
#   startup_raku         rakudo-m -e '' (the in-tree rakudo-m)
#   attr_<t>_<bind|read> tools/bench/repr/p6-box-bench.nqp, for t in i8 i16
#                        i32 i64 u8 u16 u32 u64 n32 n64 s (the P6 family's
#                        attribute kinds: one P6opaque object, an attribute
#                        of each native width)
#   attr_o_bind, attr_o_read, autoviv_type, autoviv_obj, alloc
#                        po-raw/cost/p6opaque-bench.nqp
#   alloc_small          p6opaque-bench.nqp alloc on the -nsml pair
#   does, but            po-raw/cost/p6opaque-bench.raku
# Each run:
#   env LD_LIBRARY_PATH=<prefix>/lib <setting> RAKUDO_NO_PRECOMPILATION=1 \
#       taskset -c $PIN_CPU systemd-run --user --scope -q -p MemoryMax=10G \
#       timeout 900 perf stat -x, -e instructions:u,cycles:u -o <stem>.txt COMMAND
# with none of the caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables
# or RAKULIB. Settings: nospesh (MVM_SPESH_DISABLE=1), spesh
# (MVM_SPESH_BLOCKING=1). Before every run the 1-minute load must be under
# 2.0 (polled every 10 s; load.log). PIN_CPU defaults to 1, SETTINGS to
# "nospesh spesh", KINDS to all of the above.
# Output: <setting>-<kind>-<side>-<run>.txt (perf), .out, .err; settings.log;
# instructions.tsv:
#   setting kind base_median base_min base_max head_median head_min head_max ratio
# Exit 0 when every run exits 0 with an empty stderr, 1 otherwise, 64 misuse.
# instructions.sh --summarize OUT_DIR writes instructions.tsv again.
summarize() {
    python3 - "$1" <<'PYTHON'
import glob, os, re, statistics, sys
out_dir = sys.argv[1]
counts = {}
kind_order = []
for path in sorted(glob.glob(os.path.join(out_dir, '*.txt'))):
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
    [ -d "$2" ] || { echo "usage: instructions.sh --summarize OUT_DIR" >&2; exit 64; }
    summarize "$2"; exit $?
fi
ulimit -c 0
out_dir=$1; runs_per_side=$2
case $out_dir in /*) ;; *) echo "usage: instructions.sh ABSOLUTE-OUT_DIR RUNS" >&2; exit 64 ;; esac
case $runs_per_side in ''|*[!0-9]*|0) echo "RUNS must be a positive number" >&2; exit 64 ;; esac
[ -e "$out_dir" ] && { echo "$out_dir exists" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
cost_dir=$moarvm_dir/traces/llm/bench/po-raw/cost
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
rakudo=/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m
for prefix in po-c-base po-o-base po-c-nsml po-o-nsml; do
    [ -f "$prefix_root/$prefix/lib/libmoar.so" ] || { echo "no $prefix_root/$prefix/lib/libmoar.so" >&2; exit 64; }
done
[ -x "$nqp" ] || { echo "$nqp is not executable" >&2; exit 64; }
pin_cpu=${PIN_CPU:-1}
settings=${SETTINGS:-nospesh spesh}
all_kinds="startup_nqp startup_raku"
for attribute_type in i8 i16 i32 i64 u8 u16 u32 u64 n32 n64 s; do all_kinds="$all_kinds attr_${attribute_type}_bind attr_${attribute_type}_read"; done
all_kinds="$all_kinds attr_o_bind attr_o_read autoviv_type autoviv_obj alloc alloc_small does but"
kinds=${KINDS:-$all_kinds}
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
{
    echo "runs_per_side $runs_per_side settings $settings pin_cpu $pin_cpu"
    echo "kinds $kinds"
    echo "started $(date -Iseconds); MoarVM $(git rev-parse --short HEAD); $(git diff --stat -- build | tail -1)"
    perf --version
    for prefix in po-c-base po-o-base po-c-nsml po-o-nsml; do sha256sum "$prefix_root/$prefix/lib/libmoar.so"; done
} > "$out_dir/settings.log"
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
failed_runs=0
for setting in $settings; do
    if [ "$setting" = nospesh ]; then spesh_variable="MVM_SPESH_DISABLE=1"; else spesh_variable="MVM_SPESH_BLOCKING=1"; fi
    for kind in $kinds; do
        case $kind in
            alloc_small) base_prefix=$prefix_root/po-c-nsml; head_prefix=$prefix_root/po-o-nsml ;;
            *) base_prefix=$prefix_root/po-c-base; head_prefix=$prefix_root/po-o-base ;;
        esac
        case $kind in
            startup_nqp) set -- "$nqp" -e '' ;;
            startup_raku) set -- "$rakudo" -e '' ;;
            attr_o_*|autoviv_*|alloc) set -- "$nqp" "$cost_dir/p6opaque-bench.nqp" "$kind" ;;
            alloc_small) set -- "$nqp" "$cost_dir/p6opaque-bench.nqp" alloc ;;
            attr_*) set -- "$nqp" tools/bench/repr/p6-box-bench.nqp "$kind" ;;
            does|but) set -- "$rakudo" "$cost_dir/p6opaque-bench.raku" "$kind" ;;
            *) echo "unknown kind $kind" >&2; exit 64 ;;
        esac
        run=1
        while [ "$run" -le "$runs_per_side" ]; do
            if [ $((run % 2)) = 1 ]; then side_order="base head"; else side_order="head base"; fi
            for side in $side_order; do
                if [ "$side" = base ]; then prefix=$base_prefix; else prefix=$head_prefix; fi
                until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 10 tail -f /dev/null; done
                stem=$out_dir/$setting-$kind-$side-$run
                echo "$(basename "$stem") load $(cut -d' ' -f1 /proc/loadavg) prefix $(basename "$prefix")" >> "$out_dir/load.log"
                # shellcheck disable=SC2086
                env $scrub LD_LIBRARY_PATH="$prefix/lib" "$spesh_variable" RAKUDO_NO_PRECOMPILATION=1 taskset -c "$pin_cpu" \
                    systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
                    perf stat -x, -e instructions:u,cycles:u -o "$stem.txt" "$@" > "$stem.out" 2> "$stem.err"
                exit_status=$?
                if [ "$exit_status" != 0 ] || [ -s "$stem.err" ]; then
                    echo "$(basename "$stem"): exit $exit_status; see $stem.err" >&2
                    failed_runs=$((failed_runs + 1))
                fi
            done
            run=$((run + 1))
        done
    done
    echo "instructions.sh: $setting done" >&2
done
echo "ended $(date -Iseconds) failed_runs $failed_runs" >> "$out_dir/settings.log"
summarize "$out_dir"
[ "$failed_runs" = 0 ] || { echo "$failed_runs run(s) failed" >&2; exit 1; }
