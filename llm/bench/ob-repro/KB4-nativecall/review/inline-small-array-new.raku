# Review of KB4 (not in the proposal): constructing a CStruct whose HAS
# array member is narrower than a pointer writes past the struct. On kb5-az
# the 8-byte write is in bind_attribute's concrete arm (set_ptr_at_offset,
# CStruct.c 672): the inlined-CArray arm (627-632) re-points the bound
# array's storage at the member's room and then stores that address, 8
# bytes, into the room; a type object takes the arm at 676, which stores 8
# bytes of NULL. Ordinary code, no nqp:: op. Run:
#   sh probe.sh kb5-zz inline-small-array-new.raku
#   PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m ASAN_OPTIONS=detect_leaks=0 sh probe.sh kb5-az inline-small-array-new.raku
use NativeCall;
class Small is repr('CStruct') {
    HAS int8 @.a[4] is CArray;
}
say 'nativesizeof(Small) = ', nativesizeof(Small);
my $small = Small.new;
say 'Small.new made; a[0] = ', $small.a[0];
