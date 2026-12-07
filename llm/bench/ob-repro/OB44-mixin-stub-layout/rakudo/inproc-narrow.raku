# OB44, the Rakudo form in one process: nothing read from a precompiled file
# but the setting.
use nqp;
my native narrow8 is repr('P6int') is Int is nativesize(8) { }
class Holder {
    has narrow8 $!a;
    has narrow8 $!b;
    has narrow8 $!c;
    has narrow8 $!d;
    has $!obj;
    method fill() { $!a = 1; $!b = 2; $!c = 3; $!d = 4; $!obj = 'hello'; self }
    method show() { "a=$!a b=$!b c=$!c d=$!d" }
    method obj() { $!obj }
}
role Extra { has $.extra }
my $o = Holder.new.fill;
say 'before: ', $o.show;
$o does Extra;
say 'after:  ', $o.show;
say 'obj: ', $o.obj;
nqp::force_gc;
say 'survived gc';
