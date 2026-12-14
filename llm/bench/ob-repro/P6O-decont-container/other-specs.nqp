# Which container specs can be put on a P6str or P6int type.
class ContHOW { }
class Attrs { }
sub store($cont, $value) { }
my $str_type := nqp::newtype(ContHOW, 'P6str');
nqp::composetype($str_type, nqp::hash());
my $died := 'did not die';
try {
    nqp::setcontspec($str_type, 'value_desc_cont', nqp::hash('store', &store, 'store_unchecked', &store, 'cas', &store,
        'atomic_store', &store, 'attrs_class', Attrs, 'value_attr', '$!value', 'descriptor_attr', '$!descriptor'));
    CATCH { $died := 'DIED ' ~ nqp::getmessage($!) }
}
say("value_desc_cont on a P6str type: $died");
say('a box of that type is a container afterwards: ' ~ nqp::iscont(nqp::box_s('own', $str_type)));
my $int_type := nqp::newtype(ContHOW, 'P6int');
nqp::composetype($int_type, nqp::hash());
$died := 'did not die';
try { nqp::setcontspec($int_type, 'native_ref', nqp::hash()); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
say("native_ref on a P6int type: $died");
say('a box of that type is a container afterwards: ' ~ nqp::iscont(nqp::box_i(7, $int_type)));
$died := 'did not die';
my $read;
try { $read := nqp::decont_i(nqp::box_i(7, $int_type)); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
say("decont_i of that box: $died" ~ ($died eq 'did not die' ?? ", read $read" !! ''));
