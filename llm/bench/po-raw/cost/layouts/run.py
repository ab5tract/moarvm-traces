#!/usr/bin/env python3
# run.py ABSOLUTE-OUT_DIR SETTING PROCESSES [--kinds=K,K] [--builds=B,B]:
# the P6opaque campaign's cost row, wall and RSS over eight layouts a side
# (Task 7; the P6 family's p6-bench-layouts-raw/run.py with the kinds, the
# builds and two measures changed), for one setting (nospesh:
# MVM_SPESH_DISABLE=1; spesh: MVM_SPESH_BLOCKING=1).
# One process per run of one kind:
#   taskset -c 1 systemd-run --user --scope -q -p MemoryMax=10G timeout 900
#       perf stat -x, -e cycles:u,instructions:u -o <file> COMMAND
# with LD_LIBRARY_PATH=<prefix>/lib, RAKUDO_NO_PRECOMPILATION=1 and none of
# the caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables or RAKULIB.
# COMMAND per kind (the kinds of po-raw/cost/instructions.sh):
#   attr_<t>_<bind|read>   nqp-m tools/bench/repr/p6-box-bench.nqp KIND
#   attr_o_*, autoviv_*, alloc
#                          nqp-m po-raw/cost/p6opaque-bench.nqp KIND
#   does, but              rakudo-m po-raw/cost/p6opaque-bench.raku KIND
#   startup_raku           rakudo-m -e ''
# The builds are the 16 of plan.tsv and the two unpadded ones (po-c-base,
# po-o-base). PROCESSES rounds; in a round every kind is run once on every
# build before the next kind; within a kind the control's nine and the
# head's nine alternate, the side that goes first alternates from round to
# round, and each side's list is rotated by the round and by the kind's
# place; the kinds' order is rotated by the round (as the P6 family's).
# Before every run the 1-minute load has to be under 2.0 (polled every 10 s).
# Output: runs.tsv, one line per process, written as it goes:
#   setting round kind build side seconds exit cycles instructions load wall maxrss_kb
# seconds is the kind's own timer (the line the program prints; empty for
# startup_raku), wall the process's elapsed time from the start of taskset
# to its end, maxrss_kb the largest resident set of the process tree
# (wait4's ru_maxrss, as tools/bench/timev.py reads it); and settings.log
# (arguments, start, the libraries' sha256).
import os, subprocess, sys, time
moarvm_dir = '/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM'
cost_dir = moarvm_dir + '/traces/llm/bench/po-raw/cost'
nqp = '/tmp/claude-1000/tune-zig-prefix/bin/nqp-m'
rakudo = '/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m'
out_dir, setting, processes = sys.argv[1], sys.argv[2], int(sys.argv[3])
kinds = ['attr_o_read', 'attr_o_bind', 'attr_i64_read', 'attr_s_bind', 'autoviv_obj', 'alloc', 'does', 'startup_raku']
control = ['po-c-base'] + ['po-c-lay%d' % number for number in range(1, 9)]
head = ['po-o-base'] + ['po-o-lay%d' % number for number in range(1, 9)]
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
def command_of(kind):
    if kind == 'startup_raku':
        return [rakudo, '-e', '']
    if kind in ('does', 'but'):
        return [rakudo, cost_dir + '/p6opaque-bench.raku', kind]
    if kind.startswith(('attr_o_', 'autoviv_')) or kind == 'alloc':
        return [nqp, cost_dir + '/p6opaque-bench.nqp', kind]
    if kind.startswith('attr_'):
        return [nqp, 'tools/bench/repr/p6-box-bench.nqp', kind]
    sys.exit('unknown kind ' + kind)
os.makedirs(out_dir)
environment = {name: value for name, value in os.environ.items()
               if not (name.startswith(('MVM_', 'RAKUDO_', 'NQP_', 'RAKU_', 'PERL6')) or name == 'RAKULIB')}
environment['MVM_SPESH_DISABLE' if setting == 'nospesh' else 'MVM_SPESH_BLOCKING'] = '1'
environment['RAKUDO_NO_PRECOMPILATION'] = '1'
with open(os.path.join(out_dir, 'settings.log'), 'w') as settings:
    settings.write('setting %s processes %d kinds %s pin_cpu 1\nstarted %s\n' % (setting, processes, ','.join(kinds), time.strftime('%Y-%m-%dT%H:%M:%S%z')))
    for build in control + head:
        settings.write(subprocess.run(['sha256sum', '%s/.superpowers/pb/%s/lib/libmoar.so' % (moarvm_dir, build)], capture_output=True, text=True).stdout)
def rotated(items, by):
    by %= len(items)
    return items[by:] + items[:by]
perf_file = os.path.join(out_dir, 'perf.txt')
stdout_file, stderr_file = os.path.join(out_dir, 'last.out'), os.path.join(out_dir, 'last.err')
failed = 0
with open(os.path.join(out_dir, 'runs.tsv'), 'w') as runs:
    runs.write('setting\tround\tkind\tbuild\tside\tseconds\texit\tcycles\tinstructions\tload\twall\tmaxrss_kb\n')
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
                environment['LD_LIBRARY_PATH'] = '%s/.superpowers/pb/%s/lib' % (moarvm_dir, build)
                command = ['taskset', '-c', '1', 'systemd-run', '--user', '--scope', '-q', '-p', 'MemoryMax=10G', 'timeout', '900',
                           'perf', 'stat', '-x,', '-e', 'cycles:u,instructions:u', '-o', perf_file] + command_of(kind)
                with open(stdout_file, 'w') as stdout_handle, open(stderr_file, 'w') as stderr_handle:
                    start = time.monotonic()
                    process = subprocess.Popen(command, cwd=moarvm_dir, env=environment, stdout=stdout_handle, stderr=stderr_handle)
                    _, wait_status, resource_usage = os.wait4(process.pid, 0)
                    wall = time.monotonic() - start
                process.returncode = returncode = os.waitstatus_to_exitcode(wait_status)
                maxrss = resource_usage.ru_maxrss
                stdout, stderr = open(stdout_file).read(), open(stderr_file).read()
                seconds = ''
                for line in stdout.splitlines():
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
                if returncode != 0 or stderr or (not seconds and kind != 'startup_raku'):
                    failed += 1
                    with open(os.path.join(out_dir, 'failures.log'), 'a') as failures:
                        failures.write('%s round %d %s %s exit %d\n%s\n%s\n' % (setting, round_number, kind, build, returncode, stdout, stderr))
                runs.write('\t'.join([setting, str(round_number), kind, build, 'control' if build in control else 'head', seconds, str(returncode),
                                      counts.get('cycles:u', ''), counts.get('instructions:u', ''), load, '%.4f' % wall, str(maxrss)]) + '\n')
                runs.flush()
with open(os.path.join(out_dir, 'settings.log'), 'a') as settings:
    settings.write('ended %s failed %d\n' % (time.strftime('%Y-%m-%dT%H:%M:%S%z'), failed))
sys.exit(1 if failed else 0)
