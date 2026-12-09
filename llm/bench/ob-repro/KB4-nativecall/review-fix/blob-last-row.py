#!/usr/bin/env python3
# blob-last-row.py sc-tail.blob sc-tail.heap: for an nqp::serialize output
# (base64), the REPR of the last STable row and the zero bytes between the
# end of the STables data and the objects table.
import base64, struct, sys
blob = base64.b64decode(open(sys.argv[1]).read())
heap = open(sys.argv[2]).read().split('\n')
def int32(offset): return struct.unpack_from('<i', blob, offset)[0]
stables_table, count, stables_data, objects_table = int32(12), int32(16), int32(20), int32(24)
last = stables_table + 12 * (count - 1)
region = blob[stables_data:objects_table]
name_index = int32(last)
print('%d STables, last %s, its row at %d; STables data %d bytes, trailing zero bytes %d' % (
    count, heap[name_index] if 0 <= name_index < len(heap) else '?', int32(last + 4), len(region),
    len(region) - len(region.rstrip(b'\0'))))
