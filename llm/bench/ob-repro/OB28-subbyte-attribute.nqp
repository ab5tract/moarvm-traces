# OB28: P6opaque gives an integer attribute of 1, 2 or 4 bits no room
# (src/6model/reprs/P6opaque.c, compose: `cur_alloc_addr += bits / 8`), and
# P6int stores such an attribute as one byte (the `default:` arm of
# MVMP6int_set_int). The byte lands on whatever follows: the next attribute,
# or, for the last attribute, the first byte after the object.
#
# Run: nqp-m OB28-subbyte-attribute.nqp   (any spesh setting)
sub int_type(int $bits) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', $bits)));
    $type
}
sub class_of(@attributes) {
    my $class := nqp::newtype(nqp::null(), 'P6opaque');
    nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class, @attributes, nqp::list()))));
    $class
}

# 1. Two attributes: the 4-bit one shares its byte with the one after it.
my $pair_class := class_of(nqp::list(
    nqp::hash('name', '$!nibble', 'type', int_type(4)),
    nqp::hash('name', '$!byte', 'type', int_type(8))));
my $pair := nqp::create($pair_class);
nqp::bindattr_i($pair, $pair_class, '$!byte', 85);
nqp::bindattr_i($pair, $pair_class, '$!nibble', 7);
say('1. bound byte to 85, then nibble to 7: byte reads ' ~ nqp::getattr_i($pair, $pair_class, '$!byte') ~ ' (85 expected)');

# 2. One 4-bit attribute: its byte is the first byte after the object, which
# in the nursery is the first byte of the next object's header (the low byte
# of its serialization context index). The neighbour is in no context; after
# the bind it says it is in context number 1.
my $single_class := class_of(nqp::list(nqp::hash('name', '$!nibble', 'type', int_type(4))));
my $first := nqp::create($single_class);
my $neighbour := nqp::create($single_class);
my int $in_context_before := !nqp::isnull(nqp::getobjsc($neighbour));
nqp::bindattr_i($first, $single_class, '$!nibble', 1);
my int $in_context_after := !nqp::isnull(nqp::getobjsc($neighbour));
nqp::bindattr_i($first, $single_class, '$!nibble', 0);
my int $in_context_restored := !nqp::isnull(nqp::getobjsc($neighbour));
say("2. the neighbour is in a serialization context: before the bind $in_context_before, after it $in_context_after, after binding 0 again $in_context_restored (0 0 0 expected)");
