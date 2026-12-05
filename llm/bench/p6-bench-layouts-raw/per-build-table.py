#!/usr/bin/env python3
# per-build-table.py PER_BUILD_TSV [--markdown]: per-build.py's medians of
# the kind's timer as one table, a row per build and a column per kind.
import csv, sys
rows = list(csv.DictReader(open(sys.argv[1]), delimiter='\t'))
kinds = ['attr_n32_bind', 'attr_n64_bind', 'attr_s_bind', 'attr_s_read', 'attr_i8_bind', 'attr_u64_bind', 'box_s', 'box_i']
table = {}
for row in rows:
    table.setdefault(row['build'], {})[row['kind']] = row['seconds_median']
builds = ['p6-c-base'] + ['p6-c-lay%d' % number for number in range(1, 9)] + ['p6-n-base'] + ['p6-n-lay%d' % number for number in range(1, 9)]
if '--markdown' in sys.argv:
    print('| build | ' + ' | '.join('`%s`' % kind for kind in kinds) + ' |')
    print('|---|' + '---:|' * len(kinds))
    for build in builds:
        print('| `%s` | ' % build + ' | '.join(table[build][kind][:5] for kind in kinds) + ' |')
else:
    print('\t'.join(['build'] + kinds))
    for build in builds:
        print('\t'.join([build] + [table[build][kind] for kind in kinds]))
