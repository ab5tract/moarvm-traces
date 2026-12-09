# Review of KB4 (not in the proposal; the OB41 strike): CStruct's compose
# takes an inlined array member's dimension unchecked (CStruct.c 236-253): a
# negative one gives the member a negative width that passes the "multiple
# of 8 bits" guard, and the members after it are laid out before it. No
# nqp:: op. Run:
#   sh probe.sh kb5-zz inline-array-negative.raku
#   PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m ASAN_OPTIONS=detect_leaks=0 sh probe.sh kb5-az inline-array-negative.raku
use NativeCall;
class Negative is repr('CStruct') {
    has int64 $.before is rw;
    HAS int64 @.a[-4] is CArray;
    has int64 $.after is rw;
}
say 'nativesizeof(Negative) = ', nativesizeof(Negative), ' (two int64 members and an array of -4)';
my $s = Negative.new;
$s.before = 1; $s.after = 2;
say 'before = ', $s.before, ', after = ', $s.after, ' (1, 2 stored)';
