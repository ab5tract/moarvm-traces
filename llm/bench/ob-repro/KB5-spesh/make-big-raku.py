#!/usr/bin/env python3
# make-big-raku.py ATTRIBUTES PROBE_SLOT: writes to standard output a Raku
# program (no nqp:: ops) for OB63 (KB5 Step 0): a class KBBig of ATTRIBUTES
# attributes '$.slot0', ... and a routine that makes an object with .new,
# giving the probed attribute a value by name, and reads it back through
# its accessor, 100,000 times. Attribute N is at object offset 32 + 8 * N
# (KB3's big/make-big-class.py); slot 4,092 and later at 32,768 or more.
import sys
attribute_count, probe_slot = int(sys.argv[1]), int(sys.argv[2])
lines = ['class KBBig {']
lines.extend('    has $.slot%d;' % slot for slot in range(attribute_count))
lines.append('''}
sub round-trip($value) { KBBig.new(slot%(probe)d => $value).slot%(probe)d }
my $bound = 'probed';
my int $other = 0;
for ^100000 { $other++ unless round-trip($bound) === $bound }
say "class of %(count)d attributes, slot %(probe)d: 100,000 round trips through .new and the accessor, $other gave something else";
say 'end';''' % {'probe': probe_slot, 'count': attribute_count})
print('\n'.join(lines))
