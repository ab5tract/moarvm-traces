# PB-E (ported-bugs interlude, area E; cfix-open-bugs.md OB28,
# p6-differences.md D1): P6opaque gives an integer attribute of 1, 2 or 4
# bits no room (`bits / 8` is 0, in compose and in deserialize_repr_data) and
# P6int stores such a value as one byte, so the byte lands on the next
# attribute or, for the last attribute, on the first byte after the object.
# After the fix such an attribute has one byte of its own.
# (OB28-subbyte-attribute.nqp is the first probe of this; checks 1 and 3
# here are its two.)
#
# Each check prints what the build does and, in brackets, what the fix
# defines. Last line: "verdict: BUG in N of M checks" or "verdict: fixed (M
# checks)".
#
# Run: nqp-m PB-E-subbyte-layout.nqp   (any spesh setting)

my int $checks := 0;
my int $bugs := 0;
sub check(str $name, str $got, str $fixed) {
    $checks++;
    my str $mark := 'as fixed';
    if $got ne $fixed { $bugs++; $mark := 'BUG' }
    say("$name: $got [fixed: $fixed] $mark");
}
sub outcome(&code) {
    my $result;
    try { $result := code(); CATCH { $result := 'DIED ' ~ nqp::getmessage($!) } }
    $result
}
sub int_type(int $bits) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::setdebugtypename($type, 'int' ~ $bits);
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', $bits)));
    $type
}
sub class_of(str $name, @attributes) {
    my $class := nqp::newtype(nqp::null(), 'P6opaque');
    nqp::setdebugtypename($class, $name);
    nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class, @attributes, nqp::list()))));
    $class
}
sub four_attributes() {
    nqp::list(
        nqp::hash('name', '$!bit', 'type', int_type(1)),
        nqp::hash('name', '$!pair', 'type', int_type(2)),
        nqp::hash('name', '$!nibble', 'type', int_type(4)),
        nqp::hash('name', '$!byte', 'type', int_type(8)))
}
# Binds the byte first and the narrow attributes after it, then reads all four.
sub bind_and_read($class) {
    my $object := nqp::create($class);
    nqp::bindattr_i($object, $class, '$!byte', 85);
    nqp::bindattr_i($object, $class, '$!nibble', 7);
    nqp::bindattr_i($object, $class, '$!pair', 3);
    nqp::bindattr_i($object, $class, '$!bit', 1);
    'bit=' ~ nqp::getattr_i($object, $class, '$!bit') ~ ' pair=' ~ nqp::getattr_i($object, $class, '$!pair')
        ~ ' nibble=' ~ nqp::getattr_i($object, $class, '$!nibble') ~ ' byte=' ~ nqp::getattr_i($object, $class, '$!byte')
}

# ---- 1. A 4-bit attribute shares its byte with the attribute after it.
my $pair_class := class_of('nibble_then_byte', nqp::list(
    nqp::hash('name', '$!nibble', 'type', int_type(4)),
    nqp::hash('name', '$!byte', 'type', int_type(8))));
my $pair_object := nqp::create($pair_class);
nqp::bindattr_i($pair_object, $pair_class, '$!byte', 85);
nqp::bindattr_i($pair_object, $pair_class, '$!nibble', 7);
check('1. a 4-bit attribute before an 8-bit one: byte bound to 85, then nibble to 7',
    'byte reads ' ~ nqp::getattr_i($pair_object, $pair_class, '$!byte'), 'byte reads 85');

# ---- 2. Attributes of 1, 2 and 4 bits before an 8-bit one all share its byte.
my $four_class := class_of('bit_pair_nibble_byte', four_attributes());
check('2. attributes of 1, 2, 4 and 8 bits: byte bound to 85, then nibble 7, pair 3, bit 1',
    outcome({ bind_and_read($four_class) }), 'bit=1 pair=3 nibble=7 byte=85');

# ---- 3. A class whose only attribute has 4 bits: its byte is the first byte
# after the object, in the nursery the low byte of the next object's
# serialization context index.
my $single_class := class_of('nibble_alone', nqp::list(nqp::hash('name', '$!nibble', 'type', int_type(4))));
my $first := nqp::create($single_class);
my $neighbour := nqp::create($single_class);
my int $in_context_before := !nqp::isnull(nqp::getobjsc($neighbour));
nqp::bindattr_i($first, $single_class, '$!nibble', 1);
my int $in_context_after := !nqp::isnull(nqp::getobjsc($neighbour));
nqp::bindattr_i($first, $single_class, '$!nibble', 0);
my int $in_context_restored := !nqp::isnull(nqp::getobjsc($neighbour));
check('3. a class with one 4-bit attribute: the next object is in a serialization context before the bind, after it, after binding 0',
    "$in_context_before $in_context_after $in_context_restored", '0 0 0');

# ---- 4. The same class read from a serialized context (the layout is then
# made by P6opaque's deserialize_repr_data). The attribute types are put in a
# context of their own first, so that the class read back refers to the
# composed types (a type read from the same blob is still a stub when the
# class is laid out, and a stub P6int answers with the 64-bit default).
my $byte_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($byte_type, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 1)));
my $bytes_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($bytes_type, nqp::hash('array', nqp::hash('type', $byte_type)));
my str $base64_digits := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
sub bytes_to_base64($bytes) {
    my @parts := nqp::list_s();
    my int $byte_count := nqp::elems($bytes);
    my int $index := 0;
    while $index < $byte_count {
        my int $bytes_left := $byte_count - $index;
        my int $triple := nqp::atpos_i($bytes, $index) * 65536;
        $triple := $triple + nqp::atpos_i($bytes, $index + 1) * 256 if $bytes_left > 1;
        $triple := $triple + nqp::atpos_i($bytes, $index + 2) if $bytes_left > 2;
        nqp::push_s(@parts, nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 18), 63), 1));
        nqp::push_s(@parts, nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 12), 63), 1));
        nqp::push_s(@parts, $bytes_left > 1 ?? nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 6), 63), 1) !! '=');
        nqp::push_s(@parts, $bytes_left > 2 ?? nqp::substr($base64_digits, nqp::bitand_i($triple, 63), 1) !! '=');
        $index := $index + 3;
    }
    nqp::join('', @parts)
}
check('4. the class of check 2 after a round trip through a serialized context',
    outcome({
        my @attributes := four_attributes();
        my $types_context := nqp::createsc('PB_E_TYPES');
        my int $type_index := 0;
        for @attributes -> $attribute {
            nqp::scsetobj($types_context, $type_index, $attribute<type>);
            nqp::setobjsc($attribute<type>, $types_context);
            $type_index++;
        }
        my $written_class := class_of('bit_pair_nibble_byte_serialized', @attributes);
        my @string_heap := nqp::list_s();
        my $write_context := nqp::createsc('PB_E_IN');
        nqp::scsetobj($write_context, 0, $written_class);
        nqp::setobjsc($written_class, $write_context);
        my $blob := nqp::serializetobuf($write_context, @string_heap, $bytes_type);
        my $read_context := nqp::createsc('PB_E_OUT');
        nqp::deserialize(bytes_to_base64($blob), $read_context, @string_heap, nqp::list(), nqp::null());
        bind_and_read(nqp::scgetobj($read_context, 0))
    }), 'bit=1 pair=3 nibble=7 byte=85');

say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
