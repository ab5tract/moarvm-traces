# P6O-X6: bind_attribute on a flattened attribute (P6opaque.c 413-417)
# checks only that the value's STable is the attribute's, then copy_to from
# OBJECT_BODY(value). A type object of the attribute's type passes that
# check, but it is only an MVMObject (gc/allocation.c 74-76): the copy reads
# past its end. P6O_CASE:
#   concrete  control: a box of 12 of int bound to an int attribute
#   int       the type object int bound to an int attribute (x was 5)
#   num       the type object num bound to a num attribute
#   str       the type object str bound to a str attribute, then two
#             collections and a read of the str
class P6OWithInt { has int $!x; has int $!y; method show() { 'x=' ~ $!x ~ ' y=' ~ $!y } }
class P6OWithNum { has num $!n; method n() { $!n } }
class P6OWithStr { has str $!s; method s() { $!s } }
my $which := nqp::atkey(nqp::getenvhash(), 'P6O_CASE');
my $bound := 0;
if $which eq 'concrete' || $which eq 'int' {
    my $object := nqp::create(P6OWithInt);
    nqp::bindattr_i($object, P6OWithInt, '$!x', 5);
    try {
        nqp::bindattr($object, P6OWithInt, '$!x', $which eq 'int' ?? int !! nqp::box_i(12, int));
        $bound := 1;
        CATCH { say('refused: ' ~ nqp::getmessage($!)) }
    }
    say('bound: ' ~ $object.show) if $bound;
}
elsif $which eq 'num' {
    my $object := nqp::create(P6OWithNum);
    try { nqp::bindattr($object, P6OWithNum, '$!n', num); $bound := 1; CATCH { say('refused: ' ~ nqp::getmessage($!)) } }
    say('bound: ' ~ $object.n) if $bound;
}
elsif $which eq 'str' {
    my $object := nqp::create(P6OWithStr);
    nqp::bindattr_s($object, P6OWithStr, '$!s', 'hello');
    try { nqp::bindattr($object, P6OWithStr, '$!s', str); $bound := 1; CATCH { say('refused: ' ~ nqp::getmessage($!)) } }
    if $bound { say('bound'); nqp::force_gc(); nqp::force_gc(); say('s: ' ~ $object.s); }
}
say('end');
