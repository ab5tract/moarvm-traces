# Re-review of the revised KB4 proposal, OB101 ("a cost, not a fault"): the
# refresh after a native call compares, for a pointer member, the address of
# the member's slot with the pointer the cached child holds (nativecall.c
# 965-996: cptr = storage + offset, never dereferenced), so it drops every
# cached child, also of an ordinary (not inlined) pointer member. A CArray
# bound to such a member is its storage's only owner; dropped, it is
# collected and frees the storage the struct still points at. The shape of
# t/04-nativecall/06-struct.t's MyStruct (an array bound in TWEAK, the
# struct then passed to C). NativeCall's `refresh` is the call's refresh.
# Plain Raku. RR_CASE=norefresh is the control.
#   sh probe.sh kb5-zz rr-refresh-pointer-member.raku [RR_CASE=norefresh]
use NativeCall;
class WithArray is repr('CStruct') {
    has int64 $.h;
    has CArray[int32] $.arr;
    submethod TWEAK { $!arr := CArray[int32].new(11, 22, 33, 44) }
}
sub read-array($struct) { (^4).map({ $struct.arr[$_] }).join(',') }
my @structs;
for ^20_000 {
    my $struct = WithArray.new;
    refresh($struct) unless (%*ENV<RR_CASE> // '') eq 'norefresh';
    @structs.push($struct);
}
say "case: ", %*ENV<RR_CASE> // 'refresh';
for ^3 { my @kept = (^300_000).map({ CArray[int32].new(99, 98, 97, 96) }).eager; }
my $wrong = @structs.grep({ read-array($_) ne '11,22,33,44' }).elems;
say "structs whose arr no longer reads 11,22,33,44: $wrong of 20000; the first reads ", read-array(@structs[0]);
