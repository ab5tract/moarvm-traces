#!/usr/bin/env python3
# marker.py LIBMOAR...: which REPR tables of each library are Zig, read from
# the library's own marker MVM_zig_repr_ops (src/zig/root.zig: one pointer
# per [zig-reprs] line, VMArray, P6int, P6num, P6str, P6opaque; null where
# the build has the REPR in C). One line per library:
#   <path>: VMArray Zig, P6int Zig, P6num Zig, P6str Zig, P6opaque C
import ctypes, sys
names = ['VMArray', 'P6int', 'P6num', 'P6str', 'P6opaque']
for path in sys.argv[1:]:
    library = ctypes.CDLL(path)
    table = (ctypes.c_void_p * len(names)).in_dll(library, 'MVM_zig_repr_ops')
    print('%s: %s' % (path, ', '.join('%s %s' % (name, 'Zig' if table[index] else 'C') for index, name in enumerate(names))))
