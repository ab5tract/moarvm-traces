# KB2, OB50: the type flattened into an attribute. An object of the class
# with two attributes of a 64-bit integer type is made and -1 and -2 are
# bound, then KBLayoutB.moarvm is loaded, whose repossession names the type
# its compilation saw for the attributes (a 64-bit num type: the same
# offsets and sizes, another type). The load is tried, so that what the
# class is afterwards shows.
use KBLayoutA;
my $type := nqp::atkey(KBLayoutHolder.WHO, 'KBLayout');
sub slots_of($object) {
    my $out;
    try {
        $out := 'slot0=' ~ nqp::getattr_i($object, $type, '$!slot0') ~ ' slot1=' ~ nqp::getattr_i($object, $type, '$!slot1');
        CATCH { $out := 'the read as integers is refused: ' ~ ~$! }
    }
    $out
}
my $first := nqp::create($type);
nqp::bindattr_i($first, $type, '$!slot0', -1);
nqp::bindattr_i($first, $type, '$!slot1', -2);
say('before: ' ~ slots_of($first));
try {
    nqp::loadbytecode('KBLayoutB.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
say('after:  ' ~ slots_of($first));
nqp::force_gc();
say('survived gc');
