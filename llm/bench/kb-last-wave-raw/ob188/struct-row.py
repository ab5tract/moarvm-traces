#!/usr/bin/env python3
# struct-row.py FILE.moarvm MODE: shows or damages, in place, the REPR data
# that FILE.moarvm holds for a CStruct type (KB4, OB48). The type is the one
# STable row of the file whose REPR is named CStruct; the script stops when
# there is none or more than one.
#   show             prints the REPR data as CStruct's deserialize_repr_data
#                    reads it (CStruct.c:881-926): the struct size and align,
#                    the number of attributes, the number of child objects,
#                    the number of classes of the name map and the number of
#                    initialize slots
#   count-negative   the number of attributes becomes -1: deserialize_repr_data
#                    then asks MVM_malloc for sizeof(MVMint32) times (size_t)-1
#                    (a size near 2^64) for each of its four arrays
#   member-ref-throw the kind byte of the first attribute's member_type
#                    reference becomes 127, a kind no reference has: the read
#                    throws after the REPR data and the four arrays were
#                    allocated (OB48's leak on a throw)
# Added after the review of Task 4's fix (m1 and the texts of P4; the
# expected refusal of the fixed reader in brackets):
#   second-member-ref-throw  as member-ref-throw, on the second attribute's
#                    reference: the read throws after the first pass of the
#                    fix had allocated its arrays (m1) [Unimplemented case
#                    of read_ref]
#   struct-size-negative     the struct size becomes -1 [struct size]
#   align-negative           the alignment becomes -1 [struct alignment]
#   child-count-negative     the number of child objects becomes -1
#                    [number of child objects out of range]
#   child-count-short        the number of child objects becomes 0 where
#                    the string member needs 1 [is not the number its
#                    attributes need]
#   kind-unknown             the string member's kind becomes 7 [unknown
#                    kind]
#   inlined-string           the string member gets the inlined bit
#                    [marked inlined with a kind that cannot be]
#   child-slot               the string member's child slot becomes 1
#                    [child object slot 1 where slot 0 is expected]
#   width                    the first int32 member's width becomes 16
#                    bits [a width that is not its type's]
#   offset-outside           the second int32 member's offset becomes 100
#                    [lies outside the struct]
#   offset-before            the string member's offset becomes 2 [lies
#                    before the attribute before it]
# Added by the last wave of "the other known bugs" (OB188; a copy of
# ob-repro/KB4-nativecall/rows/struct-row.py with this one mode):
#   inlined-array-string     the string member's kind becomes 2 (CArray)
#                    with the inlined bit, its member type staying the str
#                    type (a P6str): the reader accepts it (an inlined
#                    array whose type has no element size), and an inlined
#                    bind of a P6str value then reaches native_struct_parts
#                    with a REPR that is none of the three struct REPRs
# Every damage but the two *member-ref-throw changes one number for another
# of the same encoded length. Prints what it found and changed.
#
# The file's layout and the variable-length integers are read as in
# ob-repro/KB2-repossession/throw/damage-row.py and KB3-p6opaque/p6opaque-row.py.
# The REPR data: CStruct.c serialize_repr_data; a reference:
# serialization.c MVM_serialization_read_ref (one byte of kind; kind 2, an
# object, is followed by the packed context and index); a flattened STable's
# reference: MVM_serialization_read_stable_ref (the packed context and index,
# no kind byte).
import struct
import sys

REFERENCE_NULL, REFERENCE_OBJECT, REFERENCE_VM_NULL = 1, 2, 3
REFERENCE_VM_INT, REFERENCE_VM_NUM, REFERENCE_VM_STR = 4, 5, 6
REFERENCE_VM_ARR_VAR, REFERENCE_VM_ARR_STR, REFERENCE_VM_ARR_INT = 7, 8, 9
REFERENCE_VM_HASH_STR_VAR = 10

def int32(data, offset):
    return struct.unpack_from('<i', data, offset)[0]

def varint_length(data, offset):
    first = data[offset]
    if first & 0x80:
        return 1
    need = first >> 4
    return 9 if need == 0 else need + 1

def varint_value(data, offset):
    first = data[offset]
    if first & 0x80:
        return first - 129
    need = first >> 4
    if need == 0:
        return struct.unpack_from('<q', data, offset + 1)[0]
    value = (first & 0x0F) << (8 * need)
    value |= int.from_bytes(data[offset + 1:offset + 1 + need], 'little')
    bits = 4 + 8 * need
    return value - (1 << bits) if value & (1 << (bits - 1)) else value

def skip_context_and_index(data, offset):
    packed = varint_value(data, offset) & 0xFFFFFFFF
    offset += varint_length(data, offset)
    if packed >> 20 == 0xFFF:
        offset += varint_length(data, offset)
        offset += varint_length(data, offset)
    return offset

def heap_strings(data):
    offset, count = int32(data, 44), int32(data, 48)
    strings = []
    for _ in range(count):
        packed = struct.unpack_from('<I', data, offset)[0]
        byte_length = packed >> 1
        raw = bytes(data[offset + 4:offset + 4 + byte_length])
        strings.append(raw.decode('utf-8' if packed & 1 else 'latin-1'))
        offset += 4 + byte_length + (-byte_length % 4)
    return strings

class Cursor:
    def __init__(self, blob, offset):
        self.blob, self.offset = blob, offset
    def integer(self):
        position = self.offset
        value = varint_value(self.blob, position)
        self.offset += varint_length(self.blob, position)
        return value, position
    def stable_reference(self):
        self.offset = skip_context_and_index(self.blob, self.offset)
    def reference(self):
        position = self.offset
        kind = self.blob[position]
        self.offset += 1
        if kind == REFERENCE_OBJECT:
            self.offset = skip_context_and_index(self.blob, self.offset)
        elif kind not in (REFERENCE_NULL, REFERENCE_VM_NULL):
            sys.exit('a reference of kind %d at byte %d: this script reads kinds 1, 2 and 3 only' % (kind, position))
        return kind, position

def read_repr_data(blob, offset):
    # The fields up to the last attribute's member_type reference are
    # parsed; past it the name map is a nested hash whose format this
    # script does not read (the modes below need only these fields).
    cursor = Cursor(blob, offset)
    found = {}
    found['struct_size'], found['struct_size_at'] = cursor.integer()
    found['struct_align'], found['struct_align_at'] = cursor.integer()
    found['num_attributes'], found['num_attributes_at'] = cursor.integer()
    found['num_child_objs'], found['num_child_objs_at'] = cursor.integer()
    found['member_refs'] = []
    found['locations'] = []
    found['offsets'] = []
    for _ in range(max(found['num_attributes'], 0)):
        found['locations'].append(cursor.integer())   # attribute_locations[i]
        found['offsets'].append(cursor.integer())     # struct_offsets[i]
        flattened, _p = cursor.integer()      # flattened_stables[i] != NULL
        if flattened:
            cursor.stable_reference()
        found['member_refs'].append(cursor.reference())
    return found

def encode(value, length):
    # MVM_serialization_write_int's form, for a length of 1 to 8 bytes.
    if length == 1:
        return bytes([one_byte(value)])
    need = length - 1
    bits = 4 + 8 * need
    assert -(1 << (bits - 1)) <= value < (1 << (bits - 1)), '%d does not fit %d bytes' % (value, length)
    unsigned = value & ((1 << bits) - 1)
    return bytes([(need << 4) | (unsigned >> (8 * need))]) + (unsigned & ((1 << (8 * need)) - 1)).to_bytes(need, 'little')

def one_byte(value):
    assert -1 <= value <= 126, 'the number %d does not fit one byte' % value
    return value + 129

path, mode = sys.argv[1], sys.argv[2]
data = bytearray(open(path, 'rb').read())
assert data[:8] == b'MOARVM\r\n', 'not a MoarVM bytecode file'
strings = heap_strings(data)
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
stables_table, stables_count, stables_data = int32(blob, 12), int32(blob, 16), int32(blob, 20)
candidates = []
for stable_index in range(stables_count):
    stable_row = stables_table + 12 * stable_index
    name_index = int32(blob, stable_row)
    if not (1 <= name_index <= len(strings)) or strings[name_index - 1] != 'CStruct':
        continue
    candidates.append((stable_index, stables_data + int32(blob, stable_row + 8)))
if len(candidates) != 1:
    sys.exit('%s: %d CStruct types, need exactly one' % (path, len(candidates)))
stable_index, repr_data_at = candidates[0]
found = read_repr_data(blob, repr_data_at)
print('%s: CStruct STable %d of %d; size %d, align %d, %d attributes, %d child objects' % (
    path, stable_index, stables_count, found['struct_size'], found['struct_align'],
    found['num_attributes'], found['num_child_objs']))

def change(what, position, new_value):
    assert varint_length(blob, position) == 1, '%s is not a number of one byte' % what
    print('mode %s: %s at byte %d, %d -> %d' % (mode, what, position, varint_value(blob, position), new_value))
    blob[position] = one_byte(new_value)

def string_member(found):
    # KBStructA's third attribute, $!c, the one child object.
    return 2

damages = {
    'struct-size-negative': lambda f: ('the struct size', (f['struct_size'], f['struct_size_at']), -1),
    'align-negative': lambda f: ('the alignment', (f['struct_align'], f['struct_align_at']), -1),
    'child-count-negative': lambda f: ('the number of child objects', (f['num_child_objs'], f['num_child_objs_at']), -1),
    'child-count-short': lambda f: ('the number of child objects', (f['num_child_objs'], f['num_child_objs_at']), 0),
    'kind-unknown': lambda f: ('the location of the string member', f['locations'][string_member(f)], (f['locations'][string_member(f)][0] & ~7) | 7),
    'inlined-string': lambda f: ('the location of the string member', f['locations'][string_member(f)], f['locations'][string_member(f)][0] | 8),
    'child-slot': lambda f: ('the location of the string member', f['locations'][string_member(f)], f['locations'][string_member(f)][0] + 16),
    'inlined-array-string': lambda f: ('the location of the string member', f['locations'][string_member(f)], (f['locations'][string_member(f)][0] & ~7) | 2 | 8),
    'width': lambda f: ('the location of the first member', f['locations'][0], (16 << 4) | (f['locations'][0][0] & 15)),
    'offset-outside': lambda f: ('the offset of the second member', f['offsets'][1], 100),
    'offset-before': lambda f: ('the offset of the string member', f['offsets'][string_member(f)], 2),
}

if mode == 'show':
    print('locations %s, offsets %s' % ([v for v, _p in found['locations']], [v for v, _p in found['offsets']]))
    sys.exit(0)
elif mode == 'count-negative':
    change('the number of attributes', found['num_attributes_at'], -1)
elif mode == 'member-ref-throw':
    assert found['member_refs'], 'the type has no attributes'
    kind, position = found['member_refs'][0]
    print('mode %s: the kind of the first member_type reference at byte %d, %d -> 127' % (mode, position, kind))
    blob[position] = 127
elif mode == 'second-member-ref-throw':
    assert len(found['member_refs']) >= 2, 'the type has fewer than two attributes'
    kind, position = found['member_refs'][1]
    print('mode %s: the kind of the second member_type reference at byte %d, %d -> 127' % (mode, position, kind))
    blob[position] = 127
elif mode in damages:
    what, (value, position), new_value = damages[mode](found)
    length = varint_length(blob, position)
    print('mode %s: %s at byte %d, %d -> %d (%d bytes)' % (mode, what, position, value, new_value, length))
    blob[position:position + length] = encode(new_value, length)
else:
    sys.exit('unknown mode ' + mode)
blob.release()
open(path, 'wb').write(data)
