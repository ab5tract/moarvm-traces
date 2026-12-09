#!/usr/bin/env python3
# summarise-census.py LOG.tsv...: the census of Task 5 (../census-instrumentation.py,
# MVM_KB5_CENSUS; run by run-census.sh beside this file) in figures, per log
# and in total. A line of a log is "<process tag> PROCESS <command line>",
# "<tag> FIRST <key>" or "<tag> COUNT <n> <key>" (see the instrumentation's
# head). A process that ended by a signal wrote no COUNT lines; each key it
# saw first is then counted once and the process is listed.
#   P5 (OB31): every TRACKATTR key; "refused by P5" are repr=P6int or P6num
#     with bits below 64.
#   Q5 (ii) (OB23): every TYPEOBJ key, by function and caller ("jit" or a
#     place in libmoar); "would throw under (ii)" are those of a function
#     other than MVM_repr_at_pos_o and MVM_repr_at_key_o (which hand a type
#     object back as null and are not changed by (ii)); "from C" are those
#     whose caller is not JIT code.
import collections
import os
import sys

def summarise(title, lines):
    commands = {}
    counted = collections.Counter()
    first_only = collections.Counter()
    tags_with_counts = set()
    firsts = collections.defaultdict(set)
    for line in lines:
        parts = line.rstrip('\n').split(' ', 2)
        if len(parts) < 3:
            continue
        tag, event, rest = parts
        if event == 'PROCESS':
            commands[tag] = rest
        elif event == 'FIRST':
            firsts[tag].add(rest)
        elif event == 'COUNT':
            number, key = rest.split(' ', 1)
            counted[key] += int(number)
            tags_with_counts.add(tag)
    unfinished = [tag for tag in firsts if tag not in tags_with_counts]
    for tag in unfinished:
        for key in firsts[tag]:
            first_only[key] += 1
    total = counted + first_only
    processes_with_key = collections.Counter()
    for tag, keys in firsts.items():
        for key in keys:
            processes_with_key[key] += 1
    print('== %s' % title)
    print('  processes: %d; without their counts at exit: %d' % (len(commands), len(unfinished)))
    for tag in unfinished[:10]:
        print('    %s' % commands.get(tag, '?')[:150])
    track = {key: count for key, count in total.items() if key.startswith('TRACKATTR ')}
    typeobj = {key: count for key, count in total.items() if key.startswith('TYPEOBJ ')}
    print(' P5 (OB31): dispatcher-track-attr, by kind of attribute (events, processes)')
    if not track:
        print('    (none)')
    for key in sorted(track, key=lambda key: -track[key]):
        print('    %10d %6d  %s' % (track[key], processes_with_key[key], key))
    refused = [key for key in track
               if ('repr=P6int ' in key or 'repr=P6num ' in key) and key.split('bits=')[1] != '-'
               and int(key.split('bits=')[1]) < 64]
    print('  refused by P5 (a native attribute narrower than 64 bits): %d events' % sum(track[key] for key in refused))
    print(' Q5 (OB23): a type object at a counted MVM_repr_* function (events, processes)')
    if not typeobj:
        print('    (none)')
    by_function_caller = collections.Counter()
    for key, count in typeobj.items():
        fields = key.split(' ')
        caller = [field for field in fields if field.startswith('caller=')]
        caller = caller[0][len('caller='):] if caller else '?'
        by_function_caller[(fields[1], 'jit' if caller == 'jit' else 'C ' + caller)] += count
    for (function, caller), count in sorted(by_function_caller.items(), key=lambda item: -item[1]):
        print('    %10d  %s from %s' % (count, function, caller))
    keep_null = ('MVM_repr_at_pos_o', 'MVM_repr_at_key_o')
    would_throw = {key: count for key, count in typeobj.items() if key.split(' ')[1] not in keep_null}
    from_c = {key: count for key, count in typeobj.items() if 'caller=jit' not in key}
    print('  would throw under Q5 (ii) (a function other than at_pos_o, at_key_o): %d events' % sum(would_throw.values()))
    for key in sorted(would_throw):
        print('    %10d  %s' % (would_throw[key], key))
    print('  from a C caller (any function): %d events' % sum(from_c.values()))
    for key in sorted(from_c):
        print('    %10d  %s' % (from_c[key], key))
    print('  distinct type-object keys: %d' % len(typeobj))
    return total

all_lines = []
for path in sys.argv[1:]:
    with open(path) as handle:
        lines = handle.readlines()
    all_lines.extend(lines)
    summarise(os.path.basename(path), lines)
summarise('all logs', all_lines)
