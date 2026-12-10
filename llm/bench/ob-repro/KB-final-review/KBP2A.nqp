# KB2 part 2 (OB53, OB54, OB68): the unit that owns the types the later
# units repossess, and a registry (nqp::loadbytecode does not bring a unit's
# names to the program that loads it).
#   kbp2_int   a P6int type; its width comes from the compilation's
#              environment (KB2_INT_BITS, default 8), so that the same text
#              (one serialization context handle) can be built with another
#              width under a later unit, as width/KBWidthA.nqp
#   KBP2Cont   a container type with the spec value_desc_cont
#   KBP2Pair   a container type with the spec code_pair
# (a method call on a container is a call on what it holds, and so is an
# attribute of self written $!name: the programs and the specs' code bind and
# read the containers' attributes with nqp::bindattr and nqp::getattr)
# The container specs are set when the unit's body runs: the process then
# has container data for the two types before a later unit's row is read.
# Their code is the code of methods of the classes (the code handle inside
# the method's code object), so that it is code of this unit's serialization
# context and a later unit's row can refer to it.
native kbp2_int is repr('P6int') { }
BEGIN {
    my $int_bits := nqp::existskey(nqp::getenvhash(), 'KB2_INT_BITS') ?? +nqp::atkey(nqp::getenvhash(), 'KB2_INT_BITS') !! 8;
    nqp::composetype(kbp2_int, nqp::hash('integer', nqp::hash('bits', $int_bits)));
    nqp::settypecache(kbp2_int, [kbp2_int, NQPMu]);
}
class KBP2Registry { }
sub kbp2_method_code($class, $name) { nqp::getattr(nqp::findmethod($class, $name), NQPRoutine, '$!do') }
class KBP2Cont {
    has $!descriptor;
    has $!value;
    method store_value($value) { nqp::bindattr(self, KBP2Cont, '$!value', $value) }
    method cas_value($expected, $value) { nqp::bindattr(self, KBP2Cont, '$!value', $value); $expected }
}
nqp::setcontspec(KBP2Cont, 'value_desc_cont', nqp::hash(
    'store', kbp2_method_code(KBP2Cont, 'store_value'), 'store_unchecked', kbp2_method_code(KBP2Cont, 'store_value'),
    'cas', kbp2_method_code(KBP2Cont, 'cas_value'), 'atomic_store', kbp2_method_code(KBP2Cont, 'store_value'),
    'attrs_class', KBP2Cont, 'value_attr', '$!value', 'descriptor_attr', '$!descriptor'));
class KBP2Pair {
    has $!held;
    method held() { nqp::getattr(self, KBP2Pair, '$!held') }
    method hold($value) { nqp::bindattr(self, KBP2Pair, '$!held', $value) }
}
nqp::setcontspec(KBP2Pair, 'code_pair', nqp::hash(
    'fetch', kbp2_method_code(KBP2Pair, 'held'), 'store', kbp2_method_code(KBP2Pair, 'hold')));
