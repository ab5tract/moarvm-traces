#!/usr/bin/env python3
# compare.py BASE_LINES_DIR START_DIR NEW_DIR LIST.tsv...: the lines of every
# differential program at the branch's start against the lines of a later
# build, held to the expected-differences lists (ported-bugs interlude,
# Task 4). This is pb-p6-raw/compare.py (Task 2) extended from the four P6
# programs the lists were written from to all the programs of diff.sh
# --programs=all, and to both specialiser settings.
#
# The start's lines of a program and setting are, in this order of
# preference: BASE_LINES_DIR/<program>.out (pb-expected/base-lines: the
# default build's spesh output at the start, kept in traces for the five
# programs the lists were written from), else the file diff.sh left for the
# head (the default build, pb0-zz) in START_DIR, the directory of the
# start's comparison (<MoarVM>/.superpowers/pb/base/diff-c4; not in traces,
# so the sha256 of every file read from there is printed). NEW_DIR is the
# directory diff.sh left for the later builds. For each program:
#     <side>-<program>-<setting>-1.out      the program's output
#     <side>-<program>-read-<setting>.out   the cross-read (serial, p6-serial)
# Each LIST.tsv has the rows  program  case  old  new  rule  of one area
# (pb-expected/A.tsv, D.tsv, ...); a list row applies to the spesh output of
# its program and, for the programs that print the same lines in both
# settings (the P6 set), to the nospesh output too.
#
# Per program and setting it prints the number of lines on both sides and of
# lines that changed, were added and were removed, and then every line that
# is not as the lists say:
#   UNLISTED   a line that changed and is in no list
#   UNCHANGED  a listed line that did not change
#   OTHER      a listed line that changed to another text than the list's
#   OLD        a listed line whose text at the start is not the list's
#   REMOVED    a line the later build does not print
# The last line of a cross-read, "done: <cases read>", is no finding when it
# grew by the number of lines added (printed as COUNT; pb-p6-raw/compare.py
# reported it as UNLISTED and exited 1 for it). Added lines are counted (the new cases are held to their own lists by
# new-cases-check.py). Exit 0 when nothing is printed under those five names.
import hashlib, os, sys

base_lines_dir, start_dir, new_dir, list_paths = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
programs = ['diff-nqp', 'diff-raku', 'serial', 'serial-read', 'devirt',
            'p6int', 'p6num', 'p6str', 'p6-raku', 'p6-serial', 'p6-serial-read']
same_lines_in_both_settings = {'p6int', 'p6num', 'p6str', 'p6-raku', 'p6-serial', 'p6-serial-read'}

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

def start_path(program, setting):
    kept = '%s/%s.out' % (base_lines_dir, program)
    if setting == 'spesh' and os.path.exists(kept):
        return kept, None
    path = output_path(start_dir, program, setting)
    return path, hashlib.sha256(open(path, 'rb').read()).hexdigest()

expected = {}
for list_path in list_paths:
    for row_number, row in enumerate(open(list_path)):
        if row_number == 0:
            continue
        program, case, old, new, rule = row.rstrip('\n').split('\t')
        expected[(program, case)] = (old, new, list_path.rsplit('/', 1)[-1])

findings = 0
for program in programs:
    for setting in ('spesh', 'nospesh'):
        path, digest = start_path(program, setting)
        base = lines_of(path)
        new = lines_of(output_path(new_dir, program, setting))
        changed = [case for case in base if case in new and base[case] != new[case]]
        added = [case for case in new if case not in base]
        removed = [case for case in base if case not in new]
        applies = setting == 'spesh' or program in same_lines_in_both_settings
        listed = [case for (listed_program, case) in expected if listed_program == program] if applies else []
        print('%s %s: %d lines at the start, %d now; %d changed, %d added, %d removed; %d listed%s'
              % (program, setting, len(base), len(new), len(changed), len(added), len(removed), len(listed),
                 '' if digest is None else '; start file sha256 ' + digest))
        for case in changed:
            if (program, case) not in expected:
                # A cross-read ends with "done: <cases read>"; with N cases
                # added to the writer it reads N more.
                if program.endswith('-read') and case == 'done' and int(new[case]) - int(base[case]) == len(added):
                    print('  COUNT done: %s cases read at the start, %s now (%d added)' % (base[case], new[case], len(added)))
                    continue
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
print('findings: %d' % findings)
sys.exit(1 if findings else 0)
