# group-spread.py DIRECTORY: the driver's spread, for sums of kinds instead of
# single kinds. A run's value for a group is the sum of its kinds' seconds; a
# round's value for a side is the median of its runs' values; the spread is
# (maximum - minimum) / median over the rounds, per side, as in summary.tsv.
# Groups: the eight box and unbox kinds; the eleven attribute binds; the
# eleven attribute reads; per REPR (int, num, str) every kind of that REPR;
# and all thirty kinds. Only rounds in which every run file is complete.
# Tab-separated, to standard output.
import glob, os, re, statistics, sys
directory = sys.argv[1]
def repr_of(kind):
    if kind.endswith(('_n',)) or '_n32_' in kind or '_n64_' in kind: return 'num'
    if kind.endswith('_s') or '_s_' in kind: return 'str'
    return 'int'
groups = {
    'box_unbox': lambda kind: not kind.startswith('attr_'),
    'attr_bind': lambda kind: kind.startswith('attr_') and kind.endswith('_bind'),
    'attr_read': lambda kind: kind.startswith('attr_') and kind.endswith('_read'),
    'int': lambda kind: repr_of(kind) == 'int',
    'num': lambda kind: repr_of(kind) == 'num',
    'str': lambda kind: repr_of(kind) == 'str',
    'all': lambda kind: True,
}
# sums[setting][group][side][round] = [a sum per run]
sums = {}
expected_kinds = None
incomplete_rounds = set()
for path in sorted(glob.glob(os.path.join(directory, '*-r*-*-*.out'))):
    name_match = re.match(r'(\w+)-r(\d+)-(base|head)-(\d+)\.out$', os.path.basename(path))
    setting, round_number, side = name_match.group(1), int(name_match.group(2)), name_match.group(3)
    seconds_of_kind = dict((fields[0], float(fields[1])) for fields in (line.split() for line in open(path)) if len(fields) == 2)
    if expected_kinds is None:
        expected_kinds = len(seconds_of_kind)
    if len(seconds_of_kind) != expected_kinds:
        incomplete_rounds.add((setting, round_number))
        continue
    for group, belongs in groups.items():
        group_sum = sum(seconds for kind, seconds in seconds_of_kind.items() if belongs(kind))
        sums.setdefault(setting, {}).setdefault(group, {}).setdefault(side, {}).setdefault(round_number, []).append(group_sum)
print('\t'.join(['setting', 'group', 'rounds', 'base_median', 'base_spread', 'head_median', 'head_spread', 'ratio']))
for setting in ('nospesh', 'spesh'):
    for group in groups:
        sides = sums.get(setting, {}).get(group)
        if not sides or 'base' not in sides or 'head' not in sides:
            continue
        runs_per_round = max(len(runs) for runs in sides['base'].values())
        cells = [setting, group]
        side_medians = {}
        round_count = 0
        for side in ('base', 'head'):
            round_medians = [statistics.median(runs) for round_number, runs in sorted(sides[side].items())
                             if len(runs) == runs_per_round and (setting, round_number) not in incomplete_rounds]
            round_count = len(round_medians)
            side_medians[side] = statistics.median(round_medians)
            cells += ['%.4f' % side_medians[side], '%.4f' % ((max(round_medians) - min(round_medians)) / side_medians[side])]
        cells.insert(2, str(round_count))
        cells.append('%.4f' % (side_medians['head'] / side_medians['base']))
        print('\t'.join(cells))
