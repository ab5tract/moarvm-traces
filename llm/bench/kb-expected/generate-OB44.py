#!/usr/bin/env python3
# generate-OB44.py OUT_DIR: the expected lines of the cases that Task 1 of
# the "other known bugs" campaign adds to the differential programs for OB44
# (cfix-open-bugs.md), written from the definition on 2026-12-07 before the
# fix was written into the library and before any build ran the cases.
#
# The cases (tools/bench/repr/p6int-diff.nqp and p6num-diff.nqp,
# `opaque.stub.<bits>.*` and `loop.opaque.stub.<bits>.*`): a class of two
# attributes $!a and $!b of one native type is serialized into a context
# together with that type and read back, the class first, so that the class
# is laid out while its attribute type is a stub. An object of the class
# read back gets $!a and $!b bound; a mixin type is composed in the process
# from the class read back, with one 64-bit integer attribute $!extra of its
# own, and the object is reblessed to it.
#
# The definition (with the fix). A stub of P6int or P6num has the type's
# width from the moment it is stubbed. So the class read back has the layout
# of the class composed in the process: each attribute as many bytes as its
# type stores (one byte for 1, 2, 4 and 8 bits; P6opaque.c
# attribute_storage_bytes), aligned to that many, after P6opaque's 8-byte
# body header, and the object's size is sizeof(MVMP6opaque), 32, plus the
# attributes, rounded up to 8. The mixin type has the class's attributes at
# the same places and $!extra after them, aligned to 8. A rebless leaves
# every attribute of the class as it was bound and $!extra zero.
#
# Without the fix (the defect, modelled here to say which lines a build
# without it prints differently; these `old` texts are a prediction, held
# against the base builds before the fix is built): a stub answers 64 bits,
# signed, alignment 8. The class read back then has eight bytes for each
# attribute, at offsets 8 and 16 of the body, and 48 bytes an object. The
# mixin type, composed when the attribute type is whole, has the real
# layout. For a width under 64 bits both types have 48 bytes, the rebless
# copies nothing, and the attributes are read where the mixin type has
# them, in the bytes the class read back wrote.
#
# Three lists, in the form of pb-expected/D2.tsv (program, case, old, new,
# rule):
#   OB44-new-cases.tsv        every line the two programs gain, `old`
#                             "(new case)": the tip before this task against
#                             the tip after it (compare-tips.py, and
#                             pb-layout-raw/new-cases-check.py --on-top).
#   OB44-without-the-fix.tsv  the lines of the same program that a build
#                             without the fix prints differently: `old`
#                             without the fix, `new` with it (compare-tips.py
#                             with the base's outputs as the old side).
#   OB44-census.tsv           the census lines that hold the objects' sizes:
#                             routine, without the fix, with the fix
#                             (census-check.py). Two routines a class: the
#                             one that creates an object, and the loop that
#                             calls it, into which the specialiser inlines
#                             it with the same size. (The loops' rows were
#                             added after the first commit of the lists,
#                             when the census of the base build showed their
#                             lines, and before any build had the fix: the
#                             loop's line repeats the size of the routine it
#                             inlines.)
# A num is printed by p6num-diff.nqp as the sixteen hex digits of its 64
# bits; an unsigned read by p6int-diff.nqp as the signed integer with the
# same bits.
import os, struct, sys

out_dir = sys.argv[1]
NEW_CASE = '(new case)'
PATTERN = 0x0123456789ABCDEF
BODY_HEADER = 8          # MVMP6opaqueBody: the `replaced` pointer
OBJECT_HEADER = 32       # sizeof(MVMP6opaque): MVMObject, then the body header
LOOP_COUNT = 120000

def align(offset, alignment):
    return (offset + alignment - 1) // alignment * alignment

def layout(storage_bytes_of_attributes):
    """Offsets in the body, and the object's size."""
    offsets, offset = [], BODY_HEADER
    for storage_bytes in storage_bytes_of_attributes:
        offset = align(offset, storage_bytes)
        offsets.append(offset)
        offset += storage_bytes
    return offsets, align(OBJECT_HEADER - BODY_HEADER + offset, 8)

def signed64(value):
    value &= (1 << 64) - 1
    return value - (1 << 64) if value >> 63 else value

class Body:
    def __init__(self):
        self.bytes = bytearray(64)
    def store(self, offset, storage_bytes, packed):
        self.bytes[offset:offset + storage_bytes] = packed[:storage_bytes]
    def integer(self, offset, storage_bytes, signed):
        return int.from_bytes(self.bytes[offset:offset + storage_bytes], 'little', signed=signed)
    def num(self, offset, storage_bytes):
        return struct.unpack('<f' if storage_bytes == 4 else '<d', bytes(self.bytes[offset:offset + storage_bytes]))[0]

def pack_integer(value, storage_bytes):
    return (value & ((1 << (8 * storage_bytes)) - 1)).to_bytes(storage_bytes, 'little')
def pack_num(value, storage_bytes):
    return struct.pack('<f' if storage_bytes == 4 else '<d', value)
def integer_reads(body, offset, storage_bytes):
    return '%d/%d' % (body.integer(offset, storage_bytes, True), signed64(body.integer(offset, storage_bytes, False)))
def hex_of_num(value):
    return '%016x' % struct.unpack('<Q', struct.pack('<d', value))[0]

def mixin_lines(kind, storage_bytes, class_storage, first_values):
    """The .read.bound, .mixin and .mixin.bound lines for a class read back
    whose attributes have class_storage bytes each (the real width with the
    fix, 8 without it); the mixin type always has the real layout."""
    class_offsets, class_size = layout([class_storage, class_storage])
    mixin_offsets, mixin_size = layout([storage_bytes, storage_bytes, 8])
    pack = pack_integer if kind == 'int' else pack_num
    def show(body, offsets):
        if kind == 'int':
            return 'a=%s b=%s' % tuple(integer_reads(body, offset, storage_bytes) for offset in offsets[:2])
        return 'a=%s b=%s' % tuple(hex_of_num(body.num(offset, storage_bytes)) for offset in offsets[:2])
    def show_extra(body):
        if kind == 'int':
            return ' extra=' + integer_reads(body, mixin_offsets[2], 8)
        return ' extra=%d' % body.integer(mixin_offsets[2], 8, True)
    body = Body()
    # Binds through the class read back store the type's own width.
    for offset, value in zip(class_offsets, first_values):
        body.store(offset, storage_bytes, pack(value, storage_bytes))
    read_bound = show(body, class_offsets)
    # The rebless: a larger new body gets the old bytes and zeros after
    # them; equal sizes change nothing. (A smaller new body does not occur.)
    assert mixin_size >= class_size
    mixin = show(body, mixin_offsets) + show_extra(body)
    if kind == 'int':
        body.store(mixin_offsets[2], 8, pack_integer(PATTERN, 8))
        body.store(mixin_offsets[1], storage_bytes, pack_integer(-3, storage_bytes))
    else:
        body.store(mixin_offsets[2], 8, pack_integer(-86, 8))
        body.store(mixin_offsets[1], storage_bytes, pack_num(3.5, storage_bytes))
    mixin_bound = show(body, mixin_offsets) + show_extra(body)
    return read_bound, mixin, mixin_bound, class_size

new_cases, without_the_fix, census = [], [], []
RULE = 'OB44: a stub of %s has the type\'s width, so the class read back while its attribute type is a stub has the layout of the class composed in the process; %s'
for program, repr_name, kind, primitive, widths, first_values in (
        ('p6int', 'P6int', 'int', 1, (1, 2, 4, 8, 16, 32, 64), (-2, 77)),
        ('p6num', 'P6num', 'num', 2, (32, 64), (-2.5, 0.1))):
    for bits in widths:
        storage_bytes = max(1, bits // 8)
        fixed = mixin_lines(kind, storage_bytes, storage_bytes, first_values)
        broken = mixin_lines(kind, storage_bytes, 8, first_values)
        case = 'opaque.stub.%d' % bits
        rows = (
            ('read.spec', 'prim=%d bits=%d unsigned=0' % (primitive, bits), None,
             'the attribute type read back has the width it was composed with'),
            ('read.bound', fixed[0], broken[0],
             'a bind through the class read back is read back through it, after a collection'),
            ('mixin', fixed[1], broken[1],
             'a rebless to a mixin type composed from the class read back leaves the class\'s attributes as they were bound, and the mixin\'s own attribute zero'),
            ('mixin.bound', fixed[2], broken[2],
             'a bind of the mixin\'s own attribute and of one of the class\'s changes that attribute only'),
        )
        for part, with_fix, without_fix, rule_part in rows:
            new_cases.append((program, '%s.%s' % (case, part), NEW_CASE, with_fix, 'NEW CASE. ' + RULE % (repr_name, rule_part)))
            if without_fix is not None and without_fix != with_fix:
                without_the_fix.append((program, '%s.%s' % (case, part), without_fix, with_fix, RULE % (repr_name, rule_part)))
        if program == 'p6int':
            for loop_case, routine, type_name, size_without_fix in (
                    ('create', 'census_stub_%d_create' % bits, 'Stub%d' % bits, fixed[3]),
                    ('read.create', 'census_stub_%d_read_create' % bits, 'StubRead%d' % bits, broken[3])):
                new_cases.append((program, 'loop.opaque.stub.%d.%s' % (bits, loop_case), NEW_CASE, 'created=%d' % LOOP_COUNT,
                                  'NEW CASE. OB44: the loop that makes objects of the class; its census line holds the object\'s size'))
                census.append((routine,
                               'sp_fastcreate liti16(%d) of a %s' % (size_without_fix, type_name),
                               'sp_fastcreate liti16(%d) of a %s' % (fixed[3], type_name),
                               'OB44: an object of the class read back has the size of an object of the class composed in the process'))
                loop_routine = routine[:-len('create')] + 'loop'
                census.append((loop_routine,
                               "sp_fastcreate liti16(%d) inline of '%s'" % (size_without_fix, routine),
                               "sp_fastcreate liti16(%d) inline of '%s'" % (fixed[3], routine),
                               'OB44: the loop inlines the routine that creates the object, with the same size'))

os.makedirs(out_dir, exist_ok=True)
def write(name, header, rows):
    with open(os.path.join(out_dir, name), 'w') as out:
        out.write('\t'.join(header) + '\n')
        for row in rows:
            out.write('\t'.join(row) + '\n')
    print('%s: %d rows' % (name, len(rows)))
write('OB44-new-cases.tsv', ('program', 'case', 'old', 'new', 'rule'), new_cases)
write('OB44-without-the-fix.tsv', ('program', 'case', 'old', 'new', 'rule'), without_the_fix)
write('OB44-census.tsv', ('routine', 'without the fix', 'with the fix', 'rule'), census)
