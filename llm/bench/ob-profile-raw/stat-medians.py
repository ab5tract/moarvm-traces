#!/usr/bin/env python3
# ob-profile-raw/stat-medians.py STAT.TSV: per prefix and case the median of
# each column of stat.sh's output, then (second table) the same less the
# 'none' case's median (the start-up), and the after/before ratio per pair
# (prefixes taken two by two in the order they first appear).
import sys, statistics as st, collections
rows = [l.rstrip('\n').split('\t') for l in open(sys.argv[1])]
head, rows = rows[0], rows[1:]
cols = head[3:]
data = collections.OrderedDict()
for r in rows:
    data.setdefault((r[0], r[1]), []).append([float(x) for x in r[3:]])
med = {k: [st.median(c) for c in zip(*v)] for k, v in data.items()}
prefixes = list(dict.fromkeys(k[0] for k in data)); cases = list(dict.fromkeys(k[1] for k in data))
print('median per prefix and case'); print('\t'.join(['prefix', 'case'] + cols))
for c in cases:
    for p in prefixes:
        print('\t'.join([p, c] + ['%.4f' % med[p, c][0]] + ['%d' % x for x in med[p, c][1:]]))
print('\nless start-up (the none case), and after/before'); print('\t'.join(['pair', 'case'] + cols))
for c in cases:
    if c == 'none': continue
    for b, a in zip(prefixes[0::2], prefixes[1::2]):
        net = lambda p: [med[p, c][0]] + [x - y for x, y in zip(med[p, c][1:], med[p, 'none'][1:])]
        nb, na = net(b), net(a)
        print('\t'.join(['%s/%s' % (a, b), c] + ['%+.2f%%' % (100 * (y / x - 1)) for x, y in zip(nb, na)]))
        print('\t'.join(['  per round or push, ' + b, c] + ['-'] + ['%.2f' % (x / (1e7 if 'pop' in c else 3e7)) for x in nb[1:]]))
        print('\t'.join(['  per round or push, ' + a, c] + ['-'] + ['%.2f' % (x / (1e7 if 'pop' in c else 3e7)) for x in na[1:]]))
