#!/usr/bin/env python3
# damage-second-ref.py FILE.moarvm: as ../rows/struct-row.py member-ref-throw,
# but on the SECOND attribute's member_type reference (kind byte -> 127), so
# the reference read throws in the reader's first pass after it allocated
# its per-attribute arrays (they are allocated at the first attribute).
import importlib.util, os, sys
here = os.path.dirname(os.path.abspath(__file__))
path = sys.argv[1]
sys.argv = ['struct-row.py', path, 'show']
spec = importlib.util.spec_from_file_location('struct_row', os.path.join(here, '..', 'rows', 'struct-row.py'))
row = importlib.util.module_from_spec(spec)
try:
    spec.loader.exec_module(row)          # 'show' prints and exits
except SystemExit:
    pass
data = bytearray(open(path, 'rb').read())
strings = row.heap_strings(data)
blob_start, blob_size = row.int32(data, 52), row.int32(data, 56)
blob = memoryview(data)[blob_start:blob_start + blob_size]
stables_table, stables_count, stables_data = row.int32(blob, 12), row.int32(blob, 16), row.int32(blob, 20)
for index in range(stables_count):
    entry = stables_table + 12 * index
    name_index = row.int32(blob, entry)
    if 1 <= name_index <= len(strings) and strings[name_index - 1] == 'CStruct':
        cursor = row.Cursor(blob, stables_data + row.int32(blob, entry + 8))
        for _ in range(4):
            cursor.integer()
        for attribute in range(2):
            cursor.integer(); cursor.integer()
            flattened, _p = cursor.integer()
            if flattened:
                cursor.stable_reference()
            kind, position = cursor.reference()
        print('the kind of the second member_type reference at byte %d, %d -> 127' % (position, kind))
        blob[position] = 127
        break
blob.release()
open(path, 'wb').write(data)
