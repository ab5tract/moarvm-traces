#!/usr/bin/env python3
# damage-own.py FILE.moarvm REPR_NAME MODE: damages, in place, the REPR data
# of the first STable of FILE.moarvm's own (one that is not the target of a
# repossession) whose row names the REPR REPR_NAME. One byte is changed:
#   repr-data   the first integer of the row's REPR data becomes 3 (byte
#               0x84). For P6int that is the width: "Unsupported int size
#               (3bit)", thrown by the REPR and not by the reader, when the
#               STable is stubbed (P6int reads its REPR data there) or read
# Such a row is read when the program first needs the type: inside
# MVM_serialization_demand_stable, long after the unit was loaded.
# The file's layout: as throw/damage-row.py reads it.
import struct
import sys

def int32(data, offset):
    return struct.unpack_from('<i', data, offset)[0]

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

path, repr_name, mode = sys.argv[1], sys.argv[2], sys.argv[3]
data = bytearray(open(path, 'rb').read())
assert data[:8] == b'MOARVM\r\n', 'not a MoarVM bytecode file'
assert mode == 'repr-data', 'unknown mode ' + mode
strings = heap_strings(data)
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
stables_table, stables_count, stables_data = int32(blob, 12), int32(blob, 16), int32(blob, 20)
repossessions_table, repossessions_count = int32(blob, 56), int32(blob, 60)
repossessed_slots = set()
for entry in range(repossessions_count):
    row = repossessions_table + 16 * entry
    if int32(blob, row) == 1:
        repossessed_slots.add(int32(blob, row + 4))
print('%s: %d STables, %d of them repossessed' % (path, stables_count, len(repossessed_slots)))
for slot in range(stables_count):
    stable_row = stables_table + 12 * slot
    name_index = int32(blob, stable_row)
    if slot in repossessed_slots or not 1 <= name_index <= len(strings) or strings[name_index - 1] != repr_name:
        continue
    position = stables_data + int32(blob, stable_row + 8)
    print('STable %d (%s), mode %s: byte %d of the serialized data, %d -> %d' % (
        slot, repr_name, mode, position, blob[position], 0x84))
    blob[position] = 0x84
    blob.release()
    open(path, 'wb').write(data)
    sys.exit(0)
sys.exit('no STable of its own with the REPR ' + repr_name)
