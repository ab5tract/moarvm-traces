#!/usr/bin/env python3
# summarise-census.py LOG.tsv...: the census of census-instrumentation.py
# (MVM_KB3_CENSUS) in figures, per log and in total:
#   CHANGE   calls, by verdict; the largest numbers of classes and of
#            attributes compared and their sums; every pair of types whose
#            verdict is not "same" (at most 20 are printed)
#   READ     rows; rows whose held size is not the computed size (printed,
#            at most 20); rows with an unbox list and their pairs by kind;
#            rows with slot numbers outside; the largest number of
#            attributes and the largest size
#   COMPOSE  calls; the largest number of attributes and the largest size
#   INITED   calls, by the REPR of the attribute
#   OFFSET   calls
import collections
import os
import sys

def summarise(title, lines):
    change_verdicts = collections.Counter()
    change_not_same = collections.Counter()
    change_classes_max = change_attributes_max = change_attributes_sum = change_classes_sum = 0
    change_resized = 0
    read_rows = read_with_list = read_slots_outside = read_attributes_max = read_size_max = 0
    read_size_differs = collections.Counter()
    pairs = collections.Counter()
    compose_calls = compose_attributes_max = compose_size_max = 0
    inited = collections.Counter()
    offset_calls = 0
    for line in lines:
        fields = line.rstrip('\n').split('\t')
        kind = fields[0]
        if kind == 'CHANGE' and len(fields) == 8:
            old_name, new_name, old_size, new_size, classes, attributes, verdict = fields[1:]
            change_verdicts[verdict] += 1
            if verdict != 'same':
                change_not_same[(old_name, new_name, verdict)] += 1
            change_classes_max = max(change_classes_max, int(classes))
            change_attributes_max = max(change_attributes_max, int(attributes))
            change_classes_sum += int(classes)
            change_attributes_sum += int(attributes)
            change_resized += old_size != new_size
        elif kind == 'READ' and len(fields) == 10:
            name, attributes, held_size, computed_size, has_list, named, padding, other, outside = fields[1:]
            read_rows += 1
            if held_size != computed_size:
                read_size_differs[(name, attributes, held_size, computed_size)] += 1
            read_with_list += int(has_list)
            pairs['named'] += int(named); pairs['padding'] += int(padding); pairs['other'] += int(other)
            read_slots_outside += int(outside) > 0
            read_attributes_max = max(read_attributes_max, int(attributes))
            read_size_max = max(read_size_max, int(held_size))
        elif kind == 'COMPOSE' and len(fields) == 4:
            compose_calls += 1
            compose_attributes_max = max(compose_attributes_max, int(fields[2]))
            compose_size_max = max(compose_size_max, int(fields[3]))
        elif kind == 'INITED' and len(fields) == 3:
            inited[fields[2]] += 1
        elif kind == 'OFFSET':
            offset_calls += 1
    print('== %s' % title)
    change_calls = sum(change_verdicts.values())
    print('CHANGE: %d calls (%d with two sizes); verdicts: %s' % (change_calls, change_resized,
          ', '.join('%s %d' % item for item in sorted(change_verdicts.items())) or 'none'))
    print('CHANGE: classes compared: largest %d, sum %d; attributes compared: largest %d, sum %d' % (
          change_classes_max, change_classes_sum, change_attributes_max, change_attributes_sum))
    for (old_name, new_name, verdict), count in change_not_same.most_common(20):
        print('CHANGE not same: %d x %s -> %s: %s' % (count, old_name, new_name, verdict))
    print('READ: %d rows; held size not the computed size: %d rows; largest: %d attributes, %d bytes' % (
          read_rows, sum(read_size_differs.values()), read_attributes_max, read_size_max))
    for (name, attributes, held_size, computed_size), count in read_size_differs.most_common(20):
        print('READ size differs: %d x %s: %s attributes, held %s, computed %s' % (count, name, attributes, held_size, computed_size))
    print('READ: %d rows with an unbox list; pairs: named %d, padding %d, other %d; rows with a slot number outside: %d' % (
          read_with_list, pairs['named'], pairs['padding'], pairs['other'], read_slots_outside))
    print('COMPOSE: %d calls; largest: %d attributes, %d bytes' % (compose_calls, compose_attributes_max, compose_size_max))
    print('INITED of a flattened attribute: %d calls%s' % (sum(inited.values()),
          ''.join('; %s %d' % item for item in sorted(inited.items()))))
    print('OFFSET of an attribute that is not there: %d calls' % offset_calls)

all_lines = []
for path in sys.argv[1:]:
    with open(path, errors='replace') as log_file:
        lines = log_file.readlines()
    summarise(os.path.basename(path), lines)
    all_lines.extend(lines)
if len(sys.argv) > 2:
    summarise('total', all_lines)
