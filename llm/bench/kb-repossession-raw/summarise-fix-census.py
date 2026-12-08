#!/usr/bin/env python3
# summarise-fix-census.py LOG.tsv...: the counts of census logs written by
# the instrumentation of fix-instrumentation.py (the line kinds ROW, ST and
# BODY are described there). Prints, per log and then for all logs together:
#   the entries that name an STable, per REPR and outcome (ROW);
#   the repossessed STables whose row was read, per REPR and outcome (ST);
#   every distinct refused entry or STable, with its count;
#   the calls of P6opaque's allocate_replaced_body, and how many of them
#   read past the source or write past the new block (BODY).
# A log may be gzip-compressed (.gz).
import collections
import gzip
import re
import sys

def lines_of(path):
    opener = gzip.open if path.endswith('.gz') else open
    with opener(path, 'rt', errors='replace') as handle:
        for line in handle:
            yield line.rstrip('\n')

def summarise(name, paths):
    rows = collections.Counter(); stables = collections.Counter(); refused = collections.Counter()
    bodies = 0; bodies_reading_past = 0; bodies_writing_past = 0; other_lines = 0
    for path in paths:
        for line in lines_of(path):
            fields = line.split('\t')
            if fields[0] == 'ROW' and len(fields) == 4:
                rows[(fields[1], fields[3])] += 1
                if fields[3] != 'taken':
                    refused[('ROW', fields[1], fields[2], fields[3])] += 1
            elif fields[0] == 'ST' and len(fields) == 4:
                stables[(fields[1], fields[3])] += 1
                if fields[3].startswith('refused'):
                    refused[('ST', fields[1], fields[2], fields[3])] += 1
            elif fields[0] == 'BODY':
                bodies += 1
                values = dict(re.findall(r'(\w+)=(\S+)', line))
                bodies_reading_past += int(values.get('reads_past_source', '0')) > 0
                bodies_writing_past += int(values.get('writes_past_new_block', '0')) > 0
            else:
                other_lines += 1
    print('== %s' % name)
    print('entries that name an STable (ROW): %d' % sum(rows.values()))
    for (repr_name, outcome), count in sorted(rows.items()):
        print('    %-14s %-15s %d' % (repr_name, outcome, count))
    print('repossessed STables whose row was read (ST): %d' % sum(stables.values()))
    for (repr_name, outcome), count in sorted(stables.items()):
        print('    %-14s %-15s %d' % (repr_name, outcome, count))
    print('refused: %d' % sum(refused.values()))
    for (kind, repr_name, debug_name, outcome), count in sorted(refused.items()):
        print('    %s %s %s %s: %d' % (kind, repr_name, debug_name, outcome, count))
    print('allocate_replaced_body calls (BODY): %d, reading past the source: %d, writing past the new block: %d'
          % (bodies, bodies_reading_past, bodies_writing_past))
    if other_lines:
        print('lines of no known kind: %d' % other_lines)

paths = sys.argv[1:]
for path in paths:
    summarise(path, [path])
if len(paths) > 1:
    summarise('all %d logs together' % len(paths), paths)
