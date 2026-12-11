# P6O-X3: the delegate functions (P6opaque.c 1812-1964) read the delegate
# slot and call REPR(del) with no NULL or concreteness check; they do not
# auto-vivify, as get_attribute does (332-358). The interpreter checks only
# that the outer object is concrete (interp.c 2225-2229). P6O_CASE:
#   bound            control: the delegate bound to a list, then push, elems
#   push-unbound     push into an object whose $!list was never bound
#   push-autoviv     the same where the attribute is @!list, which nqp gives
#                    an auto-vivification value (an empty list)
#   elems-unbound    elems of the unbound one
#   atkey-unbound    atkey of an object whose associative delegate
#                    $!hash was never bound
#   push-typeobject  the delegate bound to the type object NQPArray, then push
class P6OPosDel { has $!list is positional_delegate; }
class P6OPosDelAutoviv { has @!list is positional_delegate; }
class P6OAssDel { has $!hash is associative_delegate; }
my $which := nqp::atkey(nqp::getenvhash(), 'P6O_CASE');
say('case ' ~ $which);
if $which eq 'bound' {
    my $object := nqp::create(P6OPosDel);
    nqp::bindattr($object, P6OPosDel, '$!list', nqp::list());
    nqp::push($object, 1);
    say('elems ' ~ nqp::elems($object));
}
elsif $which eq 'push-unbound'    { nqp::push(nqp::create(P6OPosDel), 1); say('pushed'); }
elsif $which eq 'push-autoviv'    { my $object := nqp::create(P6OPosDelAutoviv); nqp::push($object, 1); say('pushed; elems ' ~ nqp::elems($object)); }
elsif $which eq 'elems-unbound'   { say('elems ' ~ nqp::elems(nqp::create(P6OPosDel))); }
elsif $which eq 'atkey-unbound'   { say('atkey ' ~ nqp::atkey(nqp::create(P6OAssDel), 'key')); }
elsif $which eq 'push-typeobject' {
    my $object := nqp::create(P6OPosDel);
    nqp::bindattr($object, P6OPosDel, '$!list', NQPArray);
    nqp::push($object, 1);
    say('pushed');
}
say('end');
