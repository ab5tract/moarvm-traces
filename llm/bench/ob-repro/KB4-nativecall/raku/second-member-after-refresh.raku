# Second revision of the KB4 proposal (C1, what a test of the fix asserts):
# the shape of t/04-nativecall/06-struct.t's MyStruct, one struct, read
# AFTER the refresh a native call makes (NativeCall's `refresh` is that
# refresh). Today the member is then another object, an array of unknown
# length over the same storage; with the refresh corrected it is the array
# that was bound, and it still knows its two elements. Plain Raku.
use NativeCall;
class MyStruct is repr('CStruct') {
    has long $.long;
    has CArray[long] $.arr;
    submethod TWEAK {
        my $arr := CArray[long].new;
        $arr[0] = 1;
        $arr[1] = 2;
        $!arr := $arr;
    }
}
my $struct = MyStruct.new;
my $before = $struct.arr;
say "before: arr.elems = ", $struct.arr.elems, "; arr[0], arr[1] = ", $struct.arr[0], ", ", $struct.arr[1];
refresh($struct);
say "after:  arr is the array that was bound: ", $struct.arr === $before,
    "; arr.elems = ", (try $struct.arr.elems) // "DIES: {$!.message}",
    "; arr[0], arr[1] = ", $struct.arr[0], ", ", $struct.arr[1];
