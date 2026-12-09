# New in the revision: bind_attribute stores the value as the member's cached
# child object (CStruct.c 622) before it tests the value's REPR (625-660), so
# a bind that is refused leaves the refused value as what the member answers.
# The refused value here is a Scalar container (a bind without <>).
use NativeCall;
class Inner is repr('CStruct') { has int32 $.a is rw; has int32 $.b is rw }
class Outer is repr('CStruct') {
    has int32 $.before is rw;
    HAS Inner $.inner;
    has int32 $.after is rw;
    method bind-container($value) { $!inner := $value }
}
my $outer = Outer.new;
my $value = Inner.new(a => 5, b => 6);
try { $outer.bind-container($value); CATCH { default { say "refused: ", .message } } }
say "the member after the refused bind is the refused value: ", $outer.inner === $value,
    "; it reads a = ", $outer.inner.a, " while the member's own bytes hold ",
    nativecast(CArray[int32], $outer)[1];
