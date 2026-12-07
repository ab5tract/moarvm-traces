#!/usr/bin/env python3
# census-difference.py OLD_CENSUS NEW_CENSUS: how two specialiser censuses of
# one program differ once these are left out: the order of the lines; the
# number the log prints after the name of an inlined routine
# (`inline of '<name>' (<number>)`, the routine's id in its compilation
# unit, which blocks added to the program move); and, for the mainline's
# lines, the register and spesh-slot numbers.
# Used for p6int-diff.nqp at the campaign's tip against Task 7's tip: the
# program gained two cases in its mainline, and the ids of the routines that
# follow them are higher by six.
import collections
import re
import sys

def census_lines(path):
    lines = collections.Counter()
    for line in open(path):
        line = line.rstrip('\n')
        line = re.sub(r"' \(\d+\) candidate", "' (<number>) candidate", line)
        if line.startswith('<mainline>'):
            line = re.sub(r'r\d+\(\d+\)', 'r', line)
            line = re.sub(r'sslot\(\d+\)', 'sslot', line)
        lines[line] += 1
    return lines

old_lines, new_lines = census_lines(sys.argv[1]), census_lines(sys.argv[2])
print('lines: %d and %d' % (sum(old_lines.values()), sum(new_lines.values())))
only_old = sorted((old_lines - new_lines).elements())
only_new = sorted((new_lines - old_lines).elements())
for line in only_old:
    print('only in the first:  ' + line)
for line in only_new:
    print('only in the second: ' + line)
print('lines only in the first: %d; only in the second: %d' % (len(only_old), len(only_new)))
