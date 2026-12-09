# Review of KB4 P1 (OB39), the proposal's "Raku reach: none": a native type
# stubbed with {...} is a P6int type with the default 64-bit storage spec
# until its full declaration composes it. A CStruct (or a CArray) that uses
# it in between lays its storage out at 64 bits; the full declaration then
# composes the type to 8 bits, and the struct reads its member at 8 bits from
# 64 bits of room. No nqp:: op. Run:
#   sh probe.sh kb5-zz stub-native-member.raku
use NativeCall;
my native byte8 is repr('P6int') is Int {...}
class S is repr('CStruct') { has byte8 $.m is rw; has int8 $.after is rw }
my native byte8 is nativesize(8) { }
say "nativesizeof(S) = ", nativesizeof(S), " (C gives 2 for a struct of two int8_t: the member was laid out at 64 bits)";
my $s = S.new;
$s.m = 300;
say "m = 300 stored, read back: ", $s.m, " (an 8-bit member gives 44)";
