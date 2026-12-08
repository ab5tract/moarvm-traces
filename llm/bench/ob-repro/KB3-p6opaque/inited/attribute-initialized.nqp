# KB3, row 7 of the P6opaque table: nqp::attrinited reads eight bytes at the
# attribute's offset and answers whether they are a null pointer, whatever
# the attribute is. For an attribute that is flattened into the object (a
# native integer, number or string) those bytes are the value, and for one
# narrower than eight bytes also what follows it: the next attributes, or
# for the last attribute of an object the bytes behind the body.
# KB3_INITED:
#   values   a class with an object attribute, an int and a num attribute:
#            the answer for a native attribute follows its value
#   narrow   a class with an object attribute and two 8-bit attributes: the
#            answer for the first follows the value of the second
#   end      an object with a replaced body (a mixin with one more object
#            attribute) whose last attribute is 8 bits wide and sits in the
#            last eight bytes' middle: the read ends behind the body's block
native kb_int8 is repr('P6int') { }
BEGIN { nqp::composetype(kb_int8, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 0))); }
class KBInitedValues {
    has $!object;
    has int $!integer;
    has num $!number;
    method bind_integer($value) { $!integer := $value; self }
    method bind_number($value) { $!number := $value; self }
}
class KBInitedNarrow {
    has $!object;
    has kb_int8 $!first;
    has kb_int8 $!second;
    method bind_second($value) { nqp::bindattr_i(self, KBInitedNarrow, '$!second', $value); self }
}
role KBInitedTail {
    has kb_int8 $!tail_a;
    has kb_int8 $!tail_b;
    has kb_int8 $!tail_c;
    has kb_int8 $!tail_d;
    has kb_int8 $!tail_e;
    has kb_int8 $!tail_f;
    has kb_int8 $!tail_g;
    has kb_int8 $!tail_h;
}
my $which := nqp::atkey(nqp::getenvhash(), 'KB3_INITED');
if $which eq 'values' {
    my $object := KBInitedValues.new;
    say('object attribute, never bound: ' ~ nqp::attrinited($object, KBInitedValues, '$!object'));
    say('int attribute, never bound: ' ~ nqp::attrinited($object, KBInitedValues, '$!integer'));
    $object.bind_integer(7);
    say('int attribute, bound to 7: ' ~ nqp::attrinited($object, KBInitedValues, '$!integer'));
    $object.bind_integer(0);
    say('int attribute, bound to 0: ' ~ nqp::attrinited($object, KBInitedValues, '$!integer'));
    say('num attribute, never bound: ' ~ nqp::attrinited($object, KBInitedValues, '$!number'));
    $object.bind_number(1.5);
    say('num attribute, bound to 1.5: ' ~ nqp::attrinited($object, KBInitedValues, '$!number'));
    $object.bind_number(0.0);
    say('num attribute, bound to 0.0: ' ~ nqp::attrinited($object, KBInitedValues, '$!number'));
}
elsif $which eq 'narrow' {
    my $object := KBInitedNarrow.new;
    say('first 8-bit attribute, neither bound: ' ~ nqp::attrinited($object, KBInitedNarrow, '$!first'));
    $object.bind_second(5);
    say('first 8-bit attribute, the second bound to 5: ' ~ nqp::attrinited($object, KBInitedNarrow, '$!first'));
}
elsif $which eq 'end' {
    my $object := KBInitedNarrow.new;
    $object.HOW.mixin($object, KBInitedTail);
    say('mixed in: ' ~ $object.HOW.name($object));
    say('the last 8-bit attribute of a replaced body: ' ~ nqp::attrinited($object, $object.WHAT, '$!tail_h'));
}
say('end');
