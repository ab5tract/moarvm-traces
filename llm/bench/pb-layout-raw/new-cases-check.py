#!/usr/bin/env python3
# new-cases-check.py P6INT_OUT P6NUM_OUT P6SERIAL_OUT P6SERIAL_READ_OUT P6INT_CENSUS:
# the cases Tasks 2 and 3 of the ported-bugs interlude added to the
# differential programs, held to pb-expected/new-cases.tsv (areas A, B, D
# and E). The first four arguments are outputs of the programs (diff.sh's
# head-<program>-spesh-1.out; the fourth, head-p6-serial-read-spesh.out,
# is the cross-read), the fifth is head-p6int-spesh-1.census. Prints one
# line per rule with the number of lines checked, every line that is not as
# the rule says, and the number of new lines no rule names. Exit 0 when
# every line is as its rule says and no new line is unnamed.
#
# This is pb-p6-raw/new-cases-check.py (Task 2) with Task 3's rules added
# at the end: the whole lines of pb-expected/E-new-lines.tsv (area E's
# cases and the case of P6opaque's mark in deserialize_repr_data), and the
# object sizes in the spesh census.
#
# Task 7 (2026-12-07) added the arguments --on-top=LIST.tsv, any number,
# anywhere on the command line: lists in the form of pb-expected/D2.tsv,
# which say how a later commit changed lines of the tip the rules describe
# (program, case as printed, old, new, rule; generate-D2-G2.py). A row's
# `old` must be what the rule above expects for that line, and the line is
# then held to the row's `new`; a row whose `old` is "(new case)" is a line
# of its own, held to its `new`. Rows of other outputs than the four read
# here are left to the other checkers. Without the argument nothing differs
# from Task 3's file.
import os, re, sys

# output -> case as printed -> (old, new, list name)
on_top = {}
NEW_CASE = '(new case)'
for argument in [argument for argument in sys.argv[1:] if argument.startswith('--on-top=')]:
    sys.argv.remove(argument)
    list_path = argument[len('--on-top='):]
    for row_number, row in enumerate(open(list_path)):
        if row_number:
            row_program, case, old, new, rule = row.rstrip('\n').split('\t')
            if row_program.endswith('-spesh') or row_program.endswith('-nospesh'):
                row_program = row_program.rsplit('-', 1)[0]
            on_top.setdefault(row_program, {})[case] = (old, new, os.path.basename(list_path))
on_top_applied = set()

def lines_of(path):
    lines = {}
    for line in open(path, errors='replace'):
        line = line.rstrip('\n')
        case, separator, value = line.partition(': ')
        if not separator:
            case, value = line.rstrip(':'), ''
        lines[case] = value
    return lines

p6int, p6num, serial = (lines_of(path) for path in sys.argv[1:4])
serial_read = lines_of(sys.argv[4]) if len(sys.argv) > 4 else None
census_path = sys.argv[5] if len(sys.argv) > 5 else None
problems = 0
named = {'p6int': set(), 'p6num': set(), 'p6-serial': set()}

def check(rule, program_name, lines, expectations, output_name=None):
    # program_name is the output whose added lines the cases are counted
    # with at the end; output_name is the output the lines were read from,
    # where that is another (the cross-read).
    global problems
    wrong = 0
    output_name = output_name or program_name
    for case, expected in expectations:
        named[program_name].add(case)
        printed = lines.get(case)
        if case in on_top.get(output_name, {}):
            old, new, list_name = on_top[output_name][case]
            on_top_applied.add((output_name, case))
            if expected != old:
                wrong += 1
                print('  NOT THE OLD TEXT OF %s %s\n    the rule: %s\n    the list: %s' % (list_name, case, str(expected)[:300], old[:300]))
            expected = new
        if printed != expected:
            wrong += 1
            print('  NOT AS THE RULE %s\n    expected: %s\n    printed:  %s' % (case, str(expected)[:300], str(printed)[:300]))
    problems += wrong
    print('%s: %d lines checked, %d not as the rule' % (rule, len(expectations), wrong))

# A, p6int: compose.unsigned.<v>.stores.
unsigned_values = [case.split('.')[2] for case in p6int if re.fullmatch(r'compose\.unsigned\.[0-9m]+\.spec', case)]
check('A p6int compose.unsigned.<v>.stores (%d values)' % len(unsigned_values), 'p6int', p6int,
      [('compose.unsigned.%s.stores' % value,
        p6int['compose.bits.16.%s.stores' % ('signed' if value == '0' else 'unsigned')]) for value in unsigned_values])
# A, p6num: a refused compose on a 64-bit type.
check('A p6num compose.rejected.after64', 'p6num', p6num,
      [('compose.rejected.after64.%s.spec' % bits, 'prim=2 bits=64 unsigned=0') for bits in ('0', '16', '128')]
      + [('compose.rejected.after64.%s.stores' % bits, p6num['compose.bits.64.stores']) for bits in ('0', '16', '128')])
# D, p6int: the same compose again.
same = []
for bits in (1, 2, 4, 8, 16, 32, 64):
    for sign in ('signed', 'unsigned'):
        for part in ('spec', 'stores'):
            same.append(('compose.second.same.%d.%s.%s' % (bits, sign, part), p6int['compose.bits.%d.%s.%s' % (bits, sign, part)]))
for part in ('spec', 'stores'):
    same.append(('compose.second.same.unsigned.omitted.%s' % part, p6int['compose.bits.16.unsigned.%s' % part]))
check('D p6int compose.second.same', 'p6int', p6int, same)
int_refusal = 'DIED MVMP6int: Type instantiated is already composed with another width or signedness'
check('D p6int compose.instance.first', 'p6int', p6int,
      [('compose.instance.first.%s.%s' % (path, target), int_refusal) for path in ('box', 'create', 'clone') for target in ('8', '16u')]
      + [('compose.instance.first.same', 'composed; prim=1 bits=64 unsigned=0'),
         ('compose.instance.first.attribute', int_refusal)])
# D, p6num.
num_refusal = 'DIED MVMP6num: Type instantiated is already composed with another width'
check('D p6num compose.second.same, compose.instance.first', 'p6num', p6num,
      [('compose.second.same.%d.%s' % (bits, part), p6num['compose.bits.%d.%s' % (bits, part)]) for bits in (32, 64) for part in ('spec', 'stores')]
      + [('compose.instance.first.box.32', num_refusal), ('compose.instance.first.clone.32', num_refusal),
         ('compose.instance.first.same', 'composed; prim=2 bits=64 unsigned=0')])

# p6-serial: the reader's line is <case>.roundtrip in the writer's output
# and <case>.read in the cross-read's.
def serial_expectations(part, source):
    def line_of(case):
        return source[case + '.' + part]
    expectations = []
    for name, width in (('65544', 65544), ('32768', 32768), ('3', 3), ('0', 0), ('128', 128), ('m8', -8)):
        expectations.append(('int.crafted.%s.%s' % (name, part), 'DIED MVMP6int: Unsupported int size (%dbit)' % width))
    for value in ('2', '256'):
        expectations.append(('int.crafted.unsigned.%s.%s' % (value, part), line_of('int.u16')))
    for width in (16, 8, 4, 2, 1, 3, 0, 128):
        expectations.append(('num.crafted.%d.%s' % (width, part), 'DIED MVMP6num: Unsupported num size (%dbit)' % width))
    expectations.append(('num.crafted.32.%s' % part, line_of('num.n32')))
    expectations.append(('num.crafted.64.%s' % part, line_of('num.n64')))
    expectations.append(('int.recomposed.after.read.%s' % part,
                         'DIED MVMP6int: Type recomposed is already composed with another width or signedness'))
    return expectations
check('A B D p6-serial roundtrip', 'p6-serial', serial, serial_expectations('roundtrip', serial))
if serial_read is not None:
    check('A B D p6-serial cross-read', 'p6-serial', serial_read, serial_expectations('read', serial_read), 'p6-serial-read')
# Task 3: the whole lines of E-new-lines.tsv.
expected_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'pb-expected')
new_lines = {'p6int': [], 'p6-serial': [], 'p6-serial-read': [], 'p6int-census': []}
for row_number, row in enumerate(open(os.path.join(expected_dir, 'E-new-lines.tsv'))):
    if row_number:
        program_name, case, expected_line, rule = row.rstrip('\n').split('\t')
        new_lines[program_name].append((case, expected_line))
check('E p6int opaque.subbyte.last.*, loop.opaque.subbyte.* (E-new-lines.tsv)', 'p6int', p6int, new_lines['p6int'])
check('E D p6-serial opaque.subbyte.*, opaque.slot.type.unused roundtrip (E-new-lines.tsv)', 'p6-serial', serial, new_lines['p6-serial'])
named['p6-serial-read'] = set()
if serial_read is not None:
    check('E D p6-serial cross-read (E-new-lines.tsv)', 'p6-serial-read', serial_read, new_lines['p6-serial-read'])
# Task 7: the new cases of the lists given with --on-top, and then every row
# of those lists for these outputs must have been met by a rule above.
if on_top:
    for output_name, lines in (('p6int', p6int), ('p6num', p6num), ('p6-serial', serial), ('p6-serial-read', serial_read)):
        if lines is None:
            continue
        new_cases = [(case, new) for case, (old, new, list_name) in on_top.get(output_name, {}).items() if old == NEW_CASE]
        wrong = 0
        for case, new in new_cases:
            named[output_name].add(case)
            on_top_applied.add((output_name, case))
            if lines.get(case) != new:
                wrong += 1
                print('  NOT AS THE LIST %s\n    expected: %s\n    printed:  %s' % (case, new[:300], str(lines.get(case))[:300]))
        problems += wrong
        print('on top, %s: %d new cases checked, %d not as the list' % (output_name, len(new_cases), wrong))
        unmet = [case for case in on_top.get(output_name, {}) if (output_name, case) not in on_top_applied]
        problems += len(unmet)
        print('on top, %s: %d rows, %d that no rule above names%s'
              % (output_name, len(on_top.get(output_name, {})), len(unmet), ''.join('\n  NO RULE FOR ' + case for case in unmet)))
# The object sizes: the sp_fastcreate line of each routine
# census_<name>_create, reduced to its size literal and the type it names.
if census_path is not None:
    census = {}
    for line in open(census_path):
        match = re.fullmatch(r'(census_\w+_create) #(\d+): sp_fastcreate r\d+\(\d+\), liti16\((\d+)\), sslot\(\d+\) # sp_fastcreate of a (\w+)\n?', line)
        if match:
            census.setdefault(match.group(1), []).append('sp_fastcreate liti16(%s) of a %s' % (match.group(3), match.group(4)))
    wrong = 0
    for routine, expected_line in new_lines['p6int-census']:
        if census.get(routine) != [expected_line]:
            wrong += 1
            print('  NOT AS THE RULE %s\n    expected: one line, %s\n    printed:  %s' % (routine, expected_line, census.get(routine)))
    problems += wrong
    print('E p6int census, object sizes (E-new-lines.tsv): %d routines checked, %d not as the rule' % (len(new_lines['p6int-census']), wrong))

# New lines no rule names. The writer's .blob and .strings lines of the new
# serialization cases are the material of the cases, not expectations.
for program_name, lines, base_path in (('p6int', p6int, 'p6int'), ('p6num', p6num, 'p6num'), ('p6-serial', serial, 'p6-serial')):
    base = lines_of(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'pb-expected', 'base-lines', '%s.out' % base_path))
    added = [case for case in lines if case not in base]
    material = [case for case in added if program_name == 'p6-serial' and (case.endswith('.blob') or case.endswith('.strings'))]
    roundtrips = set(named[program_name])
    unnamed = [case for case in added if case not in roundtrips and case not in material]
    problems += len(unnamed)
    print('%s: %d lines added (%d checked above, %d blob and string-heap lines), %d unnamed%s'
          % (program_name, len(added), len([case for case in added if case in roundtrips]), len(material), len(unnamed),
             ''.join('\n  UNNAMED ' + case for case in unnamed)))
print('problems: %d' % problems)
sys.exit(1 if problems else 0)
