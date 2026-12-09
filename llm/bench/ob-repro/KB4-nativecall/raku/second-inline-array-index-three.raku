# Second revision of the KB4 proposal (I1, what an index past the member
# does today in a struct made by Raku): the array Rakudo binds at
# construction is a managed one of 4 allocated elements, re-pointed at the
# room (CStruct.c 629-631), whatever the declared dimension. Index 3 of
# `HAS int32 @.b[3]` is inside the 4 it believes it has and is the next
# member. (Index 4 and above is has-array-grow.raku: realloc() of a pointer
# into the struct's block.) One struct, never collected. Plain Raku.
use NativeCall;
class Three is repr('CStruct') {
    has int32 $.a is rw;
    HAS int32 @.b[3] is CArray;
    has int32 $.c is rw;
}
my $struct = Three.new;
$struct.c = 7;
say "c = ", $struct.c, "; b.elems = ", $struct.b.elems;
$struct.b[3] = 99;
say "after b[3] = 99 (one past the three declared): c = ", $struct.c, "; b.elems = ", $struct.b.elems;
