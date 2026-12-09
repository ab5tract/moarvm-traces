# The other known bugs, Task 4: the native-call REPRs and nativecall.c

```
Date:      2026-12-09
Branch:    zig-known-bugs (MoarVM), from bc1d28c06; zig-hash-strategies (nqp), one commit
Before:    kb-nativecall-proposal.md (sections 0/0.1, 2.11, 2.15, 3 P1-P9, 4, 5, 5.1) and the
           owner's rulings of 2026-12-09 (Q1a copy; Q1b (i); Q1c (i); Q1d (ii) plus refusing a
           longer value; Q1e (i); Q1f (ii); Q1g (i-b) on a condition; Q1h (i); Q1i (i); Q2 (a);
           Q3a (i); Q3b (i) 2147483647; Q4 (a); Q5 (a); Q7a, Q7c, Q7e, Q7f, Q7h in)
Builds:    <MoarVM>/.superpowers/pb/  kbe-c4 kbe-zz kbe-a4   before (run only; their src is bc1d28c06's)
                                      kbn-c4 kbn-zz kbn-a4   the fix, all three at 6c60d4c6e
           c4: -Dzig-reprs=false, zz: the default, a4: -Dzig-reprs=false -Dasan=true
Raw files: kb-nativecall-raw/fix/ (outputs, <home> for the home directory),
           ob-repro/KB4-nativecall/fix/ (the new programs and run-fix.sh)
```

Marks: **[ran]** was run in this task, with the file that holds the output; **[read]** is from
reading the code.

## 1. What was done, per item

Every item is done, in the order of the brief. The C is the C control's and the port's alike:
the native-call REPRs are C in every build (`-Dzig-reprs` selects VMArray and the P6 family
only), so kbn-c4 and kbn-zz run the same native-call code.

| # | Item | Commit | Test (fails before, passes after) |
|---|---|---|---|
| 1 | P7 rule 5, the refresh (OB101, OB104) | bc2251242 | `fix/fix-refresh.raku` (13 checks) |
| 2 | Q7a, OB91: a negative index into a managed CArray | fd5f357a6 | `fix/fix-carray-negative-index.raku` (5) |
| 2 | P7: a view of an array has a length (`length_is_known`) | ee95b9204 | `fix/fix-inline-rules.raku` |
| 2 | P7: copy, views, refusals Q1b-Q1d, Q1f, Q1h, Q1i; OB93; CPPStruct's get | d3d614cb2 | `fix/fix-inline-members.raku` with `.cases` (12 cases), `fix/fix-inline-rules.raku` (about 33 checks) |
| 2 | OB96: CPPStruct and CUnion values at a CUnion's pointer member | 49d8db74c | `fix/fix-inline-rules.raku` |
| 2 | Q7f, OB106: a CUnion write drops the other members' children | 4ae04dde9 | `fix/fix-inline-rules.raku`, `review/rr-*` (second-refresh-union) |
| 2 | Q1e: CUnion refuses an inlined array | 524b5085f | `fix/fix-inline-rules.raku` |
| 3 | P8 (OB89, row 8), Q3a, Q3b | f6f736a15 | `fix/fix-dimensions.raku` checks 1-12, nqp `dimensions` rows |
| 3 | Q7c, OB92: the specialiser's 16-bit offset | 81ef08fa6 | `raku/big-offset.raku` (pads 30000, 40000, 70000, with and without the JIT) |
| 3 | Q7e, OB102: the clone of a CArray | 32c2c3a77 | `fix/fix-dimensions.raku` checks 13-15, `review/rr-carray-clone-strings.raku` |
| 4 | P9, OB88: an uncomposed struct type | a595383fe | `raku/stub-struct-*.raku` |
| 4 | P3/Q2 (a), D12, OB83: one byte | 2995079a3 | nqp `subbyte` rows, `raku/nativecast-subbyte*.raku` |
| 4 | P5, OB34: the unsigned getter | 8faa5b78e | `raku/variadic-unsigned.raku` |
| 4 | P2, OB58, OB85: second composes | 0ab69ded5 | nqp `recompose` rows (18) |
| 4 | P1/Q5 (a), OB39: the used marks | 421911eac | nqp `layout` rows, `raku/stub-native-member.raku` |
| 5 | P6/Q4 (a), OB57: build once, MultiDimArray's two frees | 24ae5d051 | nqp `leaks/` rows (section 4); a probe (section 5) |
| 5 | nqp `t/nativecall/01-basic.t` builds `$ptrprint` (lines 86, 88 and 91: the build, its msvcrt fallback, and the call, all of `$ptrprint`) | nqp aedc16465 | the test itself (fails on kbn-zz without it) |
| 5 | Q7h, OB108: a throw in the string branch | b977cdeca | nqp `second/str-arg-at-int-parameter.nqp`, run by hand (not in run.sh): kbe-zz `MoarVM oops`, exit 1; kbn-zz throws, exit 0 (`ob108-str-arg.txt`) |
| 6 | P4: the seven readers, two passes (OB48, OB55, OB59) | 09c79e33e | nqp `rows` cases (damaged rows) |
| 6 | P4 (I3), OB103: the slot and the hint | 4383f9474 | none written (section 6) |
| 6 | P4, OB107: barriers in the struct composes | e44dc7859 | none (a barrier) |
| 6 | Q1g (i-b): the dimensions in a tail, after its condition | 6c60d4c6e | `fix/q1g/q1g.sh` over four writer/reader pairs |

## 2. Q1g's condition

The condition: before (i-b), prove by a test that the writer puts a struct's REPR data last in
its STable's row and writes the rows one after another in index order, repossessed rows and rows
read through `MVM_serialization_force_stable` included.

[read] `serialize_stable` (serialization.c) stores the row's start in the STables table at entry
`num_stables`, then writes the row into `stables_data` at the current offset, with
`serialize_repr_data` last; the rows are written by the loop over `root_stables` in index order;
a reference to an STable or object with no SC adds it to the work list and does not write it
there and then.

[ran] The test is a probe in the reader (`kb-nativecall-raw/fix/q1g-condition/probe.diff`, built
into a scratch prefix kbn-s1, not committed, since removed): after every row's
`deserialize_repr_data` it compares the read offset with the next row's start (or, for the last
row, the end of the STables data) and prints the REPR, the path (`worklist` or `forced`) and
whether the row is a repossessed one. The program (`q1g-condition/t.raku` with `KBNRowsA` and
`KBNRowsB`) loads the setting, NativeCall, a module with a CStruct, a CPPStruct and a CUnion that
inline structs and arrays, and a module that `augment`s three of them (repossession). 5,394 rows
were read (`probe-summary.txt`):
- every row but the last of a file ends where the next begins: CStruct plain 2 and repossessed
  1, CPPStruct plain 1, forced 1 and repossessed 1, CUnion plain 1 and repossessed 1, and every
  other REPR (P6opaque 1,918 plain, 56 repossessed; forced rows of Uninstantiable and P6num);
- 11 rows end before the next: each is the last row of its file, followed by 1 to 7 bytes, the
  padding of the STables data (`probe-gaps.txt`).

So the condition holds, with one fact the proposal did not state: the last row of a file is
followed by padding. The reader treats too few bytes for a tail as no tail; padding long enough
reads as dimensions of 0 (section 6).

[ran] With the tail (`kb-nativecall-raw/fix/q1g-tail-pairs.txt`, `fix/q1g/q1g.sh`): a type
`HAS int8 @.a[3] is CArray` before an int32 (room 4) and a CPPStruct `HAS int16 @.b[5]`:

| Written by | Read by | `.a.elems` | index 3 | `.b.elems` |
|---|---|---|---|---|
| kbn-zz | kbn-zz | 3 | refused, "CArray: Index out of bounds" | 5 |
| kbn-zz | kbe-zz | 0 | stored | 0 |
| kbe-zz | kbn-zz | 4 (the room) | stored | 8 (the room) |
| kbe-zz | kbe-zz | 0 | stored | 0 |

A file with the tail loads in the unfixed build, and a file without it in the fixed one.

## 3. What changed for Raku code

What a Raku program sees differently, item by item. Each is from a program run on kbn-zz;
kbn-c4 gives the same lines (section 4).

- **Inlined (HAS) members (P7).** Every inlined struct, union or array member is now bytes in the
  outer struct's memory, for the three outer REPRs alike:
  - reading it gives a view, not a type object and not the bound value;
  - assigning copies the bytes and leaves the value object alone, so later writes to the value
    are not seen through the member.
  - Newly refused: a value of another type, a type object, an array of unknown length, an array
    longer than the member, an array of pointers that holds elements, and any `get` of an
    inlined array of structs (a `bind` of one is allowed only when it is empty).
  - An inlined array's view has the declared length: `.elems` answers it, and an index at or past
    it is refused with "CArray: Index out of bounds". Before, writing past it ran into the next
    member, or aborted in `realloc`. So the old C idiom `[1]` for a longer trailing array stops
    working past index 0; `[0]` gives an unchecked view (Q3a).
  - `second-inline-array-index-three.raku` now dies at index 3.
- **CUnion.** An inlined array is refused at compose ("CUnion: can't inline a CArray attribute").
  A CPPStruct or CUnion value can be stored at a pointer member. A write to one member drops what
  Raku cached for the other members, so reading a member that overlaps it shows the new bytes.
- **CArray.**
  - A negative index into an array Raku made is refused, where it used to read and write before
    the block.
  - `.clone` of a `CArray[Str]` no longer double-frees, and the clone of an array of objects can
    be read.
  - A second compose of a CArray type to another element type is refused; the same type again
    changes nothing (`carray-recompose.raku`).
- **Struct sizes (P8).**
  - A negative dimension is refused.
  - A struct larger than 2147483647 bytes is refused at compose.
  - The `[536870912]` case now has C's size (536870920), not 8. This differs from P8's testable,
    which said it "dies at compose": under Q3b (i) the bound is 2147483647, and that struct is
    under it.
- **Stubbed struct types (P9).** `nativesizeof`, `nativecast`, `.new` and a struct inlining an
  array of a stubbed struct now die with a message where they crashed with SIGSEGV.
- **Stubbed native types (P1).** Declaring a native type with another width after a struct or
  CArray laid out from its stub is refused at the declaration, with P6int's existing message.
- **Sizes of 1, 2 and 4 bits (P3).** `nativesizeof` of a 1-, 2- or 4-bit native type is 1 (it
  was 0), and `nativecast` to one reads 1 byte, not 8.
- **Variadic unsigned arguments (P5).** A variadic `%lu` argument from an unsigned box narrower
  than 64 bits arrives zero-extended: 255, not 18446744073709551615.
- **Native call sites (P6).** A second `nqp::buildnativecall` on a built site dies. Rakudo
  builds each site once ([read] `!setup` tests the handle under a lock), so Raku code is not
  affected; nqp's own test was. A string at a non-string parameter throws where it used to end
  the process (OB108; nqp only).
- **Precompiled files (P4, Q1g).**
  - A damaged row is refused with a "Serialization error" where it used to panic or read out of
    bounds.
  - A precompiled struct written by a fixed build carries its inlined arrays' dimensions;
    loaded by a fixed build, its views have the declared length.
  - Files go both ways between fixed and unfixed builds (section 2).

## 4. Rows before and after

[ran] Before is a run on kbe-c4, kbe-zz and kbe-a4 with today's programs (`kbe-rows.sh`); after is
a run on kbn-c4, kbn-zz and kbn-a4 (`kbn-rows.sh`). Both are in
`kb-nativecall-raw/fix/rows-before/` and `rows-after/`. The earlier baseline in the work directory
(kbn-* built at bc1d28c06) was taken while the fix programs were being renamed, so it is not used
here. Rows are compared case by case with `cmp-rows.py`, which masks addresses, PIDs and
temporary paths, and tabulated with `rows-table.py` (first differing line).

**nqp (`run.sh`).** 46 cases. 21 changed, the same 21 on kbn-c4 and kbn-zz under both settings,
and on kbn-a4 under ASan. After, the four ordinary outputs are byte-identical to each other.

| Case | exit | before (first differing line) | after |
|---|---|---|---|
| subbyte: sizeof: KB4_SUBBYTE=sizeof subbyte-members.nqp | 0 -> 0 | nativecallsizeof of a P6int type of 1 bits: 0 | nativecallsizeof of a P6int type of 1 bits: 1 |
| layout: CStruct: KB4_LATE=CStruct late-compose.nqp | 0 -> 0 | the type the layout was taken from is composed to 8 bits: accepted | the type the layout was taken from is composed to 8 bits: refused: MVMP6int: Type kb_late is already in use an |
| layout: CPPStruct: KB4_LATE=CPPStruct late-compose.nqp | 0 -> 0 | the type the layout was taken from is composed to 8 bits: accepted | the type the layout was taken from is composed to 8 bits: refused: MVMP6int: Type kb_late is already in use an |
| layout: CUnion: KB4_LATE=CUnion late-compose.nqp | 0 -> 0 | the type the layout was taken from is composed to 8 bits: accepted | the type the layout was taken from is composed to 8 bits: refused: MVMP6int: Type kb_late is already in use an |
| layout: CArray: KB4_LATE=CArray late-compose.nqp | 0 -> 0 | the type the layout was taken from is composed to 8 bits: accepted | the type the layout was taken from is composed to 8 bits: refused: MVMP6int: Type kb_late is already in use an |
| recompose: CArray other: KB4_RECOMPOSE=CArray KB4_SECOND=other recompo | 0 -> 0 | the second compose (other), 1 times: accepted 1, refused 0 | the second compose (other), 1 times: accepted 0, refused 1: CArray: Type KBCArray is already composed with ano |
| recompose: CArray fails: KB4_RECOMPOSE=CArray KB4_SECOND=fails recompo | 139 -> 0 | exit: 139 | after:  elements 1,2,3 |
| recompose: MultiDimArray other: KB4_RECOMPOSE=MultiDimArray KB4_SECOND | 0 -> 0 | the second compose (other), 1 times: accepted 1, refused 0 | the second compose (other), 1 times: accepted 0, refused 1: MultiDimArray: Type KBMultiDimArray is already com |
| recompose: NativeRef other: KB4_RECOMPOSE=NativeRef KB4_SECOND=other r | 0 -> 0 | the second compose (other), 1 times: accepted 1, refused 0 | the second compose (other), 1 times: accepted 0, refused 1: NativeRef: Type KBNativeRef is already composed wi |
| recompose: CStruct other: KB4_RECOMPOSE=CStruct KB4_SECOND=other recom | 0 -> 0 | the second compose (other), 1 times: accepted 1, refused 0 | the second compose (other), 1 times: accepted 0, refused 1: CStruct: Type KBCStruct is already composed |
| recompose: CStruct same: KB4_RECOMPOSE=CStruct KB4_SECOND=same recompo | 0 -> 0 | the second compose (same), 1 times: accepted 1, refused 0 | the second compose (same), 1 times: accepted 0, refused 1: CStruct: Type KBCStruct is already composed |
| recompose: CStruct fails: KB4_RECOMPOSE=CStruct KB4_SECOND=fails recom | 0 -> 0 | the second compose (fails), 1 times: accepted 0, refused 1: CStruct only supports native types that are a mult | the second compose (fails), 1 times: accepted 0, refused 1: CStruct: Type KBCStruct is already composed |
| recompose: CPPStruct other: KB4_RECOMPOSE=CPPStruct KB4_SECOND=other r | 0 -> 0 | the second compose (other), 1 times: accepted 1, refused 0 | the second compose (other), 1 times: accepted 0, refused 1: CPPStruct: Type KBCPPStruct is already composed |
| recompose: CPPStruct same: KB4_RECOMPOSE=CPPStruct KB4_SECOND=same rec | 0 -> 0 | the second compose (same), 1 times: accepted 1, refused 0 | the second compose (same), 1 times: accepted 0, refused 1: CPPStruct: Type KBCPPStruct is already composed |
| recompose: CPPStruct fails: KB4_RECOMPOSE=CPPStruct KB4_SECOND=fails r | 0 -> 0 | the second compose (fails), 1 times: accepted 0, refused 1: CPPStruct only supports native types that are a mu | the second compose (fails), 1 times: accepted 0, refused 1: CPPStruct: Type KBCPPStruct is already composed |
| recompose: CUnion other: KB4_RECOMPOSE=CUnion KB4_SECOND=other recompo | 0 -> 0 | the second compose (other), 1 times: accepted 1, refused 0 | the second compose (other), 1 times: accepted 0, refused 1: CUnion: Type KBCUnion is already composed |
| recompose: CUnion same: KB4_RECOMPOSE=CUnion KB4_SECOND=same recompose | 0 -> 0 | the second compose (same), 1 times: accepted 1, refused 0 | the second compose (same), 1 times: accepted 0, refused 1: CUnion: Type KBCUnion is already composed |
| recompose: CUnion fails: KB4_RECOMPOSE=CUnion KB4_SECOND=fails recompo | 0 -> 0 | the second compose (fails), 1 times: accepted 0, refused 1: CUnion only supports native types that are a multi | the second compose (fails), 1 times: accepted 0, refused 1: CUnion: Type KBCUnion is already composed |
| dimensions: CStruct opaque: KB4_DIMENSIONS_REPR=CStruct KB4_DIMENSIONS | 0 -> 0 | CStruct, dimensions opaque: composed, size 8 (16 with three elements inline, 8 with one) | CStruct, dimensions opaque: refused: This type (KBHolder) does not support elems |
| dimensions: CPPStruct opaque: KB4_DIMENSIONS_REPR=CPPStruct KB4_DIMENS | 0 -> 0 | CPPStruct, dimensions opaque: composed, size 8 (16 with three elements inline, 8 with one) | CPPStruct, dimensions opaque: refused: This type (KBHolder) does not support elems |
| rows: damage count-negative, then use the type:  use-struct.nqp | 1 -> 1 | MoarVM panic: Memory allocation failed; could not allocate 18446744073709551612 bytes | Serialization error: CStruct's number of attributes out of range (-1). |

In the ASan run before, `recompose: CArray fails` reported an ASan error; after, no nqp case
reports one.

**The `leaks` rows (OB57)** under `KB4_LEAK_ASAN_OPTIONS=detect_leaks=1`, `--full-cleanup`
(`rows-after/leaks-*.txt`):

| Case | kbe-a4 | kbn-a4 |
|---|---|---|
| setdimensions-twice | 32 bytes in 1 allocation, exit 1 | no leak, exit 0 |
| clone-multidim | 16 bytes in 1 allocation, exit 1 | no leak, exit 0 |
| build-twice | 22 bytes in 6 allocations, exit 1 | no leak, exit 0 |

**Raku (`fix/run-fix.sh`).** 85 cases. 63 changed on kbn-zz with spesh, and the same 63 on
kbn-c4 with spesh. Without spesh 60 changed, on both: the three `big-offset` cases at pads 40000
and 70000 do not change there, because they were right before without spesh (OB92 is the
specialiser's).

| Case | exit | before (first differing line) | after |
|---|---|---|---|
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

`has-array-construct.raku` differs only by its address on kbn-c4 against kbn-zz; no other case
differs between the four after outputs except the three `big-offset` cases between the settings.

**Raku under ASan (kbn-a4, spesh).** 70 cases changed: the 63, plus 7 whose only change is that
an ASan report is gone (`inline-array-zero`, `inline-small-array-new`, `inline-union-bind`,
`nativecast-subbyte-p6int`, `nativecast-subbyte`) or its size changed (`precomp-native`,
`variadic-throw`). Cases with an AddressSanitizer or LeakSanitizer report: 30 before, 2 after:
- `precomp-native` (LeakSanitizer): 3,608 bytes in 68 allocations before, 3,594 in 65 after
  (section 6, OB150);
- `variadic-throw` (LeakSanitizer): 41,800 bytes in 10 allocations, the same before and after.
  This task did not touch it.

Rows that still exit non-zero after, and why: the refusals this task adds (`carray-negative-index`,
`inline-array-negative`, `inline-bind-alias`, `inline-bind-wider`, `inline-layout` and
`inline-members` CUnion/CArray, which hold a CUnion with an inlined array, `inline-struct-array`,
`rr-inline-array-view-bounds`, `second-inline-array-index-three`, `stub-native-member`, the four
`stub-struct-*`); `stub-native-p6opaque` (refused before too, by Task 1);
`second-carray-union-elements` (both cases exit 1 before and after, in Rakudo's
`NativeCall::Types`).

## 5. Suites

All runs [ran] at 6c60d4c6e; outputs in `kb-nativecall-raw/fix/suites/`.

| Suite | kbn-zz | kbn-a4 (ASan, kba-zz's runners) |
|---|---|---|
| Rakudo `t/04-nativecall`, all 31 files, 518 tests (`suite.sh`) | 02-simple-args.t tests 17-18 fail (OB15a, known); all else passes | the same; no ASan report |
| nqp `t/nativecall` (01-basic.t, with the nqp commit) | passes, 3 tests | passes, 3 tests |
| unit stage (`pb-evidence-raw/task7/unit.sh`, run directly so that nothing is written under `pb/kb5`) | test-default, test-vmarray, test-none: exit 0 each, 339/351 tests passed (12 skipped), repr-test 161/161, shim-test 13/13; `zig fmt --check` exit 0 (`unit/`) | (not per prefix) |

`suite.sh` copies Rakudo's `lib/` and `t/packages/` and sets RAKULIB to the copy of `lib/`.
Without that, 00-misc.t's precompilation test runs a subprocess that cannot find NativeCall. An
earlier run, made before the script set RAKULIB, failed that test for that reason only.

nqp's `01-basic.t` without its change fails on kbn-zz: the second build of `$printf` is refused
("Native call site for symbol 'printf' is already built and cannot be built again").

The P6 probe (a throwaway nqp program on kbn-zz, not kept):
- a second build of a built `printf` site printed "second: Native call site for symbol 'printf'
  is already built and cannot be built again", and the site still called printf afterwards;
- a build with 40,000 arguments printed "big: Native call cannot have more than 32767 arguments
  (got 40000)", and the site stayed unbuilt (`d built: 0`).

## 6. What I am unsure about

- **P6's leak testable is not met.** Under LeakSanitizer on kbn-a4, `precomp-native.raku` still
  reports one body's three blocks from NativeCall.c's reader: `sym_name` (4 bytes), `arg_types`
  (2) and `arg_info` (8), 3,594 bytes in 65 allocations in all (3,608 in 68 before). P6 freed the
  blocks a build over a read body leaked; these three come from a body that is read and then
  neither built over nor freed. Not investigated further: a guess is a second read into the same
  body, or a body read and never collected before exit. Open; a register entry is proposed in
  section 7.
- **Q1g, the end of a file.** A file's last row is followed by padding (1 to 7 bytes, zeros).
  When an old file's last row is a struct with N inlined arrays and the padding is at least N
  bytes, the reader takes the zeros as a tail of dimensions 0, and those views become unchecked
  rather than taking the room's length. Too few bytes is no tail. Writing dimension + 1 (0 then
  meaning "no tail") would separate the two cases; I did not do it because the ruling says one
  integer per array holding the dimension. A question for the owner.
- **Q1g, the room.** A tail dimension is bounded by the room, the next attribute's offset (or
  the struct size) minus the array's offset, divided by the element size of the array type read
  from its row. An inlined array whose CArray type has no REPR data when the row is read gets no
  bound, and no tail is read for that row.
- **P4, an inlined struct member whose type is not a struct REPR.** This is refused with "...
  inlines a type that is not composed.", the nearest text in section 4; section 4 has no text
  for a member of the wrong REPR.
- **P4 and the unit tests.** I wrote no unit test for the readers or for the OB103 slot and hint
  bound (the brief's form of e8c4fe554). The damaged-row tests are the nqp `rows` cases (three
  damages: none, a negative count, a reference that throws). The other refusals of section 4,
  the OB103 refusal and the hint bound have not been run.
- **P2 and NativeRef.** The proposal's "three zeros install nothing" is done in the reader. A
  repossessed NativeRef STable with a layout and a row of three zeros is now "the row holds none"
  and is refused by `repossessed_layout_differs`; the census saw no such row.
- **P8, compose throws.** A throw from `MVM_repr_elems` inside compose (the dimensions object is
  no positional, the opaque row) leaves the gen2 allocation flag set and the REPR data allocated,
  as every other throw inside `compute_allocation_strategy` did before. Only the P8 throws free
  and clear.
- **OB107 beyond CUnion.** CStruct's compose also stored a native member's STable without a
  barrier; it now uses `MVM_ASSIGN_REF` too (the same commit). CPPStruct already did.
- **P6, the telemetry interval.** The build now starts its telemetry interval after the checks,
  so a refused build starts none. Before, a throw left the interval open.
- **The libffi files.** `nativecall_libffi.c` (Q7h) and the `HAVE_LIBFFI` arms of the build and
  the NativeCall reader were not compiled: no prefix here builds with libffi.

## 7. Register notes

For the register's keeper; the register itself is not edited here.

| Entry | State after this task |
|---|---|
| OB34 | fixed (8faa5b78e) |
| OB39 | fixed for the native-call REPRs, at compose and in the readers (421911eac, 09c79e33e) |
| OB41 | not touched by a commit of this task |
| OB48 | fixed: the seven readers check before they allocate (09c79e33e) |
| OB55 | the native-call part fixed (09c79e33e) |
| OB57 | the build part and MultiDimArray's two frees fixed (24ae5d051); the read-body leak of `precomp-native.raku` remains (OB150) |
| OB58, OB85 | fixed (0ab69ded5) |
| OB59 | fixed for the struct readers (09c79e33e) |
| OB83 | fixed, Q2 (a) (2995079a3) |
| OB84, OB86, OB87 | fixed (d3d614cb2) |
| OB88 | fixed (a595383fe) |
| OB89 | fixed (f6f736a15) |
| OB91 | fixed (fd5f357a6) |
| OB92 | fixed with the bound 32767 (81ef08fa6); 65535 once the JIT reads the operand unsigned (OB63, Task 5) |
| OB93 | fixed (d3d614cb2) |
| OB96 | fixed (49d8db74c) |
| OB101, OB104 | fixed (bc2251242) |
| OB102 | fixed (32c2c3a77) |
| OB103 | fixed, no program run against it (4383f9474) |
| OB106 | fixed (4ae04dde9) |
| OB107 | fixed (e44dc7859) |
| OB108 | fixed (b977cdeca) |
| OB90, OB94, OB95, OB97-OB100, OB105, OB109 | not touched by a commit of this task |

New entries proposed:
- **OB150.** Under LeakSanitizer, `precomp-native.raku` leaks the three blocks the NativeCall
  reader allocates for one body (`sym_name`, `arg_types`, `arg_info`) after P6. The cause is not
  found (section 6).
- **OB151.** The last STable row of a serialized file is followed by up to 7 bytes of padding, so
  a row's end is not always the next row's start. This matters only to a reader of a row's tail
  (Q1g (i-b)): it reads zeros there as dimensions 0 (section 6).

## 8. Runs for the evidence job

This task did not run the following; the evidence job should.

- The full suites: nqp's `make test` and Rakudo's `make test` on kbn-c4 and kbn-zz, and on a
  Debug build. The new texts should be counted in the logs, in particular "is already composed"
  (P2), "must compose ... before" (P9), "Serialization error: ..." (P4) and "already built"
  (P6).
- nqp and Rakudo built and tested on an ASan prefix with leak detection on
  (`KBA_TEST_MEMORY`).
- The spectest A/B against the latest roast (fetch and detach origin/master, record the
  commit).
- `diff.sh --programs=all` for c4 against zz and for base against each.
- valgrind (in podman) on the fix programs, for the refresh (`fix-refresh.raku`) and the views
  (`fix-inline-members.raku`, `fix-inline-rules.raku`).
- The census rerun with the events of section 7 of the proposal, among them `ARRAY_ROOM`,
  `COMPOSE` and the build states; the struct rows' counts set against P4's bounds.
- Instruction counts for the paths this task made longer:
  - the refresh after a native call with a struct argument (work list, entered set);
  - a struct's compose (the dimension check, 64-bit sizes, the used marks);
  - the two-pass readers, on loading the setting and NativeCall;
  - `try_get_slot`'s bound in `get_attribute` and `bind_attribute`.
- The KB4 nqp `leaks` rows under `KB4_LEAK_ASAN_OPTIONS=detect_leaks=1` on kbn-a4 against
  kbe-a4. Run here on kbn-a4 and kbe-a4 (section 4); still to be run in the evidence job's own form.
- The damaged-row twins for CArray, MultiDimArray, NativeRef and NativeCall (P4's testable),
  which do not exist yet, and a row for each refusal text of section 4.
- Zig unit tests in the form of e8c4fe554 for `try_get_slot` and the readers, if wanted. The
  native-call REPRs are C in every build, so `zig build test` exercises them only through the
  shim.

## 9. After the review

The fix wave after the review of the fix (`kb-reviews.md`, "Task 4, the fix, reviewed 2026-12-09":
I1, m1-m6), with the owner's ruling E5 added by the controller.

```
Date:      2026-12-09
Branch:    zig-known-bugs (MoarVM), from c1e98b539
Builds:    <MoarVM>/.superpowers/pb/  kbm-c4 kbm-zz kbm-a4, all three at eff2c4952 (the last C commit)
           c4: -Dzig-reprs=false, zz: the default, a4: -Dzig-reprs=false -Dasan=true
           run only: kbe-zz (before Task 4), kbn-zz and kbn-a4 (Task 4, 6c60d4c6e)
Raw files: kb-nativecall-raw/fix-wave/ (kbm-run.sh and suite.sh; outputs, <home> for the home
           directory; unit-dev/ holds the `zig build unit-test` runs before and after each item,
           e.g. unit-m1-before.log and unit-m1.log; unit-before.log is item 1's before),
           ob-repro/KB4-nativecall/fix-wave/ob151-sc-rows.sh
```

### 9.1 Per item

| # | Item | Commit | Test | Fails before? |
|---|---|---|---|---|
| 1 | I1, OB151: the padding after a last row written without a tail | 7baac6c47 | unit (`nativecall_rows_test.zig`, a new file of repr-test): a row without a tail followed by 0-7 zero bytes loads with no dimensions, and with a tail with its dimensions; an integer of the tail that would end past the row's end is no tail. Row: `fix-wave/ob151-sc-rows.sh` (the review's `sc-tail.nqp` pair) | yes: "Read past end of serialization data buffer" at pad 1; the cut integer read as dimension 200. The row: kbn-zz refuses pads 0, 2, 3, 4, 6, 7 of kbe-zz's files; kbm-zz loads them all |
| 2 | m1: the first pass allocated its arrays | fd7cd09f2 | unit: rows of 8,000 attributes throwing at the last attribute's reference, at its offset, at a read past the end, at an initialize slot and at a dimension leave no block. Rows: nqp `rows` case `second-member-ref-throw` under LeakSanitizer | yes: 128 KiB left (unit); 48 bytes at nativecall.c 760/761 on kbn-a4 (row), none on kbm-a4 |
| 3 | m2: `case 64: default:` in the P6opaque arm of the cast | af27d16a8 | unit: a cast to a box whose integer spec is 24 bits (signed and unsigned) is "Internal error: unhandled target type" | yes: the 8 bytes were read and boxed (the box then refused: "P6opaque: must compose  before allocating") |
| 4 | m3: an inlined array of no element size | 0915c55d7 | unit: a tail 4, 2 over an uncomposed array type and a composed one gives no dimensions; both composed give 4, 2 | yes: dimensions -1, 4 |
| 5 | the missing tests: P4's texts, the twins, OB103 | 3ed479aca (tests only) | unit: each of P4's struct texts once (27 rows, plus CPPStruct's and CUnion's names and a CUnion row whose offsets go down); CArray (7), MultiDimArray (3), NativeRef (6), NativeCall body (9); OB103 for the three struct REPRs. nqp `rows`: 10 more one-number damages of `KBStructA.moarvm` (`struct-row.py`) | OB103: yes, with 4383f9474 reverted ("CStruct: invalid native get of object attribute": the hint 2 was taken as a slot). The text rows: not run before (the texts came with 09c79e33e) |
| 6 | m6: `fix/q1g/q1g.sh` wrote into Rakudo's `lib/.precomp` | traces | `q1g.sh` copies NativeCall into its work directory, as `run-raku.sh` does; the run checks `lib/.precomp` before and after: unchanged | not run before (the review saw the directory) |
| E5 | the owner's ruling: an empty slot's refusal names a context without a description `<unknown>` | eff2c4952 | E1's unit test (`serialization_demand_test.zig`), its three rows without a description | yes: they printed the handle |

What changed in the reader (`MVM_nativecall_deserialize_struct_repr_data`), [read]:
- The first pass allocates nothing. It keeps two counts: the inlined arrays, and whether one of
  them has a type without an element size (m3: then the row has no tail).
- The tail is measured in the first pass (`tail_integer_length`: an integer counts only when it ends
  at or before the row's end, `min(stables_row_end, the end of the buffer)`, and its first byte does
  not start the 9-byte form) and read in the second.
- The two checks that need the tables run after the second pass on the complete block, which is
  freed before the throw (`free_read_struct_repr_data`): an initialize slot naming an attribute
  without an STable, and a dimension outside its array's room (compared as the 64-bit value read;
  the first such is refused).
- P1's marks of the members' types come after those checks, so a refused row marks nothing.
- One order changes, for a row with more than one damage only: every initialize slot is checked
  for its range before any is checked for its STable.

m2: only the two integer switches of the P6opaque arm changed; P6int's arm already had the
default. The num switches of the P6opaque and P6num arms still read 8 bytes in `default` (P3 named
the integer switches; P6num's compose accepts 32 and 64 only).

The section 6 bullet "Q1g, the end of a file" is wrong, as the review found: padding was not read
as dimensions 0 but ran the read past the end (I1). Now padding is no tail. The bullet "Q1g, the
room" is now true of the code (m3).

### 9.2 Rows

[ran] `kb-nativecall-raw/fix-wave/kbm-run.sh`, compared case by case with the kept outputs of
`kb-nativecall-raw/fix/rows-after/` by `fix/cmp-rows.py`.

| Rows | Prefixes | Against the kept | Changed |
|---|---|---|---|
| nqp `run.sh`, spesh and nospesh | kbm-c4, kbm-zz (kept: kbn-c4, kbn-zz) | 46 cases kept, 57 now | 0 changed; 11 new (the `rows` damages below) |
| nqp `run.sh` under ASan, leaks off | kbm-a4 (kept: kbn-a4) | the same | 0 changed; the same 11 new |
| nqp `rows` under ASan with `detect_leaks=1` | kbm-a4 and kbn-a4 | (new) | kbn-a4: `second-member-ref-throw` leaks 48 bytes in 2 allocations (nativecall.c 760, 761), both settings; kbm-a4: no case reports a leak |
| nqp `leaks` (`KB4_LEAK_ASAN_OPTIONS=detect_leaks=1`) | kbm-a4 | as section 4 | the three exit 0, no leak |
| Raku `fix/run-fix.sh`, spesh and nospesh | kbm-c4, kbm-zz (kept: kbn-c4, kbn-zz) | 85 cases | 0 changed |
| Raku under ASan, leaks off as Task 4 ran it | kbm-a4 (kept: kbn-a4) | 85 cases | 1 changed: `variadic-throw` with `detect_leaks=1`, where LeakSanitizer now calls one 8,352-byte block of the same leak "indirect" and not "direct"; the total is the same, 41,800 bytes in 10 allocations (OB90). Not an intended change; the order of a leak report |
| Raku under ASan with `detect_leaks=1` for every case | kbm-a4 and kbn-a4 | (new) | the same 7 cases report leaks on both: `embedded-after-call` (CUnion.c 406), `fix-inline-rules` and both `second-inline-struct-pointer-owner` (CStruct.c 524: OB99), `precomp-native` (OB150, 3,594 bytes both), `variadic-throw` (OB90), `fix-dimensions` (6 bytes, CArray.c 153, below). 3 differ only in the number of struct blocks left (OB99: how many the collector had freed) |
| `fix-wave/ob151-sc-rows.sh` | written by kbe-zz, kbm-zz; read by kbe-zz, kbn-zz, kbm-zz | (new) | kbm-zz loads every file of both writers with elems 3; kbn-zz refuses kbe-zz's pads 0, 2, 3, 4, 6, 7 ("Read past end of serialization data buffer"), as in the review |
| `fix/q1g/q1g.sh`, four pairs | kbm-zz, kbe-zz | as section 2's table | the same lengths as there (3 and 5; 0 and 0; 4 and 8; 0 and 0); Rakudo's `lib/.precomp` unchanged |
| KB2 `run-part2.sh` `fresh` (E5) | kbm-c4, kbm-zz | `kb-ewave-raw/rows/kb2-part2` (kbe-c4, kbe-zz) | the text names the context `'<unknown>'` where it named `'kbp2-a-context-that-was-never-read'`, in all four (prefix, setting) pairs; nothing else in the row changes |

The nqp `rows` damages, each refused on kbm-c4, kbm-zz and kbm-a4 under both settings with
exit 1 (`struct-row.py` modes; KBStructA is `int32 $!a, int32 $!b, str $!c`):

| Damage | Text |
|---|---|
| second-member-ref-throw | Serialization Error: Unimplemented case of read_ref |
| struct-size-negative | Serialization error: CStruct's struct size out of range (-1 bytes). |
| align-negative | Serialization error: CStruct's struct alignment out of range (-1). |
| child-count-negative | Serialization error: CStruct's number of child objects out of range (-1). |
| child-count-short | Serialization error: CStruct's number of child objects (0) is not the number its attributes need (1). |
| kind-unknown | Serialization error: CStruct's attribute 2 has an unknown kind (7). |
| inlined-string | Serialization error: CStruct's attribute 2 is marked inlined with a kind that cannot be (4). |
| child-slot | Serialization error: CStruct's attribute 2 has child object slot 1 where slot 0 is expected. |
| width | Serialization error: CStruct's attribute 0 has a width that is not its type's (16 bits). |
| offset-outside | Serialization error: CStruct's attribute 1 lies outside the struct (offset 100, struct size 16). |
| offset-before | Serialization error: CStruct's attribute 2 lies before the attribute before it (offset 2 after 4). |

The texts a one-number change of that file cannot reach (the number of classes and of initialize
slots, an initialize slot, a dimension, an inlined type not composed, a flattened number without
an STable) and those of the four other readers are reached by the unit tests only. No damaged file
of a CArray, MultiDimArray, NativeRef or NativeCall row was made: their rows in a compiled unit
would need a parser of their own in `struct-row.py`'s form, and the unit test writes each damage
directly.

### 9.3 Suites and unit

| Run | kbm-zz | kbm-a4 (kba-zz's runners) |
|---|---|---|
| Rakudo `t/04-nativecall`, 31 files, 518 tests (`fix-wave/suite.sh`) | 02-simple-args.t 17-18 fail (OB15a, known); all else passes | leaks off (as Task 4): the same, no ASan report. Leaks on: 00-misc.t (1 failed: a subprocess's output holds the report), 02-simple-args.t 17-18, and 06-struct.t, 07-writebarrier.t, 08-callbacks.t, 26-varargs.t exit 1 with no test failed; kbn-a4 with leaks on gives the same six |
| nqp `t/nativecall/01-basic.t` | passes, 3 tests | passes, 3 tests |
| unit stage (`pb-evidence-raw/task7/unit.sh`, run directly, output dir `fix-wave/unit/`) | test-default, test-vmarray, test-none at eff2c4952: exit 0 each, 350/362 tests passed (12 skipped), repr-test 172/172 (162 at c1e98b539: 10 new tests of the native-call readers, the cast and OB103 in `nativecall_rows_test.zig`), shim-test 13/13; `zig fmt --check` exit 0 | (not per prefix) |

### 9.4 Register notes

For the register's keeper; the register itself is not edited here.

| Entry | State |
|---|---|
| OB151 | fixed (7baac6c47). The text to correct, as the review says: a load failure ("Read past end of serialization data buffer"), not dimensions 0 |
| OB48, OB55 (the native-call part) | the struct reader's first pass now allocates nothing (fd7cd09f2): a throw after the first attribute leaked 48 bytes before (m1) |
| OB83, P3 | the P6opaque integer arms' default is the internal error (af27d16a8) |
| OB103 | a unit test now runs against it (3ed479aca) |
| E1 / E5 | the empty-slot texts name a context without a description `<unknown>` (eff2c4952) |

New entry proposed (which row is a bug is the owner's ruling):
- **OB160.** A string element of a managed CArray that a bind overwrites is not freed. [ran] With
  leaks on, `fix-dimensions.raku` leaks 6 bytes allocated at CArray.c 153 (`copy_to`, Q7e's copy of
  the clone's strings): check 14 binds `'gamma'` at index 0 of the clone, and the copy of
  `'alpha'` is not freed. The same on kbn-a4. [read] `bind_pos` stores the new string through
  `bind_wrapper_and_ptr` and frees nothing; so the same should hold for any managed array, not only
  a clone (not run). Near OB109, which names the unmanaged case.

### 9.5 What I am unsure about

- **The 9-byte form as "no tail".** A sound writer writes a dimension of at most 2^31-1, so never
  the 9-byte form; a damaged tail that uses it is now "no tail" (the views take the room) instead of
  a refusal. That trades a refusal for a quiet fallback on a damaged file; the review proposed it.
- **The order of two refusals.** A row with an initialize slot out of range after one without an
  STable is now refused for the range; before, for the STable. Only a row with two damages sees it.
- **m2 and the num switches.** Left as they were (section 9.1).
- **Leaks on in the Raku rows and the a4 suite.** Task 4 ran them with leaks off; I ran both and
  compared with kbn-a4 rather than with a kept output. The leak reports are the same cases on both
  (OB90, OB99, OB150 and OB160); their sizes vary with the collector for OB99.
- **No damaged files for the four other readers** (section 9.2); the unit tests are the only runs of
  their texts.
- **libffi** was not compiled, as in Task 4.
