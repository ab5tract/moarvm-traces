# KB3, rows 2 and 4 of the P6opaque table: a unit with a class that boxes a
# big integer (an attribute of a P6bigint type that is the box target) and
# has two ordinary attributes, so that its unbox list has one pair and two
# pairs of padding. The class is put where a program that loads the file at
# run time finds it. KBUnboxListed has a positional delegate, for the
# damage of that slot.
class KBBigintStore is repr('P6bigint') { }
class KBBoxedInt {
    has KBBigintStore $!value is box_target;
    has $!other;
    has $!third;
    method other() { $!other }
    method fill($other) { $!other := $other; self }
}
class KBUnboxListed {
    has $!before;
    has @!list is positional_delegate;
    has $!after;
    has $!last;
    method fill() { @!list := nqp::list('a', 'b'); self }
}
nqp::bindhllsym('nqp', 'KBBoxedInt', KBBoxedInt);
nqp::bindhllsym('nqp', 'KBUnboxListed', KBUnboxListed);
