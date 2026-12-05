#!/usr/bin/env python3
# instructions.py PER_BUILD_TSV...: per setting and kind, the mean over the
# head's eight padded layouts of the per-build median instruction count of
# a process, over the control's; how far each side's layouts are apart
# ((highest - lowest) / mean); and the difference per process.
import csv, statistics, sys
kinds = ['attr_n32_bind', 'attr_n64_bind', 'attr_s_bind', 'attr_s_read', 'attr_i8_bind', 'attr_u64_bind', 'box_s', 'box_i']
print('\t'.join(['setting', 'kind', 'head_over_control', 'control_layouts_apart', 'head_layouts_apart', 'head_minus_control_per_process']))
for path in sys.argv[1:]:
    rows = list(csv.DictReader(open(path), delimiter='\t'))
    for kind in kinds:
        control = [float(row['instructions_median']) for row in rows if row['kind'] == kind and row['build'].startswith('p6-c-lay')]
        head = [float(row['instructions_median']) for row in rows if row['kind'] == kind and row['build'].startswith('p6-n-lay')]
        print('\t'.join([rows[0]['setting'], kind, '%.6f' % (statistics.mean(head) / statistics.mean(control)), '%.6f' % ((max(control) - min(control)) / statistics.mean(control)),
                         '%.6f' % ((max(head) - min(head)) / statistics.mean(head)), '%d' % (statistics.mean(head) - statistics.mean(control))]))
