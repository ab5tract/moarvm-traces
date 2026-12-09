# Review of KB4 (not in the proposal): CStruct's bind_attribute of an inlined
# CArray member (CStruct.c 627-632) re-points a managed CArray's storage at
# the member's room, keeps the array "managed", and then writes the room's
# own address into the room's first 8 bytes (set_ptr_at_offset, 672). The
# array's elements are not copied (this run shows it). By reading, not shown
# by this run: when the array is collected its gc_free calls free() on the
# interior pointer (CArray.c 159), and growing it realloc()s it. Run:
#   sh probe.sh kb5-zz inline-carray-bind.raku
#   PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m sh probe.sh kb5-az inline-carray-bind.raku
use NativeCall;
class Outer is repr('CStruct') {
    HAS int32 @.arr[4] is CArray;
    has int64 $.tail is rw;
    method set-arr($value) { @!arr := $value<> }
}
my $outer = Outer.new; $outer.tail = 7;
my $array = CArray[int32].new(10, 20, 30, 40);
$outer.set-arr($array);
say "after binding CArray[int32].new(10,20,30,40): outer.arr[0..3] = ",
    (^4).map({ $outer.arr[$_] }).join(','), ", tail = ", $outer.tail;
say "the bound array now reads: ", (^4).map({ $array[$_] }).join(',');
$array = Nil; $outer = Nil;
# let the collector free the bound array (its storage is the interior pointer)
for ^200 { my @garbage = (^2000).map({ CArray[int32].new($_) }) }
say "survived the collections";
