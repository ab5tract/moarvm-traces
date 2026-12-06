#!/usr/bin/env python3
# new-cases-check.py P6INT_OUT P6NUM_OUT P6SERIAL_OUT [P6SERIAL_READ_OUT]:
# the cases Task 2 of the ported-bugs interlude added to the differential
# programs, held to pb-expected/new-cases.tsv (areas A, B and D). Each
# argument is an output of the program (diff.sh's
# head-<program>-spesh-1.out; the fourth, head-p6-serial-read-spesh.out,
# is the cross-read). Prints one line per rule with the number of lines
# checked, every line that is not as the rule says, and the number of new
# lines no rule names. Exit 0 when every line is as its rule says and no
# new line is unnamed.
import os, re, sys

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
problems = 0
named = {'p6int': set(), 'p6num': set(), 'p6-serial': set()}

def check(rule, program_name, lines, expectations):
    global problems
    wrong = 0
    for case, expected in expectations:
        named[program_name].add(case)
        printed = lines.get(case)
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
    check('A B D p6-serial cross-read', 'p6-serial', serial_read, serial_expectations('read', serial_read))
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
