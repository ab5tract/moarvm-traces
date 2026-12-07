#!/usr/bin/env python3
# census-check.py without|with CENSUS: the lines of a spesh census of
# p6int-diff.nqp (diff.sh's <side>-p6int-spesh-<i>.census) for the routines
# of OB44's cases, held to OB44-census.tsv (beside this file;
# generate-OB44.py): each routine of the list has exactly one sp_fastcreate
# line, with the size and the type (or the inlined routine) of the list's
# column for a build without the fix or with it; and the census has no
# other line of a routine named census_stub_*.
#
# census-check.py between BASE_CENSUS HEAD_CENSUS: the two censuses of one
# program on a build without the fix and on one with it differ in exactly
# the lines of the list's routines whose two columns differ, and each side
# has its column's text there. The lines are compared as two multisets (a
# census has no line numbers of its own).
# Exit 0 when nothing is printed as NOT AS THE LIST.
import collections, os, re, sys
here = os.path.dirname(os.path.abspath(__file__))
rows = collections.OrderedDict()
for row_number, row in enumerate(open(os.path.join(here, 'OB44-census.tsv'))):
    if row_number:
        routine, without_fix, with_fix, rule = row.rstrip('\n').split('\t')
        rows[routine] = {'without': without_fix, 'with': with_fix}

def reduced(line):
    """(routine, reduced text) of a census line of one of OB44's routines, or None."""
    match = re.match(r'(census_stub_\w+) #\d+: (.*)$', line.rstrip('\n'))
    if not match:
        return None
    routine, text = match.group(1), match.group(2)
    created = re.fullmatch(r'sp_fastcreate r\d+\(\d+\), liti16\((\d+)\), sslot\(\d+\) # sp_fastcreate of a (\w+)', text)
    if created:
        return routine, 'sp_fastcreate liti16(%s) of a %s' % created.groups()
    inlined = re.fullmatch(r"sp_fastcreate r\d+\(\d+\), liti16\((\d+)\), sslot\(\d+\) # inline of '(\w+)' \(\d+\) candidate \d+", text)
    if inlined:
        return routine, "sp_fastcreate liti16(%s) inline of '%s'" % inlined.groups()
    return routine, text

def held(mode, census_path):
    found = collections.OrderedDict()
    for line in open(census_path):
        pair = reduced(line)
        if pair:
            found.setdefault(pair[0], []).append(pair[1])
    wrong = 0
    for routine, columns in rows.items():
        if found.get(routine) != [columns[mode]]:
            wrong += 1
            print('  NOT AS THE LIST %s\n    expected: one line, %s\n    printed:  %s' % (routine, columns[mode], found.get(routine)))
    for routine in found:
        if routine not in rows:
            wrong += 1
            print('  NOT AS THE LIST %s: not a routine of the list\n    printed:  %s' % (routine, found[routine]))
    print('%s: %d routines of the list held to the column "%s the fix", %d not as the list' % (os.path.basename(census_path), len(rows), mode, wrong))
    return wrong

mode = sys.argv[1]
if mode in ('without', 'with'):
    sys.exit(1 if held(mode, sys.argv[2]) else 0)
base_path, head_path = sys.argv[2], sys.argv[3]
base_lines = collections.Counter(open(base_path).read().splitlines())
head_lines = collections.Counter(open(head_path).read().splitlines())
only_base = sorted((base_lines - head_lines).elements())
only_head = sorted((head_lines - base_lines).elements())
differing = [routine for routine, columns in rows.items() if columns['without'] != columns['with']]
wrong = 0
for side_name, lines, column in (('base', only_base, 'without'), ('head', only_head, 'with')):
    seen = []
    for line in lines:
        pair = reduced(line)
        if not pair or pair[0] not in differing or pair[1] != rows[pair[0]][column]:
            wrong += 1
            print('  NOT AS THE LIST, only in the %s: %s' % (side_name, line[:300]))
        else:
            seen.append(pair[0])
    for routine in differing:
        if seen.count(routine) != 1:
            wrong += 1
            print('  NOT AS THE LIST %s: %d lines only in the %s, expected 1' % (routine, seen.count(routine), side_name))
print('%s against %s: %d lines in the base, %d in the head; %d only in the base, %d only in the head; %d routines of the list differ between its columns; %d not as the list'
      % (os.path.basename(base_path), os.path.basename(head_path), sum(base_lines.values()), sum(head_lines.values()), len(only_base), len(only_head), len(differing), wrong))
wrong += held('without', base_path) + held('with', head_path)
sys.exit(1 if wrong else 0)
