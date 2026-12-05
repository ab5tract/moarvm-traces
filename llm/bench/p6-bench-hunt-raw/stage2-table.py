#!/usr/bin/env python3
# stage2-table.py LABEL=RUN_DIR...: the no-specialiser ratios (other side's
# median over the control's, from each RUN_DIR's summary.tsv) of several
# driver runs side by side, per kind, as a Markdown table, with the bar of
# the gate (bar.py: the larger of 0.02 and the control-against-itself
# spread in p6-bench-raw/p6-c-base-p6-c-base). A ratio above 1 + bar is
# marked "^", one below 1 - bar "v". The last rows count them and give each
# run's largest and smallest ratio.
import csv, os, sys
bench_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
def rows_of(directory):
    with open(os.path.join(directory, 'summary.tsv')) as summary_file:
        return [row for row in csv.DictReader(summary_file, delimiter='\t') if row['setting'] == 'nospesh']
bar = {}
for row in rows_of(os.path.join(bench_dir, 'p6-bench-raw', 'p6-c-base-p6-c-base')):
    bar[row['kind']] = max(0.02, float(row['base_spread']), float(row['head_spread']))
labels, ratios = [], []
for argument in sys.argv[1:]:
    label, directory = argument.split('=', 1)
    labels.append(label)
    ratios.append({row['kind']: float(row['ratio']) for row in rows_of(directory)})
kinds = [row['kind'] for row in rows_of(sys.argv[1].split('=', 1)[1])]
print('| kind | bar | ' + ' | '.join(labels) + ' |')
print('|---|---:|' + '---:|' * len(labels))
above, below = [0] * len(labels), [0] * len(labels)
for kind in kinds:
    cells = []
    for index, table in enumerate(ratios):
        ratio = table[kind]
        mark = ''
        if ratio > 1 + bar[kind]:
            mark = ' ^'; above[index] += 1
        elif ratio < 1 - bar[kind]:
            mark = ' v'; below[index] += 1
        cells.append('%.4f%s' % (ratio, mark))
    print('| `%s` | %.4f | %s |' % (kind, bar[kind], ' | '.join(cells)))
print('| kinds above the bar | | ' + ' | '.join(str(count) for count in above) + ' |')
print('| kinds below the bar | | ' + ' | '.join(str(count) for count in below) + ' |')
print('| largest ratio | | ' + ' | '.join('%.4f' % max(table.values()) for table in ratios) + ' |')
print('| smallest ratio | | ' + ' | '.join('%.4f' % min(table.values()) for table in ratios) + ' |')
