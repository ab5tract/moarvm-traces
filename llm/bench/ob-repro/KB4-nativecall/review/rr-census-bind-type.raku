# Re-review of the revised KB4 proposal: what the census build (kbt-census)
# records as the type verdict of the binds Rakudo makes to an `HAS` array
# (construction, op 900) and to an `HAS` struct (TWEAK), against what the
# proposal (section 7, "exact type") says. Run on the census build with a log:
#   sh probe.sh kbt-census rr-census-bind-type.raku MVM_KB4_CENSUS=/tmp/rr-census.log
#   grep -E 'BIND|BINDTYPE' /tmp/rr-census.log
# One struct of each, made and not dropped (C1 aborts at a collection).
use NativeCall;
class InlinedArrayInStruct is repr('CStruct') {
    has int32 $.a is rw;
    HAS int32 @.b[3] is CArray;
    has int32 $.c is rw;
}
class Inner is repr('CStruct') { has int64 $.x is rw }
class WithInner is repr('CStruct') {
    has int64 $.h;
    HAS Inner $.inner;
    submethod TWEAK { $!inner := Inner.new }
}
my $array_struct = InlinedArrayInStruct.new;
my $inner_struct = WithInner.new;
say "made: ", $array_struct.b.^name, " ", $inner_struct.inner.^name;
