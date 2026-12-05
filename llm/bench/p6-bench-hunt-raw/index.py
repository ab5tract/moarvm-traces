#!/usr/bin/env python3
# index.py HUNT_DIR: one line per modes.py directory under HUNT_DIR: name,
# when its first and last run started (the modification times of load.log's
# neighbours are not kept by a copy, so: the times of the first and last
# perf output in the scratch directory), kind, sides, processes a side that
# exited 0 and that did not, the range of the 1-minute load before the runs,
# the lowest value of perf's coverage field, and the options.
import csv, glob, os, sys, time
hunt_dir = sys.argv[1]
print('\t'.join(['directory', 'first_run_ended', 'last_run_ended', 'kind', 'sides', 'processes_a_side_exit_0', 'not_exit_0', 'load_lowest', 'load_highest', 'lowest_coverage', 'options', 'events']))
entries = []
for runs_path in glob.glob(os.path.join(hunt_dir, '*', 'runs.tsv')):
    directory = os.path.dirname(runs_path)
    rows = list(csv.DictReader(open(runs_path), delimiter='\t'))
    settings = open(os.path.join(directory, 'settings.log')).read().split()
    setting = dict(zip(settings[0::2], settings[1::2]))
    outputs = sorted(glob.glob(os.path.join(directory, '*.out')), key=os.path.getmtime)
    loads = [float(line.split()[-1]) for line in open(os.path.join(directory, 'load.log'))]
    sides = setting['sides'].split(',')
    good = [sum(1 for row in rows if row['side'] == side and row['exit'] == '0') for side in sides]
    coverages = [float(row['coverage']) for row in rows if row.get('coverage')]
    options = ' '.join(name for name, flag in (('thp-off', setting['thp_off'] == 'True'), ('no-aslr', setting['no_aslr'] == 'True'), ('env-pad=' + setting['env_pad'], setting['env_pad'] != '0'), ('record', setting['record'] == 'True')) if flag) or '-'
    entries.append((os.path.getmtime(outputs[0]), '\t'.join([os.path.basename(directory), time.strftime('%H:%M:%S', time.localtime(os.path.getmtime(outputs[0]))), time.strftime('%H:%M:%S', time.localtime(os.path.getmtime(outputs[-1]))), setting['kind'], ' '.join(sides), '/'.join(str(count) for count in good), str(sum(1 for row in rows if row['exit'] != '0')), '%.2f' % min(loads), '%.2f' % max(loads), ('%.2f' % min(coverages)) if coverages else '-', options, setting['events']])))
for _, line in sorted(entries):
    print(line)
