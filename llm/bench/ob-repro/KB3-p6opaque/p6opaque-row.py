#!/usr/bin/env python3
# p6opaque-row.py FILE.moarvm ATTRIBUTES MODE: shows or damages, in place,
# the REPR data that FILE.moarvm holds for a P6opaque type (KB3: rows 2 and
# 4 of the P6opaque table, OB55, OB62). The type is the one STable row of
# the file whose REPR is named P6opaque and whose REPR data begins with the
# number ATTRIBUTES; the script stops when there is none or more than one.
#   show             prints the REPR data as P6opaque's deserialize_repr_data
#                    reads it: the attributes, the box slots, the unbox list
#                    (pairs of REPR id and slot, as many as attributes), the
#                    name map, the delegate slots
#   unbox-slot-equal the slot of the unbox list's first pair becomes
#                    ATTRIBUTES, one past the last slot; the reader's check
#                    (slot > attributes) lets it pass
#   unbox-slot-past  the same slot becomes ATTRIBUTES + 1; the check refuses
#   auto-viv-ref     the discriminator of the first auto-vivification
#                    reference becomes 127, a kind no reference has: a read
#                    in the middle of the REPR data throws, after the first
#                    blocks were allocated
#   name-count       the number of attributes of the name map's first class
#                    becomes 126: reads behind the row's data, which throw
#                    late in the function
#   count-negative   the number of attributes becomes -1 (the size is then
#                    computed for no attributes; deserialize_repr_data cuts
#                    the number to 16 bits, 65,535)
#   box-slot-past    the integer box slot becomes ATTRIBUTES + 3
#   name-slot-past   the slot of the last name of the name map's first
#                    class that has one becomes ATTRIBUTES + 3
#   delegate-past    the positional delegate slot becomes ATTRIBUTES + 3
# Every damage changes one byte: a number of one byte (-1 to 126) is
# replaced by another of one byte. Prints what it found and changed.
# The file's layout: damage-row.py of ob-repro/KB2-repossession (the string
# heap, the tables of the serialized data, the variable-length integers);
# the REPR data: P6opaque.c serialize_repr_data; a reference:
# serialization.c MVM_serialization_read_ref (one byte of kind; kind 2, an
# object, is followed by the packed context and index).
import struct
import sys

REFERENCE_NULL, REFERENCE_OBJECT, REFERENCE_VM_NULL = 1, 2, 3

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

def skip_string(data, offset):
    packed = struct.unpack_from('<H', data, offset)[0]
    return offset + (4 if packed & 0x8000 else 2)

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
    def string(self):
        self.offset = skip_string(self.blob, self.offset)

def read_repr_data(blob, offset, version):
    cursor = Cursor(blob, offset)
    found = {}
    found['attributes'], found['attributes_at'] = cursor.integer()
    found['flattened'] = []
    for _ in range(found['attributes']):
        flag, _position = cursor.integer()
        found['flattened'].append(flag)
        if flag:
            cursor.stable_reference()
    found['multiple_inheritance'], _position = cursor.integer()
    found['auto_viv'], _position = cursor.integer()
    found['auto_viv_references'] = [cursor.reference() for _ in range(found['attributes'])] if found['auto_viv'] else []
    found['box_slots'] = {}
    for box_kind in (('int', 'uint', 'num', 'str') if version >= 24 else ('int', 'num', 'str')):
        found['box_slots'][box_kind] = cursor.integer()
    found['unbox_list'], _position = cursor.integer()
    found['unbox_pairs'] = []
    if found['unbox_list']:
        for _ in range(found['attributes']):
            repr_id, _position = cursor.integer()
            found['unbox_pairs'].append((repr_id, cursor.integer()))
    class_count, _position = cursor.integer()
    found['classes'] = []
    for _ in range(class_count):
        cursor.reference()
        name_count = cursor.integer()
        slots = []
        for _ in range(name_count[0]):
            cursor.string()
            slots.append(cursor.integer())
        found['classes'].append((name_count, slots))
    found['positional_delegate'] = cursor.integer()
    found['associative_delegate'] = cursor.integer()
    found['end'] = cursor.offset
    return found

def one_byte(value):
    assert -1 <= value <= 126, 'the number %d does not fit one byte' % value
    return value + 129

path, attribute_count, mode = sys.argv[1], int(sys.argv[2]), sys.argv[3]
data = bytearray(open(path, 'rb').read())
assert data[:8] == b'MOARVM\r\n', 'not a MoarVM bytecode file'
strings = heap_strings(data)
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
version = int32(blob, 0)
stables_table, stables_count, stables_data = int32(blob, 12), int32(blob, 16), int32(blob, 20)
candidates = []
for stable_index in range(stables_count):
    stable_row = stables_table + 12 * stable_index
    name_index = int32(blob, stable_row)
    if not (1 <= name_index <= len(strings)) or strings[name_index - 1] != 'P6opaque':
        continue
    repr_data_at = stables_data + int32(blob, stable_row + 8)
    if varint_value(blob, repr_data_at) == attribute_count:
        candidates.append((stable_index, repr_data_at))
if len(candidates) != 1:
    sys.exit('%s: %d P6opaque types with %d attributes, need exactly one' % (path, len(candidates), attribute_count))
stable_index, repr_data_at = candidates[0]
found = read_repr_data(blob, repr_data_at, version)
print('%s: version %d, STable %d of %d is the P6opaque type with %d attributes; REPR data at byte %d of the serialized data, %d bytes' % (
    path, version, stable_index, stables_count, attribute_count, repr_data_at, found['end'] - repr_data_at))

def change(what, position, new_value):
    assert varint_length(blob, position) == 1, '%s is not a number of one byte' % what
    print('mode %s: %s at byte %d of the serialized data, %d -> %d' % (mode, what, position, varint_value(blob, position), new_value))
    blob[position] = one_byte(new_value)

if mode == 'show':
    print('flattened: ' + ' '.join(str(flag) for flag in found['flattened']))
    print('box slots: ' + ', '.join('%s %d' % (box_kind, slot[0]) for box_kind, slot in found['box_slots'].items()))
    if found['unbox_list']:
        print('unbox list (REPR id, slot): ' + ' '.join('(%d,%d)' % (repr_id, slot[0]) for repr_id, slot in found['unbox_pairs']))
    else:
        print('unbox list: none')
    print('name map: ' + '; '.join('class %d: slots %s' % (class_index, ' '.join(str(slot[0]) for slot in slots) or 'none')
                                   for class_index, (_name_count, slots) in enumerate(found['classes'])))
    print('delegate slots: positional %d, associative %d' % (found['positional_delegate'][0], found['associative_delegate'][0]))
    sys.exit(0)
elif mode in ('unbox-slot-equal', 'unbox-slot-past'):
    assert found['unbox_list'] and found['unbox_pairs'], 'the type has no unbox list'
    repr_id, (slot, position) = found['unbox_pairs'][0]
    change('the slot of the unbox pair of REPR id %d' % repr_id, position, attribute_count + (0 if mode == 'unbox-slot-equal' else 1))
elif mode == 'auto-viv-ref':
    assert found['auto_viv_references'], 'the type has no auto-vivification values'
    kind, position = found['auto_viv_references'][0]
    print('mode %s: the kind of the first auto-vivification reference at byte %d of the serialized data, %d -> 127' % (mode, position, kind))
    blob[position] = 127
elif mode == 'name-count':
    name_count, _slots = found['classes'][0]
    change('the number of attributes of the name map\'s first class', name_count[1], 126)
elif mode == 'count-negative':
    change('the number of attributes', found['attributes_at'], -1)
elif mode == 'box-slot-past':
    change('the integer box slot', found['box_slots']['int'][1], attribute_count + 3)
elif mode == 'name-slot-past':
    slots = next(slots for _name_count, slots in found['classes'] if slots)
    change('the slot of the last name of the name map\'s first class that has names', slots[-1][1], attribute_count + 3)
elif mode == 'delegate-past':
    change('the positional delegate slot', found['positional_delegate'][1], attribute_count + 3)
else:
    sys.exit('unknown mode ' + mode)
blob.release()
open(path, 'wb').write(data)
