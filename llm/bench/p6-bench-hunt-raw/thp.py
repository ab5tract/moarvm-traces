#!/usr/bin/env python3
# thp.py RUN_DIR...: per modes.py directory and side, AnonHugePages (kB,
# from /proc/PID/smaps_rollup about 0.7 s into the run): lowest, median,
# highest; the page faults per process likewise when they were counted; and
# the rank correlation of AnonHugePages with the process's cycles.
import csv, os, statistics, sys
def ranks(values):
    order = sorted(range(len(values)), key=lambda index: values[index])
    result = [0.0] * len(values)
    position = 0
    while position < len(order):
        end = position
        while end + 1 < len(order) and values[order[end + 1]] == values[order[position]]:
            end += 1
        for index in order[position:end + 1]:
            result[index] = (position + end) / 2.0
        position = end + 1
    return result
def spearman(first, second):
    a, b = ranks(first), ranks(second)
    mean_a, mean_b = statistics.mean(a), statistics.mean(b)
    denominator = (sum((x - mean_a) ** 2 for x in a) * sum((y - mean_b) ** 2 for y in b)) ** 0.5
    return sum((x - mean_a) * (y - mean_b) for x, y in zip(a, b)) / denominator if denominator else float('nan')
print('directory\tside\tprocesses\tanon_huge_kb_lowest\tmedian\thighest\tpage_faults_lowest\tmedian\thighest\trho_anon_huge_with_cycles')
for directory in sys.argv[1:]:
    rows = [row for row in csv.DictReader(open(os.path.join(directory, 'runs.tsv')), delimiter='\t') if row['exit'] == '0']
    for side in sorted({row['side'] for row in rows}):
        own = [row for row in rows if row['side'] == side]
        huge = [int(row['anon_huge_kb']) for row in own]
        faults = [int(float(row['page-faults:u'])) for row in own] if 'page-faults:u' in own[0] else []
        fault_cells = [str(min(faults)), '%d' % statistics.median(faults), str(max(faults))] if faults else ['-', '-', '-']
        print('\t'.join([os.path.basename(directory), side, str(len(own)), str(min(huge)), '%d' % statistics.median(huge), str(max(huge))] + fault_cells + ['%.2f' % spearman(huge, [float(row['cycles:u']) for row in own])]))
