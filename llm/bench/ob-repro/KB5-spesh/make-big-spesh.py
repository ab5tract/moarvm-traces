#!/usr/bin/env python3
# make-big-spesh.py CASE ATTRIBUTES PROBE_SLOT: writes to standard output an
# nqp program for OB63 (KB5 Step 0) with a class KBBig of ATTRIBUTES object
# attributes '$!slot0', '$!slot1', ... (attribute N at offset 8 + 8 * N of
# the body, 32 + 8 * N of the object; the object's size 32 + 8 * ATTRIBUTES,
# as in KB3's big/make-big-class.py). CASE:
#   create  a routine run 200,000 times creates an object with nqp::create
#           (the specialiser makes it sp_fastcreate, whose size operand is
#           the object's size), binds a string to the probed attribute and
#           keeps the object in a list (so it escapes); then every kept
#           object's probed attribute is checked
#   alloc   as create, but the routine only creates the object (no
#           attribute access in it, so partial escape analysis has nothing
#           to map); the probed attribute is bound and read afterwards
#   pea     a routine run 200,000 times creates an object, binds its
#           argument to the probed attribute and returns what it reads back
#           from it; the object does not escape, so partial escape analysis
#           (src/spesh/pea.c) replaces the object by registers and maps the
#           attribute's offset back to its slot
# Prints what was read and "end". Slot 4,092 and later are at an object
# offset of 32,768 or more, negative as a signed 16-bit number; the size of
# an object of 4,092 or more attributes is 32,768 or more.
import sys

case, attribute_count, probe_slot = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
lines = ['class KBBig {']
lines.extend('    has $!slot%d;' % slot for slot in range(attribute_count))
lines.append('}')
values = {'probe': probe_slot, 'count': attribute_count, 'size': 32 + 8 * attribute_count,
          'offset': 32 + 8 * probe_slot}
if case == 'create':
    lines.append('''sub make_one($value) {
    my $object := nqp::create(KBBig);
    nqp::bindattr($object, KBBig, '$!slot%(probe)d', $value);
    $object
}
say('class of %(count)d object attributes (object size %(size)d), slot %(probe)d at object offset %(offset)d');
my @kept := nqp::list();
my int $round := 0;
while $round < 200000 { nqp::push(@kept, make_one('probed')); $round := $round + 1; if nqp::elems(@kept) > 1000 { nqp::shift(@kept) } }
my int $wrong := 0;
for @kept -> $object { $wrong++ unless nqp::getattr($object, KBBig, '$!slot%(probe)d') eq 'probed' }
say('of the ' ~ nqp::elems(@kept) ~ ' objects kept last, ' ~ $wrong ~ ' read something else than the bound string');
say('end');''' % values)
elif case == 'alloc':
    lines.append('''sub make_one() { nqp::create(KBBig) }
say('class of %(count)d object attributes (object size %(size)d), slot %(probe)d at object offset %(offset)d');
my @kept := nqp::list();
my int $round := 0;
while $round < 200000 { nqp::push(@kept, make_one()); $round := $round + 1; if nqp::elems(@kept) > 1000 { nqp::shift(@kept) } }
for @kept -> $object { nqp::bindattr($object, KBBig, '$!slot%(probe)d', 'probed') }
nqp::force_gc();
my int $wrong := 0;
for @kept -> $object { $wrong++ unless nqp::getattr($object, KBBig, '$!slot%(probe)d') eq 'probed' }
say('of the ' ~ nqp::elems(@kept) ~ ' objects kept last, ' ~ $wrong ~ ' read something else than the bound string after a collection');
say('end');''' % values)
elif case == 'pea':
    lines.append('''sub round_trip($value) {
    my $object := nqp::create(KBBig);
    nqp::bindattr($object, KBBig, '$!slot%(probe)d', $value);
    nqp::getattr($object, KBBig, '$!slot%(probe)d')
}
say('class of %(count)d object attributes (object size %(size)d), slot %(probe)d at object offset %(offset)d');
my $bound := 'probed';
my int $other := 0;
my int $round := 0;
while $round < 200000 { $other++ unless nqp::eqaddr(round_trip($bound), $bound); $round := $round + 1 }
say('200,000 round trips through a new object: ' ~ ($other ?? $other ~ ' gave something else than the bound string' !! 'all gave the bound string'));
say('end');''' % values)
else:
    sys.exit('unknown case ' + case)
print('\n'.join(lines))
