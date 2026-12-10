#!/usr/bin/env python3
# list-stables.py FILE.moarvm [SLOT MODE]: lists the STable rows of the
# unit's own serialization context (slot, REPR name, repossessed or not);
# with SLOT and MODE, damages that row as damage-own.py does (row-start:
# the first byte of the row becomes 0x00; repr-data: the first byte of the
# REPR data becomes 0x84). Layout as KB2-repossession/part2/damage-own.py.
import struct, sys
def int32(data, offset): return struct.unpack_from('<i', data, offset)[0]
def heap_strings(data):
    offset, count = int32(data, 44), int32(data, 48)
    strings = []
    for _ in range(count):
        packed = struct.unpack_from('<I', data, offset)[0]
        n = packed >> 1
        strings.append(bytes(data[offset + 4:offset + 4 + n]).decode('utf-8' if packed & 1 else 'latin-1'))
        offset += 4 + n + (-n % 4)
    return strings
path = sys.argv[1]
data = bytearray(open(path, 'rb').read())
strings = heap_strings(data)
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
st_table, st_count, st_data = int32(blob, 12), int32(blob, 16), int32(blob, 20)
rp_table, rp_count = int32(blob, 56), int32(blob, 60)
repossessed = {int32(blob, rp_table + 16 * e + 4) for e in range(rp_count) if int32(blob, rp_table + 16 * e) == 1}
if len(sys.argv) == 2:
    for slot in range(st_count):
        row = st_table + 12 * slot
        ni = int32(blob, row)
        print(slot, strings[ni - 1] if 1 <= ni <= len(strings) else '?', 'repossessed' if slot in repossessed else '')
    sys.exit(0)
slot, mode = int(sys.argv[2]), sys.argv[3]
row = st_table + 12 * slot
position = st_data + int32(blob, row + (8 if mode == 'repr-data' else 4))
new_byte = 0x84 if mode == 'repr-data' else 0x00
print('STable %d (%s), mode %s: byte %d, %d -> %d' % (slot, strings[int32(blob, row) - 1], mode, position, blob[position], new_byte))
blob[position] = new_byte
blob.release()
open(path, 'wb').write(data)
