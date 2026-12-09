# An inlined CArray of structs: CStruct's compose gives the member room for
# the structs themselves (dimension * the element struct's size), CArray reads
# an element of a struct kind as a pointer to one.
use NativeCall;
class Elem is repr('CStruct') { has int64 $.p is rw; has int64 $.q is rw }
class Holder is repr('CStruct') {
    HAS Elem @.e[2] is CArray;
    has int64 $.t is rw;
}
my $holder = Holder.new;
say "nativesizeof(Holder) = ", nativesizeof(Holder), " (two structs of 16 bytes and an int64: 40 in C)";
# C would write the first struct's p here.
my $words = nativecast(CArray[int64], $holder);
$words[0] = 0x4141;
# A second view of the same memory, as a struct returned by C is.
my $view = nativecast(Holder, nativecast(Pointer, $holder));
say "the first element's p, read through the member: ";
say $view.e[0].p;
