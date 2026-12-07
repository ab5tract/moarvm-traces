#!/usr/bin/env python3
# hold-new-cases.py without|with P6INT_OUT P6NUM_OUT: one output of each of
# the two differential programs held to OB44-new-cases.tsv and
# OB44-without-the-fix.tsv (beside this file; generate-OB44.py). With
# "without" the outputs are of a build without OB44's fix: a line with a row
# in OB44-without-the-fix.tsv must be that row's `old`, every other new case
# its `new`. With "with" every new case must be its `new`. Prints the number
# of lines held and every line that is not as the lists say; exit 0 when
# none is.
import os, sys
mode, outputs = sys.argv[1], {'p6int': sys.argv[2], 'p6num': sys.argv[3]}
here = os.path.dirname(os.path.abspath(__file__))
def rows_of(name):
    rows = {}
    for row_number, row in enumerate(open(os.path.join(here, name))):
        if row_number:
            program, case, old, new, rule = row.rstrip('\n').split('\t')
            rows[(program, case)] = (old, new)
    return rows
new_cases, without_the_fix = rows_of('OB44-new-cases.tsv'), rows_of('OB44-without-the-fix.tsv')
wrong = 0
for program, path in outputs.items():
    lines = {}
    for line in open(path, errors='replace'):
        case, separator, value = line.rstrip('\n').partition(': ')
        lines[case] = value
    held = other_text = 0
    for (row_program, case), (old, new) in new_cases.items():
        if row_program != program:
            continue
        expected = new
        if mode == 'without' and (program, case) in without_the_fix:
            expected = without_the_fix[(program, case)][0]
            other_text += 1
        held += 1
        if lines.get(case) != expected:
            wrong += 1
            print('  NOT AS THE LISTS %s %s\n    expected: %s\n    printed:  %s' % (program, case, expected, lines.get(case)))
    print('%s (%s): %d new cases held, %d of them to the text of a build without the fix' % (program, os.path.basename(path), held, other_text))
print('not as the lists: %d' % wrong)
sys.exit(1 if wrong else 0)
