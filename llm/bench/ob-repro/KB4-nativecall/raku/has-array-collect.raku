# Structs with an inlined array, made by Raku and dropped: when the collector
# frees the array object that construction bound (managed, its storage
# re-pointed at the member's room), CArray's gc_free calls free() on a
# pointer into the middle of the struct's block.
use NativeCall;
class WithArray is repr('CStruct') { has int32 $.a is rw; HAS int32 @.b[3] is CArray; has int32 $.c is rw }
my $kept = 0;
for ^20000 {
    my $struct = WithArray.new;
    $struct.b[1] = $_;
    $kept += $struct.b[1];
}
say "made and dropped 20000 structs; sum ", $kept;
