#!/usr/bin/env python3
"""instructions-summary.py OUT_DIR BEFORE AFTER: pb-bench-instructions.sh's
summary (its own pattern takes only prefix names that start with "pb", so it
left kbt-zz out of instructions.tsv) for any two prefix names, and the
comparison of pb-evidence.md section 11: per setting and kind the median,
minimum and maximum of each side, the ratio of the medians, the difference
per iteration (the kind's iteration count from p6-box-bench.nqp's table, given
below as in pb-evidence.md), and whether the two ranges overlap. Writes
OUT_DIR/instructions-all.tsv and prints the comparison as a TSV."""
import glob, os, re, statistics, sys

out_dir, before, after = sys.argv[1:4]
iterations = {'box_i': 25e6, 'unbox_i': 50e6, 'box_u': 25e6, 'unbox_u': 50e6, 'box_n': 50e6, 'unbox_n': 80e6,
              'box_s': 50e6, 'unbox_s': 75e6, 'attr_i8_bind': 75e6, 'attr_i8_read': 75e6, 'attr_i16_bind': 62e6,
              'attr_i16_read': 62e6, 'attr_i32_bind': 58e6, 'attr_i32_read': 58e6, 'attr_i64_bind': 45e6,
              'attr_i64_read': 45e6, 'attr_u8_bind': 50e6, 'attr_u8_read': 50e6, 'attr_u16_bind': 40e6,
              'attr_u16_read': 40e6, 'attr_u32_bind': 33e6, 'attr_u32_read': 33e6, 'attr_u64_bind': 32e6,
              'attr_u64_read': 32e6, 'attr_n32_bind': 29e6, 'attr_n32_read': 29e6, 'attr_n64_bind': 28e6,
              'attr_n64_read': 28e6, 'attr_s_bind': 50e6, 'attr_s_read': 50e6}
counts, kinds = {}, []
for path in sorted(glob.glob(os.path.join(out_dir, '*.txt'))):
    match = re.match(r'(nospesh|spesh)-(\w+)-([a-z0-9]+-[a-z0-9]+)-(\d+)\.txt$', os.path.basename(path))
    if not match:
        continue
    setting, kind, prefix = match.group(1), match.group(2), match.group(3)
    for line in open(path):
        fields = line.split(',')
        if len(fields) > 2 and fields[2] == 'instructions:u':
            counts.setdefault((setting, kind, prefix), []).append(int(fields[0]))
            if kind not in kinds:
                kinds.append(kind)
kinds.sort(key=lambda kind: (kind != 'startup', list(iterations).index(kind) if kind in iterations else -1))
with open(os.path.join(out_dir, 'instructions-all.tsv'), 'w') as summary:
    summary.write('setting\tkind\tprefix\tmedian\tmin\tmax\truns\n')
    for (setting, kind, prefix), values in sorted(counts.items()):
        summary.write('%s\t%s\t%s\t%d\t%d\t%d\t%d\n' % (setting, kind, prefix, statistics.median(values), min(values), max(values), len(values)))
print('setting\tkind\t%s median\t%s median\tratio\tper iteration\tranges' % (before, after))
for setting in ('spesh', 'nospesh'):
    for kind in kinds:
        first, second = counts.get((setting, kind, before)), counts.get((setting, kind, after))
        if not first or not second:
            print('%s\t%s\tmissing' % (setting, kind)); continue
        first_median, second_median = statistics.median(first), statistics.median(second)
        per_iteration = '%+.3f' % ((second_median - first_median) / iterations[kind]) if kind in iterations else '-'
        overlap = 'overlap' if min(second) <= max(first) and min(first) <= max(second) else 'apart'
        print('%s\t%s\t%d\t%d\t%.5f\t%s\t%s' % (setting, kind, first_median, second_median, second_median / first_median, per_iteration, overlap))
