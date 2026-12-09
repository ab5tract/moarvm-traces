# Task 4, P8 (OB89, Q3a, Q3b) and Q7e (OB102): an inlined array's dimension
# at compose, the largest struct, and the clone of a CArray of strings. The
# specialiser's 16-bit offset (OB92) is ../raku/big-offset.raku. Each line
# "ok N - ..." or "not ok N - ...".
use NativeCall;
use MONKEY-SEE-NO-EVAL;
my $test_number = 0;
sub check($condition, $description) {
    say ($condition ?? "ok " !! "not ok ") ~ ++$test_number ~ " - $description";
}
sub composes($declaration) {
    my $type := try EVAL $declaration;
    $! ?? $!.message !! $type
}
for <CStruct CPPStruct> -> $repr {
    my $negative = composes "class Negative$repr is repr('$repr') \{ HAS int64 \@.a[-4] is CArray \}";
    check $negative eq "$repr: an inlined CArray attribute cannot have a negative dimension (-4)", "$repr: a negative dimension is refused: $negative";
    my $too_large = composes "class TooLarge$repr is repr('$repr') \{ has int64 \$.h; HAS int8 \@.a[2147483648] is CArray \}";
    check $too_large eq "While composing TooLarge$repr: struct too large (2147483656 bytes); a $repr can have 2147483647 at most",
        "$repr: a struct past 2147483647 bytes is refused: $too_large";
    my $huge = composes "class Huge$repr is repr('$repr') \{ HAS int64 \@.a[4611686018427387904] is CArray \}";
    check $huge eq "While composing Huge$repr: struct too large (18446744073709551615 bytes); a $repr can have 2147483647 at most",
        "$repr: a dimension whose size passes 64 bits is refused: $huge";
    my $last_member = composes "class LastMember$repr is repr('$repr') \{ HAS int8 \@.a[2147483640] is CArray; has int64 \$.t \}";
    check $last_member eq "While composing LastMember$repr: struct too large (2147483648 bytes); a $repr can have 2147483647 at most",
        "$repr: a member past the limit is refused: $last_member";
}
my $wrapped = composes "class Wrapped is repr('CStruct') \{ HAS int8 \@.a[536870912] is CArray; has int64 \$.after is rw \}; Wrapped";
check $wrapped !~~ Str && nativesizeof($wrapped) == 536870920, "a dimension of 2**29 gives C's size: {$wrapped ~~ Str ?? $wrapped !! nativesizeof($wrapped)}";
my $flexible = composes "class Flexible is repr('CStruct') \{ has int64 \$.n is rw; HAS int32 \@.items[0] is CArray \}; Flexible";
check $flexible !~~ Str && nativesizeof($flexible) == 8, "Q3a: a dimension of 0 composes, no room ({$flexible ~~ Str ?? $flexible !! nativesizeof($flexible)})";
if $flexible !~~ Str {
    my $buffer = CArray[int32].new(3, 0, 10, 11, 12);
    my $over_c = nativecast($flexible, $buffer);
    check $over_c.items[2] == 12, "its view over C memory is unchecked, as C's ({$over_c.items[2]})";
    my $made = $flexible.new(n => 1);
    check $made.n == 1, "a struct of it is made by Raku (the room of 0 bytes is not overflowed)";
}

# Q7e (OB102): the clone of a CArray[Str] has its own strings and children.
for ^2000 {
    my $original = CArray[Str].new("alpha", "beta");
    my $clone = $original.clone;
}
my @churn = (^200_000).map({ [$_] });
my $original = CArray[Str].new("alpha", "beta");
my $clone = $original.clone;
check $clone[0] eq 'alpha' && $clone[1] eq 'beta', "the clone of a CArray[Str] reads alpha, beta";
$clone[0] = 'gamma';
check $original[0] eq 'alpha' && $clone[0] eq 'gamma', "a write to the clone leaves the original";
my $pointers = CArray[CArray[int32]].new;
$pointers[0] = CArray[int32].new(1, 2);
my $pointers_clone = $pointers.clone;
check $pointers_clone[0] === $pointers[0], "the clone of an array of arrays holds the original's element objects";
