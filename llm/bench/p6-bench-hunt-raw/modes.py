#!/usr/bin/env python3
# modes.py OUT_DIR KIND RUNS EVENTS [option...]: one process per run of one kind
# of tools/bench/repr/p6-box-bench.nqp without the specialiser, on two (or
# more) prefixes, to see in which "mode" (fast or slow at equal instruction
# counts) each process is and what goes with it.
#   OUT_DIR  absolute, must not exist
#   KIND     a kind of the benchmark (attr_s_read, attr_n32_bind, ...)
#   RUNS     processes per side
#   EVENTS   comma-separated perf events, counted for the whole process with
#            `perf stat -x,` (keep the hardware events at or under what the
#            unit counts at once: the fifth field of perf's lines, the share
#            of the time the event was counted, is copied to the table and
#            must be 100.00)
# Options:
#   --sides=NAME,NAME   prefixes under <MoarVM>/.superpowers/p6/ (default
#                       p6-c-base,p6-n-base); the sides alternate run by run
#                       and the side that goes first alternates too
#   --thp-off           prctl(PR_SET_THP_DISABLE, 1) before the exec, so the
#                       process and its children get no transparent huge
#                       pages (no system setting is changed); /proc/PID/status
#                       of the measured process is saved to show it took
#   --no-aslr           run under `setarch -R` (address randomisation off for
#                       the process)
#   --env-pad=N         add an environment variable of N bytes (moves the
#                       stack's start)
#   --smaps             save /proc/PID/smaps of the measured process (large)
#   --record            `perf record -e cycles:u` instead of `perf stat`
#                       (EVENTS is ignored; writes <stem>.data)
# Every run is pinned to CPU 1 (PIN_CPU in the environment changes it) and is
#   taskset -c 1 systemd-run --user --scope -q -p MemoryMax=10G timeout 900 \
#       perf stat -x, -e EVENTS -o <stem>.txt <nqp-m> p6-box-bench.nqp KIND
# with LD_LIBRARY_PATH=<prefix>/lib, MVM_SPESH_DISABLE=1 and none of the
# caller's MVM_*, RAKUDO_*, NQP_*, RAKU_*, PERL6* variables, RAKULIB. Before
# every run the 1-minute load has to be under 2.0. About 0.7 s after the
# measured process (nqp-m) appears, its /proc/PID/maps, smaps_rollup and
# status are copied (one read each).
# Output: <side>-<run>.txt (perf), .out (the program's line), .err, .maps,
# .rollup, .status; load.log; runs.tsv:
#   side run seconds exit anon_huge_kb rss_kb thp_enabled <event>... coverage
# (coverage is the lowest fifth field over the run's events).
import ctypes, os, subprocess, sys, time

moarvm_dir = '/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM'
nqp = os.environ.get('NQP', '/tmp/claude-1000/tune-zig-prefix/bin/nqp-m')
pin_cpu = os.environ.get('PIN_CPU', '1')

def usage():
    sys.stderr.write('usage: modes.py ABSOLUTE-OUT_DIR KIND RUNS EVENTS [--sides=A,B] [--thp-off] [--no-aslr] [--env-pad=N] [--smaps] [--record]\n')
    sys.exit(64)

if len(sys.argv) < 5:
    usage()
out_dir, kind, runs_per_side, events = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
side_names = ['p6-c-base', 'p6-n-base']
thp_off = no_aslr = save_smaps = record = False
env_pad = 0
for option in sys.argv[5:]:
    if option.startswith('--sides='):
        side_names = option[len('--sides='):].split(',')
    elif option == '--thp-off':
        thp_off = True
    elif option == '--no-aslr':
        no_aslr = True
    elif option.startswith('--env-pad='):
        env_pad = int(option[len('--env-pad='):])
    elif option == '--smaps':
        save_smaps = True
    elif option == '--record':
        record = True
    else:
        usage()
if not out_dir.startswith('/') or os.path.exists(out_dir):
    sys.stderr.write('OUT_DIR must be absolute and must not exist\n')
    sys.exit(64)
os.makedirs(out_dir)

environment = {name: value for name, value in os.environ.items()
               if not (name.startswith(('MVM_', 'RAKUDO_', 'NQP_', 'RAKU_', 'PERL6')) or name == 'RAKULIB')}
environment['MVM_SPESH_DISABLE'] = '1'
if env_pad:
    environment['P6_HUNT_PAD'] = 'x' * env_pad

PR_SET_THP_DISABLE = 41
def before_exec():
    if thp_off:
        libc = ctypes.CDLL(None, use_errno=True)
        if libc.prctl(PR_SET_THP_DISABLE, 1, 0, 0, 0) != 0:
            os._exit(111)

def children_of(pid):
    found = []
    try:
        for task in os.listdir('/proc/%d/task' % pid):
            with open('/proc/%d/task/%s/children' % (pid, task)) as children_file:
                found += [int(child) for child in children_file.read().split()]
    except OSError:
        pass
    return found

def measured_process(root_pid):
    # The process whose name is nqp-m among the descendants of root_pid.
    pending = [root_pid]
    while pending:
        pid = pending.pop()
        try:
            with open('/proc/%d/comm' % pid) as comm_file:
                if comm_file.read().strip() == 'nqp-m':
                    return pid
        except OSError:
            continue
        pending += children_of(pid)
    return None

def copy_proc(pid, name, path):
    try:
        with open('/proc/%d/%s' % (pid, name)) as source:
            text = source.read()
        with open(path, 'w') as target:
            target.write(text)
        return text
    except OSError:
        return ''

def field_kb(text, label):
    for line in text.splitlines():
        if line.startswith(label + ':'):
            return line.split()[1]
    return ''

with open(os.path.join(out_dir, 'settings.log'), 'w') as settings:
    settings.write('kind %s runs_per_side %d events %s sides %s thp_off %s no_aslr %s env_pad %d record %s pin_cpu %s\n'
                   % (kind, runs_per_side, events, ','.join(side_names), thp_off, no_aslr, env_pad, record, pin_cpu))
    settings.write('started %s\n' % time.strftime('%Y-%m-%dT%H:%M:%S%z'))
    for side_name in side_names:
        settings.write(subprocess.run(['sha256sum', '%s/.superpowers/p6/%s/lib/libmoar.so' % (moarvm_dir, side_name)], capture_output=True, text=True).stdout)

event_names = [] if record else events.split(',')
rows = ['\t'.join(['side', 'run', 'seconds', 'exit', 'anon_huge_kb', 'rss_kb', 'thp_enabled'] + event_names + ['coverage'])]
failed_runs = 0
for run in range(1, runs_per_side + 1):
    order = side_names if run % 2 == 1 else list(reversed(side_names))
    for side_name in order:
        while float(open('/proc/loadavg').read().split()[0]) >= 2.0:
            time.sleep(10)
        stem = os.path.join(out_dir, '%s-%d' % (side_name, run))
        with open(os.path.join(out_dir, 'load.log'), 'a') as load_log:
            load_log.write('%s-%d load %s\n' % (side_name, run, open('/proc/loadavg').read().split()[0]))
        environment['LD_LIBRARY_PATH'] = '%s/.superpowers/p6/%s/lib' % (moarvm_dir, side_name)
        command = ['taskset', '-c', pin_cpu, 'systemd-run', '--user', '--scope', '-q', '-p', 'MemoryMax=10G', 'timeout', '900']
        if no_aslr:
            command += ['setarch', '-R']
        if record:
            command += ['perf', 'record', '-q', '-e', 'cycles:u', '-o', stem + '.data']
        else:
            command += ['perf', 'stat', '-x,', '-e', events, '-o', stem + '.txt']
        command += [nqp, 'tools/bench/repr/p6-box-bench.nqp', kind]
        with open(stem + '.out', 'w') as out_file, open(stem + '.err', 'w') as err_file:
            process = subprocess.Popen(command, cwd=moarvm_dir, env=environment, stdout=out_file, stderr=err_file, preexec_fn=before_exec)
            measured_pid = None
            deadline = time.time() + 10
            while measured_pid is None and process.poll() is None and time.time() < deadline:
                measured_pid = measured_process(process.pid)
                if measured_pid is None:
                    time.sleep(0.02)
            rollup = status = ''
            if measured_pid is not None:
                time.sleep(0.7)
                copy_proc(measured_pid, 'maps', stem + '.maps')
                rollup = copy_proc(measured_pid, 'smaps_rollup', stem + '.rollup')
                status = copy_proc(measured_pid, 'status', stem + '.status')
                if save_smaps:
                    copy_proc(measured_pid, 'smaps', stem + '.smaps')
            exit_status = process.wait()
        seconds = ''
        for line in open(stem + '.out'):
            fields = line.split()
            if len(fields) == 2 and fields[0] == kind:
                seconds = fields[1]
        counts, coverage = {}, []
        if not record and os.path.exists(stem + '.txt'):
            for line in open(stem + '.txt'):
                fields = line.strip().split(',')
                if len(fields) > 4 and fields[2] in event_names:
                    counts[fields[2]] = fields[0]
                    if fields[4]:
                        coverage.append(float(fields[4]))
        if exit_status != 0 or not seconds or os.path.getsize(stem + '.err') > 0:
            failed_runs += 1
        rows.append('\t'.join([side_name, str(run), seconds, str(exit_status), field_kb(rollup, 'AnonHugePages'), field_kb(rollup, 'Rss'),
                               field_kb(status, 'THP_enabled')] + [counts.get(name, '') for name in event_names] + ['%.2f' % min(coverage) if coverage else '']))
        with open(os.path.join(out_dir, 'runs.tsv'), 'w') as table:
            table.write('\n'.join(rows) + '\n')
print('\n'.join(rows))
sys.exit(1 if failed_runs else 0)
