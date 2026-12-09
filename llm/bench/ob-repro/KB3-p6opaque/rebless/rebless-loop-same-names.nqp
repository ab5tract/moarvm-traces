# KB3, the cost of the check proposed for change_type (proposal, P8): a
# loop of 500,000 reblesses, for instruction counts of a build without the
# check against a build with it (perf stat -e instructions:u; the commands
# are in kb-p6opaque-proposal.md, "Runs for the evidence agent").
# The object's type has one class with KB3_LOOP_ATTRIBUTES object
# attributes (default 8); the mixin type has that class, laid out the same
# way, and one more class with one attribute, so every rebless compares
# KB3_LOOP_ATTRIBUTES attributes and copies the body into a larger one.
# Each round creates an object, binds its first attribute and reblesses
# it. With KB3_LOOP_REBLESS=0 the loop does everything but the rebless: the
# difference of the two runs of one build is what the reblesses cost.
class KBLoopShared { }
class KBLoopExtra { }
class KBLoopHandMade { }
my %environment := nqp::getenvhash();
my int $attribute_count := nqp::existskey(%environment, 'KB3_LOOP_ATTRIBUTES') ?? +%environment<KB3_LOOP_ATTRIBUTES> !! 8;
my int $with_rebless := nqp::existskey(%environment, 'KB3_LOOP_REBLESS') ?? +%environment<KB3_LOOP_REBLESS> !! 1;
sub shared_attributes() {
    my @attributes;
    my int $attribute_index := 0;
    while $attribute_index < $attribute_count {
        nqp::push(@attributes, nqp::hash('name', '$!a' ~ $attribute_index));
        $attribute_index++;
    }
    @attributes
}
my @shared_once := shared_attributes();
my $object_type := nqp::newtype(KBLoopHandMade, 'P6opaque');
nqp::composetype($object_type, nqp::hash('attribute', nqp::list(
    nqp::list(KBLoopShared, @shared_once, nqp::list()))));
my $mixin_type := nqp::newmixintype(KBLoopHandMade, 'P6opaque');
nqp::composetype($mixin_type, nqp::hash('attribute', nqp::list(
    nqp::list(KBLoopExtra, nqp::list(nqp::hash('name', '$!extra')), nqp::list(KBLoopShared)),
    nqp::list(KBLoopShared, @shared_once, nqp::list()))));
my int $round := 0;
my int $reblessed := 0;
my $object;
while $round < 500000 {
    $object := nqp::create($object_type);
    nqp::bindattr($object, KBLoopShared, '$!a0', $object_type);
    if $with_rebless {
        nqp::rebless($object, $mixin_type);
        $reblessed++;
    }
    $round++;
}
say($attribute_count ~ ' attributes, ' ~ $round ~ ' rounds, ' ~ $reblessed ~ ' reblesses; the last object is a '
    ~ (nqp::eqaddr(nqp::what($object), $mixin_type) ?? 'mixin type object' !! 'base type object')
    ~ ' and its first attribute is ' ~ (nqp::eqaddr(nqp::getattr($object, KBLoopShared, '$!a0'), $object_type) ?? 'what was bound' !! 'something else'));
