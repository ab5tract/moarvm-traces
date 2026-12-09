| big-offset.raku KB4_PAD=40000 | 0 -> 0 | pad 40000: the far member at offset 40008; of 300000 values written to it, 299531 were not what the member and | pad 40000: the far member at offset 40008; of 300000 values written to it, 0 were not what the member and the  |
| big-offset.raku KB4_PAD=70000 | 0 -> 0 | pad 70000: the far member at offset 70008; of 300000 values written to it, 299523 were not what the member and | pad 70000: the far member at offset 70008; of 300000 values written to it, 0 were not what the member and the  |
| big-offset.raku KB4_PAD=70000 MVM_JIT_DISABLE=1 | 0 -> 0 | pad 70000: the far member at offset 70008; of 300000 values written to it, 299518 were not what the member and | pad 70000: the far member at offset 70008; of 300000 values written to it, 0 were not what the member and the  |
| carray-negative-index.raku | 0 -> 1 | CArray[int64].new(1,2,3)[-2] read: 32368 | CArray: Index out of bounds |
| carray-recompose.raku | 0 -> 0 | CArray[int64] composed again with int8 elements | the second compose is refused: CArray: Type NativeCall::Types::CArray[int64] is already composed with another  |
| embedded-after-call.raku | 0 -> 0 | before a call: out.nested.integer = 17; the struct's 8 bytes as C reads them: not 17 (a pointer) | before a call: out.nested.integer = 17; the struct's 8 bytes as C reads them: 17 |
| fix-carray-negative-index.raku | 139 -> 0 | not ok 1 - a read at -2 of a managed array is refused: 0 | ok 1 - a read at -2 of a managed array is refused: CArray: Index out of bounds |
| fix-dimensions.raku | 139 -> 0 | Use of uninitialized value $negative of type NegativeCStruct in string context. | ok 1 - CStruct: a negative dimension is refused: CStruct: an inlined CArray attribute cannot have a negative d |
| fix-inline-members.raku KB4_OUTER=CStruct KB4_INNER=CStruct | 0 -> 0 | not ok 6 - the member is not the bound value | ok 6 - the member is not the bound value |
| fix-inline-members.raku KB4_OUTER=CStruct KB4_INNER=CPPStruct | 0 -> 0 | not ok 5 - after the bind the room holds the value's bytes (250457728 42) | ok 5 - after the bind the room holds the value's bytes (5 6) |
| fix-inline-members.raku KB4_OUTER=CStruct KB4_INNER=CUnion | 0 -> 0 | not ok 5 - after the bind the room holds the value's bytes (454897072) | ok 5 - after the bind the room holds the value's bytes (5) |
| fix-inline-members.raku KB4_OUTER=CStruct KB4_INNER=CArray | 0 -> 0 | not ok 5 - after the bind the room holds the value's bytes (850367416 42) | ok 5 - after the bind the room holds the value's bytes (5 6) |
| fix-inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CStruct | 1 -> 0 | Cannot bind attributes in a Inner type object. Did you forget a '.new'? | ok 2 - a get before any bind answers a view, not the type object |
| fix-inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CPPStruct | 1 -> 0 | Cannot bind attributes in a Inner type object. Did you forget a '.new'? | ok 2 - a get before any bind answers a view, not the type object |
| fix-inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CUnion | 1 -> 0 | Cannot bind attributes in a Inner type object. Did you forget a '.new'? | ok 2 - a get before any bind answers a view, not the type object |
| fix-inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CArray | 0 -> 0 | not ok 4 - writes through the view reach the room | ok 4 - writes through the view reach the room |
| fix-inline-members.raku KB4_OUTER=CUnion KB4_INNER=CStruct | 0 -> 0 | not ok 5 - after the bind the room holds the value's bytes (1055276464 42) | ok 5 - after the bind the room holds the value's bytes (5 6) |
| fix-inline-members.raku KB4_OUTER=CUnion KB4_INNER=CPPStruct | 0 -> 0 | not ok 5 - after the bind the room holds the value's bytes (0 42) | ok 5 - after the bind the room holds the value's bytes (5 6) |
| fix-inline-members.raku KB4_OUTER=CUnion KB4_INNER=CUnion | 0 -> 0 | not ok 5 - after the bind the room holds the value's bytes (0) | ok 5 - after the bind the room holds the value's bytes (5) |
| fix-inline-members.raku KB4_OUTER=CUnion KB4_INNER=CArray | 0 -> 0 | not ok 1 - a HAS array in a CUnion is refused at compose: accepted | ok 1 - a HAS array in a CUnion is refused at compose: CUnion: can't inline a CArray attribute |
| fix-inline-rules.raku | 134 -> 0 | not ok 1 - Q1b: a subclass instance is refused: accepted | ok 1 - Q1b: a subclass instance is refused: Can only store an object of the attribute's own type in an inlined |
| fix-refresh.raku | 139 -> 0 | not ok 1 - a bound array is the same object after the refresh | ok 1 - a bound array is the same object after the refresh |
| has-array-collect.raku | 134 -> 0 | free(): invalid pointer | made and dropped 20000 structs; sum 199990000 |
| has-array-construct.raku | 0 -> 0 | byte 2 set to 42 through a cast of the struct; a[2] as Raku reads it: 0 | byte 2 set to 42 through a cast of the struct; a[2] as Raku reads it: 42 |
| has-array-grow.raku | 134 -> 0 | realloc(): invalid pointer | b = 100,101,102,103,104,105,106,107; tail = 7 |
| inline-array-negative.raku | 0 -> 1 | nativesizeof(Negative) = 0 (two int64 members and an array of -4) | ===SORRY!=== Error while compiling inline-array-negative.raku |
| inline-array-overflow.raku | 0 -> 0 | nativesizeof(Wrapped) = 8 (C: 536870920) | nativesizeof(Wrapped) = 536870920 (C: 536870920) |
| inline-bind-alias.raku | 0 -> 1 | 1. bound into first then second; first.inner.a = 42 -> first.inner.a: 42, second.inner.a: 42 (an independent c | 1. bound into first then second; first.inner.a = 42 -> first.inner.a: 42, second.inner.a: 1 (an independent co |
| inline-bind-refused.raku | 0 -> 0 | the member after the refused bind is the refused value: True; it reads a = 5 while the member's own bytes hold | the member after the refused bind is the refused value: False; it reads a = 0 while the member's own bytes hol |
| inline-bind-wider.raku | 0 -> 1 | tail after binding a Bigger to the inlined Inner: 0 (7 before) | Can only store an object of the attribute's own type in an inlined CStruct slot in CStruct |
| inline-carray-bind.raku | 0 -> 0 | after binding CArray[int32].new(10,20,30,40): outer.arr[0..3] = 83444,0,-174297654,435455255, tail = 7 | after binding CArray[int32].new(10,20,30,40): outer.arr[0..3] = 10,20,30,40, tail = 7 |
| inline-carray-bind.raku ASAN_OPTIONS=detect_leaks=1 | 0 -> 0 | after binding CArray[int32].new(10,20,30,40): outer.arr[0..3] = 153182,0,-132291487,1963572431, tail = 7 | after binding CArray[int32].new(10,20,30,40): outer.arr[0..3] = 10,20,30,40, tail = 7 |
| inline-layout.raku | 0 -> 1 | char x; char a[3] (C: 4, as a union 3): CStruct 4, CPPStruct 16, CUnion 8 | ===SORRY!=== Error while compiling inline-layout.raku |
| inline-members.raku KB4_OUTER=CStruct KB4_INNER=CStruct | 0 -> 0 | 5. get after the bind: is the bound value: True; is the object got before: False; reads (a=5,b=6) | 5. get after the bind: is the bound value: False; is the object got before: True; reads (a=5,b=6) |
| inline-members.raku KB4_OUTER=CStruct KB4_INNER=CPPStruct | 0 -> 0 | 4. after binding a value holding 5, 6:   1 VALUE 42 9 | 4. after binding a value holding 5, 6:   1 5 6 9 |
| inline-members.raku KB4_OUTER=CStruct KB4_INNER=CUnion | 0 -> 0 | 4. after binding a value holding 5, 6:   1 VALUE 9 | 4. after binding a value holding 5, 6:   1 5 9 |
| inline-members.raku KB4_OUTER=CStruct KB4_INNER=CArray | 0 -> 0 | 1. after Outer.new:                      1 OUTER+8 0 9 | 1. after Outer.new:                      1 0 0 9 |
| inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CStruct | 0 -> 0 | 2. get before any bind by this program:  Inner TYPE OBJECT; a second get is the same object: True | 2. get before any bind by this program:  Inner object; a second get is the same object: True |
| inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CPPStruct | 0 -> 0 | 2. get before any bind by this program:  Inner TYPE OBJECT; a second get is the same object: True | 2. get before any bind by this program:  Inner object; a second get is the same object: True |
| inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CUnion | 0 -> 0 | 2. get before any bind by this program:  Inner TYPE OBJECT; a second get is the same object: True | 2. get before any bind by this program:  Inner object; a second get is the same object: True |
| inline-members.raku KB4_OUTER=CPPStruct KB4_INNER=CArray | 0 -> 0 | 1. after Outer.new:                      1 1079806704 0 9 | 1. after Outer.new:                      1 0 0 9 |
| inline-members.raku KB4_OUTER=CUnion KB4_INNER=CStruct | 0 -> 0 | 4. after binding a value holding 5, 6:   VALUE 42 | 4. after binding a value holding 5, 6:   5 6 |
| inline-members.raku KB4_OUTER=CUnion KB4_INNER=CPPStruct | 0 -> 0 | 4. after binding a value holding 5, 6:   0 42 | 4. after binding a value holding 5, 6:   5 6 |
| inline-members.raku KB4_OUTER=CUnion KB4_INNER=CUnion | 0 -> 0 | 4. after binding a value holding 5, 6:   0 | 4. after binding a value holding 5, 6:   5 |
| inline-members.raku KB4_OUTER=CUnion KB4_INNER=CArray | 0 -> 1 | outer CUnion, inlined CArray: nativesizeof 8 | ===SORRY!=== Error while compiling EVAL_0 |
| inline-struct-array.raku | 139 -> 1 | timeout: the monitored command dumped core | CStruct can't perform get on an inlined CArray attribute of struct elements yet |
| nativesizeof.raku | 0 -> 0 | nativesizeof(nibble, 4 bits): 0 | nativesizeof(nibble, 4 bits): 1 |
| rr-carray-clone-strings.raku | 1 -> 0 | Cannot look up attributes in a VMNull type object. Did you forget a '.new'? | 2000 clones made and dropped; collections ran |
| rr-inline-array-view-bounds.raku | 0 -> 1 | b = 7 | CArray: Index out of bounds |
| rr-refresh-pointer-member.raku | 0 -> 0 | structs whose arr no longer reads 11,22,33,44: 20000 of 20000; the first reads 99,98,97,96 | structs whose arr no longer reads 11,22,33,44: 0 of 20000; the first reads 11,22,33,44 |
| rr-view-refresh-owner.raku | 0 -> 0 | first struct before the churn: inner.arr[0..3] = 1002306578,0,1253678130,1735271345 | first struct before the churn: inner.arr[0..3] = 11,22,33,44 |
| second-inline-array-index-three.raku | 0 -> 1 | c = 7; b.elems = 0 | c = 7; b.elems = 3 |
| second-inline-struct-pointer-owner.raku | 0 -> 0 | structs whose inner.arr no longer reads 11,22,33,44: 20000 of 20000; the first reads 0,0,969586160,0 | structs whose inner.arr no longer reads 11,22,33,44: 0 of 20000; the first reads 11,22,33,44 |
| second-member-after-refresh.raku | 0 -> 0 | after:  arr is the array that was bound: False; arr.elems = DIES: Don't know how many elements a C array retur | after:  arr is the array that was bound: True; arr.elems = 2; arr[0], arr[1] = 1, 2 |
| second-refresh-cycle.raku | 139 -> 0 | timeout: the monitored command dumped core | survived: refresh |
| second-refresh-union.raku | 0 -> 0 | union after C cleared it:  pointer in C = 0; arr is still the array bound before the call, [0] = 11 | union after C cleared it:  pointer in C = 0; arr is the type object |
| stub-native-member.raku | 0 -> 1 | nativesizeof(S) = 16 (C gives 2 for a struct of two int8_t: the member was laid out at 64 bits) | ===SORRY!=== Error while compiling stub-native-member.raku |
| stub-struct-array-member.raku | 139 -> 1 | timeout: the monitored command dumped core | ===SORRY!=== Error while compiling stub-struct-array-member.raku |
| stub-struct-new.raku | 139 -> 1 | timeout: the monitored command dumped core | ===SORRY!=== Error while compiling stub-struct-new.raku |
| stub-struct-sizeof.raku | 139 -> 1 | timeout: the monitored command dumped core | ===SORRY!=== Error while compiling stub-struct-sizeof.raku |
| stub-struct-sizeof.raku KB4R_CASE=cast | 139 -> 1 | timeout: the monitored command dumped core | ===SORRY!=== Error while compiling stub-struct-sizeof.raku |
| union-pointer-bind.raku | 0 -> 0 | after binding a CUnion value:    NULL | after binding a CUnion value:    a pointer |
| variadic-unsigned.raku | 0 -> 0 | snprintf("%lu", <uint8 box of 255>): 18446744073709551615 | snprintf("%lu", <uint8 box of 255>): 255 |
