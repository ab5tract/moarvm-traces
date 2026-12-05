#!/usr/bin/env python3
# counters-table.py GROUPS_TSV_KIND_1 GROUPS_TSV_KIND_2: the two kinds'
# tables of groups.py side by side as a Markdown table: per event the
# control's and the head's count per iteration (medians over the group's 16
# processes a side), head minus control per iteration, and the rank
# correlation of the event with cycles among the head's processes. cycles is
# given once, as the median over all eight groups' medians.
import csv, statistics, sys
tables = []
for path in sys.argv[1:3]:
    rows = list(csv.DictReader(open(path), delimiter='\t'))
    tables.append(rows)
def cell(value):
    value = float(value)
    return '%.1f' % value if abs(value) >= 10 else ('%.2f' % value if abs(value) >= 0.1 else '%.4f' % value)
print('| event | control | head | head - control | rho, head | control | head | head - control | rho, head |')
print('|---|---:|---:|---:|---:|---:|---:|---:|---:|')
cycles_cells = []
for rows in tables:
    control = statistics.median(float(row['control_per_iteration']) for row in rows if row['event'] == 'cycles:u')
    head = statistics.median(float(row['head_per_iteration']) for row in rows if row['event'] == 'cycles:u')
    cycles_cells += ['%.1f' % control, '%.1f' % head, '%+.1f' % (head - control), '']
print('| cycles:u (median of the 8 groups) | ' + ' | '.join(cycles_cells) + ' |')
events = [row['event'] for row in tables[0] if row['event'] not in ('seconds', 'cycles:u', 'instructions:u')]
for event in events:
    cells = []
    for rows in tables:
        row = [row for row in rows if row['event'] == event][0]
        control, head = float(row['control_per_iteration']), float(row['head_per_iteration'])
        difference = head - control
        cells += [cell(control), cell(head), ('%+.1f' % difference if abs(difference) >= 0.95 else '%+.2f' % difference if abs(difference) >= 0.005 else '%+.4f' % difference), row['head_rho_with_cycles']]
    print('| `%s` | ' % event.replace(':u', '') + ' | '.join(cells) + ' |')
