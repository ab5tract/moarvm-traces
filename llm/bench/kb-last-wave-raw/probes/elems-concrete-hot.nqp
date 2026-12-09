# OB183, no lost optimisation: nqp::elems on a concrete VMArray of int, always
# the same type, in a hot routine (200,000 calls), as elems-typeobj-hot.nqp
# does it on the type object. The specialiser should still rewrite elems
# into sp_get_i64 (the spesh log shows "specialized from elems on VMArray").
my $array_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', int)));
my $array := nqp::create($array_type);
nqp::push_i($array, 1); nqp::push_i($array, 2); nqp::push_i($array, 3);
sub elems_of($thing) { nqp::elems($thing) }
my int $index := 0; my int $total := 0;
while $index < 200000 {
    $total := $total + elems_of($array);
    $index++;
}
say("elems of a concrete array of 3: total $total of 600000");
