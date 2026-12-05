#!/usr/bin/env python3
# per-build.py RUNS_TSV...: the values analyse.py starts from, one line per
# setting, kind and build: the number of processes that exited 0, and the
# median, lowest and highest of the kind's timer (seconds), and the medians
# of the process's cycles and instructions. Written after the method was
# fixed, to show the per-layout values; it computes no statistic of its own.
import csv, statistics, sys
samples, order = {}, []
for path in sys.argv[1:]:
    for row in csv.DictReader(open(path), delimiter='\t'):
        if row['exit'] != '0':
            continue
        key = (row['setting'], row['kind'], row['build'])
        if key not in samples:
            samples[key] = {'seconds': [], 'cycles': [], 'instructions': []}
            order.append(key)
        for measure in samples[key]:
            if row[measure]:
                samples[key][measure].append(float(row[measure]))
print('\t'.join(['setting', 'kind', 'build', 'processes', 'seconds_median', 'seconds_lowest', 'seconds_highest', 'cycles_median', 'instructions_median']))
for key in sorted(order, key=lambda key: (key[0] != 'nospesh', key[1], key[2][3], key[2])):
    values = samples[key]
    print('\t'.join(list(key) + [str(len(values['seconds'])), '%.4f' % statistics.median(values['seconds']), '%.4f' % min(values['seconds']), '%.4f' % max(values['seconds']),
                                 '%d' % statistics.median(values['cycles']), '%d' % statistics.median(values['instructions'])]))
