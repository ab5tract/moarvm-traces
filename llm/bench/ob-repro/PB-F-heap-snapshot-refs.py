#!/usr/bin/env python3
# PB-F-heap-snapshot-refs.py SNAPSHOT_FILE TYPE_NAME: the references that the
# objects of one type have in a MoarVM heap snapshot (format 3, the format
# src/profiler/heapsnapshot.c writes when the build has zstd), by kind and
# description. Written for PB-F-p6str-describe-refs.nqp (ported-bugs
# interlude, area F): a REPR without describe_refs gets its references from
# gc_mark, as kind "unknown" with no description.
#
# The file: "MoarHeapDumpv003", then blocks; its last 8 bytes are the offset
# of the top-level table of contents ("toc", a count, then name, start and end
# of each block). A snapshot is a "toc" entry of that table (the last such
# entry is empty), whose own table names its streams: colkind, coltofi, colrfcnt, colrfstr (per collectable:
# kind, type index, reference count, first reference), refdescr (per
# reference: the kind in the low 2 bits, an index above them), strings and
# typename (both written incrementally, so every snapshot's are read in
# order). A stream is its 8-byte name, a 16-bit element size, 8 bytes, and a
# zstd frame; the strings block is its name, 8 bytes, and a zstd frame of
# (32-bit length, bytes) records.
# Prints one line per distinct list of references, with the number of objects
# that have it, and a verdict line. Exit 0 always; 64 on misuse.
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

def main():
    if len(sys.argv) != 3:
        print('usage: PB-F-heap-snapshot-refs.py SNAPSHOT_FILE TYPE_NAME', file=sys.stderr)
        sys.exit(64)
    snapshot_path, wanted_type_name = sys.argv[1], sys.argv[2]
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
    reference_counts = stream_values(data, *last_snapshot['colrfcnt'])
    reference_starts = stream_values(data, *last_snapshot['colrfstr'])
    descriptions = stream_values(data, *last_snapshot['refdescr'])
    shapes = {}
    object_count = unknown_count = 0
    for collectable_index, kind in enumerate(kinds):
        if kind != OBJECT_KIND or strings[type_names[type_indexes[collectable_index]]] != wanted_type_name:
            continue
        object_count += 1
        parts = []
        first_reference = reference_starts[collectable_index]
        for description in descriptions[first_reference:first_reference + reference_counts[collectable_index]]:
            reference_kind = REFERENCE_KINDS.get(description & 3, '?')
            if reference_kind == 'string':
                parts.append('string "%s"' % strings[description >> 2])
            elif reference_kind == 'index':
                parts.append('index %d' % (description >> 2))
            else:
                parts.append(reference_kind)
                unknown_count += 1
        shape = ', '.join(parts)
        shapes[shape] = shapes.get(shape, 0) + 1
    print('%d objects of type %s in the last snapshot' % (object_count, wanted_type_name))
    for shape in sorted(shapes):
        print('%d with the references: %s' % (shapes[shape], shape))
    if object_count == 0:
        print('verdict: no object of the type found')
    elif unknown_count:
        print('verdict: BUG (%d references of kind unknown: the REPR does not describe them)' % unknown_count)
    else:
        print('verdict: fixed (every reference is described)')

main()
