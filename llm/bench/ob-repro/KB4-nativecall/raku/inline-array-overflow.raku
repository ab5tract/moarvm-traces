# Review of KB4 (not in the proposal; the OB41 strike): CStruct's compose
# computes an inlined array member's width in bits as an MVMint32
# (CStruct.c 170 and 244-253: bits = elem_size * 8 * dim_one), which wraps for
# a dimension of 2**29 one-byte elements (2**32 bits): the member gets
# bits / 8 == 0 bytes of room and the "multiple of 8 bits" guard passes. No
# nqp:: op. Run:
#   sh probe.sh kb5-zz inline-array-overflow.raku
#   PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m ASAN_OPTIONS=detect_leaks=0 sh probe.sh kb5-az inline-array-overflow.raku
use NativeCall;
class Wrapped is repr('CStruct') {
    HAS int8 @.a[536870912] is CArray;
    has int64 $.after is rw;
}
say 'nativesizeof(Wrapped) = ', nativesizeof(Wrapped), ' (C: 536870920)';
my $s = Wrapped.new;
$s.after = 7;
$s.a[0] = 1; $s.a[8] = 2; $s.a[64] = 3;
say 'after = ', $s.after, ' (7 before the writes to a[0], a[8], a[64])';
