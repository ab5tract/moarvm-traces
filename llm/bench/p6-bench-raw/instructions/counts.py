# counts.py DIRECTORY: instructions and cycles per kind from the perf files of
# p6-bench-instructions.sh (<setting>-<kind>-<side>-<run>.txt in DIRECTORY).
# Writes DIRECTORY/counts.tsv, in the kind order of instructions.tsv:
#   setting kind base_instructions head_instructions instructions_ratio
#   base_instructions_spread head_instructions_spread
#   base_cycles head_cycles cycles_ratio base_cycles_spread head_cycles_spread
# A side's value is the median of its runs; a ratio is head over base; a
# spread is (maximum - minimum) / median over the side's runs.
import glob, os, re, statistics, sys
directory = sys.argv[1]
values = {}
for path in glob.glob(os.path.join(directory, '*-*-*-*.txt')):
    name_match = re.match(r'(nospesh|spesh)-(.+)-(base|head)-(\d+)\.txt$', os.path.basename(path))
    if not name_match:
        continue
    for line in open(path):
        fields = line.strip().split(',')
        if len(fields) > 2 and fields[0].isdigit():
            values.setdefault((name_match.group(1), name_match.group(2)), {}).setdefault(fields[2], {}).setdefault(name_match.group(3), []).append(int(fields[0]))
def median_of(counts, event, side):
    return statistics.median(counts[event][side])
def spread_of(counts, event, side):
    return (max(counts[event][side]) - min(counts[event][side])) / median_of(counts, event, side)
rows = ['\t'.join(['setting', 'kind', 'base_instructions', 'head_instructions', 'instructions_ratio', 'base_instructions_spread', 'head_instructions_spread',
                   'base_cycles', 'head_cycles', 'cycles_ratio', 'base_cycles_spread', 'head_cycles_spread'])]
for line in open(os.path.join(directory, 'instructions.tsv')):
    columns = line.rstrip('\n').split('\t')
    if len(columns) < 2 or columns[0] == 'setting':
        continue
    counts = values[(columns[0], columns[1])]
    row = [columns[0], columns[1]]
    for event in ('instructions:u', 'cycles:u'):
        base_median, head_median = median_of(counts, event, 'base'), median_of(counts, event, 'head')
        digits = '%.5f' if event == 'instructions:u' else '%.4f'
        row += ['%d' % base_median, '%d' % head_median, digits % (head_median / base_median),
                digits % spread_of(counts, event, 'base'), digits % spread_of(counts, event, 'head')]
    rows.append('\t'.join(row))
open(os.path.join(directory, 'counts.tsv'), 'w').write('\n'.join(rows) + '\n')
