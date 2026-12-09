#!/usr/bin/env python3
# last-row.py FILE.moarvm: the REPR of the last STable row of the file's
# serialization blob, where that row's REPR data starts, and how many bytes
# lie between the end of the STables data the writer wrote and the objects
# table (the padding the fixed reader takes as the last row's tail). The
# layout is that of ../rows/struct-row.py.
import struct, sys
data = open(sys.argv[1], 'rb').read()
def int32(buffer, offset): return struct.unpack_from('<i', buffer, offset)[0]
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
strings = heap_strings(data)
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = data[blob_start:blob_start + blob_size]
stables_table, stables_count, stables_data, objects_table = int32(blob, 12), int32(blob, 16), int32(blob, 20), int32(blob, 24)
last_row = stables_table + 12 * (stables_count - 1)
name_index = int32(blob, last_row)
region = blob[stables_data:objects_table]
trailing_zeros = len(region) - len(region.rstrip(b'\0'))
print('%d STables; the last is %s, its REPR data at %d; STables data %d bytes to the objects table; trailing zero bytes %d' % (
    stables_count, strings[name_index - 1] if 1 <= name_index <= len(strings) else '?',
    int32(blob, last_row + 8), len(region), trailing_zeros))
