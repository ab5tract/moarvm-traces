# rounds.py KIND[,KIND...] RUN_DIR...: per kind, how the round medians of the
# two sides lie against each other in the run directories given (the driver's
# files, <setting>-r<round>-<side>-<run>.out). A round's value for a side is
# the median of its runs' seconds for the kind. Per setting and kind, over
# all rounds of all directories: the number of rounds, in how many the head's
# value is above the base's, the lowest and highest head/base of a round,
# and whether every head value is above every base value (the two sets of
# round medians do not overlap). Tab-separated, to standard output.
import glob, os, re, statistics, sys
kinds = sys.argv[1].split(',')
seconds = {}
for directory_number, directory in enumerate(sys.argv[2:]):
    for path in glob.glob(os.path.join(directory, '*-r*-*-*.out')):
        name_match = re.match(r'(\w+)-r(\d+)-(base|head)-(\d+)\.out$', os.path.basename(path))
        if not name_match:
            continue
        for line in open(path):
            fields = line.split()
            if len(fields) == 2 and fields[0] in kinds:
                seconds.setdefault((name_match.group(1), fields[0]), {}).setdefault((directory_number, int(name_match.group(2))), {}).setdefault(name_match.group(3), []).append(float(fields[1]))
print('\t'.join(['setting', 'kind', 'rounds', 'head_above_base', 'lowest_round_ratio', 'highest_round_ratio', 'base_highest', 'head_lowest', 'sets_apart']))
for setting in ('nospesh', 'spesh'):
    for kind in kinds:
        rounds = seconds.get((setting, kind))
        if not rounds:
            continue
        base_values = [statistics.median(sides['base']) for sides in rounds.values()]
        head_values = [statistics.median(sides['head']) for sides in rounds.values()]
        ratios = [statistics.median(sides['head']) / statistics.median(sides['base']) for sides in rounds.values()]
        print('\t'.join([setting, kind, str(len(ratios)), str(sum(1 for ratio in ratios if ratio > 1)), '%.4f' % min(ratios), '%.4f' % max(ratios),
                         '%.4f' % max(base_values), '%.4f' % min(head_values), 'yes' if min(head_values) > max(base_values) else 'no']))
