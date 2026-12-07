#!/bin/sh
# instructions.sh OUT_DIR RUNS PREFIX...: user-space instruction counts of a
# start of nqp and of Rakudo on each named prefix under
# <MoarVM>/.superpowers/pb/ (the method of pb-bench-instructions.sh, the
# kind `startup`, with Rakudo's start added).
# Per setting (nospesh: MVM_SPESH_DISABLE=1; spesh: MVM_SPESH_BLOCKING=1),
# per kind (nqp: the runner's nqp-m -e ''; rakudo: the Rakudo checkout's
# ./rakudo-m -e ''), RUNS runs a prefix; within a run number the prefixes go
# in the order given for odd run numbers and in reverse for even ones:
#     taskset -c $PIN_CPU systemd-run --user --scope -q -p MemoryMax=10G \
#         timeout 300 perf stat -x, -e instructions:u,cycles:u -o <stem>.txt <command>
# with LD_LIBRARY_PATH=<prefix>/lib and none of the caller's MVM_*, RAKUDO_*,
# NQP_*, RAKU_*, PERL6* variables. The count is of the whole process (and of
# rakudo-m's shell). Before every run the 1-minute load must be under 2.0
# (polled every 10 s; logged in load.log). PIN_CPU defaults to 1.
# Output: <setting>-<kind>-<prefix>-<run>.txt (perf's lines), .err, and
# instructions.tsv: setting kind prefix median min max runs, then for each
# pair of prefixes given (first and second, third and fourth) the ratio of
# the second's median to the first's.
# Before the runs a probe through each runner prints the libmoar.so it maps
# (probe.log); one outside the prefix stops the script with exit 4.
# Exit 0 when every run exits 0, 1 otherwise, 64 misuse.
out_dir=$1; runs_per_prefix=$2
[ $# -ge 3 ] || { echo "usage: instructions.sh OUT_DIR RUNS PREFIX..." >&2; exit 64; }
shift 2
prefix_names=$*
reversed_names=$(for name in $prefix_names; do echo "$name"; done | tac | tr '\n' ' ')
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
pin_cpu=${PIN_CPU:-1}
mkdir -p "$out_dir"
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
exit_status=0
# Each runner must map the prefix's libmoar, or the counts are another library's.
nqp_probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
raku_probe='say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]'
: > "$out_dir/probe.log"
for name in $prefix_names; do
  # shellcheck disable=SC2086
  nqp_maps=$(env $scrub LD_LIBRARY_PATH="$prefix_root/$name/lib" /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e "$nqp_probe" 2>&1)
  # shellcheck disable=SC2086
  raku_maps=$(cd "$rakudo_dir" && env $scrub LD_LIBRARY_PATH="$prefix_root/$name/lib" ./rakudo-m -e "$raku_probe" 2>&1)
  echo "$name nqp maps $nqp_maps; rakudo maps $raku_maps" >> "$out_dir/probe.log"
  [ "$nqp_maps" = "$prefix_root/$name/lib/libmoar.so" ] && [ "$raku_maps" = "$prefix_root/$name/lib/libmoar.so" ] || { echo "$name: a runner does not map the prefix's libmoar (probe.log)" >&2; exit 4; }
done
for setting in nospesh spesh; do
  case $setting in nospesh) setting_variable=MVM_SPESH_DISABLE=1 ;; spesh) setting_variable=MVM_SPESH_BLOCKING=1 ;; esac
  for kind in nqp rakudo; do
    run_number=1
    while [ "$run_number" -le "$runs_per_prefix" ]; do
      if [ $((run_number % 2)) = 1 ]; then ordered_names=$prefix_names; else ordered_names=$reversed_names; fi
      for name in $ordered_names; do
        until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 10 tail -f /dev/null; done
        echo "$(date '+%T') $setting $kind $name $run_number load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/load.log"
        stem=$out_dir/$setting-$kind-$name-$run_number
        # shellcheck disable=SC2086
        if [ $kind = nqp ]; then
          env $scrub LD_LIBRARY_PATH="$prefix_root/$name/lib" $setting_variable taskset -c "$pin_cpu" systemd-run --user --scope -q -p MemoryMax=10G \
            timeout 300 perf stat -x, -e instructions:u,cycles:u -o "$stem.txt" /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e '' > "$stem.err" 2>&1 || exit_status=1
        else
          (cd "$rakudo_dir" && env $scrub LD_LIBRARY_PATH="$prefix_root/$name/lib" $setting_variable taskset -c "$pin_cpu" systemd-run --user --scope -q -p MemoryMax=10G \
            timeout 300 perf stat -x, -e instructions:u,cycles:u -o "$stem.txt" ./rakudo-m -e '') > "$stem.err" 2>&1 || exit_status=1
        fi
      done
      run_number=$((run_number + 1))
    done
  done
done
python3 - "$out_dir" $prefix_names <<'PYTHON'
import glob, os, re, statistics, sys
out_dir, prefix_names = sys.argv[1], sys.argv[2:]
counts = {}
for path in sorted(glob.glob(os.path.join(out_dir, '*.txt'))):
    name_match = re.match(r'(nospesh|spesh)-(nqp|rakudo)-(.+)-(\d+)\.txt$', os.path.basename(path))
    if not name_match:
        continue
    for line in open(path):
        fields = line.split(',')
        if len(fields) > 2 and fields[2] == 'instructions:u':
            counts.setdefault(name_match.group(1, 2, 3), []).append(int(fields[0]))
rows = ['\t'.join(['setting', 'kind', 'prefix', 'median', 'min', 'max', 'runs'])]
for setting in ('nospesh', 'spesh'):
    for kind in ('nqp', 'rakudo'):
        for prefix_name in prefix_names:
            run_counts = counts.get((setting, kind, prefix_name))
            if run_counts:
                rows.append('\t'.join([setting, kind, prefix_name, '%d' % statistics.median(run_counts), '%d' % min(run_counts), '%d' % max(run_counts), '%d' % len(run_counts)]))
        for pair_index in range(0, len(prefix_names) - 1, 2):
            first, second = counts.get((setting, kind, prefix_names[pair_index])), counts.get((setting, kind, prefix_names[pair_index + 1]))
            if first and second:
                rows.append('\t'.join([setting, kind, '%s / %s' % (prefix_names[pair_index + 1], prefix_names[pair_index]),
                                       'ratio of medians %.5f' % (statistics.median(second) / statistics.median(first)),
                                       'spread of the first %.3f %%' % (100.0 * (max(first) - min(first)) / statistics.median(first)),
                                       'spread of the second %.3f %%' % (100.0 * (max(second) - min(second)) / statistics.median(second)), '']))
open(os.path.join(out_dir, 'instructions.tsv'), 'w').write('\n'.join(rows) + '\n')
print('\n'.join(rows))
PYTHON
exit $exit_status
