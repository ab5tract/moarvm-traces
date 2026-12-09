# Review of KB4 (not in the proposal): what Rakudo's construction of a CStruct
# with an HAS array member does through CStruct's bind_attribute (the
# inlined-CArray arm, CStruct.c 627-632 and 672): the array object Rakudo
# binds is re-pointed at the member's room and the room's own address is
# stored into the room's first 8 bytes. A fresh struct so holds its own
# address where C reads the first elements, while Raku reads 0 there (the
# bound array object answers 0 for an index at or past its elems). Ordinary
# code, no nqp:: op. Run:
#   sh probe.sh kb5-zz has-array-construct.raku
use NativeCall;
class W is repr('CStruct') { HAS int8 @.a[16] is CArray; has int64 $.t is rw }
my $w = W.new;
say 'struct at 0x', nativecast(Pointer, $w).Int.base(16),
    '; its first 8 bytes after W.new, as C reads them: 0x',
    nativecast(CArray[uint64], $w)[0].base(16);
say 'a[0..3] as Raku reads them: ', (^4).map({ $w.a[$_] }).join(',');
# What C writes into the room is not seen either: a write through another
# view of the struct's bytes (as a C function would make) reads back as 0.
my $raw = nativecast(CArray[int8], $w);
$raw[2] = 42;
say 'byte 2 set to 42 through a cast of the struct; a[2] as Raku reads it: ', $w.a[2];
