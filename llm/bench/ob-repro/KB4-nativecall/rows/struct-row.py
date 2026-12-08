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
# Every damage but member-ref-throw changes one byte (a number of one byte,
# -1 to 126, for another of one byte). Prints what it found and changed.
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
    # Only the fields up to the first attribute's member_type reference are
    # parsed; past it the name map is a nested hash whose format this script
    # does not read (the two modes below need only these fields).
    cursor = Cursor(blob, offset)
    found = {}
    found['struct_size'], _p = cursor.integer()
    found['struct_align'], _p = cursor.integer()
    found['num_attributes'], found['num_attributes_at'] = cursor.integer()
    found['num_child_objs'], _p = cursor.integer()
    found['member_refs'] = []
    if found['num_attributes'] > 0:
        cursor.integer()                      # attribute_locations[0]
        cursor.integer()                      # struct_offsets[0]
        flattened, _p = cursor.integer()      # flattened_stables[0] != NULL
        if flattened:
            cursor.stable_reference()
        found['member_refs'].append(cursor.reference())
    return found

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

if mode == 'show':
    sys.exit(0)
elif mode == 'count-negative':
    change('the number of attributes', found['num_attributes_at'], -1)
elif mode == 'member-ref-throw':
    assert found['member_refs'], 'the type has no attributes'
    kind, position = found['member_refs'][0]
    print('mode %s: the kind of the first member_type reference at byte %d, %d -> 127' % (mode, position, kind))
    blob[position] = 127
else:
    sys.exit('unknown mode ' + mode)
blob.release()
open(path, 'wb').write(data)
