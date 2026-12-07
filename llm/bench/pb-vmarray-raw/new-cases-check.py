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
#
# Task 7 (2026-12-07) added the arguments --on-top=LIST.tsv, any number,
# anywhere on the command line: lists in the form of pb-expected/D2.tsv and
# G2.tsv, which say how a later commit changed lines of the tip that
# G-new-lines.tsv describes (program, with "-spesh" or "-nospesh" after it
# when the row holds for one setting; case as printed; old; new; rule:
# generate-D2-G2.py). A row's `old` must be the line G-new-lines.tsv expects,
# and the line is then held to the row's `new`. Rows of other outputs than
# the three read here are left to the other checker; a "(new case)" row for
# one of these three is refused (Task 7 adds no case to the array's
# programs). Without the argument nothing differs from Task 4's file.
import os, sys

# (output, setting) -> case as printed -> (old, new, list name)
on_top = {}
for argument in [argument for argument in sys.argv[1:] if argument.startswith('--on-top=')]:
    sys.argv.remove(argument)
    list_path = argument[len('--on-top='):]
    for row_number, row in enumerate(open(list_path)):
        if row_number:
            row_program, case, old, new, rule = row.rstrip('\n').split('\t')
            row_settings = ('spesh', 'nospesh')
            for setting in ('spesh', 'nospesh'):
                if row_program.endswith('-' + setting):
                    row_program, row_settings = row_program[:-len(setting) - 1], (setting,)
            if row_program in ('diff-nqp', 'serial', 'serial-read'):
                if old == '(new case)':
                    sys.exit('%s: a new case of %s: not handled here' % (list_path, row_program))
                for setting in row_settings:
                    on_top.setdefault((row_program, setting), {})[case] = (old, new, os.path.basename(list_path))
on_top_applied = set()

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
        if case + suffix in on_top.get((program, setting), {}):
            old, new, list_name = on_top[(program, setting)][case + suffix]
            on_top_applied.add((program, setting, case + suffix))
            if expected_line != old:
                wrong += 1
                print('  NOT THE OLD TEXT OF %s %s %s %s\n    G-new-lines.tsv: %s\n    the list:        %s' % (list_name, program, setting, case + suffix, expected_line[:300], old[:300]))
            expected_line = new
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
if on_top:
    unmet = [(program, setting, case) for (program, setting), cases in on_top.items() for case in cases
             if (program, setting, case) not in on_top_applied]
    problems += len(unmet)
    print('on top: %d rows (counted per setting), %d that G-new-lines.tsv does not name%s'
          % (sum(len(cases) for cases in on_top.values()), len(unmet), ''.join('\n  NO ROW FOR %s %s %s' % row for row in unmet)))
print('problems: %d' % problems)
sys.exit(1 if problems else 0)
