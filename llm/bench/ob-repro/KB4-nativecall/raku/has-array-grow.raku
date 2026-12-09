# A struct made by Raku with an inlined array of more than 4 elements: the
# array object Rakudo binds at construction is a managed CArray of 4
# allocated elements whose storage CStruct's bind_attribute re-pointed at the
# member's room. A write at index 4 or above grows it: realloc() of a pointer
# into the middle of the struct's block.
use NativeCall;
class Wide is repr('CStruct') { has int64 $.head is rw; HAS int32 @.b[8] is CArray; has int64 $.tail is rw }
my $wide = Wide.new;
$wide.tail = 7;
say "nativesizeof ", nativesizeof(Wide), "; writing b[0..7]";
$wide.b[$_] = 100 + $_ for ^8;
say "b = ", (^8).map({ $wide.b[$_] }).join(','), "; tail = ", $wide.tail;
say "as C reads the struct: ", nativecast(CArray[int32], $wide)[2..9].join(','), "; tail ", nativecast(CArray[int64], $wide)[5];
