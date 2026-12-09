# Second revision of the KB4 proposal (I2, widened): who owns what a copied
# pointer points at. The one combination that copies today is CStruct in
# CStruct: the bind copies the value's bytes into the room, and the bytes
# here are a pointer to an array that the bound VALUE owns (through its
# child_objs). Today the value is kept as the member's cached child; once it
# is not (today: after the refresh of a native call, OB101; under a rule that
# copies the bytes and keeps nothing of the value: at once), nothing owns the
# array and the struct points at freed storage. KB4_CASE=norefresh is the
# control. Plain Raku.
use NativeCall;
class Inner is repr('CStruct') {
    has CArray[int32] $.arr;
    submethod TWEAK { $!arr := CArray[int32].new(11, 22, 33, 44) }
}
class Outer is repr('CStruct') {
    has int64 $.h;
    HAS Inner $.inner;
    submethod TWEAK { $!inner := Inner.new }
}
sub read-inner-array($outer) { (^4).map({ $outer.inner.arr[$_] }).join(',') }
my @outers;
for ^20_000 {
    my $outer = Outer.new;
    refresh($outer) unless (%*ENV<KB4_CASE> // '') eq 'norefresh';
    @outers.push($outer);
}
say "case: ", %*ENV<KB4_CASE> // 'refresh';
for ^3 { my @kept = (^300_000).map({ CArray[int32].new(99, 98, 97, 96) }).eager; }
my $wrong = @outers.grep({ read-inner-array($_) ne '11,22,33,44' }).elems;
say "structs whose inner.arr no longer reads 11,22,33,44: $wrong of 20000; the first reads ", read-inner-array(@outers[0]);
