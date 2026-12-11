#!/usr/bin/env python3
# P6O-row.py FILE.moarvm ATTRIBUTES MODE [ARGUMENT...]: shows or edits, in
# place, the REPR data that FILE.moarvm holds for a P6opaque type (Task 1 of
# the P6opaque campaign, traces/llm/plans/2026-12-11-zig-p6opaque-repr.md:
# the crafted precompiled files of OB79, OB80, X5 (and OB116, X4 through
# it), X10 and L). A copy of ob-repro/KB3-p6opaque/p6opaque-row.py's reader;
# the modes are new. The type is the one STable row of the unit's own
# context whose REPR is named P6opaque and whose REPR data begins with the
# number ATTRIBUTES; the script stops when there is none or more than one.
#
# Every edit keeps the file's length: a field that becomes shorter is
# followed by a number written again in a longer form, which the reader
# reads as the same number (MVM_serialization_read_int takes the count of
# bytes that follow from the first byte, and does not ask for the shortest
# form). So no offset of the file or of the serialized data moves.
#
#   show                   prints the REPR data as P6opaque's
#                          deserialize_repr_data reads it, and the STables of
#                          the unit (index, REPR, the first number of the
#                          REPR data of a P6opaque one)
#   null-class-key CLASS   the class key of name-map entry CLASS (0 is the
#                          first entry the row holds) becomes a null
#                          reference (kind 1); the number of attributes of
#                          that entry, which follows, is written again in as
#                          many more bytes as the reference had (OB79)
#   null-name CLASS NAME   the string-heap index of name NAME of entry CLASS
#                          becomes 0, which the reader reads as a null
#                          string (OB80)
#   int-box-to-uint        the int box slot becomes -1 and the uint box slot
#                          the slot the int box slot was; for a type that
#                          boxes a P6bigint that is a P6bigint as the uint
#                          box target, which compose never makes (X5, OB116,
#                          X4)
#   uint-box-to-int        the other way round: an unsigned P6int as the int
#                          box target (X5)
#   flattened-to SLOT TARGET_ATTRIBUTES
#                          the STable reference of the flattened attribute
#                          SLOT becomes a reference to the unit's own
#                          P6opaque STable whose REPR data begins with
#                          TARGET_ATTRIBUTES, written in as many bytes as
#                          the reference had: a flattened attribute of a
#                          type that is not inlineable (X10, L)
# Prints what it found and changed. The file's layout: damage-row.py of
# ob-repro/KB2-repossession; the REPR data: P6opaque.c serialize_repr_data;
# a reference: serialization.c MVM_serialization_read_ref (one byte of
# kind; kind 2, an object, is followed by the packed context and index); an
# STable reference: the packed context and index (context 0 is the unit's
# own); a string: serialization.c MVM_serialization_read_str.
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

def varint_encoding(value, length):
    """value as a number of exactly length bytes (2 to 8), in the form
    MVM_serialization_read_int reads: the count of bytes that follow in
    the first byte's high nibble, the value's highest 4 bits in its low
    nibble, the rest little-endian."""
    need = length - 1
    assert 1 <= need <= 7, 'cannot write %d in %d bytes' % (value, length)
    bits = 4 + 8 * need
    assert -(1 << (bits - 1)) <= value < (1 << (bits - 1)), '%d does not fit %d bytes' % (value, length)
    raw = value & ((1 << bits) - 1)
    encoded = bytes([(need << 4) | (raw >> (8 * need))]) + (raw & ((1 << (8 * need)) - 1)).to_bytes(need, 'little')
    assert varint_length(encoded, 0) == length and varint_value(encoded, 0) == value
    return encoded

def skip_context_and_index(data, offset):
    packed = varint_value(data, offset) & 0xFFFFFFFF
    offset += varint_length(data, offset)
    if packed >> 20 == 0xFFF:
        offset += varint_length(data, offset)
        offset += varint_length(data, offset)
    return offset

def string_length(data, offset):
    packed = struct.unpack_from('<H', data, offset)[0]
    return 4 if packed & 0x8000 else 2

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
        position = self.offset
        self.offset = skip_context_and_index(self.blob, self.offset)
        return position, self.offset - position
    def reference(self):
        position = self.offset
        kind = self.blob[position]
        self.offset += 1
        if kind == REFERENCE_OBJECT:
            self.offset = skip_context_and_index(self.blob, self.offset)
        elif kind not in (REFERENCE_NULL, REFERENCE_VM_NULL):
            sys.exit('a reference of kind %d at byte %d: this script reads kinds 1, 2 and 3 only' % (kind, position))
        return kind, position, self.offset - position
    def string(self):
        position = self.offset
        self.offset += string_length(self.blob, position)
        return position, self.offset - position

def read_repr_data(blob, offset, version):
    cursor = Cursor(blob, offset)
    found = {}
    found['attributes'], found['attributes_at'] = cursor.integer()
    found['flattened'] = []
    for _ in range(found['attributes']):
        flag, _position = cursor.integer()
        found['flattened'].append((flag, cursor.stable_reference() if flag else None))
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
        key = cursor.reference()
        name_count = cursor.integer()
        names = []
        for _ in range(name_count[0]):
            name = cursor.string()
            names.append((name, cursor.integer()))
        found['classes'].append({'key': key, 'name_count': name_count, 'names': names})
    found['positional_delegate'] = cursor.integer()
    found['associative_delegate'] = cursor.integer()
    found['end'] = cursor.offset
    return found

def one_byte(value):
    assert -1 <= value <= 126, 'the number %d does not fit one byte' % value
    return value + 129

path, attribute_count, mode, arguments = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4:]
data = bytearray(open(path, 'rb').read())
assert data[:8] == b'MOARVM\r\n', 'not a MoarVM bytecode file'
strings = heap_strings(data)
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
version = int32(blob, 0)
stables_table, stables_count, stables_data = int32(blob, 12), int32(blob, 16), int32(blob, 20)

def stable_rows():
    for stable_index in range(stables_count):
        stable_row = stables_table + 12 * stable_index
        name_index = int32(blob, stable_row)
        repr_name = strings[name_index - 1] if 1 <= name_index <= len(strings) else '?'
        yield stable_index, repr_name, stables_data + int32(blob, stable_row + 8)

def p6opaque_row(count):
    candidates = [(stable_index, repr_data_at) for stable_index, repr_name, repr_data_at in stable_rows()
                  if repr_name == 'P6opaque' and varint_value(blob, repr_data_at) == count]
    if len(candidates) != 1:
        sys.exit('%s: %d P6opaque types with %d attributes, need exactly one' % (path, len(candidates), count))
    return candidates[0]

stable_index, repr_data_at = p6opaque_row(attribute_count)
found = read_repr_data(blob, repr_data_at, version)
print('%s: version %d, STable %d of %d is the P6opaque type with %d attributes; REPR data %d bytes' % (
    path.split('/')[-1], version, stable_index, stables_count, attribute_count, found['end'] - repr_data_at))

def change_one_byte(what, position, new_value):
    assert varint_length(blob, position) == 1, '%s is not a number of one byte' % what
    print('mode %s: %s, %d -> %d' % (mode, what, varint_value(blob, position), new_value))
    blob[position] = one_byte(new_value)

if mode == 'show':
    print('flattened: ' + ' '.join(str(flag) for flag, _reference in found['flattened']))
    print('box slots: ' + ', '.join('%s %d' % (box_kind, slot[0]) for box_kind, slot in found['box_slots'].items()))
    if found['unbox_list']:
        print('unbox list (REPR id, slot): ' + ' '.join('(%d,%d)' % (repr_id, slot[0]) for repr_id, slot in found['unbox_pairs']))
    else:
        print('unbox list: none')
    print('name map: ' + '; '.join('class %d (key kind %d): slots %s' % (class_index, entry['key'][0], ' '.join(str(slot[0]) for _name, slot in entry['names']) or 'none')
                                   for class_index, entry in enumerate(found['classes'])))
    print('delegate slots: positional %d, associative %d' % (found['positional_delegate'][0], found['associative_delegate'][0]))
    for row_index, repr_name, row_repr_data_at in stable_rows():
        print('STable %d: %s%s' % (row_index, repr_name, ' (REPR data begins with %d)' % varint_value(blob, row_repr_data_at) if repr_name == 'P6opaque' else ''))
    sys.exit(0)
elif mode == 'null-class-key':
    entry = found['classes'][int(arguments[0])]
    kind, key_at, key_length = entry['key']
    name_count, name_count_at = entry['name_count']
    name_count_length = varint_length(blob, name_count_at)
    assert kind == REFERENCE_OBJECT and key_length >= 2, 'the key is no object reference of two bytes or more'
    assert name_count_at == key_at + key_length
    rewritten = bytes([REFERENCE_NULL]) + varint_encoding(name_count, key_length - 1 + name_count_length)
    print('mode %s: the class key of name-map entry %s (%d bytes, an object reference) becomes a null reference; its count of names, %d, is written again in %d bytes' % (
        mode, arguments[0], key_length, name_count, len(rewritten) - 1))
    blob[key_at:key_at + key_length + name_count_length] = rewritten
elif mode == 'null-name':
    entry = found['classes'][int(arguments[0])]
    (name_at, name_length), _slot = entry['names'][int(arguments[1])]
    print('mode %s: the string-heap index of name %s of name-map entry %s (%d bytes) becomes 0, a null string' % (mode, arguments[1], arguments[0], name_length))
    blob[name_at:name_at + name_length] = b'\x00\x80\x00\x00' if name_length == 4 else b'\x00\x00'
elif mode in ('int-box-to-uint', 'uint-box-to-int'):
    assert version >= 24, 'a row of version %d has no uint box slot' % version
    source_kind, target_kind = ('int', 'uint') if mode == 'int-box-to-uint' else ('uint', 'int')
    source_slot, source_at = found['box_slots'][source_kind]
    target_slot, target_at = found['box_slots'][target_kind]
    assert source_slot >= 0 and target_slot == -1, 'the %s box slot is %d and the %s box slot %d' % (source_kind, source_slot, target_kind, target_slot)
    change_one_byte('the %s box slot' % source_kind, source_at, -1)
    change_one_byte('the %s box slot' % target_kind, target_at, source_slot)
elif mode == 'flattened-to':
    slot, target_attributes = int(arguments[0]), int(arguments[1])
    flag, reference = found['flattened'][slot]
    assert flag and reference, 'attribute %d is not flattened' % slot
    reference_at, reference_length = reference
    target_index, _target_at = p6opaque_row(target_attributes)
    print('mode %s: the STable reference of attribute %d (%d bytes) becomes context 0, STable %d (the P6opaque type with %d attributes), in %d bytes' % (
        mode, slot, reference_length, target_index, target_attributes, reference_length))
    blob[reference_at:reference_at + reference_length] = varint_encoding(target_index, reference_length) if reference_length > 1 else bytes([one_byte(target_index)])
else:
    sys.exit('unknown mode ' + mode)
blob.release()
open(path, 'wb').write(data)
