#!/usr/bin/env python3
# interim.py RUN_DIR: while a driver run is under way, the ratio per kind of
# the medians over the runs finished so far (not the driver's statistic,
# which is over round medians; for watching only).
import collections, glob, os, re, statistics, sys
values = collections.defaultdict(list)
for path in glob.glob(os.path.join(sys.argv[1], 'nospesh-r*-*.out')):
    side = re.search(r'-r\d+-(.*)-\d+\.out$', os.path.basename(path)).group(1)
    for line in open(path):
        fields = line.split()
        if len(fields) == 2:
            values[(fields[0], side)].append(float(fields[1]))
kinds = [line.split()[0] for line in open(os.path.join(sys.argv[1], 'nospesh-r1-base-1.out'))]
print('runs', {side: len(values[(kinds[0], side)]) for side in ('base', 'head')})
print(' '.join('%s %.3f' % (kind.replace('attr_', ''), statistics.median(values[(kind, 'head')]) / statistics.median(values[(kind, 'base')])) for kind in kinds))
