# round-medians.py DIRECTORY SETTING ROUND...: for the named rounds of a
# driver's output directory, per kind: each side's median over the round's
# runs (rounds and sides in order), and the spread of those medians,
# (maximum - minimum) / their median. A round is used only if both sides have
# RUNS complete files (RUNS = the number of files of the first round's base).
# Tab-separated, to standard output.
import glob, os, statistics, sys
directory, setting, rounds = sys.argv[1], sys.argv[2], sys.argv[3:]
medians_of_kind = {}
columns = []
for round_number in rounds:
    for side in ('base', 'head'):
        runs = {}
        for path in sorted(glob.glob(os.path.join(directory, '%s-r%s-%s-*.out' % (setting, round_number, side)))):
            lines = [line.split() for line in open(path) if len(line.split()) == 2]
            for kind, seconds in lines:
                runs.setdefault(kind, []).append(float(seconds))
        columns.append('r%s_%s' % (round_number, side))
        for kind, seconds in runs.items():
            medians_of_kind.setdefault(kind, []).append(statistics.median(seconds))
print('\t'.join(['kind'] + columns + ['spread']))
above = 0
for kind, medians in medians_of_kind.items():
    spread = (max(medians) - min(medians)) / statistics.median(medians)
    above += spread > 0.02
    print('\t'.join([kind] + ['%.4f' % median for median in medians] + ['%.4f' % spread]))
print('# %d of %d kinds have a spread above 0.02' % (above, len(medians_of_kind)))
