# OB84 as registered (m8 of the review: the program was not kept with the
# others). A value of a wider subclass bound to an inlined CStruct member:
# bind_attribute copies the value's own struct_size (CStruct.c 640-642 test
# only the REPR), here 40 bytes into the 8 bytes of the member, over the
# next member and past the 16-byte struct.
use NativeCall;
class Inner is repr('CStruct') { has int64 $.a is rw }
class Bigger is Inner is repr('CStruct') {
    has int64 $.b is rw; has int64 $.c is rw; has int64 $.d is rw; has int64 $.e is rw
}
class Outer is repr('CStruct') {
    HAS Inner $.inner;
    has int64 $.tail is rw;
    method bind-inner($value) { $!inner := $value<> }
}
my $outer = Outer.new;
$outer.tail = 7;
my $wider = Bigger.new;
$wider.a = 1;
say "nativesizeof: Outer ", nativesizeof(Outer), ", Inner ", nativesizeof(Inner), ", Bigger ", nativesizeof(Bigger);
$outer.bind-inner($wider);
say "tail after binding a Bigger to the inlined Inner: ", $outer.tail, " (7 before)";
