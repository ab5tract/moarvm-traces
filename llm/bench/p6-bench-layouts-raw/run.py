#!/usr/bin/env python3
# run.py ABSOLUTE-OUT_DIR SETTING PROCESSES [--kinds=K,K] [--builds=B,B]:
# the many-layouts experiment's timed runs for one setting (nospesh:
# MVM_SPESH_DISABLE=1; spesh: MVM_SPESH_BLOCKING=1, as the driver's two).
# One process per run of one kind of tools/bench/repr/p6-box-bench.nqp:
#   taskset -c 1 systemd-run --user --scope -q -p MemoryMax=10G timeout 900
#       perf stat -x, -e cycles:u,instructions:u -o <file> <nqp-m> p6-box-bench.nqp KIND
# with LD_LIBRARY_PATH=<prefix>/lib and none of the caller's MVM_*,
# RAKUDO_*, NQP_*, RAKU_*, PERL6* variables.
# The builds are the 16 of plan.tsv and the two unpadded ones (p6-c-base,
# p6-n-base). PROCESSES rounds; in a round every kind is run once on every
# build before the next kind. Within a kind the builds are interleaved, not
# one side first: the control's nine and the head's nine alternate, the
# side that goes first alternates from round to round, and each side's list
# is rotated by the round and by the kind's place, so that no build keeps a
# place in the order. The kinds' order is rotated by the round.
# Before every run the 1-minute load has to be under 2.0 (polled every 10 s).
# Output: runs.tsv, one line per process, written as it goes:
#   setting round kind build side seconds exit cycles instructions load
# (seconds is the kind's own timer, the line the program prints), and
# settings.log (arguments, start, the libraries' sha256).
import os, subprocess, sys, time
moarvm_dir = '/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM'
raw_dir = moarvm_dir + '/traces/llm/bench/p6-bench-layouts-raw'
nqp = os.environ.get('NQP', '/tmp/claude-1000/tune-zig-prefix/bin/nqp-m')
out_dir, setting, processes = sys.argv[1], sys.argv[2], int(sys.argv[3])
kinds = ['attr_n32_bind', 'attr_n64_bind', 'attr_s_bind', 'attr_s_read', 'attr_i8_bind', 'attr_u64_bind', 'box_s', 'box_i']
control = ['p6-c-base'] + ['p6-c-lay%d' % number for number in range(1, 9)]
head = ['p6-n-base'] + ['p6-n-lay%d' % number for number in range(1, 9)]
for option in sys.argv[4:]:
    if option.startswith('--kinds='):
        kinds = option[len('--kinds='):].split(',')
    elif option.startswith('--builds='):
        chosen = option[len('--builds='):].split(',')
        control = [build for build in control if build in chosen]
        head = [build for build in head if build in chosen]
    else:
        sys.exit('unknown option ' + option)
if setting not in ('nospesh', 'spesh') or not out_dir.startswith('/') or os.path.exists(out_dir):
    sys.exit('usage: run.py ABSOLUTE-OUT_DIR nospesh|spesh PROCESSES (OUT_DIR must not exist)')
os.makedirs(out_dir)
environment = {name: value for name, value in os.environ.items()
               if not (name.startswith(('MVM_', 'RAKUDO_', 'NQP_', 'RAKU_', 'PERL6')) or name == 'RAKULIB')}
environment['MVM_SPESH_DISABLE' if setting == 'nospesh' else 'MVM_SPESH_BLOCKING'] = '1'
with open(os.path.join(out_dir, 'settings.log'), 'w') as settings:
    settings.write('setting %s processes %d kinds %s pin_cpu 1\nstarted %s\n' % (setting, processes, ','.join(kinds), time.strftime('%Y-%m-%dT%H:%M:%S%z')))
    for build in control + head:
        settings.write(subprocess.run(['sha256sum', '%s/.superpowers/p6/%s/lib/libmoar.so' % (moarvm_dir, build)], capture_output=True, text=True).stdout)
def rotated(items, by):
    by %= len(items)
    return items[by:] + items[:by]
perf_file = os.path.join(out_dir, 'perf.txt')
failed = 0
with open(os.path.join(out_dir, 'runs.tsv'), 'w') as runs:
    runs.write('setting\tround\tkind\tbuild\tside\tseconds\texit\tcycles\tinstructions\tload\n')
    for round_number in range(1, processes + 1):
        for kind_place, kind in enumerate(rotated(kinds, round_number - 1)):
            first, second = rotated(control, round_number + kind_place), rotated(head, round_number + kind_place)
            if round_number % 2 == 0:
                first, second = second, first
            order = [build for pair in zip(first, second) for build in pair]
            for build in order:
                while True:
                    load = open('/proc/loadavg').read().split()[0]
                    if float(load) < 2.0:
                        break
                    time.sleep(10)
                environment['LD_LIBRARY_PATH'] = '%s/.superpowers/p6/%s/lib' % (moarvm_dir, build)
                command = ['taskset', '-c', '1', 'systemd-run', '--user', '--scope', '-q', '-p', 'MemoryMax=10G', 'timeout', '900',
                           'perf', 'stat', '-x,', '-e', 'cycles:u,instructions:u', '-o', perf_file, nqp, 'tools/bench/repr/p6-box-bench.nqp', kind]
                result = subprocess.run(command, cwd=moarvm_dir, env=environment, capture_output=True, text=True)
                seconds = ''
                for line in result.stdout.splitlines():
                    fields = line.split()
                    if len(fields) == 2 and fields[0] == kind:
                        seconds = fields[1]
                counts = {}
                try:
                    for line in open(perf_file):
                        fields = line.strip().split(',')
                        if len(fields) > 2 and fields[2] in ('cycles:u', 'instructions:u'):
                            counts[fields[2]] = fields[0]
                except OSError:
                    pass
                if result.returncode != 0 or not seconds:
                    failed += 1
                    with open(os.path.join(out_dir, 'failures.log'), 'a') as failures:
                        failures.write('%s round %d %s %s exit %d\n%s\n%s\n' % (setting, round_number, kind, build, result.returncode, result.stdout, result.stderr))
                runs.write('\t'.join([setting, str(round_number), kind, build, 'control' if build in control else 'head', seconds, str(result.returncode),
                                      counts.get('cycles:u', ''), counts.get('instructions:u', ''), load]) + '\n')
                runs.flush()
with open(os.path.join(out_dir, 'settings.log'), 'a') as settings:
    settings.write('ended %s failed %d\n' % (time.strftime('%Y-%m-%dT%H:%M:%S%z'), failed))
sys.exit(1 if failed else 0)
