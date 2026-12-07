#!/usr/bin/env python3
# compare-tips.py OLD_DIR NEW_DIR LIST.tsv...: the lines the default build
# prints for every differential program at one commit against the lines at
# a later one, held to lists in the form of D2.tsv and G2.tsv (ported-bugs
# interlude, Task 7; generate-D2-G2.py describes the form). OLD_DIR and
# NEW_DIR are directories diff.sh left; the head's files are read:
#     head-<program>-<setting>-1.out        the program's output
#     head-<program>-read-<setting>.out     the cross-read (serial, p6-serial)
# for both specialiser settings.
#
# pb-vmarray-raw/compare.py does this for the branch's start against a later
# build. It is not used here because it takes the start's lines from
# pb-expected/base-lines, checks a list row of the array's programs with the
# specialiser only, and leaves added lines to the new-cases checkers; here
# both sides are whole directories, every row is checked in the settings it
# names, and the added lines are held to the lists too.
#
# A row  program  case  old  new  rule  holds for both settings of the
# output `program`, or, when `program` ends in "-spesh" or "-nospesh", for
# that setting. Its `old` is the text after "<case>: " in OLD_DIR and its
# `new` the text in NEW_DIR; an `old` of "(new case)" means that OLD_DIR
# does not print the line and NEW_DIR does.
#
# Per output and setting it prints the number of lines on both sides, of
# lines changed, added and removed, and of rows that apply, and then every
# line that is not as the lists say:
#   UNLISTED   a line that changed and has no row
#   UNCHANGED  a row's line that did not change
#   OTHER      a row's line that changed to another text than the row's
#   OLD        a row's line whose text in OLD_DIR is not the row's
#   ABSENT     a row's line that one of the sides does not print
#   PRESENT    a new case's line that OLD_DIR prints already
#   UNNAMED    an added line that no "(new case)" row names
#   REMOVED    a line NEW_DIR does not print
# Two kinds of added line are no finding: the .blob and .strings lines of a
# serialization case whose .roundtrip line is a new case (the material of
# the case), and the last line of a cross-read, "done: <cases read>", when
# it grew by the number of lines added (printed as COUNT). Exit 0 when
# nothing is printed under those eight names.
import sys

old_dir, new_dir, list_paths = sys.argv[1], sys.argv[2], sys.argv[3:]
programs = ['diff-nqp', 'diff-raku', 'serial', 'serial-read', 'devirt',
            'p6int', 'p6num', 'p6str', 'p6-raku', 'p6-serial', 'p6-serial-read']
settings = ('spesh', 'nospesh')
NEW_CASE = '(new case)'

def lines_of(path):
    lines = {}
    for line in open(path, errors='replace'):
        line = line.rstrip('\n')
        case, separator, value = line.partition(': ')
        if not separator:
            case, value = line.rstrip(':'), ''
        lines[case] = value
    return lines

def output_path(directory, program, setting):
    if program.endswith('-read'):
        return '%s/head-%s-%s.out' % (directory, program, setting)
    return '%s/head-%s-%s-1.out' % (directory, program, setting)

# (program, setting) -> case -> (old, new, list name)
rows = {}
row_count = 0
for list_path in list_paths:
    list_name = list_path.rsplit('/', 1)[-1]
    for row_number, row in enumerate(open(list_path)):
        if row_number == 0:
            continue
        row_program, case, old, new, rule = row.rstrip('\n').split('\t')
        row_count += 1
        row_settings = settings
        for setting in settings:
            if row_program.endswith('-' + setting):
                row_program, row_settings = row_program[:-len(setting) - 1], (setting,)
        if row_program not in programs:
            sys.exit('%s row %d: no output is named %s' % (list_name, row_number, row_program))
        for setting in row_settings:
            cases = rows.setdefault((row_program, setting), {})
            if case in cases:
                sys.exit('%s row %d: %s %s %s has a row already' % (list_name, row_number, row_program, setting, case))
            cases[case] = (old, new, list_name)

findings = 0
def finding(text):
    global findings
    findings += 1
    print('  ' + text)

for program in programs:
    for setting in settings:
        old_lines = lines_of(output_path(old_dir, program, setting))
        new_lines = lines_of(output_path(new_dir, program, setting))
        listed = rows.get((program, setting), {})
        changed = [case for case in old_lines if case in new_lines and old_lines[case] != new_lines[case]]
        added = [case for case in new_lines if case not in old_lines]
        removed = [case for case in old_lines if case not in new_lines]
        print('%s %s: %d lines before, %d now; %d changed, %d added, %d removed; %d rows apply (%d of them new cases)'
              % (program, setting, len(old_lines), len(new_lines), len(changed), len(added), len(removed),
                 len(listed), len([case for case in listed if listed[case][0] == NEW_CASE])))
        for case in changed:
            if case not in listed:
                if program.endswith('-read') and case == 'done' and int(new_lines[case]) - int(old_lines[case]) == len(added):
                    print('  COUNT done: %s cases read before, %s now (%d added)' % (old_lines[case], new_lines[case], len(added)))
                    continue
                finding('UNLISTED %s\n    old: %s\n    new: %s' % (case, old_lines[case][:300], new_lines[case][:300]))
        for case, (old, expected_new, list_name) in listed.items():
            if old == NEW_CASE:
                if case in old_lines:
                    finding('PRESENT %s (%s)\n    before: %s' % (case, list_name, old_lines[case][:300]))
                if case not in new_lines:
                    finding('ABSENT %s (%s): the new case is not printed' % (case, list_name))
                elif new_lines[case] != expected_new:
                    finding('OTHER %s (%s)\n    expected: %s\n    printed:  %s' % (case, list_name, expected_new[:300], new_lines[case][:300]))
                continue
            if case not in old_lines or case not in new_lines:
                finding('ABSENT %s (%s): printed before: %s, now: %s' % (case, list_name, case in old_lines, case in new_lines))
                continue
            if old_lines[case] != old:
                finding('OLD %s (%s)\n    list:   %s\n    before: %s' % (case, list_name, old[:300], old_lines[case][:300]))
            if new_lines[case] == old_lines[case]:
                finding('UNCHANGED %s (%s)\n    expected: %s' % (case, list_name, expected_new[:300]))
            elif new_lines[case] != expected_new:
                finding('OTHER %s (%s)\n    expected: %s\n    printed:  %s' % (case, list_name, expected_new[:300], new_lines[case][:300]))
        for case in added:
            if case in listed and listed[case][0] == NEW_CASE:
                continue
            stem, dot, kind = case.rpartition('.')
            if kind in ('blob', 'strings') and listed.get(stem + '.roundtrip', ('',))[0] == NEW_CASE:
                continue
            finding('UNNAMED %s\n    printed: %s' % (case, new_lines[case][:300]))
        for case in removed:
            finding('REMOVED %s' % case)
print('rows read: %d; findings: %d' % (row_count, findings))
sys.exit(1 if findings else 0)
