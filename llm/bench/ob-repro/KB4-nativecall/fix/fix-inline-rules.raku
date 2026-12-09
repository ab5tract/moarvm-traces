# Task 4, P7: the rules of an inlined member besides the twelve cases of
# fix-inline-members.raku: the refusals (Q1b, Q1c, Q1d, Q1f, Q1h), the view's
# length (Q1g), what a copied pointer keeps (Q1i), a refused bind changes
# nothing (OB93), CUnion's pointer arms (OB96) and overlapping members
# (OB106), and the programs of Step 0 that aborted. Plain Raku, libc only.
# Each line "ok N - ..." or "not ok N - ...".
use NativeCall;
use nqp;
my $test_number = 0;
sub check($condition, $description) {
    say ($condition ?? "ok " !! "not ok ") ~ ++$test_number ~ " - $description";
}
sub refused(&code, $text, $description) {
    my $lived = try { code(); True };
    my $message = $! ?? $!.message !! 'accepted';
    check !$lived && $message eq $text, "$description: $message";
}

class Inner is repr('CStruct') { has int32 $.a is rw; has int32 $.b is rw }
class WiderInner is Inner is repr('CStruct') { has int64 $.c is rw }
class Outer is repr('CStruct') {
    has int32 $.before is rw;
    HAS Inner $.inner;
    has int32 $.after is rw;
    method bind-inner(\value) { nqp::bindattr(self, Outer, '$!inner', value) }
}
my $outer = Outer.new(before => 1, after => 9);
refused { $outer.bind-inner(WiderInner.new(a => 5, b => 6, c => 7)) },
    "Can only store an object of the attribute's own type in an inlined CStruct slot in CStruct",
    "Q1b: a subclass instance is refused";
refused { $outer.bind-inner(Inner) },
    "Cannot store a type object in an inlined CStruct slot in CStruct",
    "Q1c: a type object is refused";
my $view_before = $outer.inner;
refused { $outer.bind-inner(CArray[int32].new(1)) },
    "Can only store CStruct attribute in CStruct slot in CStruct",
    "a value of another REPR is refused";
check $outer.inner === $view_before && $outer.inner.a == 0, "OB93: after the refusals the member is the view it was and reads 0";
check $outer.before == 1 && $outer.after == 9, "the members around it are untouched";

class WithArray is repr('CStruct') {
    has int64 $.head is rw;
    HAS int32 @.b[4] is CArray;
    has int64 $.tail is rw;
    method bind-b(\value) { nqp::bindattr(self, WithArray, '@!b', value) }
}
my $with_array = WithArray.new(head => 1, tail => 7);
check $with_array.b.elems == 4, "Q1g: the view of an inlined array has the declared length (4)";
$with_array.b[$_] = 10 + $_ for ^4;
check $with_array.b.list.join(',') eq '10,11,12,13' && $with_array.tail == 7, "its four elements are written and the next member is untouched";
refused { $with_array.b[4] = 99 }, "CArray: Index out of bounds", "Q1g: an index at the dimension is refused";
refused { $with_array.b.AT-POS(-1) }, "CArray: Index out of bounds", "Q1g: a negative index is refused";
check $with_array.tail == 7, "the next member is untouched";
$with_array.bind-b(CArray[int32].new(1, 2));
check $with_array.b.list.join(',') eq '1,2,0,0', "Q1d (ii): a shorter array is copied and the rest of the room zeroed";
refused { $with_array.bind-b(CArray[int32].new(1, 2, 3, 4, 5)) },
    "Cannot store a CArray of 5 elements in an inlined CArray slot of 4 elements in CStruct",
    "Q1d: a longer array is refused";
my $from_c = nativecast(CArray[int32], Pointer.new(nativecast(Pointer, $with_array).Int));
refused { $with_array.bind-b($from_c<>) },
    "Cannot store a CArray of unknown length in an inlined CArray slot in CStruct",
    "Q1d: an array of unknown length is refused";
refused { $with_array.bind-b(CArray[int64].new(1)) },
    "Can only store an object of the attribute's own type in an inlined CArray slot in CStruct",
    "Q1b: an array of another element type is refused";
check $with_array.b.list.join(',') eq '1,2,0,0' && $with_array.head == 1 && $with_array.tail == 7, "after the refusals the room is as it was";

# Step 0's index-three program: index 3 of [3] wrote the next member.
class Three is repr('CStruct') { HAS int32 @.b[3] is CArray; has int32 $.c is rw }
my $three = Three.new(c => 7);
refused { $three.b[3] = 99 }, "CArray: Index out of bounds", "index 3 of an array of three is refused";
check $three.c == 7 && $three.b.elems == 3, "the next member is 7 and .elems is 3";

# A struct over C memory: its inlined array has the declared length too.
class Padded is repr('CStruct') { HAS int8 @.a[3] is CArray; has int32 $.b is rw }
my $buffer = CArray[int32].new(0, 7, 0, 0);
my $padded = nativecast(Padded, $buffer);
check $padded.a.elems == 3, "a struct over C memory: the view's .elems is 3";
refused { $padded.a[3] = 1 }, "CArray: Index out of bounds", "and index 3 is refused";

# Q1f: an inlined array of structs keeps its layout, the access is refused.
class Elem is repr('CStruct') { has int64 $.p }
class WithStructs is repr('CStruct') { has int64 $.h; HAS Elem @.e[2] is CArray; has int64 $.t }
my $with_structs = WithStructs.new;
check nativesizeof(WithStructs) == 32, "Q1f: an array of two structs is laid out as two structs ({nativesizeof(WithStructs)})";
refused { $with_structs.e }, "CStruct can't perform get on an inlined CArray attribute of struct elements yet",
    "Q1f: a get is refused";

# Q1h: an inlined array of pointers accepts only an empty array.
class WithPointers is repr('CStruct') {
    has int64 $.h;
    HAS Pointer @.p[2] is CArray;
    method bind-p(\value) { @!p := value }
}
my $with_pointers = WithPointers.new;
refused { $with_pointers.bind-p(CArray[Pointer].new(Pointer.new(16))) },
    "Cannot store a CArray that holds elements in an inlined CArray slot of pointers in CStruct",
    "Q1h: an array that holds elements is refused";
$with_pointers.p[1] = Pointer.new(4096);
check nativecast(CArray[int64], $with_pointers)[2] == 4096, "an element set through the view is in the room";

# Q1i: the view takes over the bound value's children.
class Holder is repr('CStruct') {
    has CArray[int32] $.arr;
    submethod TWEAK { $!arr := CArray[int32].new(11, 22, 33, 44) }
}
class HolderOuter is repr('CStruct') {
    has int64 $.h;
    HAS Holder $.inner;
    method bind-inner(\value) { $!inner := value }
}
my $holder = Holder.new;
my $holder_outer = HolderOuter.new;
$holder_outer.bind-inner($holder<>);
check $holder_outer.inner.arr === $holder.arr, "Q1i: the member's array is the object the value's is";
my @holder_outers;
for ^5_000 { my $o = HolderOuter.new; $o.bind-inner(Holder.new); @holder_outers.push($o) }
for ^2 { my @churn = (^100_000).map({ CArray[int32].new(99, 98, 97, 96) }).eager }
sub read-holder($holder_outer) { (^4).map({ $holder_outer.inner.arr[$_] }).join(',') }
check @holder_outers.grep({ read-holder($_) ne '11,22,33,44' }).elems == 0,
    "5,000 structs bound a value that owns an array, the values dropped: every array still reads 11,22,33,44";

# OB96, OB106: a CUnion's pointer members.
class SomeUnion is repr('CUnion') { has int64 $.x }
class UnionOfPointers is repr('CUnion') {
    has SomeUnion $.u;
    has int64 $.number;
    method bind-u(\value) { $!u := value }
    method set-number(int $value) { $!number = $value }
}
my $union_of_pointers = UnionOfPointers.new;
my $some_union = SomeUnion.new(x => 5);
$union_of_pointers.bind-u($some_union<>);
check nativecast(CArray[int64], $union_of_pointers)[0] == nativecast(Pointer, $some_union).Int,
    "OB96: a CUnion value bound to a union's pointer member stores its pointer";
$union_of_pointers.set-number(0);
check !$union_of_pointers.u.defined, "OB106: after 0 was written over it, the pointer member is the type object";

# Step 0's programs that aborted or overflowed.
class Wide is repr('CStruct') { has int64 $.head is rw; HAS int32 @.b[8] is CArray; has int64 $.tail is rw }
my $wide = Wide.new(tail => 7);
$wide.b[$_] = 100 + $_ for ^8;
check $wide.b.list.join(',') eq (100..107).join(',') && $wide.tail == 7, "has-array-grow: eight elements written, the tail 7";
class Small is repr('CStruct') { HAS int32 @.b[3] is CArray }
my @smalls = (^20_000).map({ Small.new });
for ^2 { my @churn = (^100_000).map({ CArray[int32].new(1) }).eager }
check @smalls.elems == 20_000, "has-array-collect: 20,000 structs made and collected";
class Nested is repr('CUnion') { has int64 $!integer; method integer is rw { $!integer } }
class Embedded is repr('CStruct') {
    HAS Nested $!nested;
    submethod TWEAK { $!nested := Nested.new }
    method nested is rw { $!nested }
}
sub labs(Embedded --> long) is native { * }
my $embedded = Embedded.new;
$embedded.nested.integer = 17;
my $nested_before = $embedded.nested;
check nativecast(CArray[int64], $embedded)[0] == 17, "embedded-after-call: the struct's bytes are 17";
labs($embedded);
check $embedded.nested === $nested_before && $embedded.nested.integer == 17, "and after a native call the member is the view it was, reading 17";
