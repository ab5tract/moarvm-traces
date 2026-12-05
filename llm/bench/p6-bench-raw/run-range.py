# run-range.py DIRECTORY GLOB...: for each glob of run files of
# p6-box-bench.nqp ("<kind> <seconds>" lines) in DIRECTORY, per kind: the
# number of runs, the median, minimum and maximum, and the range
# (maximum - minimum) / median over the runs. A file that does not hold the
# same number of lines as the first of its glob is skipped and named.
# Tab-separated, to standard output.
import glob, os, statistics, sys
directory = sys.argv[1]
print('\t'.join(['runs_of', 'kind', 'runs', 'median', 'min', 'max', 'range']))
for pattern in sys.argv[2:]:
    seconds_of_kind = {}
    line_count = None
    for path in sorted(glob.glob(os.path.join(directory, pattern))):
        lines = [line.split() for line in open(path) if len(line.split()) == 2]
        if line_count is None:
            line_count = len(lines)
        if len(lines) != line_count:
            print('# skipped %s: %d lines' % (os.path.basename(path), len(lines)))
            continue
        for kind, seconds in lines:
            seconds_of_kind.setdefault(kind, []).append(float(seconds))
    for kind, seconds in seconds_of_kind.items():
        median = statistics.median(seconds)
        print('\t'.join([pattern, kind, str(len(seconds)), '%.4f' % median, '%.4f' % min(seconds),
                         '%.4f' % max(seconds), '%.4f' % ((max(seconds) - min(seconds)) / median)]))
