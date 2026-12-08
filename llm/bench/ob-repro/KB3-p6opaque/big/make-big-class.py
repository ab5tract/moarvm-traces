#!/usr/bin/env python3
# make-big-class.py LANGUAGE ATTRIBUTES PROBE_SLOT: writes to standard
# output an nqp (LANGUAGE nqp) or Raku (LANGUAGE raku) program that declares
# a class KBBig with ATTRIBUTES object attributes '$!slot0', '$!slot1', ...
# and uses the attribute PROBE_SLOT (KB3, row 10 of the P6opaque table).
# An object attribute takes eight bytes and the first one is at offset 8 of
# the body, so attribute N is at offset 8 + 8 * N of the body, 32 + 8 * N
# of the object; the object's size is 32 + 8 * ATTRIBUTES.
#   8187 attributes: 65,528 bytes, the largest object whose size fits the
#                    16 bits of an object header
#   8188 attributes: 65,536 bytes, a size of 0 in the header
#   8191 and more:   attribute 8191 is at offset 65,536 of the body, 0 in
#                    the 16 bits of P6opaque's table of offsets: the place
#                    of the pointer to a replaced body
#   4092 and more:   attribute 4092 is at offset 32,768 of the object, the
#                    first that is negative as a signed 16-bit number
# The program binds a string to the probed attribute and to attribute 0,
# reads both back, reads the probed attribute 300,000 times through a
# method (so that the specialiser and the JIT compile the read), runs a
# collection and reads both again.
import sys

language, attribute_count, probe_slot = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
lines = ['class KBBig {']
lines.extend('    has $!slot%d;' % slot for slot in range(attribute_count))
if language == 'nqp':
    lines.append('''    method fill() { $!slot0 := 'first'; $!slot%(probe)d := 'probed'; self }
    method first() { $!slot0 }
    method probed() { $!slot%(probe)d }
}
sub shown($value) { nqp::isnull($value) ?? 'null' !! nqp::isstr($value) ?? $value !! 'something that is no string' }
my $object;
try { $object := KBBig.new; CATCH { say('KBBig.new refused: ' ~ nqp::getmessage($!)); nqp::exit(0); } }
say('an object of %(count)d attributes');
$object.fill;
say('after the binds: slot 0 ' ~ shown($object.first) ~ ', slot %(probe)d ' ~ shown($object.probed));
my $bound := $object.probed;
my int $round := 0;
my int $other := 0;
while $round < 300000 {
    my $value := $object.probed;
    $other++ unless nqp::eqaddr($value, $bound);
    $round++;
}
say('300,000 reads of slot %(probe)d through a method: ' ~ ($other ?? 'some gave something else than the bound string' !! 'all gave the bound string'));
nqp::force_gc();
say('after a collection: slot 0 ' ~ shown($object.first) ~ ', slot %(probe)d ' ~ shown($object.probed));
say('end');''' % {'probe': probe_slot, 'count': attribute_count})
elif language == 'raku':
    lines.append('''    method fill() { $!slot0 = 'first'; $!slot%(probe)d = 'probed'; self }
    method first() { $!slot0 }
    method probed() { $!slot%(probe)d }
}
my $object = KBBig.new;
say 'an object of %(count)d attributes';
$object.fill;
say 'after the binds: slot 0 ', $object.first, ', slot %(probe)d ', $object.probed;
my int $other = 0;
for ^300000 { $other++ unless $object.probed === 'probed' }
say '300,000 reads of slot %(probe)d through a method: ', ($other ?? 'some gave something else than the bound string' !! 'all gave the bound string');
say 'end';''' % {'probe': probe_slot, 'count': attribute_count})
else:
    sys.exit('unknown language ' + language)
print('\n'.join(lines))
