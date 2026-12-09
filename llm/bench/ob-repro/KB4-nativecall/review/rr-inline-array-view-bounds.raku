# Re-review of the revised KB4 proposal, P7: under the rule, the `HAS` array
# of a struct made by Raku is what the same member of a struct that came from
# C is today, a view (an unmanaged CArray at the member's room). What such a
# view does today: (1) the room's size is not the declared dimension (padding
# after `HAS int8 @.a[3]` gives it 4 bytes); (2) an index past the dimension
# is written unchecked, into the next member and, far enough, past the block;
# (3) .elems dies. The struct here comes from C memory made by Raku (a
# CArray[int32] of 4 elements, 16 bytes) through nativecast. Plain Raku.
#   sh probe.sh kb5-zz rr-inline-array-view-bounds.raku
#   ASAN_OPTIONS=detect_leaks=0 PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m \
#       sh probe.sh kb5-a4 rr-inline-array-view-bounds.raku
use NativeCall;
class Padded is repr('CStruct') {
    HAS int8 @.a[3] is CArray;
    has int32 $.b is rw;
}
say "nativesizeof(Padded) = ", nativesizeof(Padded), " (a[3] of int8, then int32 b at offset 4)";
my $buffer = CArray[int32].new(0, 7, 0, 0);
my $view = nativecast(Padded, $buffer);
say "b = ", $view.b;
$view.a[3] = 1;
say "after a[3] = 1 (the padding byte): b = ", $view.b, "; buffer[0] = ", $buffer[0];
$view.a[4] = 1;
say "after a[4] = 1 (past the room): b = ", $view.b;
say ".elems of the view: ", (try $view.a.elems) // "DIES: {$!.message}";
say "writing a[16] (the first byte past the 16-byte block)";
$view.a[16] = 1;
say "written; a[16] reads ", $view.a[16];
