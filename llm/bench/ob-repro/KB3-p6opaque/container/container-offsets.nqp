# KB3, row 3 of the P6opaque table: the container spec value_desc_cont asks
# MVM_p6opaque_attr_offset for the offsets of two attributes by name. The
# function indexes the offsets with the slot it finds, and a name the class
# does not have gives the slot -1: the two bytes before the array are read
# as the offset. It also takes the REPR data of whatever type it is given
# as P6opaque's.
# KB3_CONTAINER:
#   control             both names are attributes of the class
#   missing-value       the value attribute's name is not one
#   missing-descriptor  the descriptor attribute's name is not one
#   not-composed        the type is a P6opaque type that was never composed
#   not-p6opaque        the type is a VMArray type
class KBContainer {
    has $!value;
    has $!descriptor;
}
class KBNothing { }
my $which := nqp::atkey(nqp::getenvhash(), 'KB3_CONTAINER');
my $value_attribute      := $which eq 'missing-value' ?? '$!no_such_value' !! '$!value';
my $descriptor_attribute := $which eq 'missing-descriptor' ?? '$!no_such_descriptor' !! '$!descriptor';
my $container_type := KBContainer;
if $which eq 'not-composed' { $container_type := nqp::newtype(KBNothing, 'P6opaque'); }
if $which eq 'not-p6opaque' { $container_type := nqp::newtype(KBNothing, 'VMArray'); }
my $configured := 0;
try {
    nqp::setcontspec($container_type, 'value_desc_cont', nqp::hash(
        'store', -> $container, $value { 1 }, 'store_unchecked', -> $container, $value { 1 },
        'cas', -> $container, $expected, $value { 1 }, 'atomic_store', -> $container, $value { 1 },
        'attrs_class', KBContainer, 'value_attr', $value_attribute, 'descriptor_attr', $descriptor_attribute));
    $configured := 1;
    CATCH { say('setcontspec refused: ' ~ nqp::getmessage($!)); }
}
if $configured {
    say('setcontspec accepted the names ' ~ $value_attribute ~ ' and ' ~ $descriptor_attribute);
    if $which eq 'control' || $which eq 'missing-value' || $which eq 'missing-descriptor' {
        my $container := nqp::create($container_type);
        nqp::bindattr($container, KBContainer, '$!value', 'the value');
        nqp::bindattr($container, KBContainer, '$!descriptor', 'the descriptor');
        my $fetched := nqp::decont($container);
        say('decont: ' ~ (nqp::isnull($fetched) ?? 'null' !! nqp::isstr($fetched) ?? $fetched !! 'something that is no string'));
    }
}
say('end');
