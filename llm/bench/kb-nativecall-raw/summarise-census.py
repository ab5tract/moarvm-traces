#!/usr/bin/env python3
# summarise-census.py LOG.tsv...: the second native-call census of Task 4
# (census-instrumentation.py, MVM_KB4_CENSUS) in figures, per log and in
# total. Each section is headed by the proposal's fix it is for
# (kb-nativecall-proposal.md). A line of a log is
#   <process tag> <event> <fields...>
# and the events are described at the head of census-instrumentation.py.
# Where a figure should be zero for a fix to change nothing that works
# today, the programs that make it non-zero are listed (the first 20).
import collections
import os
import re
import sys

LISTED = 20

def field_map(fields):
    values = {}
    for field in fields:
        if '=' in field:
            name, value = field.split('=', 1)
            values[name] = value
    return values

def key_map(key):
    return field_map(key.split(' '))

def as_int(text, default=0):
    try:
        return int(text)
    except (TypeError, ValueError):
        return default

def print_counter(title, counter):
    print('  %s' % title)
    if not counter:
        print('    (none)')
    for key, count in sorted(counter.items(), key=lambda item: (-item[1], item[0])):
        print('    %8d  %s' % (count, key))

def print_listed(title, entries):
    print('  %s: %d' % (title, len(entries)))
    for entry in entries[:LISTED]:
        print('    %s' % entry)
    if len(entries) > LISTED:
        print('    ... and %d more' % (len(entries) - LISTED))

def summarise(title, lines):
    programs = {}
    counted = collections.Counter()
    first_seen = collections.defaultdict(set)
    tags_with_counts = set()
    members = []
    composes = []
    p6_composes = []
    struct_reads = []
    builds = []
    setup_failures = []
    bind_types = collections.Counter()
    uncounted = 0
    for line in lines:
        fields = line.rstrip('\n').split('\t')
        if len(fields) < 2:
            continue
        tag, event, rest = fields[0], fields[1], fields[2:]
        if event == 'PROCESS':
            programs[tag] = rest[0] if rest else ''
        elif event == 'COUNT' and len(rest) >= 2:
            counted[rest[1]] += as_int(rest[0])
            tags_with_counts.add(tag)
        elif event == 'FIRST' and rest:
            first_seen[tag].add(rest[0])
        elif event == 'UNCOUNTED':
            uncounted += 1
        elif event == 'MEMBER' and len(rest) >= 5:
            members.append((tag, rest[0], rest[1], rest[2], rest[3], rest[4], field_map(rest[5:])))
        elif event == 'COMPOSE' and len(rest) >= 4:
            composes.append((tag, rest[0], rest[1], rest[2], rest[3]))
        elif event == 'P6COMPOSE' and len(rest) >= 3:
            p6_composes.append((tag, rest[0], rest[1], rest[-1], field_map(rest[2:])))
        elif event == 'READ' and len(rest) >= 2:
            struct_reads.append((tag, rest[0], rest[1], field_map(rest[2:])))
        elif event == 'BUILD' and len(rest) >= 2:
            builds.append((tag, rest[0], rest[1], field_map(rest[2:])))
        elif event == 'SETUP_FAILED':
            setup_failures.append((tag, ' '.join(rest)))
        elif event == 'BINDTYPE':
            bind_types[' '.join(rest)] += 1

    def program(tag):
        command = programs.get(tag, '?')
        # The runner's own arguments say nothing; keep what follows them.
        command = re.sub(r'^.*?(?:perl6|rakudo|nqp)\.moarvm ', '', command)
        return command.strip()[:160]

    # A process that ended without writing its counts (a signal, _exit) still
    # says which counted events it had: count each of them once.
    tags_without_counts = [tag for tag in first_seen if tag not in tags_with_counts]
    for tag in tags_without_counts:
        for key in first_seen[tag]:
            counted[key] += 1

    def counted_with(prefix):
        return collections.Counter({key: count for key, count in counted.items() if key.startswith(prefix + ' ')})

    print('== %s' % title)
    print('  processes: %d; without their counts at exit (each counted event of theirs counts once): %d; UNCOUNTED lines: %d'
          % (len(programs), len(tags_without_counts), uncounted))

    print(' P1 (OB39): types a layout is taken from')
    flattened = [member for member in members if member[5] == 'flattened']
    print_counter('flattened int/num members of struct composes, by owner REPR, member REPR, composed, used',
        collections.Counter('%s %s composed=%s used=%s' % (member[1], member[4], member[6].get('composed'), member[6].get('used'))
                            for member in flattened))
    print_listed('flattened members whose type was not composed when laid out (the stub order of I1)',
        ['member %s in %s %s: %s' % (member[3], member[1], member[2], program(member[0]))
         for member in flattened if member[6].get('composed') == '0'])
    element_counts = collections.Counter()
    element_reprs = {}
    for key, count in counted_with('ELEMENT').items():
        values = key_map(key)
        element_counts['%s %s repr=%s composed=%s used=%s' % (values.get('owner'), values.get('site'),
            values.get('repr'), values.get('composed'), values.get('used'))] += count
        element_reprs[values.get('element')] = values.get('repr')
    print_counter('element / referent types (CArray, MultiDimArray, NativeRef), by owner, site, REPR, composed, used',
        element_counts)
    would_refuse = [entry for entry in p6_composes if entry[3] == 'would-refuse']
    same_width = [entry for entry in p6_composes if entry[3] == 'same']
    print_listed('composes P1 would refuse (a type composed to another width after a layout was taken from it)',
        ['%s %s laid out by %s at %s bits, composed to %s: %s' % (entry[1], entry[2], entry[4].get('laid-out-by'),
            entry[4].get('laid_bits'), entry[4].get('new_bits'), program(entry[0])) for entry in would_refuse])
    print('  composes of a laid-out type to the width laid out (accepted by P1): %d' % len(same_width))
    print_counter('other P6int / P6num composes with an integer / float key', counted_with('P6COMPOSE'))

    print(' P2 (OB58): composes')
    print_counter('by REPR, first or second, verdict',
        collections.Counter('%s %s %s' % (entry[1], entry[3], entry[4]) for entry in composes)
        + sum((collections.Counter({' '.join(key.split(' ')[1:3]) + ' -': count})
               for key, count in counted_with('COMPOSE').items()), collections.Counter()))
    print_listed('second composes', ['%s %s %s: %s' % (entry[1], entry[2], entry[4], program(entry[0]))
        for entry in composes if entry[3] == 'second'])

    print(' P3 (D12, OB83, OB88): nativesizeof and nativecast')
    sizeof_counts = counted_with('SIZEOF')
    cast_counts = counted_with('CAST')
    print_counter('nativesizeof by REPR, bits of the spec, has REPR data', sizeof_counts)
    print_counter('nativecast by target REPR, bits, signedness', cast_counts)
    print('  nativesizeof of a type of 1, 2 or 4 bits: %d; nativecast to one: %d'
          % (sum(count for key, count in sizeof_counts.items() if key_map(key).get('bits') in ('1', '2', '4')
                 and key_map(key).get('repr') in ('P6int', 'P6num')),
             sum(count for key, count in cast_counts.items() if key_map(key).get('bits') in ('1', '2', '4'))))
    print('  nativesizeof / nativecast of a struct type without REPR data (OB88): %d'
          % sum(count for key, count in list(sizeof_counts.items()) + list(cast_counts.items())
                if key_map(key).get('composed') == '0'
                and (key_map(key).get('repr') or key_map(key).get('target_repr')) in ('CStruct', 'CPPStruct', 'CUnion')))

    print(' P5 (OB34): unsigned arguments passed as objects')
    print_counter('by C type, REPR, bits, signedness of the box, negative value', counted_with('UNSIGNED_ARG'))
    print_counter('variadic arguments', counted_with('VARIADIC'))

    print(' P6 (OB57): set_dimensions, clones, native-call builds')
    print_counter('set_dimensions', counted_with('SETDIM'))
    print_counter('MultiDimArray clones', counted_with('MDCLONE'))
    print_counter('builds by the state of the body on entry and verdict',
        collections.Counter('%s %s' % (entry[1], entry[2]) for entry in builds))
    print_listed('builds of a body that was built (the refusal of P6)',
        ['%s sym=%s previous_sym=%s: %s' % (entry[2], entry[3].get('sym'), entry[3].get('previous_sym'), program(entry[0]))
         for entry in builds if entry[1] == 'built'])
    print_listed('builds over a body with data and no library handle that differ from it',
        ['sym=%s previous_sym=%s: %s' % (entry[3].get('sym'), entry[3].get('previous_sym'), program(entry[0]))
         for entry in builds if entry[1] == 'unset-with-data' and entry[2] != 'identical'])
    print('  largest number of arguments built: %d; setups that failed: %d'
          % (max([as_int(entry[3].get('num_args')) for entry in builds] or [0]), len(setup_failures)))

    print(' P7 (OB84, OB86, OB87, OB89, row 8): inlined members')
    inlined = [member for member in members if member[5] == 'inlined']
    print_counter('inlined members of struct composes, by owner REPR and member REPR',
        collections.Counter('%s %s' % (member[1], member[4]) for member in inlined))
    inlined_arrays = [member for member in inlined if member[4] == 'CArray']
    print_counter('inlined arrays by the REPR of the element type (where this process composed the array type)',
        collections.Counter('%s element repr=%s' % (member[1], element_reprs.get(member[6].get('element', '').split(':')[0], 'unknown'))
                            for member in inlined_arrays))
    dimensions = [as_int(member[6].get('dim_one'), -1) for member in inlined_arrays if as_int(member[6].get('num_dimensions')) > 0]
    print('  inlined arrays with a dimension: %d (smallest %s, largest %s; below 0: %d; 0: %d); without one: %d; with more than one: %d'
          % (len(dimensions), min(dimensions) if dimensions else '-', max(dimensions) if dimensions else '-',
             sum(1 for dimension in dimensions if dimension < 0), sum(1 for dimension in dimensions if dimension == 0),
             sum(1 for member in inlined_arrays if as_int(member[6].get('num_dimensions')) == 0),
             sum(1 for member in inlined_arrays if as_int(member[6].get('num_dimensions')) > 1)))
    print('  largest member width in bits: %d; widths not positive: %d'
          % (max([as_int(member[6].get('bits')) for member in members] or [0]),
             sum(1 for member in members if as_int(member[6].get('bits')) <= 0)))
    print_counter('the object under the "dimensions" key, by owner REPR, its REPR and concreteness (row 8)',
        collections.Counter('%s dimensions=%s' % (member[1], member[6].get('dimensions')) for member in members))
    bind_counts = counted_with('BIND')
    print_counter('binds of object members', bind_counts)
    print('  binds to an inlined member: %d; of a type object: %d; of a value not of the member\'s own type: %d; of a value whose memory is another inlined member\'s room: %d'
          % (sum(count for key, count in bind_counts.items() if key_map(key).get('inlined') == '1'),
             sum(count for key, count in bind_counts.items() if key_map(key).get('inlined') == '1' and key_map(key).get('value') == 'typeobject'),
             sum(count for key, count in bind_counts.items() if key_map(key).get('inlined') == '1'
                 and key_map(key).get('type') in ('same-repr-other-type', 'other-repr')),
             sum(count for key, count in bind_counts.items() if key_map(key).get('inlined') == '1'
                 and key_map(key).get('memory') == 'another-room')))
    print_counter('binds of a value that is not of the member\'s own type (inlined or not): member, value', bind_types)
    print_counter('gets of object members', counted_with('GET'))

    print(' P4 (OB48, OB55, OB59): rows read')
    for repr_name in ('CStruct', 'CPPStruct', 'CUnion'):
        rows = [entry for entry in struct_reads if entry[1] == repr_name]
        if not rows:
            print('  %s rows: 0' % repr_name)
            continue
        largest = {}
        for name in ('struct_size', 'struct_align', 'num_attributes', 'num_child_objs', 'num_classes', 'num_slots',
                     'largest_offset', 'largest_child_slot', 'largest_initialize_slot', 'inlined_members',
                     'flattened_without_stable'):
            largest[name] = max(as_int(entry[3].get(name)) for entry in rows)
        smallest_attributes = min(as_int(entry[3].get('num_attributes')) for entry in rows)
        print('  %s rows: %d; smallest num_attributes %d; largest %s' % (repr_name, len(rows), smallest_attributes,
            ', '.join('%s %d' % item for item in largest.items())))
    print_counter('rows of the other readers', counted_with('READ'))
    return lines

all_lines = []
for path in sys.argv[1:]:
    with open(path, errors='replace') as handle:
        lines = handle.readlines()
    all_lines += summarise(os.path.basename(path), lines)
if len(sys.argv) > 2:
    summarise('TOTAL', all_lines)
