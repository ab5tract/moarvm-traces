#!/usr/bin/env python3
# damage-own-how.py FILE.moarvm REPR_NAME: as damage-own.py (KB2 part 2),
# but the byte changed is the first of the row itself (the start of the
# packed reference to the STable's HOW), not of its REPR data. It becomes
# 0x00: a variable-length integer of eight more bytes, so the packed value
# is read from the bytes behind it and names a serialization context the
# unit does not depend on. The read of the row then fails in the reader
# (fail_deserialize: "Invalid dependencies table index"), when the type is
# first needed: inside a demand, with the context's mutex held.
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
path, repr_name = sys.argv[1], sys.argv[2]
data = bytearray(open(path, 'rb').read())
strings = heap_strings(data)
blob_start, blob_size = int32(data, 52), int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
stables_table, stables_count, stables_data = int32(blob, 12), int32(blob, 16), int32(blob, 20)
repos_table, repos_count = int32(blob, 56), int32(blob, 60)
repossessed = {int32(blob, repos_table + 16 * e + 4) for e in range(repos_count) if int32(blob, repos_table + 16 * e) == 1}
for slot in range(stables_count):
    row = stables_table + 12 * slot
    name_index = int32(blob, row)
    if slot in repossessed or not 1 <= name_index <= len(strings) or strings[name_index - 1] != repr_name:
        continue
    position = stables_data + int32(blob, row + 4)
    print('STable %d (%s): row start, byte %d: %d -> 0' % (slot, repr_name, position, blob[position]))
    blob[position] = 0
    blob.release()
    open(path, 'wb').write(data)
    sys.exit(0)
sys.exit('no STable of its own with the REPR ' + repr_name)
