#!/usr/bin/env python3
# histogram.py ITERATIONS BIN RUN_DIR...: the cycles per iteration of every
# process of the modes.py directories given, per side, as counts per bin of
# BIN cycles (the label is the bin's lower edge), with each side's count,
# median, lowest and highest.
import csv, os, statistics, sys
iterations, bin_width = int(sys.argv[1]), float(sys.argv[2])
values = {}
for directory in sys.argv[3:]:
    for row in csv.DictReader(open(os.path.join(directory, 'runs.tsv')), delimiter='\t'):
        if row['exit'] == '0' and row.get('cycles:u'):
            values.setdefault(row['side'], []).append(float(row['cycles:u']) / iterations)
sides = sorted(values)
bins = sorted({int(v // bin_width) for side in sides for v in values[side]})
print('cycles_per_iteration\t' + '\t'.join(sides))
for b in range(bins[0], bins[-1] + 1):
    print('%g\t%s' % (b * bin_width, '\t'.join(str(sum(1 for v in values[side] if int(v // bin_width) == b)) for side in sides)))
for label, function in (('processes', len), ('median', statistics.median), ('lowest', min), ('highest', max)):
    print('%s\t%s' % (label, '\t'.join('%.4g' % function(values[side]) for side in sides)))
