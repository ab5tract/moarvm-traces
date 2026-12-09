# New in the revision (I3's "what holds the struct's size"): CStruct's spesh
# hook (CStruct.c 1015, 1053) puts a member's offset, an MVMint32, into the
# 16-bit operand of sp_get_i64 / sp_bind_i64. The interpreter reads the
# operand unsigned (wrong from offset 65536), the JIT signed (wrong from
# 32768: a negative offset, before the struct's block). KB4_PAD is the length
# of the int8 array before the far member.
use NativeCall;
use MONKEY-SEE-NO-EVAL;
my $pad = (%*ENV<KB4_PAD> // 70000).Int;
EVAL qq:to/CLASS/;
    class Big is repr('CStruct') \{
        has int64 \$.first is rw;
        HAS int8 \@.pad[$pad] is CArray;
        has int64 \$.far is rw;
        method read-far()         \{ \$!far \}
        method write-far(\$value) \{ \$!far = \$value \}
    \}
    CLASS
my \Big = ::('Big');
my $big = Big.new;
$big.first = 11;
my $far_word = (8 + $pad + 7) div 8;
my $words = nativecast(CArray[int64], $big);
my $wrong = 0;
for ^300000 {
    $big.write-far($_);
    $wrong++ if $big.read-far != $_;
    $wrong++ if $words[$far_word] != $_;
}
say "pad $pad: the far member at offset {$far_word * 8}; of 300000 values written to it, ",
    $wrong, " were not what the member and the struct's own bytes then held; first = ", $big.first, " (11 stored)";
