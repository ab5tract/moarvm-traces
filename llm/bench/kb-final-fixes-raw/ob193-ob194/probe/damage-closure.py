#!/usr/bin/env python3
# damage-closure.py FILE [MODE]: lists the closure rows and the context rows
# of a serialization context (FILE a .moarvm unit, its own context; or a .ser
# file, the base64 text nqp::serialize returns); with MODE, damages
# the outer context row of the first closure that has one:
#   context-sc    the row's static code SC (offset 0) becomes 99: the read of
#                 the context is refused by the reader (fail_deserialize,
#                 "Invalid dependencies table index encountered")
#   context-code  the row's static code index (offset 4) becomes 999999: the
#                 lookup throws ("Probable version skew ... no code ref"),
#                 and the unwinder removes the reader
# Both are read by deserialize_context, which deserialize_closure calls after
# it has put the closure into the list of code objects. The header layout is
# serialization.c's (check_and_dissect_input); in a unit the blob is found as
# ob78-review/list-stables.py finds it.
import base64, struct, sys
def int32(data, offset): return struct.unpack_from('<i', data, offset)[0]
path = sys.argv[1]
is_text = path.endswith('.ser')
data = bytearray(base64.b64decode(open(path, 'rb').read()) if is_text else open(path, 'rb').read())
blob_start, blob_size = (0, len(data)) if is_text else (int32(data, 52), int32(data, 56))
blob = memoryview(data)[blob_start:blob_start + blob_size]
cl_table, cl_count = int32(blob, 36), int32(blob, 40)
cx_table, cx_count = int32(blob, 44), int32(blob, 48)
rows = []
for i in range(cl_count):
    row = cl_table + 28 * i
    rows.append((i, int32(blob, row), int32(blob, row + 4), int32(blob, row + 8), int32(blob, row + 12), int32(blob, row + 16), int32(blob, row + 20)))
if len(sys.argv) == 2:
    for r in rows:
        print('closure %d: static code %d/%d, context %d, code object %s' % (r[0], r[1], r[2], r[3], '%d/%d' % (r[5], r[6]) if r[4] else 'none'))
    for i in range(cx_count):
        row = cx_table + 16 * i
        print('context %d: static code %d/%d, outer %d' % (i, int32(blob, row), int32(blob, row + 4), int32(blob, row + 12)))
    sys.exit(0)
mode = sys.argv[2]
with_context = [r for r in rows if r[3]]
if not with_context:
    print('no closure with an outer context'); sys.exit(1)
closure = with_context[0]
row = cx_table + 16 * (closure[3] - 1)
offset, value = {'context-sc': (0, 99), 'context-code': (4, 999999)}[mode]
print('closure %d (of %d), context row %d, mode %s: int32 at %d, %d -> %d' % (closure[0], cl_count, closure[3] - 1, mode, offset, int32(blob, row + offset), value))
struct.pack_into('<i', blob, row + offset, value)
blob.release()
open(path, 'wb').write(base64.b64encode(bytes(data)) if is_text else data)
