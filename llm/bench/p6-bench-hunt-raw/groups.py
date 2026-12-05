#!/usr/bin/env python3
# groups.py ITERATIONS RUN_DIR...: per run directory of modes.py (runs.tsv),
# per event: each side's median count, the count per iteration of the kind's
# loop (median / ITERATIONS), head over control, and within each side the
# rank correlation (Spearman) between a process's cycles and its count of
# the event: what goes with a slow process of one build. The first side of
# the table is taken as the control. Also the lowest coverage in the
# directory. Tab-separated, to standard output.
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
            result[index] = (position + end) / 2 + 1
        position = end + 1
    return result

def spearman(first, second):
    if len(first) < 3 or len(set(first)) < 2 or len(set(second)) < 2:
        return float('nan')
    first_ranks, second_ranks = ranks(first), ranks(second)
    first_mean, second_mean = statistics.mean(first_ranks), statistics.mean(second_ranks)
    numerator = sum((a - first_mean) * (b - second_mean) for a, b in zip(first_ranks, second_ranks))
    denominator = (sum((a - first_mean) ** 2 for a in first_ranks) * sum((b - second_mean) ** 2 for b in second_ranks)) ** 0.5
    return numerator / denominator

iterations = int(sys.argv[1])
print('\t'.join(['directory', 'event', 'control_median', 'head_median', 'head_over_control', 'control_per_iteration', 'head_per_iteration',
                 'control_rho_with_cycles', 'head_rho_with_cycles', 'runs_control', 'runs_head', 'lowest_coverage']))
for directory in sys.argv[2:]:
    with open(os.path.join(directory, 'runs.tsv')) as table:
        rows = [row for row in csv.DictReader(table, delimiter='\t') if row['seconds'] and row['exit'] == '0']
    sides = []
    for row in rows:
        if row['side'] not in sides:
            sides.append(row['side'])
    fixed = ('side', 'run', 'seconds', 'exit', 'anon_huge_kb', 'rss_kb', 'thp_enabled', 'coverage')
    events = ['seconds'] + [name for name in rows[0] if name not in fixed]
    coverage = min(float(row['coverage']) for row in rows if row['coverage'])
    by_side = {side: [row for row in rows if row['side'] == side] for side in sides}
    for event in events:
        medians, rhos = [], []
        for side in sides[:2]:
            counts = [float(row[event]) for row in by_side[side]]
            cycles = [float(row['cycles:u']) for row in by_side[side]]
            medians.append(statistics.median(counts))
            rhos.append(spearman(cycles, counts))
        scale = 1 if event == 'seconds' else iterations
        print('\t'.join([os.path.basename(directory.rstrip('/')), event, '%.6g' % medians[0], '%.6g' % medians[1],
                         '%.4f' % (medians[1] / medians[0]) if medians[0] else 'n/a',
                         '%.4f' % (medians[0] / scale), '%.4f' % (medians[1] / scale), '%.2f' % rhos[0], '%.2f' % rhos[1],
                         str(len(by_side[sides[0]])), str(len(by_side[sides[1]])), '%.2f' % coverage]))
