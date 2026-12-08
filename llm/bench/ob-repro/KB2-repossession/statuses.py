#!/usr/bin/env python3
# statuses.py SUMMARY.tsv...: the exit statuses of run.sh's summaries as one
# table: a line per case, a column per prefix, "<exit status with the
# specialiser>/<without>"; "-" where a prefix has no run of the case.
import collections
import sys

table = collections.OrderedDict()
prefixes = []
for path in sys.argv[1:]:
    for line in open(path):
        fields = line.rstrip('\n').split('\t')
        if fields[0] == 'prefix':
            continue
        prefix, setting, case, status = fields[:4]
        if prefix not in prefixes:
            prefixes.append(prefix)
        table.setdefault(case, {}).setdefault(prefix, {})[setting] = status
print('\t'.join(['case'] + prefixes))
for case, row in table.items():
    print('\t'.join([case] + ['%s/%s' % (row.get(prefix, {}).get('spesh', '-'), row.get(prefix, {}).get('nospesh', '-'))
                              for prefix in prefixes]))
