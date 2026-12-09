# Rakudo's t/04-nativecall/25-embedded.t, continued: what the inlined union
# member answers before and after the struct was passed to a native function.
use NativeCall;
class Nested is repr('CUnion') { has int64 $!integer; method integer is rw { $!integer } }
class Outer is repr('CStruct') {
    HAS Nested $!nested;
    submethod TWEAK { $!nested := Nested.new }
    method nested is rw { $!nested }
}
sub labs(Outer --> long) is native { * }   # any C function that takes the pointer
my $out = Outer.new;
$out.nested.integer = 17;
say "before a call: out.nested.integer = ", $out.nested.integer,
    "; the struct's 8 bytes as C reads them: ", nativecast(CArray[int64], $out)[0] == 17 ?? '17' !! 'not 17 (a pointer)';
my $before = $out.nested;
labs($out);
say "after a call:  out.nested.integer = ", $out.nested.integer == 17 ?? '17' !! 'not 17',
    "; out.nested is the object it was before the call: ", $out.nested === $before;
