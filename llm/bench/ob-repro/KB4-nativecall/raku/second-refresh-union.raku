# Second revision of the KB4 proposal (C1): MVM_nativecall_refresh has arms
# for CArray, CStruct and CPPStruct and none for CUnion (nativecall.c
# 892-1054), so the cached child of a union's pointer member is never looked
# at after a call. memset(p, 0, 8) makes C's pointer NULL in a struct and in
# a union of the same shape; then each is asked for the member. Second part:
# a write from Raku to an overlapping member of the union leaves the cached
# child of the other member too. Plain Raku, libc only.
use NativeCall;
class AsStruct is repr('CStruct') {
    has CArray[int32] $.arr;
    submethod TWEAK { $!arr := CArray[int32].new(11, 22, 33, 44) }
}
class AsUnion is repr('CUnion') {
    has CArray[int32] $.arr;
    has int64 $.number;
    submethod TWEAK { $!arr := CArray[int32].new(11, 22, 33, 44) }
    method set-number(int $value) { $!number = $value }
}
sub clear-struct(AsStruct, int32, size_t --> Pointer) is native is symbol('memset') { * }
sub clear-union(AsUnion, int32, size_t --> Pointer) is native is symbol('memset') { * }
sub pointer-in-c($thing) { nativecast(CArray[size_t], $thing)[0] }
my $struct = AsStruct.new;
clear-struct($struct, 0, 8);
say "struct after C cleared it: pointer in C = ", pointer-in-c($struct), "; arr is ",
    $struct.arr.defined ?? "still the array bound before the call, [0] = {$struct.arr[0]}" !! "the type object";
my $union = AsUnion.new;
clear-union($union, 0, 8);
say "union after C cleared it:  pointer in C = ", pointer-in-c($union), "; arr is ",
    $union.arr.defined ?? "still the array bound before the call, [0] = {$union.arr[0]}" !! "the type object";
my $second_union = AsUnion.new;
$second_union.set-number(0);
say "union after Raku wrote 0 to the overlapping member: pointer in C = ", pointer-in-c($second_union), "; arr is ",
    $second_union.arr.defined ?? "still the array bound before, [0] = {$second_union.arr[0]}" !! "the type object";
