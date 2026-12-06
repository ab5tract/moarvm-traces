#!/usr/bin/env python3
# analyse-compose-log.py LOG.tsv...: what the compose logs of the scratch
# build (apply-instrumentation.py, run-survey.sh) hold, per log.
#
# A log line: pid, event, REPR, type name, STable address, flags (before the
# event), detail, state, frames (callers, innermost first, " <- " between).
# A compose is a compose-begin line and the next compose-end line of the
# same process and STable; a begin without an end threw (or the process
# ended there). Flags: 1 composed (a compose with the REPR's key returned
# before, in this process), 2 allocated, 4 fast allocation emitted, 8 spec
# asked, 16 deserialized, 32 allocated by serialization.c, 64 flattened into
# a P6opaque layout.
#
# Per log and REPR it prints the counts, and for every class of compose that
# areas D and G could refuse, the call sites (the innermost frame, with the
# number of composes and up to three type names). The classes:
#   second, changing         a compose after one with the key, whose result
#                            differs from the state before (areas D, G:
#                            refused)
#   first after instance     flags 2, 4 or 32 before a first compose whose
#                            result differs (area D; for VMArray any result
#                            but object slots, OB11: refused)
#   first after deserialize  flag 16 before a first compose in this process
#                            whose result differs (refused if a type read
#                            from a blob counts as composed)
#   first after flatten      flag 64 before a first compose whose result
#                            differs (refused only if a type whose spec a
#                            class has used counts as instantiated)
#   first after spec query   flag 8 (and not 64) before a first compose whose
#                            result differs (refused only if any spec query
#                            seals the type)
# and the same classes for composes whose result is the same (accepted
# everywhere). Then the other events: allocate-stub, flatten-stub,
# splice-str-to-obj, splice-non-vmarray.
import collections, sys

COMPOSED, ALLOCATED, FAST, SPEC_ASKED, DESERIALIZED, DIRECT, FLATTENED = 1, 2, 4, 8, 16, 32, 64

def kind_of(repr_name, state):
    """The part of a state a compose may not change."""
    if repr_name == 'VMArray':
        return ' '.join(word for word in state.split() if not word.startswith('elem_type='))
    return state

def site_of(frames):
    return frames.split(' <- ')[0] if frames else '(no frame: called from C)'

def analyse(path):
    composes = []                      # dicts
    open_composes = {}                 # (pid, st) -> dict
    other_events = collections.defaultdict(list)
    line_count = 0
    for line in open(path, errors='replace'):
        fields = line.rstrip('\n').split('\t')
        if len(fields) < 9:
            continue
        line_count += 1
        pid, event, repr_name, type_name, st_address, flags, detail, state, frames = fields[:9]
        flags = int(flags)
        key = (pid, st_address)
        if event == 'compose-begin':
            compose = dict(repr=repr_name, name=type_name, flags=flags, key_present=detail == 'key',
                           old=state, new=None, frames=frames)
            composes.append(compose)
            open_composes[key] = compose
        elif event == 'compose-end':
            compose = open_composes.pop(key, None)
            if compose is not None:
                compose['new'] = state
        else:
            other_events[event].append(dict(repr=repr_name, name=type_name, detail=detail, frames=frames))
    print('== %s: %d lines, %d composes' % (path, line_count, len(composes)))
    for repr_name in ('P6int', 'P6num', 'VMArray'):
        of_repr = [compose for compose in composes if compose['repr'] == repr_name]
        classes = collections.OrderedDict()
        def add(class_name, compose):
            classes.setdefault(class_name, []).append(compose)
        counts = collections.Counter()
        for compose in of_repr:
            counts['composes'] += 1
            if compose['new'] is None:
                counts['threw (no end)'] += 1
                add('threw', compose)
                continue
            if not compose['key_present']:
                counts['without the key'] += 1
                continue
            changed = kind_of(repr_name, compose['old']) != kind_of(repr_name, compose['new'])
            suffix = ', changing' if changed else ', same result'
            flags = compose['flags']
            if flags & COMPOSED:
                counts['second or later'] += 1
                add('second' + suffix, compose)
                continue
            counts['first'] += 1
            if flags & (ALLOCATED | FAST | DIRECT):
                add('first after instance' + suffix, compose)
            if flags & DESERIALIZED:
                add('first after deserialize' + suffix, compose)
            if flags & FLATTENED:
                add('first after flatten' + suffix, compose)
            elif flags & SPEC_ASKED:
                add('first after spec query' + suffix, compose)
            if not flags & (ALLOCATED | FAST | DIRECT | DESERIALIZED | FLATTENED | SPEC_ASKED):
                counts['first, of a type nothing had touched'] += 1
        print('-- %s: %s' % (repr_name, ', '.join('%s %d' % (name, count) for name, count in counts.items()) or 'no compose'))
        results = collections.Counter('%s -> %s' % (kind_of(repr_name, compose['old']), kind_of(repr_name, compose['new']))
                                      for compose in of_repr if compose['new'] is not None and compose['key_present'])
        for result, count in results.most_common(12):
            print('     %6d  %s' % (count, result))
        for class_name, members in classes.items():
            print('   %s: %d' % (class_name, len(members)))
            sites = collections.OrderedDict()
            for compose in members:
                sites.setdefault(site_of(compose['frames']), []).append(compose)
            for site, at_site in sorted(sites.items(), key=lambda item: -len(item[1]))[:12]:
                names = []
                for compose in at_site:
                    label = '%s (%s -> %s, flags %d)' % (compose['name'] or '<anon>', compose['old'], compose['new'], compose['flags'])
                    if label not in names:
                        names.append(label)
                print('     %6d  %s' % (len(at_site), site))
                for label in names[:3]:
                    print('             %s' % label)
                if class_name.endswith('changing') or class_name == 'threw':
                    print('             frames: %s' % at_site[0]['frames'])
    for event, occurrences in sorted(other_events.items()):
        print('-- %s: %d lines' % (event, len(occurrences)))
        groups = collections.Counter()
        for occurrence in occurrences:
            groups[(occurrence['repr'], occurrence['name'] or '<anon>', occurrence['detail'], site_of(occurrence['frames']) if occurrence['frames'] else '')] += 1
        for (repr_name, type_name, detail, site), count in groups.most_common(15):
            print('     %6d  %s %s %s %s' % (count, repr_name, type_name, detail, site))

for log_path in sys.argv[1:]:
    analyse(log_path)
