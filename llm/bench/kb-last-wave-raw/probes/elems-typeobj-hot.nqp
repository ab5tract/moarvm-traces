# Review probe: nqp::elems on a VMArray type object, always the same type
# object, in a hot routine (so the specialiser logs and guards one type, a
# type object). The interpreter throws "elems requires a concrete object";
# the VMArray REPR's spesh hook rewrites elems on a known type into
# sp_get_i64 at the body's elems offset, whether or not the object is
# concrete.
my $array_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', int)));
sub elems_of($thing) { nqp::elems($thing) }
my int $died := 0; my int $returned := 0; my str $message := 'none'; my $last := 'none';
my int $index := 0;
while $index < 200000 {
    try {
        $last := elems_of($array_type);
        $returned++;
        CATCH { $died++; $message := nqp::getmessage($!) }
    }
    $index++;
}
say("elems of a type object: died $died, returned $returned, last result $last, last message [$message]");
