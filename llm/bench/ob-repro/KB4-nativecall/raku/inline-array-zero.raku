# I3 of the review, the dimension the owner is asked about: a struct ending
# in an array of dimension 0 (C's flexible array member). It composes, with
# no room for the array; the object made binds the array member as every
# construction does, which writes a pointer, 8 bytes, at the struct's end.
use NativeCall;
class Flexible is repr('CStruct') { has int64 $.count is rw; HAS int32 @.items[0] is CArray }
say "a struct ending in an array of dimension 0: nativesizeof ", nativesizeof(Flexible);
my $flexible = Flexible.new;
$flexible.count = 3;
say "count = ", $flexible.count;
