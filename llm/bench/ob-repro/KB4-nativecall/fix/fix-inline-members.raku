# Task 4, P7 (Q1a copy): an inlined member is bytes in the outer's memory, for
# one outer REPR and one inlined kind (KB4_OUTER: CStruct, CPPStruct, CUnion;
# KB4_INNER: CStruct, CPPStruct, CUnion, CArray). The form of
# ../raku/inline-members.raku, with what the fix asserts. A CArray in a
# CUnion is refused at compose (Q1e). Each line "ok N - ..." or "not ok N".
use NativeCall;
use MONKEY-SEE-NO-EVAL;
my $test_number = 0;
sub check($condition, $description) {
    say ($condition ?? "ok " !! "not ok ") ~ ++$test_number ~ " - $description";
}
my $outer_repr = %*ENV<KB4_OUTER> // 'CStruct';
my $inner_kind = %*ENV<KB4_INNER> // 'CStruct';
my $member_declaration = $inner_kind eq 'CArray'
    ?? 'HAS int64 @.inner[2] is CArray'
    !! 'HAS Inner $.inner';
my $inner_declaration = $inner_kind eq 'CArray'
    ?? ''
    !! $inner_kind eq 'CUnion'
        ?? "class Inner is repr('CUnion') \{ has int64 \$.a is rw; has int32 \$.b is rw \}"
        !! "class Inner is repr('$inner_kind') \{ has int64 \$.a is rw; has int64 \$.b is rw \}";
my $sigil = $inner_kind eq 'CArray' ?? '@' !! '$';
my $declared = try EVAL qq:to/CLASSES/;
    $inner_declaration
    class Outer is repr('$outer_repr') \{
        has int64 \$.before is rw;
        $member_declaration;
        has int64 \$.after is rw;
        method bind-inner(\\value) \{ {$sigil}!inner := value \}
    \}
    1;
    CLASSES
if $outer_repr eq 'CUnion' && $inner_kind eq 'CArray' {
    check !$declared && ($!.message // '') eq "CUnion: can't inline a CArray attribute",
        "a HAS array in a CUnion is refused at compose: {$! ?? $!.message !! 'accepted'}";
    exit 0;
}
check $declared, "the declaration composes";
my \Outer = ::('Outer');
my $room_offset = $outer_repr eq 'CUnion' ?? 0 !! 8;
sub room-words($struct) {
    my $words = nativecast(CArray[int64], $struct);
    my $first = $room_offset div 8;
    $inner_kind eq 'CUnion' ?? $words[$first].Str !! "{$words[$first]} {$words[$first + 1]}"
}
sub read-member($member) {
    $inner_kind eq 'CArray' ?? "{$member[0]} {$member[1]}"
        !! $inner_kind eq 'CUnion' ?? "{$member.a}"
        !! "{$member.a} {$member.b}"
}
sub write-member($member, $first, $second) {
    if $inner_kind eq 'CArray' { $member[0] = $first; $member[1] = $second }
    elsif $inner_kind eq 'CUnion' { $member.a = $first }
    else { $member.a = $first; $member.b = $second }
}
sub expected($first, $second) { $inner_kind eq 'CUnion' ?? "$first" !! "$first $second" }
my $outer = Outer.new;
my $got = $outer.inner;
check $got.defined, "a get before any bind answers a view, not the type object";
check $got === $outer.inner, "a second get is the same view";
write-member($got, 41, 42);
check room-words($outer) eq expected(41, 42), "writes through the view reach the room";
my $value = $inner_kind eq 'CArray' ?? CArray[int64].new(5, 6) !! ::('Inner').new;
write-member($value, 5, 6) unless $inner_kind eq 'CArray';
$outer.bind-inner($value<>);
check room-words($outer) eq expected(5, 6), "after the bind the room holds the value's bytes ({room-words($outer)})";
check !($outer.inner === $value<>), "the member is not the bound value";
check read-member($outer.inner) eq expected(5, 6), "the member reads the value's bytes";
write-member($value, 71, 72);
check room-words($outer) eq expected(5, 6), "writes through the bound value leave the room";
write-member($outer.inner, 81, 82);
check room-words($outer) eq expected(81, 82), "writes through the member reach the room";
check read-member($value) eq expected(71, 72), "and leave the value";
unless $outer_repr eq 'CUnion' {
    $outer.before = 1; $outer.after = 9;
    check $outer.before == 1 && $outer.after == 9, "the members around the room are untouched";
}
