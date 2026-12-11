# P6O-X11-get_bigint_offset: MVM_p6opaque_get_bigint_offset (P6opaque.c
# 2826-2834) reads repr_data->unbox_slots with no check that the type is
# composed. The specialiser calls it from its bigint lowerings
# (optimize.c optimize_bigint_bool_op and the add_I/sub_I/mul_I lowering at
# 1902) for any P6opaque type it knows an operand to be. Here: an
# uncomposed P6opaque type object (nqp::newtype, no composetype) is the
# argument of a sub whose bool_I is in a try, called 100,000 times, so that
# the specialiser compiles the sub with the type object's type as the
# argument's. P6O_CASE=composed was meant as the control (a composed type
# with a P6bigint box target, whose type object is the argument); it shows
# a second fault: optimize_bigint_bool_op (optimize.c 1936-1957) lowers
# bool_I to sp_bool_I for a known type without asking that the operand is
# concrete, and sp_bool_I then reads the P6bigint at the type object's
# address + offset (interp.c 6683; with the JIT, in its code).
class P6OHandMadeHOW { }
class P6OBigStore is repr('P6bigint') { }
class P6OShared { }
my $type := nqp::newtype(P6OHandMadeHOW, 'P6opaque');
if nqp::atkey(nqp::getenvhash(), 'P6O_CASE') eq 'composed' {
    nqp::composetype($type, nqp::hash('attribute', nqp::list(
        nqp::list(P6OShared, nqp::list(nqp::hash('name', '$!v', 'type', P6OBigStore, 'box_target', 1)), nqp::list()))));
}
sub truth_once($object) {
    my $answer := 'thrown';
    try { $answer := nqp::bool_I($object); CATCH { } }
    $answer
}
my $last := '';
my int $i := 0;
while $i < 100000 { $last := truth_once($type); $i++ }
say('bool_I of the type object, 100000 times: last ' ~ $last);
say('end');
