#!/usr/bin/env python3
# summarise-census.py LOG.tsv...: the counts of one or more census logs
# written by the instrumentation of census-instrumentation.py (the line
# kinds ST, OBJ and BODY are described there). Prints, per log:
#   the processes that wrote a line;
#   the repossessed STables per REPR, how many had REPR data, and how many
#   times the REPR data read differed (layout, P6opaque's name map, the
#   rest), with every distinct differing case;
#   what else of the row changed;
#   what happened in the window (between the free of the old REPR data and
#   the store of the new): per counter the number of windows in which it is
#   not zero and its sum, and the distinct types of the windows in which an
#   object of the type was stubbed or read, a reference to the type was
#   resolved, or a mutex was taken that the thread did not hold;
#   the repossessed objects per REPR and how many change type;
#   the calls of P6opaque's allocate_replaced_body, and those whose copy
#   reads past the object's own body or writes past the new block.
import collections
import re
import sys

window_counters = ['stubbed_stables', 'stubbed_objects', 'read_stables', 'read_objects', 'refs_to_window_stable',
                   'objects_stubbed_of_window_stable', 'objects_read_of_window_stable', 'demands', 'blocking_locks']

def key_values(text):
    return dict(re.findall(r'(\w+)=(\S+)', text))

for log_path in sys.argv[1:]:
    processes = set()
    stables_per_repr = collections.Counter()
    stables_without_data = collections.Counter()
    differing = {'layout_differs': collections.Counter(), 'names_differ': collections.Counter(), 'other_differs': collections.Counter()}
    differing_cases = collections.Counter()
    row_changes = collections.Counter()
    windows_nonzero = collections.Counter()
    window_sums = collections.Counter()
    window_types = {counter: collections.Counter() for counter in window_counters}
    readers = collections.Counter()
    objects_per_repr = collections.Counter()
    objects_changing_type = collections.Counter()
    body_calls = 0
    body_reads_past = collections.Counter()
    body_writes_past = collections.Counter()
    stable_lines = 0
    for line in open(log_path, errors='replace'):
        fields = line.rstrip('\n').split('\t')
        if len(fields) < 3:
            continue
        processes.add(fields[0])
        kind = fields[1]
        if kind == 'ST' and len(fields) >= 11:
            stable_lines += 1
            reader, repr_name, debug_name = fields[2], fields[3], fields[4]
            readers[reader] += 1
            stables_per_repr[repr_name] += 1
            if fields[5] == 'had_repr_data=0':
                stables_without_data[repr_name] += 1
            for field in fields[6:9]:
                name, value = field.split('=')
                if value != '0':
                    differing[name][repr_name] += 1
            if any(field.endswith('=1') for field in fields[6:9]):
                detail = fields[11] if len(fields) > 11 else ''
                detail = re.sub(r'0x[0-9a-f]+', '0x..', detail)
                differing_cases[(repr_name, debug_name, ' '.join(fields[6:9]), detail)] += 1
            row = key_values(fields[9])
            for name in ('what_changed', 'who_changed', 'name_changed'):
                if row.get(name) != '0':
                    row_changes[name] += 1
            mode_old, mode_new = row['mode'].split('>')
            if mode_old != mode_new:
                row_changes['mode_flags changed'] += 1
            cache_old, cache_new = row['type_check_cache'].split('>')
            if cache_old != cache_new:
                row_changes['type check cache length changed'] += 1
            window = key_values(fields[10])
            for counter in window_counters:
                count = int(window.get(counter, '0'))
                if count:
                    windows_nonzero[counter] += 1
                    window_sums[counter] += count
                    window_types[counter][(repr_name, debug_name)] += 1
        elif kind == 'OBJ' and len(fields) >= 10:
            objects_per_repr[fields[3]] += 1
            if fields[9] != 'type_changes=0':
                objects_changing_type[(fields[3], fields[4], fields[10] if len(fields) > 10 else '')] += 1
        elif kind == 'BODY' and len(fields) >= 13:
            body_calls += 1
            if fields[11] != 'reads_past_inline_body=0':
                body_reads_past[(fields[2], fields[3], fields[4], fields[8], fields[9], fields[11])] += 1
            if fields[12] != 'writes_past_new_block=0':
                body_writes_past[(fields[2], fields[3], fields[8], fields[10], fields[12])] += 1
    print('==', log_path)
    print('processes that wrote a line:', len(processes))
    print('repossessed STables:', stable_lines)
    for repr_name, count in sorted(stables_per_repr.items(), key=lambda item: -item[1]):
        print('  %-16s %6d   without REPR data before: %d   layout differs: %d   names differ: %d   other differs: %d' % (
            repr_name, count, stables_without_data[repr_name], differing['layout_differs'][repr_name],
            differing['names_differ'][repr_name], differing['other_differs'][repr_name]))
    print('readers (compilation units) with a repossessed STable:', len(readers))
    for reader, count in sorted(readers.items(), key=lambda item: -item[1])[:12]:
        print('  %6d  %s' % (count, reader))
    print('distinct cases in which the REPR data read differs:', len(differing_cases))
    for (repr_name, debug_name, flags, detail), count in sorted(differing_cases.items(), key=lambda item: -item[1]):
        print('  %5d x %s %s [%s] %s' % (count, repr_name, debug_name, flags, detail[:1500]))
    print('what else of the row changed (number of repossessions):', dict(row_changes))
    print('the window, per counter: windows in which it is not zero, sum')
    for counter in window_counters:
        print('  %-36s %6d %8d' % (counter, windows_nonzero[counter], window_sums[counter]))
    for counter in ('refs_to_window_stable', 'objects_stubbed_of_window_stable', 'objects_read_of_window_stable', 'blocking_locks'):
        if window_types[counter]:
            print('  types with %s (windows):' % counter)
            for (repr_name, debug_name), count in sorted(window_types[counter].items(), key=lambda item: -item[1])[:40]:
                print('    %5d x %s %s' % (count, repr_name, debug_name))
    print('repossessed objects:', sum(objects_per_repr.values()), dict(objects_per_repr))
    print('  of them change type:', sum(objects_changing_type.values()))
    for (repr_name, debug_name, updated), count in sorted(objects_changing_type.items(), key=lambda item: -item[1])[:20]:
        print('    %5d x %s %s -> %s' % (count, repr_name, debug_name, updated))
    print('calls of allocate_replaced_body:', body_calls)
    print('  copies that read past the object\'s own body:', sum(body_reads_past.values()))
    for case, count in sorted(body_reads_past.items(), key=lambda item: -item[1])[:20]:
        print('    %5d x %s' % (count, ' '.join(case)))
    print('  copies that write past the new block:', sum(body_writes_past.values()))
    for case, count in sorted(body_writes_past.items(), key=lambda item: -item[1])[:20]:
        print('    %5d x %s' % (count, ' '.join(case)))
