#!/usr/bin/env python3
# new-cases-check.py NEW_DIR START_DIR: the cases Task 4 of the ported-bugs
# interlude added to the array's differential programs, held to the whole
# lines of pb-expected/G-new-lines.tsv (area G: OB11, and the array's row of
# OB39), which were written before the fix. NEW_DIR is the directory diff.sh
# left for the tip's builds; the head's outputs are read:
#     head-diff-nqp-spesh-1.out, head-diff-nqp-nospesh-1.out
#     head-serial-spesh-1.out, head-serial-nospesh-1.out   (<case>.roundtrip)
#     head-serial-read-spesh.out, head-serial-read-nospesh.out   (<case>.read)
# A row of the program diff-nqp or serial applies to both settings unless
# the list has a row for <program>-nospesh and the same case (the one line
# that differs between the settings by design).
#
# Then every line the two programs print that the start's builds did not
# (START_DIR, the directory of the start's comparison, as compare.py) must
# be named by a row; the .blob and .strings lines of the new serialization
# cases are the material of the cases, not expectations. Exit 0 when every
# line is as its row says and no new line is unnamed.
import os, sys

new_dir, start_dir = sys.argv[1], sys.argv[2]
expected_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'pb-expected')

def lines_of(path):
    lines = {}
    for line in open(path, errors='replace'):
        line = line.rstrip('\n')
        case, separator, value = line.partition(': ')
        if not separator:
            case, value = line.rstrip(':'), ''
        lines[case] = value
    return lines

rows = {}
for row_number, row in enumerate(open(os.path.join(expected_dir, 'G-new-lines.tsv'))):
    if row_number:
        program, case, expected_line, rule = row.rstrip('\n').split('\t')
        rows[(program, case)] = expected_line

# output name -> (file, the list's program name, suffix of the printed case)
outputs = []
for setting in ('spesh', 'nospesh'):
    outputs.append(('diff-nqp', setting, '%s/head-diff-nqp-%s-1.out' % (new_dir, setting), ''))
    outputs.append(('serial', setting, '%s/head-serial-%s-1.out' % (new_dir, setting), '.roundtrip'))
    outputs.append(('serial-read', setting, '%s/head-serial-read-%s.out' % (new_dir, setting), '.read'))

problems = 0
named = {}
for program, setting, path, suffix in outputs:
    lines = lines_of(path)
    checked = wrong = 0
    for (row_program, case), expected_line in rows.items():
        if row_program != program:
            continue
        if setting == 'nospesh' and (program + '-nospesh', case) in rows:
            expected_line = rows[(program + '-nospesh', case)]
        named.setdefault((program, setting), set()).add(case + suffix)
        checked += 1
        printed = lines.get(case + suffix)
        if printed != expected_line:
            wrong += 1
            print('  NOT AS THE LIST %s %s %s\n    expected: %s\n    printed:  %s' % (program, setting, case + suffix, expected_line[:300], str(printed)[:300]))
    problems += wrong
    print('%s %s: %d lines checked against G-new-lines.tsv, %d not as the list' % (program, setting, checked, wrong))

for program, setting, path, suffix in outputs:
    if program == 'serial-read':
        start_path = '%s/head-serial-read-%s.out' % (start_dir, setting)
    else:
        start_path = '%s/head-%s-%s-1.out' % (start_dir, program, setting)
    start = lines_of(start_path)
    lines = lines_of(path)
    added = [case for case in lines if case not in start]
    material = [case for case in added if program == 'serial' and (case.endswith('.blob') or case.endswith('.strings'))]
    unnamed = [case for case in added if case not in named.get((program, setting), set()) and case not in material]
    problems += len(unnamed)
    print('%s %s: %d lines added (%d named by the list, %d blob and string-heap lines), %d unnamed%s'
          % (program, setting, len(added), len(added) - len(material) - len(unnamed), len(material), len(unnamed),
             ''.join('\n  UNNAMED ' + case for case in unnamed)))
print('problems: %d' % problems)
sys.exit(1 if problems else 0)
