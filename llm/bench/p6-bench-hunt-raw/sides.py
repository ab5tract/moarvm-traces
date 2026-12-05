#!/usr/bin/env python3
# sides.py ITERATIONS RUN_DIR...: per modes.py directory, side and event,
# the median over the side's processes per iteration, the range of
# AnonHugePages (kB, from /proc/PID/smaps_rollup about 0.7 s into the run)
# and the processes' sorted cycles per iteration. Works for any number of
# sides.
import csv, os, statistics, sys
iterations = int(sys.argv[1])
for directory in sys.argv[2:]:
    rows = [row for row in csv.DictReader(open(os.path.join(directory, 'runs.tsv')), delimiter='\t') if row['exit'] == '0']
    events = [name for name in rows[0] if ':u' in name]
    sides = []
    for row in rows:
        if row['side'] not in sides:
            sides.append(row['side'])
    print('directory\tside\tprocesses\tseconds\t' + '\t'.join(events) + '\tlowest_coverage\tanon_huge_kb_lowest_median_highest\tsorted_cycles_per_iteration')
    for side in sides:
        own = [row for row in rows if row['side'] == side]
        print('\t'.join([os.path.basename(directory), side, str(len(own)), '%.3f' % statistics.median(float(row['seconds']) for row in own)]
                        + ['%.4f' % (statistics.median(float(row[name]) for row in own) / iterations) for name in events]
                        + ['%.2f' % min(float(row['coverage']) for row in own), '%d %d %d' % (min(int(row['anon_huge_kb']) for row in own), statistics.median(int(row['anon_huge_kb']) for row in own), max(int(row['anon_huge_kb']) for row in own)), ' '.join('%.0f' % (float(row['cycles:u']) / iterations) for row in sorted(own, key=lambda row: float(row['cycles:u'])))]))
