# The order of declarations of stub-native-member.raku with an ordinary
# (P6opaque) class in place of the CStruct: a native type stubbed, used as
# an attribute type, then declared with its width. P6opaque marks the
# attribute's type as used when it lays the attribute out.
my native byte8 is repr('P6int') is Int { ... }
class Holder { has byte8 $.m is rw; has int8 $.after is rw }
BEGIN say "Holder is composed while byte8 is a stub";
my native byte8 is nativesize(8) { }
my $holder = Holder.new;
$holder.m = 300;
say "stored 300, read back ", $holder.m;
