#!/usr/bin/env python3
# summarise-census.py LOG.tsv...: the native-call census of
# census-instrumentation.py (MVM_KB4_CENSUS) in figures, per log and in total:
#   SIZEOF   calls, by REPR; how many at a sub-byte width (bits 1/2/4, which
#            answer 0 today: D12, OB83); the widths seen
#   BUILD    calls, by first vs rebuild (a rebuild is the leak of OB57)
#   COMPOSE  CStruct composes, by first vs recompose (a recompose is OB58);
#            the largest attribute count and size (the laid-out members of
#            OB39)
#   READ     CStruct deserialize_repr_data rows; the largest attribute,
#            child-object and size counts (the numbers OB48/OB55/OB59 trust)
import collections
import os
import sys

def summarise(title, lines):
    sizeof_by_repr = collections.Counter()
    sizeof_subbyte = 0
    sizeof_widths = collections.Counter()
    build = collections.Counter()
    compose = collections.Counter()
    compose_attrs_max = compose_size_max = 0
    read_rows = read_attrs_max = read_child_max = read_size_max = 0
    for line in lines:
        fields = line.rstrip('\n').split('\t')
        kind = fields[0]
        if kind == 'SIZEOF' and len(fields) >= 3:
            repr_name, bits = fields[1], int(fields[2])
            sizeof_by_repr[repr_name] += 1
            sizeof_widths[bits] += 1
            if bits in (1, 2, 4):
                sizeof_subbyte += 1
        elif kind == 'BUILD' and len(fields) >= 2:
            build[fields[1]] += 1
        elif kind == 'COMPOSE' and len(fields) >= 5:
            compose[fields[4]] += 1
            compose_attrs_max = max(compose_attrs_max, int(fields[2]))
            compose_size_max = max(compose_size_max, int(fields[3]))
        elif kind == 'READ' and len(fields) >= 5:
            read_rows += 1
            read_attrs_max = max(read_attrs_max, int(fields[2]))
            read_child_max = max(read_child_max, int(fields[3]))
            read_size_max = max(read_size_max, int(fields[4]))
    print('== %s' % title)
    print('  SIZEOF %d (%s); sub-byte (1/2/4 bits) %d; widths %s'
          % (sum(sizeof_by_repr.values()), dict(sizeof_by_repr), sizeof_subbyte,
             dict(sorted(sizeof_widths.items()))))
    print('  BUILD  first %d, rebuild %d' % (build['first'], build['rebuild']))
    print('  COMPOSE first %d, recompose %d; largest attrs %d, size %d'
          % (compose['first'], compose['recompose'], compose_attrs_max, compose_size_max))
    print('  READ   %d rows; largest attrs %d, child objs %d, size %d'
          % (read_rows, read_attrs_max, read_child_max, read_size_max))
    return [line for line in lines]

all_lines = []
for path in sys.argv[1:]:
    with open(path) as handle:
        lines = handle.readlines()
    all_lines += summarise(os.path.basename(path), lines)
if len(sys.argv) > 2:
    summarise('TOTAL', all_lines)
