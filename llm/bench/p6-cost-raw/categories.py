# categories.py: lines added and removed per task and per category of file,
# from `git diff --numstat` between the commits that bound each task of the
# P6 family campaign (and, as one range, the VMArray campaign). Run in the
# MoarVM checkout. Categories:
#   repr   src/zig/6model/reprs/** and src/zig/6model/repr.zig (the REPR code)
#   test   src/zig/6model/test/**, src/zig/6model/repr_test.zig,
#          src/zig/test/layout_probe.c (unit tests, table dumps, probes)
#   tools  tools/bench/repr/** (differential programs, runner, benchmark)
#   build  build.zig, build/**, src/zig/root.zig, Configure.pl (the switch)
#   other  everything else outside traces (src/zig/moar.zig, docs/)
# Tab-separated: range name, then added/removed per category, then the sum.
import subprocess
ranges = [
    ('task1 (switch)', '41a4d2b3d', 'b653676cd'),
    ('task2-step0 (task 1 review)', 'b653676cd', '633ba821f'),
    ('task2 (records, programs; with its fix round)', '633ba821f', '6ec4ceccb'),
    ('task3-step0 (task 2 re-review)', '6ec4ceccb', '867f791a2'),
    ('task3 (P6int)', '867f791a2', '8eaa7e6eb'),
    ('task4-step0 (task 3 review)', '8eaa7e6eb', 'e7b45fd24'),
    ('task4 (P6num, P6str)', 'e7b45fd24', '65b902292'),
    ('task5-step0 (task 4 review) and comments', '65b902292', 'eed2b308b'),
    ('P6 family, whole branch to eed2b308b', '41a4d2b3d', 'eed2b308b'),
    ('VMArray campaign (a16434ac3..dd9489d5f)', 'a16434ac3', 'dd9489d5f'),
]
def category_of(path):
    if path.startswith('src/zig/6model/reprs/') or path == 'src/zig/6model/repr.zig':
        return 'repr'
    if path.startswith('src/zig/6model/test/') or path in ('src/zig/6model/repr_test.zig', 'src/zig/test/layout_probe.c'):
        return 'test'
    if path.startswith('tools/bench/repr/'):
        return 'tools'
    if path.startswith('build/') or path in ('build.zig', 'src/zig/root.zig', 'Configure.pl'):
        return 'build'
    return 'other'
categories = ['repr', 'test', 'tools', 'build', 'other']
print('\t'.join(['range'] + ['%s +/-' % category for category in categories] + ['all +/-']))
for name, first, last in ranges:
    numstat = subprocess.run(['git', 'diff', '--numstat', first, last, '--', '.', ':!traces'], capture_output=True, text=True, check=True).stdout
    totals = {category: [0, 0] for category in categories}
    for line in numstat.splitlines():
        added, removed, path = line.split('\t')
        if added == '-':
            continue
        totals[category_of(path)][0] += int(added)
        totals[category_of(path)][1] += int(removed)
    cells = [name] + ['%d/%d' % tuple(totals[category]) for category in categories]
    cells.append('%d/%d' % (sum(total[0] for total in totals.values()), sum(total[1] for total in totals.values())))
    print('\t'.join(cells))
