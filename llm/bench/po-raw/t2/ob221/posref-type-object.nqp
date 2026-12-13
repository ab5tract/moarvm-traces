# Scratch: the integer atomics through a positional reference to an array type object.
class RefHOW { }
my $int_pos_ref := nqp::newtype(RefHOW, 'NativeRef');
nqp::composetype($int_pos_ref, nqp::hash('nativeref', nqp::hash('type', int, 'refkind', 'positional')));
nqp::setcontspec($int_pos_ref, 'native_ref', nqp::null());
nqp::sethllconfig('nqp', nqp::hash('int_pos_ref', $int_pos_ref));
class ArrHOW { }
my $array_type := nqp::newtype(ArrHOW, 'VMArray');
nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', int)));
my $neighbour := nqp::list_i(7, 8, 9);
sub attempt($label, $code) {
    my $result;
    try { $result := 'returned ' ~ $code(); CATCH { $result := 'refused: ' ~ nqp::getmessage($!) } }
    say($label ~ ': ' ~ $result);
}
my $ref;
attempt('atposref_i', { $ref := nqp::atposref_i($array_type, 0); 'a reference' });
attempt('atomicload_i', { nqp::atomicload_i($ref) });
attempt('decont_i', { nqp::decont_i($ref) });
say('end');
