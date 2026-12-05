#!/usr/bin/env python3
# rodata-cmp.py A.bin B.bin: the bytes in which two .rodata images
# (objcopy -O binary --only-section=.rodata) differ: how many, in how many
# runs (differing bytes at most 16 apart are one run), and for each run its
# offset, length and the text around its start in both.
import sys
a, b = open(sys.argv[1], 'rb').read(), open(sys.argv[2], 'rb').read()
differing = [offset for offset in range(min(len(a), len(b))) if a[offset] != b[offset]]
runs = []
for offset in differing:
    if runs and offset <= runs[-1][1] + 16:
        runs[-1][1] = offset
    else:
        runs.append([offset, offset])
def around(data, offset):
    return ''.join(chr(byte) if 32 <= byte < 127 else '.' for byte in data[max(0, offset - 40):offset + 40])
print('sizes %d and %d; %d differing bytes in %d runs' % (len(a), len(b), len(differing), len(runs)))
for first, last in runs:
    print('offset %d, %d bytes\n  A: %s\n  B: %s' % (first, last - first + 1, around(a, first), around(b, first)))
