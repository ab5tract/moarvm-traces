#!/usr/bin/env python3
# generate-new-E.py > E-new-lines.tsv: the whole lines of the cases Task 3 of
# the ported-bugs interlude adds to the differential programs for area E (a
# 1-, 2- or 4-bit integer attribute has one byte of its own in a P6opaque
# object) and for the mark P6opaque sets in deserialize_repr_data (area D,
# Task 2's review). Written from the spec's definition before the fix
# (2026-12-07): no build printed these lines when this file was written.
#
# The model. P6int stores a value of a 1-, 2-, 4- or 8-bit type as one byte,
# of a 16-, 32- or 64-bit type at its width (p6-differences.md D1, kept). An
# attribute is printed as <signed read>/<unsigned read>: the signed read
# sign-extends the stored width whatever the type's signedness (D2, kept),
# the unsigned read zero-extends it and is printed as the 64-bit signed
# number with those bits. After the fix every attribute has room of its own,
# so each holds the last value bound to it and nothing else.
PATTERN = 0x0123456789ABCDEF

def stored_width(bits):
    return bits if bits in (16, 32, 64) else 8

def reads(bits, value):
    width = stored_width(bits)
    unsigned_read = value & ((1 << width) - 1)
    signed_read = unsigned_read - (1 << width) if unsigned_read >> (width - 1) else unsigned_read
    printed_unsigned = unsigned_read - (1 << 64) if unsigned_read >> 63 else unsigned_read
    return '%d/%d' % (signed_read, printed_unsigned)

rows = []
def row(program, case, line, rule):
    rows.append((program, case, line, rule))

# ---- p6int-diff.nqp: a class whose last attribute is 1, 2 or 4 bits wide,
# after a 64-bit attribute, so that the attributes before it end on the
# object's alignment (the byte P6int writes was the first byte after the
# object: OB28, case 2). Three objects made one after the other.
LAST_RULE = 'E: the last attribute of a class has one byte of its own inside the object; a bind changes that attribute of that object only, and the value stays through a collection and a clone'
def three(values):
    return ' '.join('%s[before=%s last=%s]' % (name, reads(64, before), reads(bits, last))
                    for name, (before, last, bits) in zip('abc', values))
for bits in (1, 2, 4):
    state = [(0, 0, bits), (0, 0, bits), (0, 0, bits)]
    row('p6int', 'opaque.subbyte.last.%d.fresh' % bits, three(state), LAST_RULE)
    state = [(PATTERN, -1, bits), (-2, 90, bits), (3, 5, bits)]
    row('p6int', 'opaque.subbyte.last.%d.bound' % bits, three(state), LAST_RULE)
    state[1] = (-2, -128, bits)
    row('p6int', 'opaque.subbyte.last.%d.rebound' % bits, three(state), LAST_RULE)
    row('p6int', 'opaque.subbyte.last.%d.collected' % bits, three(state), LAST_RULE)
    row('p6int', 'opaque.subbyte.last.%d.clone' % bits, three(state), LAST_RULE)
    # (Added 2026-12-07, before the fix's commit.) The class written to a
    # serialized context and read back in the same process, its attribute
    # types in a context serialized before it: the reader lays the class out
    # from the serialized REPR data. Three new objects of the class read,
    # bound as `bound` binds them, after a collection.
    state = [(PATTERN, -1, bits), (-2, 90, bits), (3, 5, bits)]
    row('p6int', 'opaque.subbyte.last.%d.read.bound' % bits, three(state),
        'E: the same for a class laid out by deserialize_stable_size and deserialize_repr_data')
# The loops that make objects of the classes in a routine the census reads:
# the output line is the count; the object's size is the literal of the
# sp_fastcreate line in the census (48 for the three classes above: a
# 24-byte header, the 8-byte body header, 8 bytes, one byte, rounded up to
# 8; 40 before the fix. 64 for the class of opaque.subbyte.*, before and
# after: its three sub-byte attributes take bytes that were padding).
SIZE_RULE = 'E: the line is the number of objects made; the census line of census_<name>_create holds the object size (sp_fastcreate liti16): 64 for subbyte, 48 for subbyte_last_<bits> and for subbyte_last_<bits>_read (the class read from a serialized context)'
row('p6int', 'loop.opaque.subbyte.create', 'created=120000', SIZE_RULE)
for bits in (1, 2, 4):
    row('p6int', 'loop.opaque.subbyte.last.%d.create' % bits, 'created=120000', SIZE_RULE)
    row('p6int', 'loop.opaque.subbyte.last.%d.read.create' % bits, 'created=120000', SIZE_RULE)

# ---- p6-serial.nqp: the class of opaque.subbyte.* written and read, its
# attribute types in an earlier context (read whole before the class is laid
# out: deserialize_stable_size and deserialize_repr_data see the real
# widths) and in the class's own context (stubs when the class is laid out:
# a stub P6int answers with the 64-bit default, so the fix changes nothing
# there but what the writer wrote).
ATTRIBUTES = [('before', 8, 0), ('four', 4, 0), ('after4', 8, 1), ('two', 2, 1), ('after2', 16, 0),
              ('one', 1, 0), ('after1', 32, 1), ('last', 8, 0)]
def type_text(bits, unsigned):
    return 'type(P6int prim=%d bits=%d unsigned=%d stores=%s)' % (10 if unsigned else 1, bits, unsigned, reads(bits, PATTERN))
TYPES = ' '.join(type_text(bits, unsigned) for name, bits, unsigned in ATTRIBUTES)
def subbyte_object(head, values, tail):
    return 'subbyte(head=%s %s tail=%s)' % (head, ' '.join('%s=%s' % (name, reads(bits, values[name]))
                                                         for name, bits, unsigned in ATTRIBUTES), tail)
untouched = subbyte_object('<null>', {name: 0 for name, bits, unsigned in ATTRIBUTES}, '<null>')
all_ones = subbyte_object('<null>', {name: -1 for name, bits, unsigned in ATTRIBUTES}, '<null>')
distinct = subbyte_object('i:1000/1000', {'before': 17, 'four': 7, 'after4': 200, 'two': 3, 'after2': -2, 'one': 1,
                                          'after1': PATTERN, 'last': -128},
                          'chars=4,sha1=FBF5F2A2875B3BB65B8E3B23E6CC01D58CA30447')
CLASS = 'type(P6opaque prim=0 bits=0 unsigned=0 stores=nothing)'
OBJECTS = ' '.join((CLASS, untouched, all_ones, distinct))
SERIAL_RULE = 'E: every attribute has its own value after the read, whether the class was laid out by compose or by deserialize_stable_size and deserialize_repr_data'
for part in ('roundtrip', 'read'):
    row('p6-serial' if part == 'roundtrip' else 'p6-serial-read', 'opaque.subbyte.types.' + part, 'objects=8 ' + TYPES,
        'E: the context of the attribute types (the earlier context of opaque.subbyte.earlier)')
    row('p6-serial' if part == 'roundtrip' else 'p6-serial-read', 'opaque.subbyte.earlier.' + part, 'objects=4 ' + OBJECTS, SERIAL_RULE)
    row('p6-serial' if part == 'roundtrip' else 'p6-serial-read', 'opaque.subbyte.same.' + part, 'objects=12 ' + OBJECTS + ' ' + TYPES, SERIAL_RULE)
    # A class read from a blob whose attribute type is a live type of the
    # reader's process that nothing has composed or used: P6opaque's
    # deserialize_repr_data marks it as used, so its first compose to
    # another width is refused. (In the writer's own process the class's
    # compose has marked the type already; the cross-read isolates the call.)
    row('p6-serial' if part == 'roundtrip' else 'p6-serial-read', 'opaque.slot.type.unused.' + part,
        'DIED MVMP6int: Type slot_type is already composed with another width or signedness',
        'D (amendment 1): P6opaque marks a type as used when it lays a slot out from it in deserialize_repr_data')

# The census lines that hold the sizes (program "p6int-census": the lines of
# head-p6int-spesh-1.census whose routine is census_<name>_create; the case
# is the routine, the expected text is what the line holds between the
# target register and the comment).
for name, size, type_name in [('subbyte', 64, 'Subbyte')] + [
        (name % bits, 48, type_name % bits) for bits in (1, 2, 4)
        for name, type_name in (('subbyte_last_%d', 'SubbyteLast%d'), ('subbyte_last_%d_read', 'SubbyteLast%dRead'))]:
    row('p6int-census', 'census_%s_create' % name, 'sp_fastcreate liti16(%d) of a %s' % (size, type_name),
        'E: the size P6opaque computed for the class (Review Focus 5); 40 for the subbyte_last classes before the fix')

# ---- (Added 2026-12-07, Task 4 Step 0 of the interlude, after the fix: the
# review of Task 3 found no test with a sub-byte attribute in a parent
# class. Written from the model above before any build ran the cases.)
# p6int-diff.nqp: a parent class of a 64-bit attribute `before` and a
# `narrow` attribute of 1, 2 or 4 bits, and a child class with one 64-bit
# attribute `own`. A child's objects hold the parent's attributes first, so
# `own` follows `narrow`: it begins at the next 8-byte boundary after
# narrow's byte (before the fix it began at narrow's own offset, and a bind
# of either changed the other's low byte). One object: `before` bound to
# -2, `own` to the pattern, then `narrow` to -1; then `own` to 3.
INHERITED_RULE = 'E: a narrow attribute inherited from a parent class has one byte of its own in the child\'s objects; a bind of it leaves the child\'s attribute after it, and the other way round'
def inherited(bits, before, narrow, own):
    return 'before=%s narrow=%s own=%s' % (reads(64, before), reads(bits, narrow), reads(64, own))
for bits in (1, 2, 4):
    case = 'opaque.subbyte.inherited.%d.' % bits
    row('p6int', case + 'fresh', inherited(bits, 0, 0, 0), INHERITED_RULE)
    row('p6int', case + 'bound', inherited(bits, -2, -1, PATTERN), INHERITED_RULE)
    row('p6int', case + 'rebound', inherited(bits, -2, -1, 3), INHERITED_RULE)
    row('p6int', case + 'collected', inherited(bits, -2, -1, 3), INHERITED_RULE)
    row('p6int', case + 'clone', inherited(bits, -2, -1, 3), INHERITED_RULE)
    # The child and the parent written to one serialized context and read
    # back in the same process (the attribute types in a context of their
    # own, read whole): a new object of the child read, bound as `bound`
    # binds, after a collection.
    row('p6int', case + 'read.bound', inherited(bits, -2, -1, PATTERN),
        'E: the same for a child class laid out by deserialize_stable_size and deserialize_repr_data')
INHERITED_SIZE_RULE = 'E: the line is the number of objects made; the census line holds the object size: 56 for the child (a 24-byte header, the 8-byte body header, 8 bytes, one byte rounded up to 8, 8 bytes; 48 before the fix)'
for bits in (1, 2, 4):
    row('p6int', 'loop.opaque.subbyte.inherited.%d.create' % bits, 'created=120000', INHERITED_SIZE_RULE)
    row('p6int', 'loop.opaque.subbyte.inherited.%d.read.create' % bits, 'created=120000', INHERITED_SIZE_RULE)
for bits in (1, 2, 4):
    for name, type_name in (('subbyte_inherited_%d', 'SubbyteChild%d'), ('subbyte_inherited_%d_read', 'SubbyteChild%dRead')):
        row('p6int-census', 'census_%s_create' % (name % bits), 'sp_fastcreate liti16(56) of a %s' % (type_name % bits),
            'E: the size P6opaque computed for the child class; 48 before the fix')

print('program\tcase\texpected line at the tip\trule')
for program, case, line, rule in rows:
    print('\t'.join((program, case, line, rule)))
