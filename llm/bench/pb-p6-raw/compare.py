#!/usr/bin/env python3
# compare.py BASE_LINES_DIR NEW_DIR LIST.tsv...: the lines of the differential
# programs at the branch's start against the lines of a later build, held
# to the expected-differences lists (ported-bugs interlude, Task 2 Step 7).
#
# BASE_LINES_DIR is pb-expected/base-lines (<program>.out, the default
# build's output at the start). NEW_DIR is a directory diff.sh left for the
# later builds: head-<program>-spesh-1.out, and for the cross-read
# head-p6-serial-read-spesh.out. Each LIST.tsv has the rows
#     program  case  old  new  rule
# of one area (pb-expected/A.tsv, D.tsv, ...).
#
# Per program it prints the number of lines on both sides and of lines that
# changed, were added and were removed, and then every line that is not as
# the lists say:
#   UNLISTED   a line that changed and is in no list
#   UNCHANGED  a listed line that did not change
#   OTHER      a listed line that changed to another text than the list's
#   OLD        a listed line whose text at the start is not the list's
#   REMOVED    a line the later build does not print
# Added lines are counted and, with --added, printed (the new cases of
# new-cases.tsv are checked against that list by reading). Exit 0 when
# nothing is printed under those five names.
import sys

arguments = [argument for argument in sys.argv[1:] if not argument.startswith('--')]
show_added = '--added' in sys.argv
base_dir, new_dir, list_paths = arguments[0], arguments[1], arguments[2:]
programs = ['p6int', 'p6num', 'p6-serial', 'p6-serial-read']

def lines_of(path):
    lines = {}
    for line in open(path, errors='replace'):
        line = line.rstrip('\n')
        case, separator, value = line.partition(': ')
        if not separator:
            case, value = line.rstrip(':'), ''
        lines[case] = value
    return lines

def new_path(program):
    if program.endswith('-read'):
        return '%s/head-%s-spesh.out' % (new_dir, program)
    return '%s/head-%s-spesh-1.out' % (new_dir, program)

expected = {}
for list_path in list_paths:
    for row_number, row in enumerate(open(list_path)):
        if row_number == 0:
            continue
        program, case, old, new, rule = row.rstrip('\n').split('\t')
        expected[(program, case)] = (old, new, list_path.rsplit('/', 1)[-1])

findings = 0
for program in programs:
    base = lines_of('%s/%s.out' % (base_dir, program))
    new = lines_of(new_path(program))
    changed = [case for case in base if case in new and base[case] != new[case]]
    added = [case for case in new if case not in base]
    removed = [case for case in base if case not in new]
    listed = [case for (listed_program, case) in expected if listed_program == program]
    print('%s: %d lines at the start, %d now; %d changed, %d added, %d removed; %d listed'
          % (program, len(base), len(new), len(changed), len(added), len(removed), len(listed)))
    for case in changed:
        if (program, case) not in expected:
            findings += 1
            print('  UNLISTED %s\n    old: %s\n    new: %s' % (case, base[case][:300], new[case][:300]))
    for case in listed:
        old, expected_new, list_name = expected[(program, case)]
        if case in removed:
            continue
        if base.get(case) != old:
            findings += 1
            print('  OLD %s (%s)\n    list: %s\n    base: %s' % (case, list_name, old[:300], str(base.get(case))[:300]))
        if new.get(case) == base.get(case):
            findings += 1
            print('  UNCHANGED %s (%s)\n    expected: %s' % (case, list_name, expected_new[:300]))
        elif new.get(case) != expected_new:
            findings += 1
            print('  OTHER %s (%s)\n    expected: %s\n    printed:  %s' % (case, list_name, expected_new[:300], str(new.get(case))[:300]))
    for case in removed:
        findings += 1
        print('  REMOVED %s' % case)
    if show_added:
        for case in added:
            print('  added %s: %s' % (case, new[case][:200]))
print('findings: %d' % findings)
sys.exit(1 if findings else 0)
