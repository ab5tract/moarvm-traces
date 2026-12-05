#!/usr/bin/env python3
# analyze.py RAW_DIR: the spectest A/B of the P6 family campaign (Task 5,
# Step 6), from the files p6-spectest-driver.sh leaves in RAW_DIR
# (run<N>-<side>.time from tools/bench/timev.py, run<N>-<side>.log, the
# harness's output). Per run: wall, peak RSS, user and system time (of the
# whole `make`, from the .time file), the harness's own cusr and csys, the
# exit status, the Files/Tests line, the result, and every failing file with
# its failed tests and every file with a TODO-passed test. Then per side the
# median, min-max and spread ((max - min) / median) of wall, RSS, user and
# system time, and the head/base ratios of the medians. Prints to standard
# output.
import os, re, statistics, sys
raw_dir = sys.argv[1]
def seconds_of(text):
    parts = text.split(':')
    return float(parts[-1]) + 60 * float(parts[-2]) + (3600 * float(parts[0]) if len(parts) == 3 else 0)
def summary_of(log_text):
    report_start = log_text.find('Test Summary Report')
    report = log_text[report_start:] if report_start >= 0 else ''
    todo_files, failures = [], []
    current_file = None
    for line in report.split('\n'):
        file_match = re.match(r'^(t/\S+)\s+\(Wstat: (\d+)(?: \([^)]*\))? Tests: (\d+) Failed: (\d+)\)', line)
        if file_match:
            current_file = file_match.groups()
            if current_file[1] != '0' or current_file[3] != '0':
                failures.append(line.strip())
            continue
        if current_file and 'TODO passed' in line:
            todo_files.append(current_file[0])
        if current_file and (line.strip().startswith('Failed test') or 'Non-zero exit status' in line or 'Parse errors' in line):
            failures.append('  ' + line.strip())
    return sorted(set(todo_files)), failures
runs = []
for file_name in sorted(os.listdir(raw_dir)):
    name_match = re.match(r'run(\d+)-(base|head)\.time$', file_name)
    if not name_match:
        continue
    run_number, side = int(name_match.group(1)), name_match.group(2)
    time_text = open(os.path.join(raw_dir, file_name)).read()
    log_text = open(os.path.join(raw_dir, 'run%d-%s.log' % (run_number, side)), errors='replace').read()
    files_line = re.search(r'^(Files=\d+, Tests=\d+.*)$', log_text, re.M)
    harness_times = re.search(r'\+ ([\d.]+) cusr\s+([\d.]+) csys', files_line.group(1)) if files_line else None
    result_line = re.search(r'^Result: (\S+)', log_text, re.M)
    todo_files, failures = summary_of(log_text)
    runs.append({
        'run': run_number, 'side': side,
        'wall': seconds_of(re.search(r'Elapsed \(wall clock\) time \(h:mm:ss or m:ss\): (\S+)', time_text).group(1)),
        'rss': int(re.search(r'Maximum resident set size \(kbytes\): (\d+)', time_text).group(1)),
        'user': float(re.search(r'User time \(seconds\): ([\d.]+)', time_text).group(1)),
        'system': float(re.search(r'System time \(seconds\): ([\d.]+)', time_text).group(1)),
        'exit': re.search(r'Exit status: (\d+)', time_text).group(1),
        'cusr': harness_times.group(1) if harness_times else '?', 'csys': harness_times.group(2) if harness_times else '?',
        'files': files_line.group(1) if files_line else '?', 'result': result_line.group(1) if result_line else '?',
        'all_successful': 'All tests successful.' in log_text,
        'todo': todo_files, 'failures': failures,
    })
runs.sort(key=lambda run: run['run'])
print('## per run')
print('run\tside\texit\twall_s\trss_kB\tuser_s\tsystem_s\tharness_cusr\tharness_csys\tresult\tall_successful\ttodo_passed_files\tfailing_lines')
for run in runs:
    print('\t'.join(str(cell) for cell in [run['run'], run['side'], run['exit'], '%.2f' % run['wall'], run['rss'], '%.2f' % run['user'],
                                           '%.2f' % run['system'], run['cusr'], run['csys'], run['result'], run['all_successful'],
                                           len(run['todo']), len(run['failures'])]))
    print('  ' + run['files'])
    for failure in run['failures']:
        print('  FAIL ' + failure)
    for todo_file in run['todo']:
        print('  TODO-passed ' + todo_file)
print()
print('## per side')
medians = {}
for side in ('base', 'head'):
    side_runs = [run for run in runs if run['side'] == side]
    medians[side] = {}
    for measure in ('wall', 'rss', 'user', 'system'):
        values = [run[measure] for run in side_runs]
        median = statistics.median(values)
        medians[side][measure] = median
        print('%s %s: %s median %.2f min %.2f max %.2f spread %.4f' % (side, measure, ' '.join('%.2f' % value for value in values), median, min(values), max(values), (max(values) - min(values)) / median))
print()
print('## head/base, ratio of medians')
for measure in ('wall', 'rss', 'user', 'system'):
    print('%s %.3f' % (measure, medians['head'][measure] / medians['base'][measure]))
print()
print('## in run order (system time rising?)')
print(' '.join('%d:%s:wall=%.2f:sys=%.2f:user=%.2f' % (run['run'], run['side'], run['wall'], run['system'], run['user']) for run in runs))
