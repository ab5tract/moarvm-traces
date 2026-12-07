#!/usr/bin/env python3
# generate-new-G.py > G-new-lines.tsv: the whole lines of the cases Task 4 of
# the ported-bugs interlude adds to the array's differential programs, for
# area G (OB11: a first compose of an array type that is in use, to anything
# but an object array, is refused) and for the array's row of OB39 (an array
# type that takes its kind from an element type marks that type as used,
# when it is composed and when it is read). Written from the spec's
# definition before the fix (2026-12-07): no build printed these lines when
# this file was written. What the builds of that day print for the same
# cases (the bug) is in pb-vmarray.md.
#
# Programs: diff-nqp is vmarray-diff.nqp with the specialiser (diff.sh's
# head-diff-nqp-spesh-1.out), diff-nqp-nospesh the same without it (one line
# differs by design), serial is vmarray-serial.nqp (the writer's .roundtrip
# lines) and serial-read its cross-read (the .read lines).
#
# The definitions used:
# - the refusal's text, settled 2026-12-06 (spec, "Amendments after task
#   1"): "MVMArray: Type <name> already has instances and cannot be composed
#   with another element kind", <name> being the type's debug name or <anon>;
# - a refused compose leaves the type as it was: the arrays made before it
#   are object arrays still ("live: elems=N [first element]") and so is a
#   new one ("new: [x]", an object pushed and read back);
# - the older refusals come first and keep their text: an element type
#   narrower than 8 bits, and a type that already has an element type
#   (upstream 40b448381: "is already composed with another element kind");
# - P6int's and P6num's refusals of area D for an element type that an array
#   type marked: "MVMP6int: Type <name> is already composed with another
#   width or signedness", "MVMP6num: Type <name> is already composed with
#   another width".
ARRAY_REFUSAL = 'DIED MVMArray: Type %s already has instances and cannot be composed with another element kind'
ARRAY_OLDER_REFUSAL = 'DIED MVMArray: Type %s is already composed with another element kind'
INT_REFUSAL = 'DIED MVMP6int: Type %s is already composed with another width or signedness'
NUM_REFUSAL = 'DIED MVMP6num: Type %s is already composed with another width'

rows = []
def row(program, case, line, rule):
    rows.append((program, case, line, rule))

REFUSED_RULE = 'G (OB11): a first compose of a type that has an array, to a kind other than object, is refused; the arrays made before it and a new one are object arrays'
for kind in ('i8', 'u16', 'i64', 'n64', 'n32', 'str'):
    row('diff-nqp', '%s.late.refused' % kind,
        ARRAY_REFUSAL % ('late_' + kind) + ' / live: elems=3 [a] / new: [x]', REFUSED_RULE)
row('diff-nqp', 'i8.late.refused.anon', ARRAY_REFUSAL % '<anon>' + ' / live: elems=1 [a] / new: [x]',
    'G: a type without a debug name is named <anon>, as in the older refusal (OB12)')
row('diff-nqp', 'i8.late.refused.empty', ARRAY_REFUSAL % 'late_empty' + ' / live: elems=0 [] / new: [x]',
    'G: an array without elements is an instance')
row('diff-nqp', 'i8.late.refused.collected', ARRAY_REFUSAL % 'late_collected' + ' / new: [x]',
    'G (decision 1): the type has been used "even if no instance is alive"; the array was dead and a collection ran before the compose')
row('diff-nqp', 'i8.late.refused.hot', ARRAY_REFUSAL % 'late_hot' + ' / live: elems=1 [a] / new: [x]',
    'G: arrays made in a routine that runs hot (the slot first, then the fast allocation the specialiser emits)')
EMITTED_RULE = ('G (decision 1): the REPR marks the type where it emits a fast allocation. No array is ever made (the create is in a branch never taken): '
                'with the specialiser the type has been used and the compose is refused; without it nothing has used the type, the compose is accepted and '
                'the type makes int8 arrays, which refuse the object pushed ("MVMArray: push expected int register", the text the start builds print for it)')
row('diff-nqp', 'i8.late.emitted', ARRAY_REFUSAL % 'late_emitted' + ' / new: [x]', EMITTED_RULE)
row('diff-nqp-nospesh', 'i8.late.emitted', 'composed / new: DIED MVMArray: push expected int register', EMITTED_RULE)
row('diff-nqp', 'i8.late.refused.then',
    ARRAY_REFUSAL % 'late_then' + ' / composed / ' + ARRAY_OLDER_REFUSAL % 'late_then' + ' / live: elems=1 [a] / new: [x]',
    'G: after the refusal a compose to an object array is accepted, and from then on the older rule refuses another kind with its own text')
ACCEPTED_RULE = 'G (OB11): "to anything but an object array": an object element type, an `array` entry without a `type`, and a compose without the `array` key are accepted on a type in use'
for case in ('obj.late.accepted', 'notype.late.accepted', 'nokey.late.accepted'):
    row('diff-nqp', case, 'composed / live: elems=3 [a] / new: [x]', ACCEPTED_RULE)
row('diff-nqp', 'i8.fresh.accepted', 'composed / new: [-2]', 'G: a first compose of a type that has not been used is accepted, to any kind')

ELEMENT_RULE = 'OB39 (the array): an array type that takes its kind from an element type marks it as used, so a P6int or P6num type nothing had composed cannot be given another width afterwards; the array type keeps its kind'
row('diff-nqp', 'elemtype.int.late', INT_REFUSAL % 'late_elem_int' + ' / bits=64 / new: [300]', ELEMENT_RULE)
row('diff-nqp', 'elemtype.int.late.same', 'composed / bits=64 / new: [300]',
    'OB39 with area D: the compose that says what the element type is (64 bits, signed) is accepted')
row('diff-nqp', 'elemtype.num.late', NUM_REFUSAL % 'late_elem_num' + ' / bits=64 / new: [0.1]', ELEMENT_RULE)
row('diff-nqp', 'elemtype.int.second', 'composed / ' + INT_REFUSAL % 'late_elem_second' + ' / bits=64',
    'OB39: a second compose of the array type with another element type of the same kind (accepted by the older rule) marks the new element type')
row('diff-nqp', 'elemtype.refused.unmarked', ARRAY_REFUSAL % 'late_refuser' + ' / composed / bits=8',
    'G: "a compose that throws leaves the type as it was", and it does not mark the element type it named, which can still be composed')
row('diff-nqp', 'elemtype.array.unmarked', 'composed / new: [-2] / outer: elems=1',
    'OB39: an element type that gives object slots is not marked (nothing is laid out from it); here it is an array type without an array, which can still be composed to int8')

# vmarray-serial.nqp. The contents printed before the outcome are those of
# the older cases obj.3 and i64.3 (the same arrays), and the object counts
# are what the start builds print for these contexts (the type's context
# holds the type object alone; the element type of late.elemtype is in a
# context of its own).
OBJECT_ARRAY = 'VMArray elems=3 [first <null> (0.5)] +u,p elems=5'
INT_ARRAY = 'VMArray elems=3 [-1 1311768467463790320 -9223372036854775808] +8,7 elems=5'
for program in ('serial', 'serial-read'):
    row(program, 'late.type', 'objects=1 ' + ARRAY_REFUSAL % 'serial_late_type' + ' / new: [x]',
        'G (decision 1): a type read from serialized data counts as used (deserialize_repr_data); the context holds the type object and no array')
    row(program, 'late.array', 'objects=3 ' + OBJECT_ARRAY + ' / ' + ARRAY_REFUSAL % 'serial_late_array' + ' / new: [x]',
        'G: the type of an array that was read (the deserializer allocated the array through the slot on the stub STable, and read the type)')
    row(program, 'late.elemtype', 'objects=2 ' + INT_ARRAY + ' / ' + INT_REFUSAL % 'serial_late_elem' + ' / bits=64',
        'OB39: an array type that is read marks the element type it takes its kind from. In the writer the compose has marked it already; '
        'the cross-read (another process, a type nothing has used) is the half that isolates the call in deserialize_repr_data')

print('program\tcase\texpected line at the tip\trule')
for program, case, line, rule in rows:
    print('\t'.join((program, case, line, rule)))
