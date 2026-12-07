#!/usr/bin/env python3
# generate-D2-G2.py OUT_DIR: the expected-differences lists of Task 7 of the
# ported-bugs interlude, D2.tsv and G2.tsv, written from the spec's
# "Amendment after the hand-back (2026-12-07)" before the library changes
# (2026-12-07): no build printed the new texts when this file was written.
#
# The older lists (A.tsv to H.tsv, new-cases.tsv, E-new-lines.tsv,
# G-new-lines.tsv) describe the branch's start against the campaign's tip
# (MoarVM 2b8dab957; the default build's lines there are the kept outputs
# <MoarVM>/.superpowers/pb/task5/diff-c4/head-*). They stay as they are.
# These two describe that tip against Task 7's:
#     program  case  old  new  rule
# as D.tsv has it, `old` being the text after "<case>: " at the campaign's
# tip and `new` the text at Task 7's. Two things are added to D.tsv's form:
#   - a row whose `old` is "(new case)" is a line the differential programs
#     gain in Task 7: nothing printed it at the campaign's tip;
#   - `program` is diff.sh's name of the output (p6int, p6num, p6-serial,
#     p6-serial-read, diff-nqp, serial, serial-read) and the row holds for
#     both specialiser settings, or that name with "-spesh" or "-nospesh"
#     after it, and the row holds for that setting alone. The case is the
#     case as printed: with ".roundtrip" in a writer's output and ".read" in
#     a cross-read's.
#
# D2.tsv: area D's two texts (P6int, P6num).
#   A type that has been composed with its key, or was read from serialized
#   data (which counts as composed), keeps
#       MVMP6int: Type %s is already composed with another width or signedness
#       MVMP6num: Type %s is already composed with another width
#   whether or not it has also been used. A type that was never composed
#   and is in use gets
#       MVMP6int: Type %s is already in use and cannot be composed with another width or signedness
#       MVMP6num: Type %s is already in use and cannot be composed with another width
# G2.tsv: the array's text for a first compose of a type in use.
#       MVMArray: Type %s already has instances and cannot be composed with another element kind
#   becomes
#       MVMArray: Type %s is already in use and cannot be composed with another element kind
#   wherever it is printed; "is already composed with another element kind"
#   (upstream #2081) stays.
#
# The candidates were every line of the default build at the campaign's tip
# that holds "already composed with another width" (55 a setting: p6int 40,
# p6num 6, p6-serial 2, p6-serial-read 2, diff-nqp 3, serial 1, serial-read
# 1) or "already has instances" (17 with the specialiser, 16 without). Each
# was decided by reading its case in the program:
#
# P6 lines that KEEP the old text (39), because the type the refused
# compose is called on was composed before, by int_type() / num_type() (a
# compose with the key that succeeded) or by the deserializer:
#   p6int  compose.rejected.after16u.<0|3|128>.then32.spec (3): int_type(16, 1)
#   p6int  compose.nobits.after8.spec, .after8.stores, .after16u.spec,
#          .after16u.unsigned0.spec, .bits.null.spec (5): int_type(8, 0), int_type(16, 1)
#   p6int  compose.unsigned.sticky.spec, .cleared.spec (2): int_type(8, 1)
#   p6int  compose.second.8.then.32, compose.second.64.then.1.then.16u (2): int_type
#   p6int  compose.live.<32|16|8|4|2|1>.<signed|unsigned>.read (12): int_type(64, ...),
#          then boxes of it: composed and used
#   p6int  opaque.retyped.*.narrow (9): $retyped_type is int_type(64, 0), then
#          the attribute type of a class: composed and used
#   p6num  compose.second.32.then.64.then.32, compose.live.64.read.at.32,
#          compose.live.32.read.at.64, opaque.retyped.narrow (4): num_type(...)
#   p6-serial, p6-serial-read  int.recomposed.after.read.roundtrip / .read (2):
#          the type was read from a blob
#
# P6 lines that CHANGE (16), because nothing composed the type: it is made
# by nqp::newtype and then only used:
#   p6int  compose.instance.first.<box|create|clone>.<8|16u> (6): one object
#          of the type; compose.instance.first.attribute (1): a class laid a
#          slot out from it
#   p6num  compose.instance.first.<box|clone>.32 (2)
#   p6-serial, p6-serial-read  opaque.slot.type.unused.roundtrip / .read (2):
#          slot_type is made by slot_type_context() in the writer and in the
#          reader, never composed; P6opaque's compose (the writer) or its
#          deserialize_repr_data (the cross-read) laid a slot out from it.
#          The type is not read from a blob: the class's blob names it by
#          its own context
#   diff-nqp  elemtype.int.late, elemtype.num.late, elemtype.int.second (3):
#          the element type is made by nqp::newtype and the array type's
#          compose took its kind from it
#   serial, serial-read  late.elemtype.roundtrip / .read (2): the element
#          type is made by late_elem_context() in the writer and in the
#          reader, never composed; the array type's compose or its
#          deserialize_repr_data marked it
#
# The array's lines: all 17 change (the text is printed by one throw, and
# it is that throw's text that changes). i8.late.emitted prints it with the
# specialiser only (without, nothing has used the type and the compose is
# accepted), and i8.late.refused.then holds both array texts, of which the
# first changes.
#
# New cases (the differential programs gain them in Task 7, so that each
# text is compared between the builds for a type without a name, for one
# type that goes from "in use" to "composed", and for a P6num type read
# from a blob):
#   p6int  compose.instance.first.anon.8   a type without a debug name, one
#          box, composed to 8 bits
#   p6int  compose.instance.first.then     a named type, one box; composed to
#          8 bits (refused, in use), to 16 bits unsigned (refused, in use:
#          the refused compose did not make the type composed), to 64 bits
#          signed (what it is: accepted, and now composed), to 8 bits
#          (refused, composed); then the spec
#   p6num  compose.instance.first.anon.32, compose.instance.first.then  the
#          same for P6num: 32, 32 again, 64, 32
#   p6-serial  num.recomposed.after.read   a 32-bit num type that is composed
#          to 64 bits after it was read (.roundtrip, and .read in the
#          cross-read); its .blob and .strings lines are the material of
#          the case, not expectations
import os, sys

out_dir = sys.argv[1]
NEW_CASE = '(new case)'

INT_COMPOSED = 'DIED MVMP6int: Type %s is already composed with another width or signedness'
NUM_COMPOSED = 'DIED MVMP6num: Type %s is already composed with another width'
INT_IN_USE = 'DIED MVMP6int: Type %s is already in use and cannot be composed with another width or signedness'
NUM_IN_USE = 'DIED MVMP6num: Type %s is already in use and cannot be composed with another width'
ARRAY_INSTANCES = 'DIED MVMArray: Type %s already has instances and cannot be composed with another element kind'
ARRAY_IN_USE = 'DIED MVMArray: Type %s is already in use and cannot be composed with another element kind'
ARRAY_COMPOSED = 'DIED MVMArray: Type %s is already composed with another element kind'

def write_list(name, rows):
    with open(os.path.join(out_dir, name), 'w') as out:
        out.write('program\tcase\told\tnew\trule\n')
        for row in rows:
            assert len(row) == 5 and row[2] != row[3] and not any('\t' in field for field in row), row
            out.write('\t'.join(row) + '\n')

# ---------------------------------------------------------------- D2.tsv
d2 = []
USED_RULE = 'D (amendment of 2026-12-07): the type was never composed and is in use (%s), so the refusal has the text of its own'
for case in ('box.8', 'box.16u', 'create.8', 'create.16u', 'clone.8', 'clone.16u'):
    d2.append(('p6int', 'compose.instance.first.' + case, INT_COMPOSED % 'instantiated', INT_IN_USE % 'instantiated',
               USED_RULE % 'an object of it was allocated'))
d2.append(('p6int', 'compose.instance.first.attribute', INT_COMPOSED % 'instantiated', INT_IN_USE % 'instantiated',
           USED_RULE % 'an attribute slot was laid out from it'))
for case in ('box.32', 'clone.32'):
    d2.append(('p6num', 'compose.instance.first.' + case, NUM_COMPOSED % 'instantiated', NUM_IN_USE % 'instantiated',
               USED_RULE % 'an object of it was allocated'))
d2.append(('p6-serial', 'opaque.slot.type.unused.roundtrip', INT_COMPOSED % 'slot_type', INT_IN_USE % 'slot_type',
           USED_RULE % "an attribute slot was laid out from it by the class's compose"))
d2.append(('p6-serial-read', 'opaque.slot.type.unused.read', INT_COMPOSED % 'slot_type', INT_IN_USE % 'slot_type',
           USED_RULE % "an attribute slot was laid out from it by P6opaque's deserialize_repr_data; the type itself is not read from the blob"))
ELEMENT_RULE = USED_RULE % 'an array type took its kind from it'
d2.append(('diff-nqp', 'elemtype.int.late', INT_COMPOSED % 'late_elem_int' + ' / bits=64 / new: [300]',
           INT_IN_USE % 'late_elem_int' + ' / bits=64 / new: [300]', ELEMENT_RULE))
d2.append(('diff-nqp', 'elemtype.num.late', NUM_COMPOSED % 'late_elem_num' + ' / bits=64 / new: [0.1]',
           NUM_IN_USE % 'late_elem_num' + ' / bits=64 / new: [0.1]', ELEMENT_RULE))
d2.append(('diff-nqp', 'elemtype.int.second', 'composed / ' + INT_COMPOSED % 'late_elem_second' + ' / bits=64',
           'composed / ' + INT_IN_USE % 'late_elem_second' + ' / bits=64', ELEMENT_RULE))
INT_ARRAY = 'VMArray elems=3 [-1 1311768467463790320 -9223372036854775808] +8,7 elems=5'
d2.append(('serial', 'late.elemtype.roundtrip', 'objects=2 ' + INT_ARRAY + ' / ' + INT_COMPOSED % 'serial_late_elem' + ' / bits=64',
           'objects=2 ' + INT_ARRAY + ' / ' + INT_IN_USE % 'serial_late_elem' + ' / bits=64',
           USED_RULE % "an array type took its kind from it in the array type's compose"))
d2.append(('serial-read', 'late.elemtype.read', 'objects=2 ' + INT_ARRAY + ' / ' + INT_COMPOSED % 'serial_late_elem' + ' / bits=64',
           'objects=2 ' + INT_ARRAY + ' / ' + INT_IN_USE % 'serial_late_elem' + ' / bits=64',
           USED_RULE % "an array type took its kind from it in the array type's deserialize_repr_data; the element type itself is not read from the blob"))
# The new cases.
ANON_RULE = 'NEW CASE. D (amendment of 2026-12-07): a type without a debug name is named <anon> in the text for a type in use too'
THEN_RULE = ('NEW CASE. D (amendment of 2026-12-07): a refused compose leaves the type as it was, never composed, so a second refusal has the same text; '
             'the compose that says what the type is is accepted and makes it composed, and from then on the refusal has the text for a composed type '
             '("a type that is both composed and used gets this text")')
d2.append(('p6int', 'compose.instance.first.anon.8', NEW_CASE, INT_IN_USE % '<anon>', ANON_RULE))
d2.append(('p6int', 'compose.instance.first.then', NEW_CASE,
           ' / '.join((INT_IN_USE % 'instantiated_then', INT_IN_USE % 'instantiated_then', 'composed',
                       INT_COMPOSED % 'instantiated_then', 'prim=1 bits=64 unsigned=0')), THEN_RULE))
d2.append(('p6num', 'compose.instance.first.anon.32', NEW_CASE, NUM_IN_USE % '<anon>', ANON_RULE))
d2.append(('p6num', 'compose.instance.first.then', NEW_CASE,
           ' / '.join((NUM_IN_USE % 'instantiated_then', NUM_IN_USE % 'instantiated_then', 'composed',
                       NUM_COMPOSED % 'instantiated_then', 'prim=2 bits=64 unsigned=0')), THEN_RULE))
READ_RULE = ('NEW CASE. D (amendment 2 of 2026-12-06 and the amendment of 2026-12-07): a P6num type read from a blob counts as composed, '
             'so its compose to the other width is refused with the text for a composed type (P6int has int.recomposed.after.read)')
d2.append(('p6-serial', 'num.recomposed.after.read.roundtrip', NEW_CASE, NUM_COMPOSED % 'recomposed_num', READ_RULE))
d2.append(('p6-serial-read', 'num.recomposed.after.read.read', NEW_CASE, NUM_COMPOSED % 'recomposed_num', READ_RULE))
write_list('D2.tsv', d2)

# ---------------------------------------------------------------- G2.tsv
g2 = []
ARRAY_RULE = 'G (amendment of 2026-12-07, the array): the text of the refusal of a first compose of a type in use is aligned with P6int and P6num'
def array_row(program, case, line_format, name):
    g2.append((program, case, line_format % (ARRAY_INSTANCES % name), line_format % (ARRAY_IN_USE % name), ARRAY_RULE))
for kind in ('i8', 'u16', 'i64', 'n64', 'n32', 'str'):
    array_row('diff-nqp', '%s.late.refused' % kind, '%s / live: elems=3 [a] / new: [x]', 'late_' + kind)
array_row('diff-nqp', 'i8.late.refused.anon', '%s / live: elems=1 [a] / new: [x]', '<anon>')
array_row('diff-nqp', 'i8.late.refused.empty', '%s / live: elems=0 [] / new: [x]', 'late_empty')
array_row('diff-nqp', 'i8.late.refused.collected', '%s / new: [x]', 'late_collected')
array_row('diff-nqp', 'i8.late.refused.hot', '%s / live: elems=1 [a] / new: [x]', 'late_hot')
# With the specialiser only: without it nothing has used the type, the
# compose is accepted and the line holds no refusal (G-new-lines.tsv).
array_row('diff-nqp-spesh', 'i8.late.emitted', '%s / new: [x]', 'late_emitted')
# The second refusal of this line is the older rule's, which stays.
array_row('diff-nqp', 'i8.late.refused.then', '%s / composed / ' + ARRAY_COMPOSED % 'late_then' + ' / live: elems=1 [a] / new: [x]', 'late_then')
array_row('diff-nqp', 'elemtype.refused.unmarked', '%s / composed / bits=8', 'late_refuser')
OBJECT_ARRAY = 'VMArray elems=3 [first <null> (0.5)] +u,p elems=5'
for program, suffix in (('serial', '.roundtrip'), ('serial-read', '.read')):
    array_row(program, 'late.type' + suffix, 'objects=1 %s / new: [x]', 'serial_late_type')
    array_row(program, 'late.array' + suffix, 'objects=3 ' + OBJECT_ARRAY + ' / %s / new: [x]', 'serial_late_array')
write_list('G2.tsv', g2)
