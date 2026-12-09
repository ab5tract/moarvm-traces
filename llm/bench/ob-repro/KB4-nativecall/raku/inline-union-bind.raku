# Review of KB4 P7 (OB84's "CPPStruct and CUnion to be checked"): CStruct's
# bind_attribute has an inlined arm for a CStruct member only. A value bound
# to an inlined CUnion (or CPPStruct) member takes the general arm: the
# value's C pointer is written with set_ptr_at_offset (CStruct.c 672) into
# the member's room, which may be narrower than a pointer, and the value's
# bytes are not copied. No nqp:: op. Run:
#   sh probe.sh kb5-zz inline-union-bind.raku
#   PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m ASAN_OPTIONS=detect_leaks=0 sh probe.sh kb5-az inline-union-bind.raku
use NativeCall;
class OneByte is repr('CUnion') { has int8 $.x is rw; has uint8 $.y is rw }
class Holder is repr('CStruct') {
    HAS OneByte $.u;
    method set-u($value) { $!u := $value<> }
}
say 'nativesizeof(Holder) = ', nativesizeof(Holder);
my $holder = Holder.new;
my $value = OneByte.new; $value.x = 5;
$holder.set-u($value);
say 'bound a OneByte with x = 5; holder.u.x = ', $holder.u.x;
