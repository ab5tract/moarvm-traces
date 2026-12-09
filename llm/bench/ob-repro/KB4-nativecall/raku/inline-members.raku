# What an inlined (HAS) member is today, for one outer REPR and one inlined
# kind: KB4_OUTER is CStruct, CPPStruct or CUnion; KB4_INNER is CStruct,
# CPPStruct, CUnion or CArray. Plain Raku, no nqp:: op. The outer's memory
# is shown as 64-bit words; a word that is an address this program knows is
# shown by name (ROOM = the member's own room, VALUE = the bound value's
# memory before the bind), so that the output is the same on every run.
use NativeCall;
use MONKEY-SEE-NO-EVAL;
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
EVAL qq:to/CLASSES/;
    $inner_declaration
    class Outer is repr('$outer_repr') \{
        has int64 \$.before is rw;
        $member_declaration;
        has int64 \$.after is rw;
        method bind-inner(\\value) \{ {$sigil}!inner := value \}
    \}
    CLASSES
my \Outer = ::('Outer');
my $outer_size = nativesizeof(Outer);
my $word_count = $outer_size div 8;
my %known_addresses;
sub words($struct) {
    my $base = nativecast(Pointer, $struct).Int;
    nativecast(CArray[uint64], $struct)[^$word_count].map({
        %known_addresses{$_} // ($_ == $base ?? 'OUTER' !! $_ == $base + 8 ?? 'OUTER+8' !! $_)
    }).join(' ')
}
sub read-member($member) {
    $inner_kind eq 'CArray' ?? "[{$member[0]},{$member[1]}]"
        !! $inner_kind eq 'CUnion' ?? "(a={$member.a})"
        !! "(a={$member.a},b={$member.b})"
}
sub write-member($member, $first, $second) {
    if $inner_kind eq 'CArray' { $member[0] = $first; $member[1] = $second }
    elsif $inner_kind eq 'CUnion' { $member.a = $first }
    else { $member.a = $first; $member.b = $second }
}
sub make-value($first, $second) {
    my $value = $inner_kind eq 'CArray' ?? CArray[int64].new($first, $second) !! ::('Inner').new;
    write-member($value, $first, $second) unless $inner_kind eq 'CArray';
    $value
}
say "outer $outer_repr, inlined $inner_kind: nativesizeof {$outer_size}";
my $outer = Outer.new;
$outer.before = 1 unless $outer_repr eq 'CUnion';
$outer.after = 9 unless $outer_repr eq 'CUnion';
say "1. after Outer.new:                      ", words($outer);
my $got = $outer.inner;
say "2. get before any bind by this program:  ", $got.^name, $got.defined ?? ' object' !! ' TYPE OBJECT',
    "; a second get is the same object: ", $got === $outer.inner;
if $got.defined {
    write-member($got, 41, 42);
    say "3. 41, 42 written through the got object: ", words($outer), "; got reads ", read-member($got);
}
my $value = make-value(5, 6);
%known_addresses{nativecast(Pointer, $value).Int} = 'VALUE';
$outer.bind-inner($value<>);
say "4. after binding a value holding 5, 6:   ", words($outer);
my $got_after = $outer.inner;
say "5. get after the bind: is the bound value: ", $got_after === $value<>,
    "; is the object got before: ", $got_after === $got, "; reads ", read-member($got_after);
write-member($value, 71, 72);
say "6. 71, 72 written through the bound value: ", words($outer);
write-member($outer.inner, 81, 82);
say "7. 81, 82 written through outer.inner:    ", words($outer), "; the value reads ", read-member($value);
