#!/usr/bin/env python3
# rodata-words.py A.bin B.bin FIRST LAST OFFSET...: the differing bytes of
# two .rodata images that lie outside the run FIRST..LAST and are not one
# of the single OFFSETs, taken as aligned little-endian 32-bit words: how
# many words, and B's value minus A's for each (counted).
import collections, struct, sys
a, b = open(sys.argv[1], 'rb').read(), open(sys.argv[2], 'rb').read()
first, last = int(sys.argv[3]), int(sys.argv[4])
single = {int(argument) for argument in sys.argv[5:]}
differing = [offset for offset in range(len(a)) if a[offset] != b[offset] and not first <= offset <= last and offset not in single]
words = sorted({offset & ~3 for offset in differing})
change = collections.Counter(struct.unpack_from('<i', b, word)[0] - struct.unpack_from('<i', a, word)[0] for word in words)
print('%d differing bytes inside the run %d..%d' % (sum(1 for offset in range(first, last + 1) if a[offset] != b[offset]), first, last))
print('%d differing bytes at the %d single offsets' % (sum(1 for offset in single if a[offset] != b[offset]), len(single)))
print('%d differing bytes elsewhere, in %d aligned 4-byte words; B minus A per word: %s' % (len(differing), len(words), dict(change)))
