**Update, 2026-12-01:** the commit was amended (40b448381 before, 0cb423a59 now, on the same base). One change: the refusal now names a type without a debug name `<anon>`. `MVM_6model_get_stable_debug_name` gives an empty string for such a type (one made by `nqp::newtype` with no `nqp::setdebugtypename`), so the message read "Type  is already composed with another element kind", with two spaces. Nothing else changed. Merged into `main` at 19fc0d8d9, nqp's and Rakudo's test suites pass locally on Linux with gcc, and the recompose programs run with no AddressSanitizer report.

This makes a second compose of a VMArray type throw if it would change the element kind, that is, the slot type or the element size. The check runs before anything is changed. This is new behaviour, so here is the choice first. It follows P6opaque, which refuses any second compose ("Type %s is already composed"), but it is limited to the case that breaks existing arrays. A recompose to the same kind stays allowed, also with another object type. A type that was never composed with an element type (BOOTArray, or one fresh from `nqp::newtype`) can still be composed once with anything. The new message is "MVMArray: Type <name> is already composed with another element kind".

A type that already has instances when it is first composed with an element type is not protected: VMArray cannot know about those arrays, and their object slots are then read as the new kind. Closing that would need VMArray to note when the first array of a type is created (in a REPR-specific allocate and in the paths that bypass it, such as the `sp_fastcreate` its spesh hook emits) and to refuse a change of kind from then on, which costs a store in every allocation; this change does not do that.

The alternative would be to give object element types object slots in spec_to_repr_data, which sets nothing for them today, and keep allowing every recompose. That fixes the second problem below but not the first: arrays that exist when the type is recomposed keep storage laid out for the old kind and are read through the new one.

The two problems. compose rewrote slot_type and elem_size in the STable's REPR data, which every array of the type uses. An int8 array of three elements has 8 bytes of storage. After a recompose to int64, its ssize of 8 means 64 bytes, and every element but the first lies past the buffer (AddressSanitizer: heap-buffer-overflow in MVM_VMArray_at_pos). And because spec_to_repr_data ignores an object element type, a type composed with int64 and recomposed with an object type kept int64 slots while elem_type named the object type.

```
sub int_type(int $bits) {
    my $t := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($t, nqp::hash('integer', nqp::hash('bits', $bits)));
    $t
}
sub compose($type, $elem, $what) {
    my $r := 'returned';
    try { nqp::composetype($type, nqp::hash('array', nqp::hash('type', $elem)));
          CATCH { $r := 'died: ' ~ nqp::getmessage($!) } }
    say("$what: $r");
}

# An int8 array alive when its type is recomposed to int64.
my $t1 := nqp::newtype(nqp::null(), 'VMArray');
nqp::setdebugtypename($t1, 'Bytes');
compose($t1, int_type(8), 'compose with int8');
my $a := nqp::create($t1);
nqp::push_i($a, 1); nqp::push_i($a, 4); nqp::push_i($a, 7);
compose($t1, int_type(64), 'recompose with int64');
nqp::setelems($a, 8);
say("elems " ~ nqp::elems($a) ~ ", element 2: " ~ nqp::atpos_i($a, 2) ~ ", element 7: " ~ nqp::atpos_i($a, 7));

# A type composed with int64, recomposed with an object type.
my $t2 := nqp::newtype(nqp::null(), 'VMArray');
nqp::setdebugtypename($t2, 'Ints');
compose($t2, int_type(64), 'compose with int64');
compose($t2, nqp::what(nqp::hash()), 'recompose with an object type');
my $b := nqp::create($t2);
my $r := 'returned';
try { nqp::push($b, nqp::hash()); CATCH { $r := 'died: ' ~ nqp::getmessage($!) } }
say("push an object: $r");

# Same kind again, and the first compose of a type without an element type.
compose($t2, int_type(64), 'recompose with another int64 type');
my $t3 := nqp::newtype(nqp::null(), 'VMArray');
compose($t3, int_type(8), 'first compose of a fresh type with int8');
```

Before (the two elements read are past the 8-byte buffer; element 7 differs from run to run, and with AddressSanitizer the program stops at element 2 with a heap-buffer-overflow):

```
compose with int8: returned
recompose with int64: returned
elems 8, element 2: 64, element 7: 3912022129048
compose with int64: returned
recompose with an object type: returned
push an object: died: MVMArray: push expected int register
recompose with another int64 type: returned
first compose of a fresh type with int8: returned
```

After (plain and AddressSanitizer builds alike):

```
compose with int8: returned
recompose with int64: died: MVMArray: Type Bytes is already composed with another element kind
elems 8, element 2: 7, element 7: 0
compose with int64: returned
recompose with an object type: died: MVMArray: Type Ints is already composed with another element kind
push an object: died: MVMArray: push expected int register
recompose with another int64 type: returned
first compose of a fresh type with int8: returned
```

After the refused compose the int8 array is still an int8 array, and the int64 type is still an int64 type. I also ran every pair of nine kinds (never composed, two object types, int8, uint8, int64, uint64, num64, str), each with a live array of two elements. With this change, the 18 allowed pairs (same kind, or no element type before) print exactly what they printed before. The other 54 die, and the live array and the type stay as they were. Types that only differ in signedness (int8 and uint8, int64 and uint64) or are int64 and num64 count as different kinds, because existing elements would be reinterpreted.

A side effect: the refusals of spec_to_repr_data itself ("Unsupported int size" and the like) now happen before elem_type is assigned instead of after. P6int and P6num refuse such sizes when they are composed, so I don't know of a way to see this.

NQP and Rakudo compose each type once (NQPClassHOW and Rakudo's REPRComposeProtocol guard it, and the other `composetype` calls on VMArray types are on fresh types). `make test` of nqp and Rakudo gives the same per-file results as before. Code that composes one array type twice with different element kinds will now die at the second compose.

Found while porting the VMArray REPR to Zig.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

