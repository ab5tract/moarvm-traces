# OB226: setcontspec sets the container spec before it configures it
# (interp.c, OP(setcontspec): set_container_spec, then
# configure_container_spec). A value_desc_cont configuration that is
# refused leaves the type a container whose offsets were never computed
# (they are 0), and the type cannot be given a spec again.
#   PROBE_CASE=p6opaque-missing-key  a P6opaque type, the configuration
#                                    lacks descriptor_attr
#   PROBE_CASE=p6str                 a P6str type, which the configuration
#                                    refuses for its representation
class ContHOW { }
class ContAttrs { }
sub store($cont, $value) { }
my $probe_case := nqp::atkey(nqp::getenvhash(), 'PROBE_CASE');
my $type;
my $container;
my %config := nqp::hash('store', &store, 'store_unchecked', &store, 'cas', &store, 'atomic_store', &store,
    'attrs_class', ContAttrs, 'value_attr', '$!value', 'descriptor_attr', '$!descriptor');
if $probe_case eq 'p6opaque-missing-key' {
    $type := nqp::newtype(ContHOW, 'P6opaque');
    nqp::composetype($type, nqp::hash('attribute', nqp::list(
        nqp::list(ContAttrs, nqp::list(nqp::hash('name', '$!value'), nqp::hash('name', '$!descriptor')), nqp::list()))));
    $container := nqp::create($type);
    nqp::bindattr($container, ContAttrs, '$!value', 'held');
    nqp::deletekey(%config, 'descriptor_attr');
}
else {
    $type := nqp::newtype(ContHOW, 'P6str');
    nqp::composetype($type, nqp::hash());
    $container := nqp::box_s('own', $type);
}
say('a container before setcontspec: ' ~ nqp::iscont($container));
my $died := 'did not die';
try { nqp::setcontspec($type, 'value_desc_cont', %config); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
say("setcontspec: $died");
say('a container after the refused setcontspec: ' ~ nqp::iscont($container));
%config<descriptor_attr> := '$!descriptor';
$died := 'did not die';
try { nqp::setcontspec($type, 'value_desc_cont', %config); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
say("a second setcontspec, with every key: $died");
if $probe_case eq 'p6opaque-missing-key' {
    say('the attribute that holds the value, read as an attribute: ' ~ nqp::getattr($container, ContAttrs, '$!value'));
}
# The fetch reads at the offsets the configuration never computed.
my $fetched := nqp::decont($container);
say('decont of the container gives a null: ' ~ nqp::isnull($fetched));
say('decont of the container gives the container: ' ~ nqp::eqaddr($fetched, $container));
