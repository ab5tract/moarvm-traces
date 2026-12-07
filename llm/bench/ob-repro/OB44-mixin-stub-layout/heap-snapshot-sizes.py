#!/usr/bin/env python3
# heap-snapshot-sizes.py SNAPSHOT_FILE TYPE_NAME...: the sizes of the objects
# of the named types in a MoarVM heap snapshot (format 3), for OB44's
# sizes.nqp. The size is the collectable's own size as the snapshot records
# it (the stream colsize: the object header's size field, which is the
# type's st->size). The reading functions are those of
# ../PB-E-heap-snapshot-sizes.py (the format is described in
# ../PB-F-heap-snapshot-refs.py).
#
# Prints one line per type name: the number of objects and their sizes.
# Exit 0 always; 64 on misuse.
import struct, sys
import zstandard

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

def main():
    if len(sys.argv) < 3:
        print('usage: heap-snapshot-sizes.py SNAPSHOT_FILE TYPE_NAME...', file=sys.stderr)
        sys.exit(64)
    snapshot_path, wanted_names = sys.argv[1], sys.argv[2:]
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
        if type_name in wanted_names:
            sizes_by_type.setdefault(type_name, []).append(sizes[collectable_index])
    for type_name in wanted_names:
        found = sizes_by_type.get(type_name, [])
        print('%s: %d objects of %s bytes' % (type_name, len(found), '/'.join(str(size) for size in sorted(set(found))) or '-'))

main()
