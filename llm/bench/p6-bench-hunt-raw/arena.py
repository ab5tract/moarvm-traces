#!/usr/bin/env python3
# arena.py KIND HUNT_DIR: does the time of a process go with where its
# allocator's 1 GiB arena was mapped? With address randomisation off the
# arena ([anon:mimalloc], placed by the allocator's own random numbers at a
# multiple of 256 MiB) is the only mapping that differs between processes.
# Over the survey, the eight counter groups, the trial without address
# randomisation and the two with a larger environment of KIND under
# HUNT_DIR (control and head, 200 processes a side): per side, the number of
# processes, and for each of the bits 28..39 of the arena's base the median
# cycles of the processes with the bit clear and set, and their ratio.
import csv, glob, os, statistics, sys
kind, hunt_dir = sys.argv[1], sys.argv[2]
directories = [d for d in sorted(glob.glob(os.path.join(hunt_dir, '*'))) if os.path.isfile(os.path.join(d, 'runs.tsv'))
               and (os.path.basename(d) == {'attr_s_read': 'a-s-read', 'attr_n32_bind': 'a-n32-bind'}[kind]
                    or (os.path.basename(d).endswith(kind) and os.path.basename(d).startswith(('g-', 'noaslr-', 'pad'))))]
samples = {}
for directory in directories:
    for row in csv.DictReader(open(os.path.join(directory, 'runs.tsv')), delimiter='\t'):
        if row['exit'] != '0' or not row.get('cycles:u'):
            continue
        arena_base = None
        for line in open(os.path.join(directory, '%s-%s.maps' % (row['side'], row['run']))):
            fields = line.split()
            if len(fields) > 5 and fields[5] == '[anon:mimalloc]':
                low, high = [int(part, 16) for part in fields[0].split('-')]
                if high - low == 1 << 30:
                    arena_base = low
        if arena_base is not None:
            samples.setdefault(row['side'], []).append((arena_base, float(row['cycles:u'])))
print('directories: ' + ' '.join(os.path.basename(d) for d in directories))
print('side\tbit\tprocesses_clear\tprocesses_set\tmedian_cycles_clear\tmedian_cycles_set\tset_over_clear')
for side, pairs in samples.items():
    print('%s\tall\t%d\t\t%.4g\t\t' % (side, len(pairs), statistics.median(c for _, c in pairs)))
    for bit in range(28, 40):
        clear = [c for a, c in pairs if not a >> bit & 1]
        set_ = [c for a, c in pairs if a >> bit & 1]
        if clear and set_:
            print('%s\t%d\t%d\t%d\t%.4g\t%.4g\t%.4f' % (side, bit, len(clear), len(set_), statistics.median(clear), statistics.median(set_), statistics.median(set_) / statistics.median(clear)))
