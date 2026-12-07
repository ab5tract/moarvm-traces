# OB44, the Rakudo form: a native type of 8 bits and a class with four
# attributes of it and an object attribute, in one compilation unit, as
# same-file/MixOne.nqp.
my native narrow8 is repr('P6int') is Int is nativesize(8) is export { }
class Holder is export {
    has narrow8 $!a;
    has narrow8 $!b;
    has narrow8 $!c;
    has narrow8 $!d;
    has $!obj;
    method fill() { $!a = 1; $!b = 2; $!c = 3; $!d = 4; $!obj = 'hello'; self }
    method show() { "a=$!a b=$!b c=$!c d=$!d" }
    method obj() { $!obj }
}
