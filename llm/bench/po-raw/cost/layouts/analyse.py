#!/usr/bin/env python3
# analyse.py RUNS_TSV...: the statistic of the P6opaque campaign's cost row
# over eight layouts a side (po-evidence.md, the cost row), the P6 family's
# p6-bench-layouts-raw/analyse.py with the names of this campaign, the
# measures wall and maxrss_kb added, no `four_missed` group, and the seed
# string 20261215.
# Input: the runs.tsv files of run.py. Only processes that exited 0 count.
# Per setting, kind and measure (seconds: the kind's own timer; wall: the
# process's elapsed time; maxrss_kb: its largest resident set; cycles and
# instructions: the whole process's, from perf stat):
#   value of a build   the median over the build's processes
#   value of a side    the mean of the values of its 8 padded layouts
#                      (po-?-lay1..8; the unpadded po-c-base and po-o-base
#                      are not in it)
#   ratio              head's value / control's value
#   interval           the 2.5th and 97.5th percentile of the ratio over
#                      10,000 bootstrap resamples; a resample draws 8
#                      layouts with replacement from each side's 8 and
#                      takes the ratio of the two means. The generator is
#                      random.Random('20261215 <setting> <kind> <measure>').
#   spread             lowest and highest layout value of each side over the
#                      side's mean
#   unpadded           po-o-base's value / po-c-base's value, and each
#                      unpadded build's value over its side's mean
# "verdict" is "above 1" when the whole interval is above 1 (the head's
# code slower over layouts), "below 1" when it is below, "includes 1"
# otherwise. Prints one tab-separated table; --markdown prints the seconds
# rows as a Markdown table instead.
import csv, math, random, statistics, sys
markdown = '--markdown' in sys.argv
paths = [argument for argument in sys.argv[1:] if not argument.startswith('--')]
four = []
measures = [('seconds', 'seconds'), ('wall', 'wall'), ('maxrss_kb', 'maxrss_kb'), ('cycles', 'cycles'), ('instructions', 'instructions')]
samples, kinds, settings = {}, [], []
for path in paths:
    for row in csv.DictReader(open(path), delimiter='\t'):
        if row['exit'] != '0':
            continue
        if row['kind'] not in kinds:
            kinds.append(row['kind'])
        if row['setting'] not in settings:
            settings.append(row['setting'])
        for measure, column in measures:
            if row[column]:
                samples.setdefault((row['setting'], row['kind'], measure, row['build']), []).append(float(row[column]))
def layouts(side):
    return ['po-%s-lay%d' % (side, number) for number in range(1, 9)]
def build_values(setting, kind, measure):
    values = {}
    for build in layouts('c') + layouts('o') + ['po-c-base', 'po-o-base']:
        if kind == 'four_missed':
            parts = [samples.get((setting, name, measure, build)) for name in four]
            if all(parts):
                values[build] = math.exp(statistics.mean(math.log(statistics.median(part)) for part in parts))
        elif (setting, kind, measure, build) in samples:
            values[build] = statistics.median(samples[(setting, kind, measure, build)])
    return values
header = ['setting', 'kind', 'measure', 'processes_per_build_lowest', 'control_mean', 'head_mean', 'ratio', 'interval_low', 'interval_high', 'interval_width', 'verdict',
          'control_lowest_over_mean', 'control_highest_over_mean', 'head_lowest_over_mean', 'head_highest_over_mean', 'unpadded_ratio', 'unpadded_control_over_mean', 'unpadded_head_over_mean']
rows = []
for setting in settings:
    for kind in kinds:
        for measure, _ in measures:
            values = build_values(setting, kind, measure)
            control = [values[build] for build in layouts('c') if build in values]
            head = [values[build] for build in layouts('o') if build in values]
            if len(control) != 8 or len(head) != 8:
                continue
            generator = random.Random('20261215 %s %s %s' % (setting, kind, measure))
            ratios = sorted(statistics.mean(generator.choices(head, k=8)) / statistics.mean(generator.choices(control, k=8)) for _ in range(10000))
            low, high = ratios[249], ratios[9749]
            control_mean, head_mean = statistics.mean(control), statistics.mean(head)
            counts = [len(samples[key]) for key in samples if key[0] == setting and key[2] == measure and (key[1] == kind or (kind == 'four_missed' and key[1] in four))]
            unpadded = ['%.4f' % (values['po-o-base'] / values['po-c-base']), '%.4f' % (values['po-c-base'] / control_mean), '%.4f' % (values['po-o-base'] / head_mean)] if 'po-c-base' in values and 'po-o-base' in values else ['', '', '']
            rows.append([setting, kind, measure, str(min(counts)), '%.6g' % control_mean, '%.6g' % head_mean, '%.4f' % (head_mean / control_mean), '%.4f' % low, '%.4f' % high, '%.4f' % (high - low),
                         'above 1' if low > 1 else 'below 1' if high < 1 else 'includes 1',
                         '%.4f' % (min(control) / control_mean), '%.4f' % (max(control) / control_mean), '%.4f' % (min(head) / head_mean), '%.4f' % (max(head) / head_mean)] + unpadded)
if markdown:
    print('| setting | kind | measure | head / control over layouts | 95 % interval | width | the interval | control\'s layouts, lowest to highest over their mean | head\'s layouts | unpadded head / unpadded control |')
    print('|---|---|---|---:|---|---:|---|---|---|---:|')
    for row in rows:
        if row[2] in ('seconds', 'wall', 'maxrss_kb'):
            print('| %s | `%s` | %s | %s | %s to %s | %s | %s | %s to %s | %s to %s | %s |' % (row[0], row[1], row[2], row[6], row[7], row[8], row[9], row[10], row[11], row[12], row[13], row[14], row[15]))
else:
    print('\t'.join(header))
    for row in rows:
        print('\t'.join(row))
