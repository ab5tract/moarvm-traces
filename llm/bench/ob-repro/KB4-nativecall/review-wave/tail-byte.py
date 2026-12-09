#!/usr/bin/env python3
# tail-byte.py IN.blob OUT.blob HEXBYTES: an nqp::serialize output (base64)
# whose last STable row ends with a one-byte tail (0x84, dimension 3) has
# that byte replaced by HEXBYTES (e.g. "00" or "1001"); the bytes after it
# (the padding of the STables data) are overwritten as far as HEXBYTES
# reaches. Refuses if the byte is not 0x84 or HEXBYTES passes the region.
import base64, struct, sys
blob = bytearray(base64.b64decode(open(sys.argv[1]).read()))
def int32(offset): return struct.unpack_from('<i', blob, offset)[0]
stables_data, objects_table = int32(20), int32(24)
region = bytes(blob[stables_data:objects_table])
tail_at = stables_data + len(region.rstrip(b'\0')) - 1
assert blob[tail_at] == 0x84, hex(blob[tail_at])
new = bytes.fromhex(sys.argv[3])
assert tail_at + len(new) <= objects_table
blob[tail_at:tail_at + len(new)] = new
open(sys.argv[2], 'w').write(base64.b64encode(bytes(blob)).decode())
