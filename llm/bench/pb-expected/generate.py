#!/usr/bin/env python3
# generate.py DIFF_DIR OUT_DIR: the expected-differences lists of the
# ported-bugs interlude (plan Task 1 Step 7), written from the spec's
# definitions (traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md,
# "What each fix defines") before any fix exists.
#
# DIFF_DIR is a directory diff.sh left for the branch's start
# (<MoarVM>/.superpowers/pb/base/diff-c4): the lines of the default build's
# outputs are read from head-<program>-spesh-1.out (the two settings and the
# three runs print the same lines, and so do the three builds: diff.sh
# exited 0). Or it is pb-expected/base-lines, the copies of those five files
# kept with the lists (<program>.out). OUT_DIR gets one file per area, <area>.tsv, with a header and
# one row per line that changes:
#     program  case  old  new  rule
# `program` is diff.sh's name of the differential program (p6int, p6num,
# p6-serial, diff-nqp; p6-serial-read is the cross-read of p6-serial, whose
# <case>.read line is the writer's <case>.roundtrip line, read from
# head-p6-serial-read-spesh.out), `old` the text after "<case>: " at the start, `new`
# the text the unchanged program prints at the tip, `rule` the definition
# the new text follows from. A line that two areas change is in the list of
# the later one (the order of the work: A, B, C, D, F, E, G, H) with both
# named in `rule`; the lists give the text at the tip, not after each area.
# Rows are only written where old and new differ. Each rule below says, in
# its comment, which of the spec's sentences it applies.
#
# No line of the other programs is expected to change: diff-raku
# (vmarray-diff.raku), serial (vmarray-serial.nqp), devirt, p6str, p6-raku
# (p6-diff.raku); nor is any line listed for areas B, C, F and G, whose
# fixed behaviour the programs do not reach today (new-cases.tsv has the
# cases they should gain), nor for area H, which is dropped (see below).
#
# Brought in line with the spec's "Amendments after task 1" on 2026-12-06
# (Task 2 Step 0), before any fix: area H's list is empty (the code that
# wrote its rows is taken out, see the end of this file), and each
# assumption below says how it was settled. The rows of A, D and E are the
# ones Task 1 wrote: this change does not touch them (checked by running
# the file again: A.tsv, D.tsv and E.tsv byte-identical).
#
# What the lists assume where the spec leaves a text or an order open:
#  1. Area D, a second compose that names the type's width and leaves
#     `unsigned` out, on an unsigned type (p6int compose.live.*.unsigned.back):
#     taken as "the result is the same" (the signedness the type has is
#     kept), so accepted; the six lines do not change. If a compose without
#     `unsigned` means signed, they become the refusal for u64.
#     SETTLED as assumed (amendments, "Settled by the controller").
#  2. Area D on top of C2 (kept): `integer` without `bits` means 64 bits, so
#     on a composed type of another width it is refused
#     (compose.nobits.after8.*, .after16u.*, .bits.null.spec).
#  3. Areas A and D together: a read that throws (a `bits` or `unsigned` of
#     the wrong kind) throws before D's check, which needs both values, so
#     the compose.badinfo.*.compose lines keep their text.
#  4. Area G: the spec gives no text for OB11's refusal and no order between
#     it and the existing refusal of a sub-byte element type. The 705
#     <kind>.late.* lines and u4.late.serialize compose a 4-bit or 1-bit
#     element type on a type that has an instance; the lists assume the
#     existing width refusal still comes first (it is part of working out
#     the kind), so those lines do not change. If OB11's check comes first
#     all 706 take its text.
#     SETTLED as assumed: the existing refusal of a sub-byte element type
#     runs first; OB11's message is "MVMArray: Type %s already has instances
#     and cannot be composed with another element kind".
#  5. Area H, a source that is not a VMArray: the spec's definition (the
#     source is asked for its elements) is applied, so a hash with an
#     element is refused by VMHash's own positional-access message, before
#     the target is changed. The builds of the branch's start already refuse
#     with "MVMArray: Can only splice from a VMArray, got a VMHash"; if that
#     refusal is kept instead, the twelve cfix.*.splice.fromhash.full lines
#     do not change.
#     VOID: area H is dropped, the refusal of the start builds is kept, the
#     twelve lines do not change. The rows this assumption wrote rested on
#     one more assumption that this list did not state (found by the review
#     of Task 1): the text after " / " in each line, the dump of the target
#     array, was copied from the old line, that is, the new refusal was
#     assumed to come before the target is changed for every one of the
#     twelve kinds, and VMHash's message was assumed to name the boot type
#     ("for type BOOTHash"). It was said only in the rule column of the
#     rows.
#  6. Area H, string into object: decision 2 is applied as written (every
#     pair across classes throws); the start builds allow this one pair on
#     purpose ("a string is an object"). The text is the one the other pairs
#     have today.
#     VOID: area H is dropped; string into object stays allowed
#     (cfix.cross.obj.from.str does not change).
#  7. Area A, the message for a C type code whose width is refused (P6num's
#     long double, code -3): "prints the value that was given" is taken to
#     mean the width the code maps to, as today ("(128bit)"), not the code
#     ("(-3bit)"): compose.ctype.m3.compose and
#     compose.rejected.after32.m3.compose of p6num do not change.
#     Not ruled on; Task 2 keeps it (the message prints the width a C type
#     code stands for, and the value given when it is no code).
#  8. (Added 2026-12-06.) Area A, the deserializer and `unsigned`: no line of
#     the unchanged programs depends on it (after area A no compose writes
#     an `unsigned` other than 0 or 1); the new cases
#     int.crafted.unsigned.<2|256>.read do. SETTLED: the deserializer reads
#     any non-zero `unsigned` as 1, as compose does by decision 3.
import os, sys

diff_dir, out_dir = sys.argv[1], sys.argv[2]

def output_path(program):
    """The base output of a program: diff.sh's file name, or the copy's."""
    for name in ('head-%s-spesh-1.out' % program, 'head-%s-spesh.out' % program, '%s.out' % program):
        path = os.path.join(diff_dir, name)
        if os.path.exists(path):
            return path
    sys.exit('generate.py: no output of %s in %s' % (program, diff_dir))

def lines_of(program):
    lines = {}
    for line in open(output_path(program), errors='replace'):
        line = line.rstrip('\n')
        case, separator, value = line.partition(': ')
        if not separator:
            case, value = line.rstrip(':'), ''
        lines[case] = value
    return lines

rows = {area: [] for area in 'ABCDEFGH'}
problems = []

def change(area, program, lines, case, new, rule):
    if case not in lines:
        problems.append('%s: no line %s' % (program, case))
        return
    if lines[case] != new:
        rows[area].append((program, case, lines[case], new, rule))

def value_of_name(name):
    """The number a case name stands for: m3 is -3."""
    return -int(name[1:]) if name.startswith('m') else int(name)

# ------------------------------------------------------------------ p6int
p6int = lines_of('p6int')
STORES_64 = p6int['compose.bits.64.signed.stores']
STORES_16U = p6int['compose.bits.16.unsigned.stores']
STORES_16 = p6int['compose.bits.16.signed.stores']
STORES_32 = p6int['compose.bits.32.signed.stores']
SPEC_FRESH = 'prim=1 bits=64 unsigned=0'
SPEC_16U = 'prim=10 bits=16 unsigned=1'
def int_refusal(type_name):
    return 'DIED MVMP6int: Type %s is already composed with another width or signedness' % type_name
FAILED_LEAVES = 'A: a compose that throws leaves the type exactly as it was'

for case in sorted(p6int):
    parts = case.split('.')
    # Area A, a compose that throws leaves the type as it was: a new type
    # stays 64 bits, signed.
    if case.startswith('compose.rejected.') and parts[2] != 'after16u' and case.endswith('.stores'):
        change('A', 'p6int', p6int, case, STORES_64, FAILED_LEAVES + ' (a new type: 64 bits, signed)')
    # The same on a type composed to 16 bits, unsigned, before; the compose
    # to 32 bits after it is a second compose to another width (area D).
    if case.startswith('compose.rejected.after16u.'):
        if case.endswith('.then32.spec'):
            change('D', 'p6int', p6int, case, int_refusal('u16'), 'A+D: the type is still 16 bits, unsigned; a compose to 32 bits is refused')
        elif case.endswith('.then32.stores'):
            change('D', 'p6int', p6int, case, STORES_16U, 'A+D: the type is still 16 bits, unsigned')
        elif case.endswith('.spec'):
            change('A', 'p6int', p6int, case, SPEC_16U, FAILED_LEAVES + ' (16 bits, unsigned)')
        elif case.endswith('.stores'):
            change('A', 'p6int', p6int, case, STORES_16U, FAILED_LEAVES + ' (16 bits, unsigned)')
    # Area A, the 64-bit value is checked, not the value narrowed to 16
    # bits, and the message prints the value that was given.
    if case.startswith('compose.narrowed.'):
        given = value_of_name(parts[2])
        if case.endswith('.compose'):
            change('A', 'p6int', p6int, case, 'DIED MVMP6int: Unsupported int size (%dbit)' % given,
                   'A: the 64-bit value is checked against the accepted widths; the message prints the value given')
        elif case.endswith('.spec'):
            change('A', 'p6int', p6int, case, SPEC_FRESH, FAILED_LEAVES + ' (a new type)')
        elif case.endswith('.stores'):
            change('A', 'p6int', p6int, case, STORES_64, FAILED_LEAVES + ' (a new type)')
    # Area A (C3): any non-zero `unsigned` is stored as 1.
    if case.startswith('compose.unsigned.') and parts[2] not in ('sticky', 'cleared') and value_of_name(parts[2]) != 0:
        change('A', 'p6int', p6int, case, SPEC_16U, 'A (decision 3): `unsigned` is stored as 0 or 1, any non-zero value meaning unsigned')
    # Area A (D4): a throw while `unsigned` is read comes before anything is stored.
    if case.startswith('compose.badinfo.') and case.endswith('.stores'):
        change('A', 'p6int', p6int, case, STORES_16U, FAILED_LEAVES + ' (16 bits, unsigned: nothing is stored before every read has passed)')
    # The two types a failed compose left behind are now a 16-bit signed and
    # a 16-bit unsigned type: every line of theirs is the line of that type
    # (the debug name in a message stays the type's own).
    for failed_name, healthy_name in (('failed3', 'i16'), ('failed0', 'u16')):
        if failed_name in parts and parts[0] != 'isint':  # isint is 1 for any box: no change
            reference_case = '.'.join(healthy_name if part == failed_name else part for part in parts)
            if reference_case not in p6int:
                problems.append('p6int: no reference line %s for %s' % (reference_case, case))
                continue
            change('A', 'p6int', p6int, case, p6int[reference_case].replace('(%s)' % healthy_name, '(%s)' % failed_name),
                   FAILED_LEAVES + ' (the line of %s)' % reference_case)

change('A', 'p6int', p6int, 'compose.nointeger.after0.spec', SPEC_16U + ' ' + STORES_16U, FAILED_LEAVES + '; a compose without `integer` changes nothing')
change('A', 'p6int', p6int, 'compose.nointeger.after3.spec', 'after the failure %s then %s %s' % (SPEC_16U, SPEC_16U, STORES_16U), FAILED_LEAVES + '; a compose without `integer` changes nothing')
change('A', 'p6int', p6int, 'compose.nointeger.after128.spec', 'after the failure prim=1 bits=32 unsigned=0 then prim=1 bits=32 unsigned=0 ' + STORES_32, FAILED_LEAVES + '; a compose without `integer` changes nothing')
change('A', 'p6int', p6int, 'compose.nointeger.integer.null.after3.spec', 'prim=1 bits=16 unsigned=0 ' + STORES_16, FAILED_LEAVES)
change('A', 'p6int', p6int, 'compose.nointeger.float.after3.spec', 'prim=1 bits=16 unsigned=0 ' + STORES_16, FAILED_LEAVES)

# Area D: a second compose to another width or signedness throws.
SECOND = 'D: a compose of a composed type whose result would be another width or signedness throws'
change('D', 'p6int', p6int, 'compose.nobits.after8.spec', int_refusal('i8'), SECOND + ' (`integer` without `bits` means 64 bits, C2 kept)')
change('D', 'p6int', p6int, 'compose.nobits.after8.stores', int_refusal('i8'), SECOND + ' (`integer` without `bits` means 64 bits, C2 kept)')
change('D', 'p6int', p6int, 'compose.nobits.after16u.spec', int_refusal('u16'), SECOND + ' (`integer` without `bits` means 64 bits, C2 kept)')
change('D', 'p6int', p6int, 'compose.nobits.after16u.unsigned0.spec', int_refusal('u16'), SECOND)
change('D', 'p6int', p6int, 'compose.nobits.bits.null.spec', int_refusal('i8'), SECOND + ' (a null `bits` means 64 bits)')
change('D', 'p6int', p6int, 'compose.unsigned.sticky.spec', int_refusal('u8'), SECOND)
change('D', 'p6int', p6int, 'compose.unsigned.cleared.spec', int_refusal('u8'), SECOND)
change('D', 'p6int', p6int, 'compose.second.8.then.32', int_refusal('i8'), SECOND)
change('D', 'p6int', p6int, 'compose.second.64.then.1.then.16u', int_refusal('i64'), SECOND + ' (the first of the two)')
for case in sorted(p6int):
    parts = case.split('.')
    if case.startswith('compose.live.'):
        type_name = ('u' if parts[3] == 'unsigned' else 'i') + '64'
        if case.endswith('.read'):
            change('D', 'p6int', p6int, case, int_refusal(type_name), SECOND + ' (boxes exist)')
        elif case.endswith('.clone'):
            change('D', 'p6int', p6int, case, 'DIED Cannot unbox a type object (NQPMu) to an int.',
                   'D: the compose before the clone threw, so the case reads the variable it never assigned')
        # .back composes to 64 bits again, which the type has: accepted, the same line.
    if case.startswith('opaque.retyped.') and case.endswith('.narrow'):
        change('D', 'p6int', p6int, case, int_refusal('i64'), SECOND + ' (an attribute slot exists)')
    if case.startswith('opaque.retyped.') and case.endswith('.wide'):
        change('D', 'p6int', p6int, case, p6int['opaque.retyped.fresh'], 'D: the compose to 64 bits, signed, changes nothing and is accepted; the slot was never narrowed')

# Area E: a 1-, 2- or 4-bit attribute has a byte of its own. The object of
# the case, attribute by attribute: (name, bits read, own value).
subbyte_width = {'before': 8, 'four': 8, 'after4': 8, 'two': 8, 'after2': 16, 'one': 8, 'after1': 32, 'last': 8}
subbyte_order = ['before', 'four', 'after4', 'two', 'after2', 'one', 'after1', 'last']
subbyte_value = {name: 0 for name in subbyte_order}
PATTERN = 0x0123456789ABCDEF
def subbyte_dump():
    parts = []
    for name in subbyte_order:
        width = subbyte_width[name]
        unsigned_read = subbyte_value[name] & ((1 << width) - 1)
        signed_read = unsigned_read - (1 << width) if unsigned_read >> (width - 1) else unsigned_read
        parts.append('%s=%d/%d' % (name, signed_read, unsigned_read))
    return ' '.join(parts)
OWN_BYTE = 'E: a sub-byte integer attribute has one byte of its own; a bind of it or of its neighbour changes that attribute only'
change('E', 'p6int', p6int, 'opaque.subbyte.fresh', subbyte_dump(), OWN_BYTE)
for step, attribute, bound in (('before.17', 'before', 17), ('after4.200', 'after4', 200), ('after2.m2', 'after2', -2),
        ('after1.pattern', 'after1', PATTERN), ('last.m1', 'last', -1), ('four.7', 'four', 7), ('four.m8', 'four', -8),
        ('four.255', 'four', 255), ('two.3', 'two', 3), ('two.256', 'two', 256), ('one.1', 'one', 1), ('one.m1', 'one', -1),
        ('after4.again', 'after4', 9)):
    subbyte_value[attribute] = bound
    change('E', 'p6int', p6int, 'opaque.subbyte.' + step, subbyte_dump(), OWN_BYTE)
change('E', 'p6int', p6int, 'opaque.subbyte.clone', subbyte_dump(), OWN_BYTE)

# ------------------------------------------------------------------ p6num
p6num = lines_of('p6num')
NUM_STORES_32 = p6num['compose.bits.32.stores']
NUM_STORES_64 = p6num['compose.bits.64.stores']
NUM_SPEC_32 = 'prim=2 bits=32 unsigned=0'
def num_refusal(type_name):
    return 'DIED MVMP6num: Type %s is already composed with another width' % type_name
for case in sorted(p6num):
    parts = case.split('.')
    if case.startswith('compose.rejected.after32.'):
        if case.endswith('.then32.spec') or case.endswith('.then32.stores'):
            pass  # the compose to 32 bits changes nothing: accepted, the same lines
        elif case.endswith('.spec'):
            change('A', 'p6num', p6num, case, NUM_SPEC_32, FAILED_LEAVES + ' (32 bits)')
        elif case.endswith('.stores'):
            change('A', 'p6num', p6num, case, NUM_STORES_32, FAILED_LEAVES + ' (32 bits)')
    if case.startswith('compose.narrowed.'):
        given = value_of_name(parts[2])
        if case.endswith('.compose'):
            change('A', 'p6num', p6num, case, 'DIED MVMP6num: Unsupported num size (%dbit)' % given,
                   'A: the 64-bit value is checked against the accepted widths; the message prints the value given')
        elif case.endswith('.spec'):
            change('A', 'p6num', p6num, case, 'prim=2 bits=64 unsigned=0', FAILED_LEAVES + ' (a new type)')
        elif case.endswith('.stores'):
            change('A', 'p6num', p6num, case, NUM_STORES_64, FAILED_LEAVES + ' (a new type)')
    for failed_name in ('failed16', 'failed0'):
        if failed_name in parts and parts[0] != 'isnum':  # isnum is 1 for any box: no change
            reference_case = '.'.join('n32' if part == failed_name else part for part in parts)
            if reference_case not in p6num:
                problems.append('p6num: no reference line %s for %s' % (reference_case, case))
                continue
            change('A', 'p6num', p6num, case, p6num[reference_case].replace('(n32)', '(%s)' % failed_name),
                   FAILED_LEAVES + ' (the line of %s)' % reference_case)
change('A', 'p6num', p6num, 'compose.nofloat.after0.spec', NUM_SPEC_32 + ' ' + NUM_STORES_32, FAILED_LEAVES)
change('A', 'p6num', p6num, 'compose.nofloat.after16.spec', 'after the failure %s then %s %s' % (NUM_SPEC_32, NUM_SPEC_32, NUM_STORES_32), FAILED_LEAVES)
change('A', 'p6num', p6num, 'compose.nofloat.after128.spec', 'after the failure %s then %s %s' % (NUM_SPEC_32, NUM_SPEC_32, NUM_STORES_32), FAILED_LEAVES)
change('A', 'p6num', p6num, 'compose.nobits.after16.spec', NUM_SPEC_32 + ' ' + NUM_STORES_32, FAILED_LEAVES)
change('A', 'p6num', p6num, 'compose.nofloat.float.null.after16.spec', NUM_SPEC_32 + ' ' + NUM_STORES_32, FAILED_LEAVES)
NUM_SECOND = 'D: a compose of a composed type whose result would be another width throws'
change('D', 'p6num', p6num, 'compose.second.32.then.64.then.32', num_refusal('n32'), NUM_SECOND + ' (the first of the two)')
change('D', 'p6num', p6num, 'compose.live.64.read.at.32', num_refusal('n64'), NUM_SECOND + ' (a box exists)')
change('D', 'p6num', p6num, 'compose.live.32.read.at.64', num_refusal('n32'), NUM_SECOND + ' (a box exists)')
change('D', 'p6num', p6num, 'opaque.retyped.narrow', num_refusal('n64'), NUM_SECOND + ' (an attribute slot exists)')
change('D', 'p6num', p6num, 'opaque.retyped.wide', p6num['opaque.retyped.fresh'], 'D: the compose to 64 bits changes nothing and is accepted; the slot was never narrowed')

# -------------------------------------------------------------- p6-serial
serial = lines_of('p6-serial')
serial_read = lines_of('p6-serial-read')
def same_as(case, reference_case, rule):
    for part in ('blob', 'roundtrip'):
        change('A', 'p6-serial', serial, '%s.%s' % (case, part), serial['%s.%s' % (reference_case, part)], rule + ' (the line of %s.%s)' % (reference_case, part))
    change('A', 'p6-serial-read', serial_read, case + '.read', serial_read[reference_case + '.read'], rule + ' (the line of %s.read)' % reference_case)
same_as('int.unsigned2', 'int.u16', 'A (decision 3): `unsigned` 2 is stored as 1, so the type written is a 16-bit unsigned one')
same_as('int.unsigned256', 'int.u16', 'A (decision 3): `unsigned` 256 is stored as 1, so the type written is a 16-bit unsigned one')
NARROWED = 'A: a compose with a width of 65544 throws, so the case has no type to write'
change('A', 'p6-serial', serial, 'int.narrowed65544.blob', 'DIED MVMP6int: Unsupported int size (65544bit)', NARROWED)
change('A', 'p6-serial', serial, 'int.narrowed65544.strings', '0 ', NARROWED)
change('A', 'p6-serial', serial, 'int.narrowed65544.roundtrip', 'DIED no blob', NARROWED)
change('A', 'p6-serial-read', serial_read, 'int.narrowed65544.read', 'DIED no blob', NARROWED)
for case, reference_case in (('num.failed16', 'num.n32'), ('num.failed8', 'num.n64'), ('num.failed1', 'num.n32'),
        ('num.failed2', 'num.n32'), ('num.failed4', 'num.n64'), ('int.failed3', 'int.i16'), ('int.failed0', 'int.i16'),
        ('int.failed128', 'int.i32'), ('num.failed3', 'num.n32'), ('num.failed0', 'num.n32'), ('num.failed128', 'num.n32')):
    same_as(case, reference_case, FAILED_LEAVES + ', so the type written is the one composed before')

# --------------------------------------------------------------- diff-nqp
# Area H is dropped (the owner, 2026-12-06, spec "Amendments after task 1",
# 3): at the branch's start a source that is not a VMArray is refused before
# anything is copied and every pair of element classes throws except string
# into object, which stays allowed. No line of diff-nqp changes for it, so
# H.tsv has its header and no row. Until 2026-12-06 this part wrote thirteen
# rows (cfix.cross.obj.from.str and the twelve
# cfix.<kind>.splice.fromhash.full lines) from assumptions 5 and 6.

header = 'program\tcase\told\tnew\trule\n'
os.makedirs(out_dir, exist_ok=True)
for area, area_rows in rows.items():
    with open(os.path.join(out_dir, area + '.tsv'), 'w') as out:
        out.write(header)
        for row in area_rows:
            out.write('\t'.join(row) + '\n')
    by_program = {}
    for row in area_rows:
        by_program[row[0]] = by_program.get(row[0], 0) + 1
    print('%s: %d lines%s' % (area, len(area_rows), ''.join(' %s %d' % item for item in sorted(by_program.items()))))
for problem in problems:
    print('PROBLEM:', problem)
