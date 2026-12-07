#!/usr/bin/env python3
# PB-E-heap-snapshot-sizes.py SNAPSHOT_FILE: the sizes of the objects of the
# types named pb_e_* in a MoarVM heap snapshot (format 3), for
# PB-E-object-sizes.nqp (ported-bugs interlude, area E, Review Focus 5). The
# size is the collectable's own size as the snapshot records it (the stream
# colsize: the object header's size field, which is the type's st->size).
# The file format is described in PB-F-heap-snapshot-refs.py, whose reading
# functions are repeated here.
#
# Prints one line per type: the number of objects, their size, and the size
# the fix of area E defines for the class (see the program's header), with
# "as fixed" or "BUG"; then the verdict. A type <name>_read is the class
# <name> read back from a serialized context and has the same expectation.
# Exit 0 always; 64 on misuse.
import struct, sys
import zstandard

REFERENCE_KINDS = {0: 'unknown', 1: 'index', 2: 'string'}
OBJECT_KIND = 1

def table_of_contents(data, start):
    if data[start:start + 3] != b'toc':
        raise SystemExit('no table of contents at offset %d' % start)
    (entry_count,) = struct.unpack_from('<Q', data, start + 8)
    entries = []
    for entry_index in range(entry_count):
        entry_at = start + 16 + 24 * entry_index
        name = data[entry_at:entry_at + 8].rstrip(b'\0').decode()
        block_start, block_end = struct.unpack_from('<QQ', data, entry_at + 8)
        entries.append((name, block_start, block_end))
    return entries

def inflate(compressed):
    return zstandard.ZstdDecompressor().decompressobj().decompress(compressed)

def stream_values(data, block_start, block_end):
    (element_size,) = struct.unpack_from('<H', data, block_start + 8)
    raw = inflate(data[block_start + 18:block_end])
    letter = {1: 'B', 2: 'H', 4: 'I', 8: 'Q'}[element_size]
    return list(struct.unpack('<%d%s' % (len(raw) // element_size, letter), raw))

def strings_of(data, block_start, block_end):
    raw = inflate(data[block_start + 16:block_end])
    strings, at = [], 0
    while at < len(raw):
        (length,) = struct.unpack_from('<I', raw, at)
        strings.append(raw[at + 4:at + 4 + length].decode('utf-8', 'replace'))
        at += 4 + length
    return strings


# Type name -> the object size with a byte for every attribute of 1, 2 or 4
# bits (written from the definition: a 24-byte header, an 8-byte body
# header, each attribute at its alignment, the whole rounded up to 8).
FIXED_SIZES = {
    'pb_e_i64_i1': 48, 'pb_e_i64_i2': 48, 'pb_e_i64_i4': 48,
    'pb_e_i1_alone': 40, 'pb_e_i2_alone': 40, 'pb_e_i4_alone': 40,
    'pb_e_i4_i8': 40, 'pb_e_subbyte': 64, 'pb_e_nine_i4': 48,
    'pb_e_i64_i8': 48, 'pb_e_i8_i16_i32_i64': 48, 'pb_e_obj_i8_obj': 56,
}

def main():
    if len(sys.argv) != 2:
        print('usage: PB-E-heap-snapshot-sizes.py SNAPSHOT_FILE', file=sys.stderr)
        sys.exit(64)
    snapshot_path = sys.argv[1]
    data = open(snapshot_path, 'rb').read()
    if data[:16] != b'MoarHeapDumpv003':
        raise SystemExit('%s is not a format 3 heap snapshot (it starts %r)' % (snapshot_path, data[:16]))
    (top_start,) = struct.unpack_from('<Q', data, len(data) - 8)
    strings, type_names = [], []
    last_snapshot = None
    for name, block_start, block_end in table_of_contents(data, top_start):
        if name != 'toc':
            continue
        streams = {}
        for stream_name, stream_start, stream_end in table_of_contents(data, block_start):
            streams[stream_name] = (stream_start, stream_end)
        if 'strings' in streams:
            strings += strings_of(data, *streams['strings'])
        if 'typename' in streams:
            type_names += stream_values(data, *streams['typename'])
        if 'colkind' in streams:
            last_snapshot = streams
    if last_snapshot is None:
        raise SystemExit('%s holds no snapshot' % snapshot_path)
    kinds = stream_values(data, *last_snapshot['colkind'])
    type_indexes = stream_values(data, *last_snapshot['coltofi'])
    sizes = stream_values(data, *last_snapshot['colsize'])
    sizes_by_type = {}
    for collectable_index, kind in enumerate(kinds):
        if kind != OBJECT_KIND:
            continue
        type_name = strings[type_names[type_indexes[collectable_index]]]
        if type_name.startswith('pb_e_'):
            sizes_by_type.setdefault(type_name, []).append(sizes[collectable_index])
    bugs = checks = 0
    for type_name in sorted(FIXED_SIZES):
        for name in (type_name, type_name + '_read'):
            checks += 1
            found = sizes_by_type.get(name, [])
            fixed_size = FIXED_SIZES[type_name]
            distinct = sorted(set(found))
            as_fixed = len(found) == 10 and distinct == [fixed_size]
            bugs += not as_fixed
            print('%s: %d objects of %s bytes [fixed: 10 objects of %d bytes] %s'
                  % (name, len(found), '/'.join(str(size) for size in distinct) or '-', fixed_size, 'as fixed' if as_fixed else 'BUG'))
    print('verdict: BUG in %d of %d checks' % (bugs, checks) if bugs else 'verdict: fixed (%d checks)' % checks)

main()
