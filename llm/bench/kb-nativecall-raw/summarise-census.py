#!/usr/bin/env python3
# summarise-census.py LOG.tsv...: the second native-call census of Task 4
# (census-instrumentation.py, MVM_KB4_CENSUS) in figures, per log and in
# total. Each section is headed by the proposal's fix it is for
# (kb-nativecall-proposal.md). A line of a log is
#   <process tag> <event> <fields...>
# and the events are described at the head of census-instrumentation.py.
# Where a figure should be zero for a fix to change nothing that works
# today, the programs that make it non-zero are listed (the first 20), and
# every such figure is repeated in one list at the end of each summary
# ("figures that must be zero"). The events of the second revision of the
# proposal (ARRAY_ROOM, ACCESS_AFTER_BIND, GET_TYPEOBJECT, BIND_INLINED_ARRAY,
# BIND_INLINED_STRUCT, REFRESH_DROP, GET_AFTER_DROP, the MEMBER field
# dimensions_positional) are absent from a log of the earlier
# instrumentation; their figures are then 0 and the summary says that the
# log has none of them.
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
    addresses_full = 0
    zero_figures = []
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
        elif event == 'ADDRESSES_FULL':
            addresses_full += 1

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
    zero_figures.append(('P1: flattened members laid out from a type that was not composed', sum(1 for member in flattened if member[6].get('composed') == '0')))
    zero_figures.append(('P1: composes P1 would refuse', len(would_refuse)))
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
    zero_figures.append(('P2: second composes', sum(1 for entry in composes if entry[3] == 'second')))

    print(' P3 (D12, OB83, OB88): nativesizeof and nativecast')
    sizeof_counts = counted_with('SIZEOF')
    cast_counts = counted_with('CAST')
    print_counter('nativesizeof by REPR, bits of the spec, has REPR data', sizeof_counts)
    print_counter('nativecast by target REPR, bits, signedness', cast_counts)
    narrow_sizeofs = sum(count for key, count in sizeof_counts.items() if key_map(key).get('bits') in ('1', '2', '4')
                         and key_map(key).get('repr') in ('P6int', 'P6num'))
    narrow_casts = sum(count for key, count in cast_counts.items() if key_map(key).get('bits') in ('1', '2', '4'))
    uncomposed_struct_uses = sum(count for key, count in list(sizeof_counts.items()) + list(cast_counts.items())
                                 if key_map(key).get('composed') == '0'
                                 and (key_map(key).get('repr') or key_map(key).get('target_repr')) in ('CStruct', 'CPPStruct', 'CUnion'))
    print('  nativesizeof of a type of 1, 2 or 4 bits: %d; nativecast to one: %d' % (narrow_sizeofs, narrow_casts))
    print('  nativesizeof / nativecast of a struct type without REPR data (OB88): %d' % uncomposed_struct_uses)
    zero_figures.append(('P3 (Q2): nativesizeof of a type of 1, 2 or 4 bits', narrow_sizeofs))
    zero_figures.append(('P3 (Q2): nativecast to a type of 1, 2 or 4 bits', narrow_casts))
    zero_figures.append(('P9: nativesizeof / nativecast of a struct type without REPR data', uncomposed_struct_uses))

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
    zero_figures.append(("P6 (Q4): builds of a body that was built (nqp's t/nativecall/01-basic.t makes one)",
        sum(1 for entry in builds if entry[1] == 'built')))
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
    zero_figures.append(('P8: inlined arrays with a dimension below 0', sum(1 for dimension in dimensions if dimension < 0)))
    zero_figures.append(('P8: members whose width is not positive', sum(1 for member in members if as_int(member[6].get('bits')) <= 0)))
    zero_figures.append(('P7 (Q1e): HAS arrays declared in a CUnion',
        sum(1 for member in inlined_arrays if member[1] == 'CUnion')))
    not_positional = [member for member in members
                      if member[6].get('dimensions', '').endswith(':1') and member[6].get('dimensions_positional') == '0']
    has_positional_field = any('dimensions_positional' in member[6] for member in members)
    print_listed('concrete "dimensions" objects that are not positional (the refusal P8 adds for row 8)%s'
        % ('' if has_positional_field or not members else ' [this log has no dimensions_positional field]'),
        ['%s %s member %s dimensions=%s: %s' % (member[1], member[2], member[3], member[6].get('dimensions'), program(member[0]))
         for member in not_positional])
    zero_figures.append(('P8 (row 8): concrete "dimensions" objects that are not positional', len(not_positional)))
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
    inlined_binds = {key: count for key, count in bind_counts.items() if key_map(key).get('inlined') == '1'}
    zero_figures.append(('P7 (Q1c): binds of a type object to an inlined member',
        sum(count for key, count in inlined_binds.items() if key_map(key).get('value') == 'typeobject')))
    zero_figures.append(("P7 (Q1b): binds to an inlined member of a value not of the member's own type",
        sum(count for key, count in inlined_binds.items() if key_map(key).get('type') in ('same-repr-other-type', 'other-repr'))))
    zero_figures.append(("P7: binds to an inlined member of a value whose memory is another inlined member's room",
        sum(count for key, count in inlined_binds.items() if key_map(key).get('memory') == 'another-room')))
    zero_figures.append(('P7 (Q1d): binds of an array of unknown length to an inlined array',
        sum(count for key, count in inlined_binds.items() if key_map(key).get('size') == 'managed=0')))

    print(' P7, the changes that are not refusals (the events of the second revision)')
    array_rooms = counted_with('ARRAY_ROOM')
    after_binds = counted_with('ACCESS_AFTER_BIND')
    type_object_gets = counted_with('GET_TYPEOBJECT')
    array_binds = counted_with('BIND_INLINED_ARRAY')
    struct_binds = counted_with('BIND_INLINED_STRUCT')
    refresh_drops = counted_with('REFRESH_DROP')
    gets_after_drop = counted_with('GET_AFTER_DROP')
    has_second_events = bool(array_rooms or after_binds or type_object_gets or array_binds or struct_binds
                             or refresh_drops or gets_after_drop or has_positional_field)
    if not has_second_events:
        print('  (this log has none of these events: it is of the earlier instrumentation, or nothing fired)')
    print('  ADDRESSES_FULL lines (the events below undercount in such a process): %d' % addresses_full)
    print_counter('accesses to a CArray whose storage is an inlined member\'s room (managed=1: the array bound into a struct made by Raku; managed=0: a view)',
        array_rooms)
    def array_room_sum(test):
        return sum(count for key, count in array_rooms.items() if test(key_map(key), key))
    elems_managed = array_room_sum(lambda values, key: values.get('op') == 'elems' and values.get('managed') == '1')
    elems_view = array_room_sum(lambda values, key: values.get('op') == 'elems' and values.get('managed') == '0')
    in_padding = array_room_sum(lambda values, key: key.endswith(' in-padding'))
    past_room = array_room_sum(lambda values, key: key.endswith(' past-room'))
    negative_index = array_room_sum(lambda values, key: key.endswith(' negative'))
    print('  .elems on such an array: of a struct made by Raku (answers a count today) %d, of a view (dies today) %d; '
          'indexes in the padding %d, past the room %d, negative %d'
          % (elems_managed, elems_view, in_padding, past_room, negative_index))
    zero_figures.append(("P7 (Q1g): .elems on the inlined array of a struct made by Raku (its answer changes)", elems_managed))
    zero_figures.append(('P7 (Q1g): indexes at or past the declared dimension, in the padding (refused under Q1g (i))', in_padding))
    zero_figures.append(('P7 (Q1g): indexes past the room of an inlined array (refused under Q1g (i) and (ii))', past_room))
    zero_figures.append(('OB91: negative indexes into an inlined array', negative_index))
    print_counter('gets and binds through a struct object whose memory is a room a struct value was bound into (an upper bound of the aliasing P7 ends: the bound value and the member are one object today)',
        after_binds)
    zero_figures.append(('P7 (Q1a): accesses through a struct object after it was bound into an inlined member (upper bound of the aliasing)',
        sum(after_binds.values())))
    print_counter('gets of an inlined member that answer a type object (CPPStruct; P7 answers a view)', type_object_gets)
    zero_figures.append(('P7 (Q1a): CPPStruct gets of an inlined member that answer a type object', sum(type_object_gets.values())))
    print_counter('binds of a CArray to an inlined array, by element kind (1 numeric, 2 string, 3 CPointer, 4 CArray, 5 CStruct, 6 CUnion, 7 CPPStruct), managed, counted elements, room, dimension',
        array_binds)
    def array_bind_sum(test):
        return sum(count for key, count in array_binds.items() if test(key_map(key)))
    def counted_elements(values):
        text = values.get('counted_elements', '0')
        return 64 if text == '64+' else as_int(text, 0)
    pointer_elements_counted = array_bind_sum(lambda values: values.get('element_kind') != '1'
                                              and values.get('counted_elements') not in ('0', None))
    longer_than_room = array_bind_sum(lambda values: values.get('managed') == '1'
                                      and counted_elements(values) > as_int(values.get('room_elems')))
    shorter_than_room = array_bind_sum(lambda values: values.get('managed') == '1'
                                       and 0 < counted_elements(values) < as_int(values.get('room_elems')))
    print('  of pointer elements with counted elements (or of unknown length): %d; with more counted elements than the room holds: %d; '
          'with fewer, and not none (the tail of the room, Q1d): %d'
          % (pointer_elements_counted, longer_than_room, shorter_than_room))
    zero_figures.append(('P7 (Q1h): binds to an inlined array of pointer elements of an array with counted elements', pointer_elements_counted))
    zero_figures.append(('P7 (Q1d): binds to an inlined array of an array with more counted elements than the room holds', longer_than_room))
    print_counter('binds of a struct or union to an inlined member, by the number of concrete child objects the value holds',
        struct_binds)
    print('  of a value that holds child objects (what its pointer members point at; Q1h): %d'
          % sum(count for key, count in struct_binds.items() if key_map(key).get('value_children') not in ('0', None)))
    print_counter('cached children dropped by the refresh after a native call', refresh_drops)
    wrong_drops = {key: count for key, count in refresh_drops.items() if key.endswith(' unchanged') or key.endswith(' room-same')}
    print('  drops of a child whose pointer C had not changed, or of a view of the room (OB101; the fix keeps these): %d; of those a managed array (the owner of its storage): %d'
          % (sum(wrong_drops.values()),
             sum(count for key, count in wrong_drops.items() if key_map(key).get('child_managed') == '1')))
    print_counter('first gets of a member after a refresh dropped its child', gets_after_drop)
    print('  of those after a drop the fix does not make (today the get answers a new object; with the fix the object from before the call): %d'
          % sum(count for key, count in gets_after_drop.items()
                if key_map(key).get('dropped') in ('unchanged', 'room-same')))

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

    print(' figures that must be zero for the fixes to change nothing that works today')
    for name, value in zero_figures:
        print('    %8d  %s' % (value, name))
    return lines

all_lines = []
for path in sys.argv[1:]:
    with open(path, errors='replace') as handle:
        lines = handle.readlines()
    all_lines += summarise(os.path.basename(path), lines)
if len(sys.argv) > 2:
    summarise('TOTAL', all_lines)
