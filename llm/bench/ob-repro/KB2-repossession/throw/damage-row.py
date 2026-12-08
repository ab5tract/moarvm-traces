#!/usr/bin/env python3
# damage-row.py FILE.moarvm MODE: damages, in place, the serialized row of
# the first STable that FILE.moarvm repossesses, so that reading it throws
# between the free of the STable's old REPR data and the store of the new
# one (OB38). One byte is changed (four for the mode slot):
#   who         the discriminator of the row's WHO reference becomes 127,
#               a kind no reference has: the read of the WHO throws
#               ("Serialization Error: Unimplemented case of read_ref"),
#               right after the free
#   repr-data   the first integer of the row's REPR data becomes 3 (byte
#               0x84). For P6int and P6num that is the width: "Unsupported
#               int size (3bit)", thrown by deserialize_repr_data, at the
#               end of the window
#   attributes  the first integer of the REPR data becomes 126 (byte 0xFF).
#               For P6opaque that is the number of attributes: its
#               deserialize_repr_data then reads past the row's data and
#               one of its reads throws
#   slot        not the row: the slot that the repossession names in this
#               file's STables table (4 bytes of the repossession's entry)
#               becomes the number of STables plus 3, a row the table does
#               not have (OB51)
# Prints what it found and changed. The file's layout is read from
# src/core/bytecode.c (the serialized data's offset and size at 52 and 56 of
# the header) and src/6model/serialization.c (the tables' offsets in the
# data's header; rows of 12 bytes for STables and 16 for repossessions; the
# variable-length integers of MVM_serialization_read_int).
import struct
import sys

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

def skip_sc_and_index(data, offset):
    packed = varint_value(data, offset) & 0xFFFFFFFF
    offset += varint_length(data, offset)
    if packed >> 20 == 0xFFF:
        offset += varint_length(data, offset)
        offset += varint_length(data, offset)
    return offset

path, mode = sys.argv[1], sys.argv[2]
data = bytearray(open(path, 'rb').read())
assert data[:8] == b'MOARVM\r\n', 'not a MoarVM bytecode file'
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
version = int32(blob, 0)
stables_table, stables_count, stables_data = int32(blob, 12), int32(blob, 16), int32(blob, 20)
repossessions_table, repossessions_count = int32(blob, 56), int32(blob, 60)
print('%s: serialized data at %d, %d bytes, version %d, %d STables, %d repossessions' % (
    path, blob_start, blob_size, version, stables_count, repossessions_count))
slot = None
for entry in range(repossessions_count):
    row = repossessions_table + 16 * entry
    if int32(blob, row) == 1:
        slot = int32(blob, row + 4)
        print('repossession %d: an STable, slot %d here, STable %d of dependency %d' % (
            entry, slot, int32(blob, row + 12), int32(blob, row + 8)))
        break
assert slot is not None, 'no STable is repossessed'
if mode == 'slot':
    position = row + 4
    print('mode slot: the slot at byte %d of the serialized data, %d -> %d' % (position, slot, stables_count + 3))
    struct.pack_into('<i', blob, position, stables_count + 3)
    blob.release()
    open(path, 'wb').write(data)
    sys.exit(0)
stable_row = stables_table + 12 * slot
row_data = stables_data + int32(blob, stable_row + 4)
repr_data = stables_data + int32(blob, stable_row + 8)
if mode == 'who':
    position = skip_sc_and_index(blob, row_data)       # the HOW
    position = skip_sc_and_index(blob, position)       # the WHAT
    new_byte = 127
elif mode == 'repr-data':
    position, new_byte = repr_data, 0x84
elif mode == 'attributes':
    position, new_byte = repr_data, 0xFF
else:
    sys.exit('unknown mode ' + mode)
print('mode %s: byte %d of the serialized data, %d -> %d' % (mode, position, blob[position], new_byte))
blob[position] = new_byte
blob.release()
open(path, 'wb').write(data)
