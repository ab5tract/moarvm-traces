# KB2 part 2, OB53: a unit with an integer type of its own and three
# classes. Nothing of them is read while the unit is loaded but KBP2Lazy,
# which the unit's body puts into the registry; each method reads one more
# thing of the unit's serialization context when it is first called:
#   box     the integer type (the row that damage-own.py damages)
#   thing   the class KBP2LazyThing
#   other   the class KBP2LazyOther
use KBP2A;
native kbp2_lazy_int is repr('P6int') { }
BEGIN { nqp::composetype(kbp2_lazy_int, nqp::hash('integer', nqp::hash('bits', 16))); }
class KBP2LazyThing {
    has $!name;
    method named($name) { $!name := $name; self }
    method name() { $!name }
}
class KBP2LazyOther {
    method answer() { 'other' }
}
class KBP2Lazy {
    method box()   { nqp::unbox_i(nqp::box_i(5, kbp2_lazy_int)) }
    method thing() { KBP2LazyThing.new.named('seven').name }
    method other() { KBP2LazyOther.answer }
}
nqp::bindkey(KBP2Registry.WHO, 'lazy', KBP2Lazy);
