# Review of KB4 P7 (OB84): CStruct's bind_attribute of an inlined CStruct
# member copies the value's bytes into the member's room and then re-points
# the value object at that room (CStruct.c 640-643). The value is from then
# on read and written at its own type's layout over the member's room, and
# an object that was inlined in another struct before keeps being returned by
# that struct while it now aliases the new one. Copying "the member's size"
# (P7's proposal) leaves both. Run on kb5-zz (no AddressSanitizer):
#   sh probe.sh kb5-zz inline-bind-alias.raku
use NativeCall;
class Inner is repr('CStruct') { has int64 $.a is rw }
class Bigger is Inner is repr('CStruct') { has int64 $.b is rw; has int64 $.c is rw }
class Outer is repr('CStruct') {
    HAS Inner $.inner;
    has int64 $.t1 is rw;
    has int64 $.t2 is rw;
    method set-inner(Inner:D $value) { $!inner := $value<> }
}
# 1. a value of the member's own type, bound into two structs in turn
my $first  = Outer.new; my $second = Outer.new;
my $shared = Inner.new; $shared.a = 1;
$first.set-inner($shared);
$second.set-inner($shared);
$first.inner.a = 42;
say "1. bound into first then second; first.inner.a = 42 -> first.inner.a: ",
    $first.inner.a, ", second.inner.a: ", $second.inner.a,
    " (an independent copy would give 42, 1)";
# 2. a wider value whose bytes fit the outer struct: the bind's copy is in
#    bounds, then writes through the value land in the outer's next members
my $outer = Outer.new; $outer.t1 = 7; $outer.t2 = 8;
my $wide = Bigger.new; $wide.a = 1; $wide.b = 2; $wide.c = 3;
$outer.set-inner($wide);
say "2. after the bind: t1 = ", $outer.t1, ", t2 = ", $outer.t2, " (7, 8 before)";
$outer.t1 = 7; $outer.t2 = 8;
$wide.b = 1234; $wide.c = 5678;
say "   after \$wide.b = 1234, \$wide.c = 5678: t1 = ", $outer.t1, ", t2 = ", $outer.t2;
