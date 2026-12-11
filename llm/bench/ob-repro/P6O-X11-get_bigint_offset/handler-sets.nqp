# P6O-X11-get_bigint_offset, variant of Task 2 (X11 fix, d60a84f43): uncomposed-bool.nqp with the
# value set in the CATCH instead of before the try. With the X11 fix, uncomposed-bool.nqp's uncomposed
# case no longer crashes the specialiser's thread but the main thread: the specialised truth_once
# lost `$answer := 'thrown'` (written before the try, overwritten in it) and its handler path returns
# an unset register (decont of NULL, interp.c:2873 under gdb on a debug build of d60a84f43). That is a
# specialiser fault of its own (handler paths and dead writers), not of P6opaque; this variant keeps the
# probe's question (does a hot bool_I of the type object reach the type's body?) without it.
class P6OHandMadeHOW { }
class P6OBigStore is repr('P6bigint') { }
class P6OShared { }
my $type := nqp::newtype(P6OHandMadeHOW, 'P6opaque');
if nqp::atkey(nqp::getenvhash(), 'P6O_CASE') eq 'composed' {
    nqp::composetype($type, nqp::hash('attribute', nqp::list(
        nqp::list(P6OShared, nqp::list(nqp::hash('name', '$!v', 'type', P6OBigStore, 'box_target', 1)), nqp::list()))));
}
sub truth_once($object) {
    my $answer := 'not set';
    try { $answer := nqp::bool_I($object); CATCH { $answer := 'thrown' } }
    $answer
}
my $last := '';
my int $i := 0;
while $i < 100000 { $last := truth_once($type); $i++ }
say('bool_I of the type object, 100000 times: last ' ~ $last);
say('end');
