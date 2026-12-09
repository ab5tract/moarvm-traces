# The native-call REPRs and nativecall.c: a proposal (Step 0 of Task 4), revised after the review

This is the proposal for the known defects of the five native-call REPRs
(CStruct, CPPStruct, CUnion, CArray, MultiDimArray), of NativeRef and the
NativeCall REPR, and of `src/core/nativecall.c`, at the tip of
`zig-known-bugs` (code at 240095695). Nothing under `src/` is changed in
this step; the code is the owner's to rule on. The form is that of
`kb-p6opaque-proposal.md`.

It is the second version. The first (traces `2bb6db7`) was reviewed on
2026-12-09 (`kb-reviews.md`, "Task 4, the proposal before the owner's
rulings": two Critical, six Important, eight Minor). Section 0 says what
became of each finding; a section that changed is marked **(revised after
the review)**, a new one **(new)**.

Every statement is marked **[run]** (a run showed it) or **[read]** (the code
says it). Line numbers are those of 240095695. The runs are on the kb5
prefixes, the specialiser on (`spesh`) and off (`nospesh`): the ordinary C
control `kb5-c4` (`-Dzig-reprs=false`), the default build `kb5-zz`, and the
AddressSanitizer builds `kb5-a4` and `kb5-az` (with `kba-zz`'s runners). All
are dyncall builds; nothing here was run on a libffi build. The programs are
under `ob-repro/KB4-nativecall/` with `run.sh` (nqp) and `run-raku.sh`
(Raku); the kept outputs are under `kb-nativecall-raw/`: `repro/`,
`repro-asan/`, `repro-raku/`, `repro-raku-asan/` (the first version's, left
as they were) and `repro-raku-revised/` (`kb5-zz`, `kb5-c4`, both settings),
`repro-raku-asan-revised/` (`kb5-a4`, `kb5-az`, `spesh` only) for this one.
A run named below without a directory is in the two `-revised` directories.
`kb5-zz` and `kb5-c4` agree on every row but for addresses [run].

One thing about the AddressSanitizer evidence: on `kb5-az` the P6int
functions are the Zig ones, which that build does not instrument, so an
element read or written through them is not checked there. OB91 shows it:
`kb5-az` reports nothing, `kb5-a4` reports the read [run]. Where a row
matters for memory safety I name the prefix that showed it.

## 0. What became of each finding of the review (new)

| # | Finding | Taken or refuted | Where, and the evidence |
|---|---|---|---|
| C1 | CStruct's `bind_attribute` has an inlined arm for CStruct members only; CPPStruct and CUnion have none | **taken**, and found wider | 2.11, P7. All twelve combinations of outer REPR and inlined kind were run (`inline-members.raku`): the member's bytes are in the member in one of the twelve. The free and the realloc of the interior pointer, which the review read, were run: `has-array-collect.raku` and `has-array-grow.raku` abort ordinary builds (exit 134) |
| C2 | P7 as proposed does not close OB84: the bound value is re-pointed | **taken** | P7 is now copy semantics: the bytes are copied, the value is never re-pointed, the member answers a view. The old Q5 is replaced (Q1) |
| I1 | OB39 is reachable from Raku by a stubbed native type; P1 then refuses the declaration | **taken** | 2.1, P1, Q5. The same order of declarations with an ordinary class is already refused since Task 1, with the text P1 would give (`stub-native-p6opaque.raku` [run]) |
| I2 | `nativesizeof` and `nativecast` dereference the REPR data of a struct type that is not composed | **taken**, and found wider | 2.12, P9. Two more sites by run: making an object of such a type (CStruct.c 426) and composing a struct that inlines an array of one (CStruct.c 244) |
| I3 | An inlined array's width is 32-bit arithmetic on an unchecked dimension | **taken** | 2.13, P8, Q3. Dimension 0 run too; "what holds a struct's size" answered (2.13), which found OB92 |
| I4 | Free-and-rebuild of a built native-call body is neither safe nor without a behaviour change | **taken**; one fact added | 2.8, P6, Q4. Added by run: Rakudo does build over a body that was read from a precompiled module (`precomp-native.raku`), so "the only rebuild known is nqp's test" needed that state told apart |
| I5 | The census does not count what section 7 says | **taken** | Section 7. Written again (ten files, every event the fixes rest on, per process, appended, with the command line), built once and checked against what test files visibly do |
| I6 | P4 does not make the readers sound | **taken**, each of (a) to (e) | 2.9, P4. Two passes on P6opaque's model; every number of each row; the NativeCall reader added; 2.9's MultiDimArray corrected |
| m1 | P5 changes a signed box and P6bigint too | **taken** | P5: `_ulong` and `_ulonglong` only, the getter chosen by the box's signedness |
| m2 | Marks on inlined struct types change nothing; marks survive a failed compose | **taken** | P1: no mark on a struct-kind member; marks are made after the last check of the compose |
| m3 | Testing `slots.any` first still leaks in the race | **taken** | P6: the free on the failed compare-and-set; no early test |
| m4 | "Identical" is not defined | **taken** | P2: the comparison of `repossessed_layout_differs`, as one function that both call |
| m5 | Both arms of the cast; `nativesizeof` belongs with the cast | **taken** | 2.10 (the P6int arm run), P3, Q2 |
| m6 | A throwing native call leaks its call VM (OB90) | **taken as a finding, reproduced**; proposed out of Task 4 | 2.14: `variadic-throw.raku` under LeakSanitizer. No one-line fix exists (Q7) |
| m7 | A negative index into a managed CArray (OB91) | **taken**; proposed into Task 4 | 2.14: the read is reported on `kb5-a4`. One line in each of two functions (Q7) |
| m8 | The OB84 reproduction was not kept | **taken** | `raku/inline-bind-wider.raku`; its output on `kb5-az`, `kb5-a4`: WRITE of size 40 at CStruct.c:640 |

Nothing of the review is refuted. Two statements of it are made more exact:
"the only rebuild known is nqp's `01-basic.t`" (I4; Rakudo builds over a
*read* body, which is not a built one), and "kb5-az reported nothing" for
OB91 (m7; that build cannot see the read).

## 1. In short (revised after the review)

Reproduced by a run: OB39, now from plain Raku; OB58 and OB85; OB48; OB34;
D12; OB57's three leaks; OB83 in both arms of the cast; OB84, OB86, OB87
(the inlined members); OB88 at four sites; OB89; OB90; OB91; row 8; and six
things the revision found (OB92 on, section 6).

Confirmed by reading, with the reason no run shows it: OB55 and OB59 (the
readers; a run needs a hand-built serialization context whose object is in
the nursery of the loading process), and the NativeCall REPR's reader.

The centre of the revision is what an inlined (`HAS`) member is. Today it is
three different things in the three struct REPRs and for the four kinds, and
in one combination of twelve do the member's bytes hold the member [run].
Constructing a struct with an inlined array in Raku and dropping it aborts
an ordinary build when the collector runs [run]. The proposal is one rule
(P7): the member's room holds the member's bytes; a get answers a view of
the room; a bind copies bytes into the room and leaves the value alone.

Struck as registered: OB41's "a member of 1, 2 or 4 bits gets no room", in
those words only (2.5). What is real of it for the struct REPRs is OB89.

## 2. Each entry at the tip

| Entry | REPR / file | At the tip | Raku reach |
|---|---|---|---|
| OB39 | CStruct, CPPStruct, CUnion, CArray, MultiDimArray compose and readers; NativeRef compose | **reproduced** [run]: a type composed to 8 bits after a struct or array laid storage out from it at 64 is accepted; the values are then wrong | **yes** (revised): a native type stubbed with `{...}`, used as a member, then declared (`stub-native-member.raku`) |
| OB58, OB85 | the six composes | **reproduced** [run]: a second compose with another layout is accepted by all six; a second compose CArray refuses nulls the REPR data and the existing array segfaults | yes, CArray: `Metamodel::Primitives.compose_type` [run] |
| OB48 | CStruct, CPPStruct, CUnion `deserialize_repr_data` | **reproduced** [run]: an unchecked count asks for ~2^64 bytes; a read that throws leaks the blocks | a damaged `.moarvm` |
| OB34 | nativecall.c unmarshal | **reproduced** [run]: a uint8 box of 255 passed variadically as `%lu` prints 18446744073709551615 | yes [run] |
| OB41 (member) | the three struct composes | a member of 1, 2 or 4 bits is **refused** [run]; a member can still get no room through an inlined array's dimension (OB89) | n/a |
| D12 | `MVM_nativecall_sizeof` | **reproduced** [run]: 0 for a type of 1, 2 or 4 bits | yes [run] |
| row 8 | CStruct, CPPStruct compose | **reproduced** [run]: the `dimensions` object's REPR data is read as P6opaque's | only through a hand-built attribute hash |
| OB57 | MultiDimArray, nativecall.c | **reproduced** [run]: three leaks; the third also on every load of a precompiled module whose native sub was called while it was compiled [run] | yes [run] |
| OB55, OB59 | the readers of CArray, MultiDimArray and the structs | **read** | a damaged `.moarvm` |
| OB83 | `nativecall_cast`, both arms | **reproduced** [run]: READ of size 8 past a one-byte source at 696 and at 755 | yes [run] |
| OB84, OB86, OB87 | `bind_attribute` and `get_attribute` of the three struct REPRs | **reproduced** [run]: 2.11 | yes: every struct with a `HAS` array made by `.new` [run] |
| OB88 | nativecall.c, the structs' `initialize`, CStruct compose | **reproduced** [run]: NULL dereference at four sites | yes: a struct stubbed with `{...}` and a `BEGIN` block [run] |
| OB89 | the struct composes | **reproduced** [run]: negative and wrapping dimensions | yes [run] |
| OB90 | nativecall_dyncall.c | **reproduced** [run] under LeakSanitizer | yes [run] |
| OB91 | CArray `at_pos`, `bind_pos` | **reproduced** [run]: READ of size 8 before the block on `kb5-a4` | yes [run] |

### 2.1 OB39: storage laid out from a type whose composition is not fixed (revised after the review)

[run] `layout/late-compose.nqp` (`repro/`): a P6int type left uncomposed,
used as the element of a CArray or a flattened member of a struct (which
lays out 8 bytes from its default spec), then composed to 8 bits, is
accepted; the member then reads `a=8` where it held 72623859790382856.

[run] From Raku, `stub-native-member.raku` (the review's): `my native byte8
is repr('P6int') is Int {...}`, a CStruct `{ has byte8 $.m; has int8 $.after
}`, then `my native byte8 is nativesize(8) { }`: `nativesizeof` is 16 where C
gives 2, and 300 stored reads back 44. `NativeHOW.compose` composes the REPR
only at the full declaration (`src/Raku/Metamodel/NativeHOW.nqp` 27-54
[read]). The first version's "Raku reach: none" was wrong.

[run] The same order with an ordinary class in place of the CStruct
(`stub-native-p6opaque.raku`) is refused at compile time since Task 1:
"MVMP6int: Type byte8 is already in use and cannot be composed with another
width or signedness", at the line of the full declaration. That is the
refusal P1 brings to the struct, word for word.

[read] The sites that take a width from another type's spec:
- the three struct composes, a flattened int or num member
  (`flattened_stables[i] = STABLE(type)`, CStruct.c 184-204 and the twins);
- CArray compose, the element type when its kind is numeric (CArray.c
  33-52);
- MultiDimArray compose and reader, the element type when the slot kind is
  taken from its spec (`spec_to_repr_data`, MultiDimArray.c 72, 457-459);
- NativeRef compose, the referent type (NativeRef.c 96-143).
An inlined array's room is the array type's `elem_size` times the dimension:
the array type took the width, and its compose is the one that marks. An
inlined struct member takes `struct_size` from a struct type, whose compose
never reads the mark (m2).

### 2.2 OB58 and OB85: a second compose

As the first version, by the kept runs (`recompose/recompose.nqp`,
`repro/`): `KB4_SECOND=other` is accepted by all six; `same` is accepted;
`fails` on CArray exits 139, because CArray's compose stores the new REPR
data pointer at 31 before its checks and, refusing, frees it and stores NULL
(37-38). The other five leak the old block when they overwrite the pointer.
From Raku: `raku/carray-recompose.raku` [run].

[read] No HOW of nqp or Rakudo composes a REPR twice (the review checked the
guards: `$!composed_repr`, `is_composed`, `$!repr_composed`, `$!composed`).
A second compose is reachable through `Metamodel::Primitives.compose_type`
and `nqp::composetype` only.

[read] (m4) `serialization.c`'s `repossessed_layout_differs` (2632-2700) has
the comparison for every one of these REPRs: CArray `elem_kind`,
`elem_size`, `elem_type` by identity; MultiDimArray `num_dimensions`,
`slot_type`, `elem_size`; NativeRef `primitive_type`, `ref_kind`,
`is_unsigned`; the structs through `cstruct_layout_differs` and its twins.
It is `static` and takes two STables; a compose has one STable and a new
block.

### 2.3 OB48: the struct readers trust three counts and leak on a throw

As the first version (`rows/struct-row.py`, `repro/`, `repro-asan/`):
`count-negative` is "MoarVM panic: Memory allocation failed; could not
allocate 18446744073709551612 bytes"; `member-ref-throw` leaks the REPR data
and its four arrays under LeakSanitizer. The class count and the slot count
are read only (the script does not reach them).

### 2.4 OB34: a variadic unsigned argument read with the signed getter

As the first version (`raku/variadic-unsigned.raku`). [read] (m1) The five
unsigned unmarshal functions (nativecall.c 374-392) all read with
`MVM_repr_get_int`. The three narrow ones truncate to 8, 16 or 32 bits, so
the sign extension is cut off again; only `_ulong` and `_ulonglong` hand the
sign-extended 64 bits on. Only an object argument reaches them: Rakudo
passes native integers in registers (nativecall_dyncall.c 1055-1085), so its
fixed-arity calls do not; the variadic path and nqp's `nativecall` do.

### 2.5 OB41, the member half (revised after the review)

[run] `subbyte/subbyte-members.nqp` (`repro/`): a member of 1, 2 or 4 bits
is refused at compose by all three ("CStruct only supports native types that
are a multiple of 8 bits wide (was passed: 4)"; CStruct.c 334-339, CPPStruct.c
325-330, CUnion.c 256-261). The review confirmed the guard is on every
compose path. So "a member of 1, 2 or 4 bits gets no room" does not happen,
and that sentence is what is struck. The first version's wider sentence, "no
member reaches zero room", was wrong: an inlined array's dimension gives a
member no room or negative room (2.13, OB89).

### 2.6 D12: nativesizeof of a sub-byte type is 0

As the first version (`raku/nativesizeof.raku`): 0 for a 4-bit type;
`Pointer[nibble].add(2)` moves 0 bytes (nativecall.c 874, 876: `bits / 8`).

### 2.7 Row 8: the dimensions object read as P6opaque REPR data

As the first version (`dimensions/dimensions-objects.nqp`, `repro/`; the
cast is CStruct.c 165-169 and CPPStruct's twin). [run] (census, section 7)
In seven files of Rakudo's `t/04-nativecall` the object under the key was a
type object of a P6opaque type 81 times (no dimension; Rakudo hands `Mu`
over [read]), a concrete VMArray once (`HAS int32 @.b[3] is CArray`), and
for the 9 attributes of CUnions, whose compose does not ask for the key,
nothing.

### 2.8 OB57: three leaks (revised after the review)

[run] (`repro-asan/`, as the first version) `leaks/setdimensions-twice.nqp`:
32 bytes from MultiDimArray.c:700, `MVM_calloc`'d before the
compare-and-set and not freed when it fails. `leaks/clone-multidim.nqp`: 16
bytes from MultiDimArray.c:62; `copy_to` (244-256) overwrites the
`dimensions` block `allocate` made.

The third, the native-call body, with the first version's line numbers
corrected. [read] `MVM_nativecall_build` (nativecall.c 569-657) encodes the
library name (571) and the symbol name (572), stores the library name over
the body's (590), keeps the symbol name only when the body has no entry
point yet or the caller hands an entry point in (599-608; else it frees the
new one, 612-614), makes the argument type array (621) and the argument info array (622), stores both over the
body's (640-641), and calls `MVM_nativecall_setup` (652), which loads the
library again (539) and looks the symbol up only when the body has no entry
point (550). So a build over a body that was built leaks the old library
name and both old arrays, **keeps the old function** whatever symbol was
asked for (unless an entry point is handed in, when the old symbol name
leaks too), and takes a second reference on the library.

[read] (I4) `MVM_nativecall_dispatch` copies `body->arg_info` and
`body->arg_types` into locals (nativecall_dyncall.c 905, 930) and uses them
until the call returns, with no lock on the body: freeing them in a rebuild
is a use-after-free for a thread that is inside the call. A thread blocked
in the C function does not hold the collector off, so freeing at a safepoint
is no safer. The JIT bakes the entry point and the argument kinds into
specialised code (the review, `graph.c` 3915-3980).

[run] Who builds twice. nqp's `t/nativecall/01-basic.t` makes three builds:
`$printf`, `$strdup`, and at 86 `$printf` again with a `cpointer` argument;
`$ptrprint`, created at 80 for that, is never built (the census: "BUILD
built differs sym=printf previous_sym=printf"). Rakudo builds a body once
per process (`!setup`, `lib/NativeCall.rakumod` from 338, returns when
`nqp::unbox_i($!call)`, which is "has a library handle") **but** it builds
over a body that was *read*: a native sub called while its module was
compiled is written with its names and arrays, the loading process reads
them (NativeCall.c 110-136) and `!setup` builds again, because a body that
was read has no handle. `precomp-native.raku`: the census shows "BUILD
unset-with-data identical sym=abs" in every process that loads the module,
and LeakSanitizer on `kb5-az` and `kb5-a4` reports the reader's blocks from
NativeCall.c 114, 118 and 119. So the body has three states on entry to a
build: empty; with data and no handle (read, or a build whose setup threw);
built.

### 2.9 OB55, OB59 and the readers (revised after the review)

[read] The rows, as their writers write them:

- **CStruct, CPPStruct, CUnion** (CStruct.c 841-878 and twins): `struct_size`,
  `struct_align`, `num_attributes`, `num_child_objs`; per attribute its
  location, its offset, a flag, an STable reference when the flag is set,
  the member type; `num_classes`; per class the class key and the name map;
  `num_slots`; the initialize slots. The reader (881-926) allocates the REPR
  data first (882), stores the four counts into `MVMint32` fields straight
  from the 64-bit reads (885-888), sizes four arrays from `num_attributes`
  (890-893), stores `flattened_stables[i]` with a barrier (900) and
  `member_types[i]`, the class keys and the name maps without one (906,
  911-912), and checks no offset, slot or kind. The location holds the kind
  in its low three bits, "inlined" in bit 3 and, from bit 4, the
  child-object slot, or for a flattened number its width in bits (CStruct.c
  196). A string member has an STable in `flattened_stables` too (210), and
  can be an initialize slot.
- **CArray** (485-502): `elem_size`, the element type, `elem_kind`. The
  reader allocates first, checks nothing, and stores the element type
  without a barrier.
- **MultiDimArray** (432-468): `num_dimensions` and the element type, or a
  single 0 for a type without REPR data. The first version described this
  reader wrongly. It reads **no slot type** (it computes the slot type from
  the element type's spec, 457-459) and it **already** stores the element
  type with `MVM_ASSIGN_REF` (455). What is wrong with it: a negative count
  is taken as "no REPR data" (`if (num_dims > 0)`); and the block is
  allocated (450) before three calls that can throw (the reference read
  454, `MVM_serialization_force_stable` 458, `spec_to_repr_data` 459, which
  throws for a width it does not support).
- **NativeRef** (31-52): `primitive_type`, `ref_kind`, `is_unsigned`, or
  three zeros for a type without REPR data. The reader allocates first,
  checks nothing and installs REPR data even for the three zeros; `gc_mark`
  switches on `ref_kind` (58).
- **the NativeCall REPR**, an object's body, not REPR data (NativeCall.c
  82-136): the library name, the symbol name, the convention, `num_args`,
  the return type, `num_args` argument types, `num_args` argument infos, two
  references, `variadic`. The reader writes straight into the body:
  `num_args` into an `MVMint16` unchecked, which then sizes two `MVM_malloc`s
  (a negative count asks for ~2^64 bytes); the argument infos and the two
  references by plain assignment.

[run] (census) A struct row is read before the row of a struct it inlines:
loading a precompiled module, the row of `Outer` (which has `HAS Inner`) was
read before `Inner`'s. A struct reader cannot take an inlined member's size
from that member's REPR data without forcing its STable.

OB59's barrier by run would need an object from the nursery reaching a
reader; deserialization allocates in the second generation, so it was not
built (as the first version said).

### 2.10 OB83: the cast, both arms (revised after the review)

[run] `raku/nativecast-subbyte.raku` (a 4-bit type that is an `Int`; Rakudo's
`nativecast` hands such a type on with `Int` as the target, `NativeCall.rakumod`
530-533, so it takes the P6opaque arm): READ of size 8 at nativecall.c:696,
"0 bytes after 4-byte region". `nativecast-subbyte-p6int.raku` (a 4-bit type
that is not an `Int`; the P6int arm): READ of size 8 at nativecall.c:755.
Both on `kb5-az` and `kb5-a4`. The `switch (ss->bits)` of each arm has cases
8, 16, 32 and a `case 64: default:` that reads 8 bytes, for the unsigned and the
signed half (679-681, 694-696; 738-740, 753-755).

### 2.11 What an inlined member is today (new)

The facts for C1 and C2, for the three struct REPRs and the four kinds that
can be inlined (CStruct, CPPStruct, CUnion, CArray). `inline-members.raku`
runs each of the twelve: it shows the outer's memory as 64-bit words after
each step, with `VALUE` standing for the address of the bound value's own
memory and `OUTER+8` for the address of the member's room.

**compose** [read], [run] `inline-layout.raku`:

| | inlined CStruct, CPPStruct, CUnion | inlined CArray |
|---|---|---|
| CStruct (219-311) | room of the member type's `struct_size`, its alignment; "can't inline ... before its type's definition" when the type has no REPR data | room of `elem_size` times the dimension, the element's alignment for a numeric element; with no dimension one element's room at a pointer's alignment (`HAS int32 @.a` between two `int8`: size 16); an array of structs gets `struct_size` times the dimension |
| CPPStruct (219-300) | the same | the same room, but always a pointer's alignment (`char x; char a[3]`: 16 where C++ gives 4) |
| CUnion (183-231) | the same | **no arm**: an `HAS` array is a pointer (`char x; char a[3]`: 8 where C gives 3) |

**initialize** [read]: `calloc` of `struct_size` and of the child-object
table (CStruct.c 421-442 and twins); nothing is done for an inlined member.
**copy_to** [read]: the three throw "cloning a CStruct is NYI" (445-447).
**gc_free** [read]: frees the child-object table; the C block is never freed
(a commented-out `free`, "XXX ... causes crashes", CStruct.c 794-802).
**child_objs** [read]: one slot per member that is not a flattened number;
`gc_mark` marks them (734-740).

**get_attribute** before any bind, and **bind_attribute** of a concrete
value [run], with the lines [read]:

| outer × inlined | get before a bind | the room after binding a value holding 5, 6 | later writes through the value | through `outer.inner` |
|---|---|---|---|---|
| CStruct × CStruct | a view of the room | `5 6`: bytes copied, and the value re-pointed at the room (640-643) | reach the room (alias) | reach the room |
| CStruct × CPPStruct, CUnion | a view of the room | `VALUE`: the value's pointer, 8 bytes (653, 659, 672) | go to the value's own memory | go to the value's own memory |
| CStruct × CArray | (construction already bound an array) | `OUTER+8`: the room's own address (629-631, 672); the value's elements are not copied, the value is re-pointed and reads `[<the address>,42]` | reach the room | reach the room |
| CPPStruct × any struct kind | **the type object** (483-484: the room's first 8 bytes are read as a pointer and are zero) | `VALUE` (no inlined arm, 606-641) | value's own memory | value's own memory |
| CPPStruct × CArray | an array whose storage pointer is the room's content (486-488) | `VALUE` | value's own memory | value's own memory |
| CUnion × CStruct | a view of the room (430-433) | `VALUE` (562-567, 579) | value's own memory | value's own memory |
| CUnion × CPPStruct, CUnion | a view of the room | `0`: 8 NULL bytes; CUnion's bind has no arm for these two kinds at all (556-577) | value's own memory | value's own memory |
| CUnion × CArray | a pointer member in every respect | `VALUE` | value's own memory | value's own memory |

In every row the get after a bind answers the bound value itself
(`child_objs`, stored at CStruct.c 622, CPPStruct.c 603, CUnion.c 553), so
Raku code that only talks to itself sees what it wrote, whatever is in the
room. C sees the room.

More of the same function:
- The child is stored **before** the value's REPR is tested: a refused bind
  leaves the refused value as what the member answers.
  `inline-bind-refused.raku` [run]: after "Can only store CStruct attribute
  in CStruct slot in CStruct" the member is the refused value and reads a =
  5 while the room holds 0.
- A type object writes 8 NULL bytes into the room and clears the child
  (675-676), for a room of any size.
- A value of another type with the same REPR is accepted: a wider subclass
  copies its own size (`inline-bind-wider.raku` [run], `kb5-az`, `kb5-a4`:
  WRITE of size 40 at CStruct.c:640, "0 bytes after 16-byte region"; on
  `kb5-zz` the next member goes from 7 to 0) and then writes through it land
  in the next members (`inline-bind-alias.raku` [run]); one value bound into
  two structs makes the first struct's member read the second's room.
- The 8-byte store at 672 overflows a room smaller than a pointer:
  `inline-small-array-new.raku`, `inline-union-bind.raku`,
  `inline-array-zero.raku` [run] on `kb5-az` and `kb5-a4`: WRITE of size 8
  at CStruct.c:375 from 672, "0 bytes after" a 4-byte, a 1-byte and an
  8-byte region.

**What Rakudo binds, and when** [read], [run]:
- A `$`-sigil `HAS` member gets no bind at construction. `Outer.new(inner =>
  $v)` dies with "Cannot assign to an immutable value" [run]; the only way
  to bind one is `$!inner := $value` in a method. So after `.new` such a
  member is a view of zeroed room in CStruct and CUnion.
- An `@`-sigil `HAS` member **is** bound at every construction: the
  attribute gets a container initializer `CArray[T].new(:shape(N))`
  (`src/Raku/ast/simple-declaration.rakumod` 611-614; BUILDPLAN step 900,
  `src/core.c/Mu.rakumod` 363-364), and `CArray.new` ignores the named
  argument (`lib/NativeCall/Types.rakumod` 446), so what is bound is a fresh
  **managed** array of 4 allocated elements and 0 counted (CArray.c
  105-125). The census counts exactly one such bind in
  `t/04-nativecall/06-struct.t`, for its one `InlinedArrayInStruct.new`.
- CStruct re-points that managed array at the room. From then on:
  `has-array-grow.raku` [run] (`HAS int32 @.b[8]`, a write at index 4):
  "realloc(): invalid pointer", exit 134, on `kb5-zz` and `kb5-c4`;
  AddressSanitizer: "attempting free on address which was not malloc()-ed
  ... in expand CArray.c:228 ... 8 bytes inside of 48-byte region".
  `has-array-collect.raku` [run] (20,000 structs with `HAS int32 @.b[3]`
  made and dropped): "free(): invalid pointer", exit 134, on both;
  AddressSanitizer: bad-free in `gc_cleanup` CArray.c:159, "4 bytes inside
  of 20-byte region". And the array's own first block is lost
  (`inline-carray-bind.raku` under LeakSanitizer: 32 bytes from CArray.c:114).

**A native call drops the bound value** [read], [run].
`MVM_nativecall_refresh` (nativecall.c 892-1054), run on every struct
argument after a call, compares for a CStruct the *address of the member*
with the child's pointer (965-996), which are equal only for an inlined
array; every other cached child is dropped. `embedded-after-call.raku` (the
shape of `t/04-nativecall/25-embedded.t`: an inlined CUnion bound in
`TWEAK`, `$out.nested.integer = 17`): before a call the member reads 17
while the struct's bytes hold a pointer; after one call that takes the
struct the member is another object and does not read 17. The test passes
today because it only asks that the call lives; its C function prints "Have" and a pointer's value where 11, hexadecimal
for 17, is meant [run] (by hand; that output is not among the kept ones).

**What the tests ask** [read]: `06-struct.t` reads an inlined struct that C
filled, checks `nativesizeof` of a struct of two inlined structs, writes
`$iais.b[0..2]` of a Raku-made struct and passes it to C, reads `b[0..2]` of
a C-made one; `12-sizeof.t` sizes; `13-union.t` reads an inlined union and a
union of inlined structs after C wrote them; `23-incomplete-types.t` the
refusal of inlining a stub; `25-embedded.t` as above; `28-inline-array-shape.t`
sizes, and one write and read of `a[3]`. No test binds a struct-kind value
to an inlined member and then reads it from C. nqp's `t/nativecall` (one file) has no
struct. Roast (9d4a9873c) has a CUnion in `S02-types/int-uint.t` and a
CStruct in `S12-attributes/native.t`, neither with a `HAS` member [read].

An inlined array of structs is laid out as the structs and read as pointers:
`inline-struct-array.raku` [run]: with 0x4141 written where C has the first
struct's first member, `$view.e[0].p` is a SEGV at that address (CArray's
`at_pos` takes the element as a pointer to a struct).

### 2.12 OB88: a struct type that is not composed (new)

[run] A class stubbed with `{...}` has no REPR data until its definition;
a `BEGIN` block runs in between. All of these exit 139 on `kb5-zz` and
`kb5-c4` and are a SEGV at address 0 under AddressSanitizer:
- `stub-struct-sizeof.raku`: `nativesizeof(S)`, in `MVM_nativecall_sizeof`
  (868; the CPPStruct and CUnion lines are 870, 872);
- the same with `KB4R_CASE=cast`: `nativecast(S, ...)`, in
  `MVM_nativecall_make_cstruct` (285-291; `make_cunion` 298-311,
  `make_cppstruct` 313-326 read alike);
- `stub-struct-new.raku`: `Stubbed.new`, in `initialize` (CStruct.c:426);
- `stub-struct-array-member.raku`: a struct that inlines `HAS Elem @.e[2]`
  of a stubbed `Elem`, in compose (CStruct.c:244).

The files' own functions already refuse: "CStruct: must compose before using
get_attribute" (473), "... bind_attribute" (602), "CArray type must be
composed before use" (CArray.c 112).

### 2.13 OB89: an inlined array's dimension, and what holds a struct's size (new)

[run] `inline-array-negative.raku` (`HAS int64 @.a[-4]`): `nativesizeof` 0,
and at `.new` on `kb5-az` a WRITE of size 8 "7 bytes after 1-byte region".
`inline-array-overflow.raku` (`@.a[536870912]` of int8): size 8 where C has
536870920; the member after it reads garbage. `inline-array-zero.raku`
(`@.items[0]` last): size 8, the array has no room, and `.new` overflows by
the 8-byte store of 2.11.

[read] The width is `MVMint32 bits` (CStruct.c 170) computed as `elem_size *
8 * dim_one` or `struct_size * 8 * dim_one` (243-253) from `dim_one`, an
`MVMint64` nothing checks; the "multiple of 8" guard passes for both.

[read] What holds the size. `st->size` is `sizeof(MVMCStruct)`, the object
header and two pointers (CStruct.c 928-930); the 16-bit object size limit of
P6opaque does not apply. The C struct's size is `struct_size`, an `MVMint32`
of the REPR data, and each offset is an `MVMint32`; `initialize` gives it to
`calloc`. So the largest sound struct is 2147483647 bytes. One thing below
that is 16 bits wide: CStruct's spesh hook stores a member's offset into the
`lit_i16` operand of `sp_get_i64` and its kin (1015, 1053). [run]
`big-offset.raku`: with the far member at offset 70008, between 299,545 and
299,610 of 300,000 values written to it are not what the member then holds,
with the JIT on and off (the interpreter reads the operand with `GET_UI16`, interp.c 6070); at
40008 the same with the JIT on and none wrong with `MVM_JIT_DISABLE=1` (the
JIT's signed read of that operand is OB63, Task 5's); at 30008 none; with
the specialiser off none at any size. With the JIT the write lands before
the struct's block.

### 2.14 The other new findings (new)

- [run] OB90: `variadic-throw.raku`, five variadic calls that throw
  "Incompatible high level Raku object seen when processing argument 3":
  LeakSanitizer reports five blocks of 8352 bytes from `dcNewCallVM`
  (nativecall_dyncall.c:912) and five of 8 bytes, the variadic type lists
  (922). Every throw
  between 912 and the frees at 1331-1342 leaks them; there are throw sites
  in `handle_arg` and inside the unmarshal functions it calls.
- [run] OB91: `carray-negative-index.raku`: `CArray[int64].new(1,2,3)[-2]`
  reads a value that is no element; on `kb5-a4` READ of size 8 from
  `at_pos` CArray.c:276. `at_pos` (267-356) and `bind_pos` (367-433) test a
  managed array's index from above only.
- [run] CUnion's `bind_attribute` writes NULL for a CUnion or CPPStruct
  value bound to an ordinary pointer member (`union-pointer-bind.raku`): the
  missing arms of 2.11, not inlined.
- [read] `MVM_nativecall_build` narrows the argument count to `MVMint16`
  (620) unchecked; a count over 32767 gives a negative or wrapped count that
  sizes the two arrays. It also leaks its fresh blocks when a later step
  throws ("resolve_lib_name must be a code handle" 593; an unknown type name
  in the loop 628).
- [read] CStruct's spesh hook, in the `bindattr_i`/`bindattrs_i` case
  (1027-1031), decides whether the name is a register by `opcode ==
  MVM_OP_getattrs_i`, which is never true there: a `bindattrs_i` has its
  name operand read as a string index. Not run.

## 3. The proposal

Each fix gives the behaviour as a testable definition, where it goes,
alternatives, callers, the messages, and the effect on a written file.
"Decided by me" marks what has one defensible answer; the choices are in
section 5.

### P1. OB39: mark a type used where its width is taken (revised after the review)

**Behaviour.** When a native-call REPR takes a width from another type's
storage spec it calls `MVM_6model_note_type_used` on that type, as P6opaque
and VMArray do since Task 1. A later compose of that type to another width
or signedness is then refused by P6int and P6num with the texts they have.

Testable: the stub order of `stub-native-member.raku` is refused at the full
declaration with "MVMP6int: Type byte8 is already in use and cannot be
composed with another width or signedness"; composing the type to the width
already laid out is accepted; a type no layout was taken from composes as
before.

**Where.** The sites of 2.1: a flattened int or num member in the three
struct composes; the element type in CArray's compose when its kind is
numeric; the element type in MultiDimArray's compose and reader when the
slot kind comes from its spec; the referent in NativeRef's compose. In the
struct, CArray and MultiDimArray readers too (P4), so a loaded type marks
what it uses. **No mark on a struct-kind member or element** (m2: nothing
reads it; P2's guard is what protects a struct type). **The marks are made
after the last check** (m2): in a struct compose after
`compute_allocation_strategy` has returned, by a loop over the attributes of
kind "in struct" (a string member has a flattened STable too and gets no
mark); in the others after the new REPR data is installed. A
compose that throws marks nothing.

**Alternatives.** Refuse earlier, at the struct's compose, a member whose
type is not composed: Q5.

**Callers.** [run] The stub order is the one thing found that works today
and is refused then; today it "works" with a wrong layout. [read] The review
found no other path in Rakudo (`CArray[T]` is composed once with `T`
composed; shaped native arrays once per key; a precompiled type is read, not
composed). The census counts it: a `MEMBER ... flattened composed=0` line is
a member laid out from an uncomposed type, a `P6COMPOSE ... would-refuse`
line is a refusal P1 would add. In the seven test files run by hand: none; in the stub
program itself both lines appear.

**Messages.** None new.

**Format.** None; the mark is not written.

### P2. OB58, OB85: a second compose (revised after the review)

**Behaviour.** From the first successful compose, or from a reader's
install:
- CStruct, CPPStruct, CUnion refuse any second compose.
- CArray, MultiDimArray, NativeRef accept a second compose that asks for the
  same layout and refuse one that differs. **The same layout is what
  `repossessed_layout_differs` compares** (2.2). The switch of that function
  becomes a function of its own over a REPR, the held REPR data and the new
  one, that the repossession and these three composes call; the compose
  builds its new block, compares, and on "same" frees the new block and
  keeps the old.
- Every one of the six installs its REPR data only after its last check.
  CArray's store at 31 moves below the checks, and its two refusals stop
  storing NULL: a refused compose leaves what was there (OB85).
  MultiDimArray's compose frees its block when `spec_to_repr_data` throws
  (the review's point 3).

Testable: `recompose/recompose.nqp` with `other`: refused by all six, and
the object made before still reads its values; with `same`: accepted by the
three array and reference REPRs, refused by the three structs; with `fails`
on CArray: refused, the existing array still reads `1,2,3`.

**Where.** A guard at the top of each `compose` on `st->REPR_data`, which is
non-NULL exactly when a compose succeeded or a reader installed it (the
review checked all six; for NativeRef this needs P4's "three zeros install
nothing").

**Alternatives.** All six refuse any second compose (simpler; VMArray and
P6int accept the same layout again, and these three are their neighbours).
Structs accept the same layout too: a comparison exists
(`cstruct_layout_differs`), so cost is not the reason to refuse; the reason
is P6opaque's ruling, that a struct's layout is its identity and no caller
composes one twice. Decided by me: as written.

**Callers.** [read] None composes twice. The census counts every second
compose of the six with "identical" or "differs"; in the seven test files run by
hand there were none, and `recompose.nqp` shows the event fires for all six.

**Messages.** Section 4.

**Format.** None.

### P3. D12, OB83: a type of 1, 2 or 4 bits in nativesizeof and nativecast (revised after the review)

One decision for both (m5), put to the owner as Q2. The two options, each
complete:

**(a) One byte.** `MVM_nativecall_sizeof` answers `(bits + 7) / 8`: 1 for a
type of 1, 2 or 4 bits. `nativecall_cast` reads one byte for such a target,
in both arms and both signednesses: cases 1, 2 and 4 beside case 8 (the switches at 669-682, 684-697, 728-741, 743-756). The value is the whole byte; it is
not masked to the type's width. Testable: `nativesizeof(nibble)` is 1;
`Pointer[nibble].add(2)` moves 2 bytes; both `nativecast-subbyte` programs
read one byte and AddressSanitizer is silent.

**(b) Refuse both.** `MVM_nativecall_sizeof` and both arms of the cast throw
for a target of 1, 2 or 4 bits, with the struct REPRs' wording (section 4).
Testable: both programs and `nativesizeof(nibble)` die with those texts;
`Pointer[nibble]` cannot be moved or dereferenced.

In both, the `default` arm of each `switch` stops being "anything else is 8
bytes": 64 is a case and the default is the existing "Internal error:
unhandled target type".

**What each changes for today's callers.** Today `nativesizeof` of such a
type is 0 and a cast reads 8 bytes, so nothing correct depends on either.
With (a) code that does Pointer arithmetic over such a type starts moving;
with (b) it starts dying. [read] Rakudo's own uses are `bool`, `size_t`,
`ssize_t` and `Pointer[T]` arithmetic and `deref` (`Types.rakumod` 147,
159), all on types of 8 bits or more unless the user's `T` is narrower. The
census counts `nativesizeof` and `nativecast` by width; in the seven test
files run by hand (23 and 9 of them) none was below 8 bits.

**Format.** None.

### P4. OB48, OB55, OB59: the readers, on P6opaque's model (revised after the review)

**The model** (P6opaque.c 1258-1368, the owner's ruling in Task 3). The
reader notes the row's start (`*(reader->cur_read_offset)`). A **first
pass** allocates nothing: it makes every read, compares every number as the
64-bit value read, and makes every call that can throw (a reference read, a
forced STable, a storage spec). Then the read position is put back and a
**second pass** allocates, reads the same bytes again into the blocks, with
barriers, and installs. Nothing the second pass calls can throw, so nothing
is ever allocated and not installed, and a refused row leaves the STable as
it was. For the three readers whose row is three numbers the first pass is
"read into locals, check, then allocate"; it is the same rule.

**CStruct, CPPStruct, CUnion.** First pass, in the row's order:

| Number | A sound writer writes | Refused |
|---|---|---|
| `struct_size` | 0 to 2147483647 | outside that |
| `struct_align` | 1 or more; 0 only with no attribute | below 0; 0 with attributes; above 2147483647 |
| `num_attributes` | 0 or more (0 with `num_classes` 0 is a compose with an empty MRO) | below 0; above 134217727 (the child slot has 27 bits) |
| `num_child_objs` | the number of attributes that are not flattened numbers | below 0 or above `num_attributes` |
| location, kind bits | 0 to 6 | 7 |
| location, inlined bit | only with a struct or array kind | with kind 0, pointer or string |
| location, from bit 4 | for a flattened number its width in bits: 8, 16, 32 or 64. For the n-th attribute that is not a flattened number: n (the compose numbers them in order, `cur_obj_attr++`) | another width; any other number; at the end, a count that is not `num_child_objs` |
| offset | 0 to `struct_size`; with the member's width, within `struct_size`; in CStruct and CPPStruct not below the attribute before it | otherwise. An offset equal to `struct_size` is sound for a member of no width (an array of dimension 0, last) |
| flag and STable | set for a flattened number and for a string member | kind 0 without an STable |
| member type | a reference | (a read that throws) |
| `num_classes` | 0 or more | below 0; above what is left of the row |
| class key, name map | two references each | (a read that throws) |
| `num_slots` | 0 to `num_attributes` | outside that |
| initialize slot | the index of an attribute that has an STable | below 0, `num_attributes` or more, or an attribute without one |

The member's width, for the offset check: a flattened number, the width the
location holds, which must be the width its STable's spec gives (the spec is
asked in the first pass, as P6opaque's reader asks it, 1292); a pointer or string
member, a pointer; an inlined struct-kind member, the member type's
`struct_size`, taken after `MVM_serialization_force_stable` on its STable as
MultiDimArray's reader does for its element type, and refused when that type
has no REPR data; an inlined array, no width (its room is bounded by the
next offset, P7). The largest counts are bounded by the reads themselves: a
count larger than the row runs the first pass off the row's end, where the
read throws with nothing allocated.

Second pass: `MVM_calloc` the REPR data and the arrays (one element at least
each), read again, every reference stored with `MVM_ASSIGN_REF` on
`&(st->header)` (the member types, class keys and name maps join
`flattened_stables`: OB59), P1's marks, install.

**CArray.** Read the three into locals. `elem_kind` 1 to 7. `elem_size`: 1,
2, 4 or 8 for a numeric kind (what compose accepts, CArray.c 33-52), a
pointer's size for every other kind. The element type not NULL. Then
allocate, store the type with `MVM_ASSIGN_REF`, mark it when numeric (P1),
install.

**MultiDimArray.** `num_dimensions` below 0 is refused (a sound writer
writes 0 or the composed count, which compose keeps at 1 or more). For a
positive count: read the element type, force its STable and take the spec
into a REPR data **on the stack**; only then allocate, copy, store the type
with the barrier it has, mark (P1), install. Compose has no upper limit on
the count and the reader adds none.

**NativeRef.** Read the three into locals. Three zeros: install nothing
(what the writer wrote for a type without REPR data; `MVM_nativeref_ensure`
already says "not yet composed" for such a type, NativeRef.c 192-193). Else
`primitive_type` one of 1, 2, 3, 10 (int, num, str, uint64), `ref_kind` 1 to
4, `is_unsigned` 0 or 1; then allocate and install. [run] Every NativeRef
row the census saw is in that set (kinds 1 to 4, primitive types 1, 2, 3,
10); none was three zeros.

**The NativeCall REPR's `deserialize`.** Two passes too. The first reads
both names and frees each at once (`MVM_serialization_read_cstr` returns a
block), reads the numbers, refuses `num_args` outside 0 to 32767, reads the
argument types and makes every reference read. The second reads into the
body: the arrays `MVM_calloc`'d, `num_args` stored after the arrays are in
place (as the build does, 642-643), the argument infos and the two
references with `MVM_ASSIGN_REF` on `&(root->header)`.

Testable: the damaged rows of `rows/struct-row.py` (and twins for the other
readers, written with the fix) are refused with the texts of section 4 and
leave nothing under LeakSanitizer; every `.moarvm` of the nqp and Rakudo
builds and suites loads as before.

**Callers.** A reader runs at every load. The census records every struct
row read with its counts and its largest offset, child slot and initialize
slot, and the rows of the other four readers by value; the bounds above are
to be checked against that record before the fix is written. By hand: the
four struct rows of a small precompiled module (40 bytes, 5 attributes, 3
child objects, 2 inlined members at the largest) and the `Outer`-before-
`Inner` order of 2.9.

**Messages.** Section 4: P6opaque's texts with the REPR's name.

**Format.** None; no byte written changes.

### P5. OB34: the getter by the box's signedness (revised after the review)

**Behaviour.** `MVM_nativecall_unmarshal_ulong` and `_ulonglong` read a
value whose storage spec says unsigned with `MVM_repr_get_uint`, and any
other value with `MVM_repr_get_int`, as today. The three narrow functions do
not change: their cast already cuts the sign extension off.

Testable: a uint8 box of 255 passed variadically as `%lu` prints 255; an
int8 box of -1 at an `unsigned long` parameter still arrives as 2^64-1 (C's
conversion); a negative big integer still arrives wrapped, it does not
throw.

**Where.** nativecall.c 386-392. **Callers.** [read] m1 of the review. The
census counts every object argument that reaches the five functions by the
box's REPR, width, signedness and sign; by hand one, the uint8 box of
`variadic-unsigned.raku` ("to=ulong repr=P6int bits=8 box_unsigned=1
negative=1"). **Messages, format.** None.

### P6. OB57: the three leaks (revised after the review)

**MultiDimArray.** `set_dimensions` frees the block it made when the
compare-and-set fails, before the "can only set dimensions once" throw; the
block was never published, so the free is safe (m3). No early test.
`copy_to` frees the destination's `dimensions` block before it stores the
new one; the clone is not visible to another thread yet. Testable: the two
`leaks/` programs report nothing under `--full-cleanup`.

**The native-call body.** By the state of the body on entry (2.8):
- *built* (it has a library handle): the build is **refused**. Nothing of
  the body changes, nothing is freed.
- *with data and no handle* (a body that was read, or a build whose setup
  threw): the body's names and arrays are freed (the count set to 0 first)
  and the build proceeds. This is the state Rakudo builds in when it loads a
  precompiled native sub; it must keep working and stops leaking.
- *empty*: as today.
In every state the build first makes everything that can throw (the
encodings, the convention, the argument count, refused above 32767, the
argument types) into locals, and installs into the body only then, so a
throw leaves the body as it was and frees the locals.

Testable: `leaks/build-twice.nqp` dies at the second build with the text of
section 4; `precomp-native.raku` reports no block from NativeCall.c under
LeakSanitizer; nqp's `t/nativecall/01-basic.t`, **changed to build
`$ptrprint` at 86**, passes.

**Alternatives** (Q4): accept a build that asks for what the body has and
refuse one that differs; or free and rebuild, which the review showed to be
a use-after-free under a concurrent call and to leave specialised code on
the old function.

**Callers.** [run] Rakudo: a body is built once per process, and over a read
body "identical" each time. [read] `!setup` holds a lock and tests the
handle inside it (`NativeCall.rakumod` 337-341), so two threads making a
sub's first call do not both build. nqp: the one test. The census records every
build with the state and with "identical" or "differs".

### P7. OB84, OB86, OB87: an inlined member is bytes in the outer's memory (revised after the review)

**The definition**, for an inlined member of kind CStruct, CPPStruct, CUnion
or CArray in an outer CStruct, CPPStruct or CUnion:

1. **The room.** The member's room is the bytes of the outer's C memory from
   the member's offset: for a struct-kind member, the member type's
   `struct_size`; for an array, up to the next member's offset, or to the
   outer's `struct_size` for the last member (and in a CUnion). The room
   holds the member's bytes. A pointer is never written into it.
2. **get.** `get_attribute` answers a *view*: an object of the member's
   declared type whose C pointer is the room's address and which owns no
   memory (what `MVM_nativecall_make_cstruct` and its kin make; for an array
   an unmanaged CArray). It is made at the first get and cached in
   `child_objs`. It is never the type object, in any of the three REPRs,
   whatever the room holds.
3. **bind of a concrete value.** `bind_attribute` copies bytes from the
   value's C memory into the room: for a struct kind `struct_size` bytes;
   for an array the smaller of the room and the value's counted elements
   (`elems * elem_size`). It does not change the value object and does not
   store it in `child_objs`. Afterwards `$outer.inner === $value` is false;
   `$outer.inner` is the view. The copy tolerates a value whose memory is
   the room itself or overlaps it (a view of the same struct).
4. **Refused**, before anything is stored: a value of another REPR (the
   existing texts); a value whose type is not the member's declared type,
   by STable (Q1b); a type object (Q1c); for an array, a value whose length
   is not known (an unmanaged array; Q1d).
5. **Nothing else of the member's lifetime changes**: `initialize` zeroes
   the room with the rest; `gc_mark` marks the cached view;
   `MVM_nativecall_refresh` may drop a cached view after a call, and the
   next get makes another; views are not `===` across that, as today.

The same code in the three `bind_attribute`s and the three `get_attribute`s,
which today differ per REPR (2.11). With it, and decided by me because each
has one answer:
- the child is stored only after the checks, for every member kind (the
  refused bind of 2.11);
- CUnion's `bind_attribute` gets the two arms it lacks for a pointer member
  of kind CPPStruct or CUnion (2.14);
- CPPStruct's `get_attribute` stops reading an inlined member's room as a
  pointer.

Testable: the twelve cases of `inline-members.raku` (eleven, and a refusal
at compose for an array in a CUnion, if Q1e is ruled as recommended) each give: step 4, the
room holds `5 6` (for a CUnion value `5`); step 5, the get is not the value
and reads 5, 6; step 6, writes through the value leave the room; step 7,
writes through `outer.inner` reach the room and not the value.
`has-array-grow.raku`, `has-array-collect.raku`, the three small-room
programs, `inline-bind-wider.raku` and `inline-bind-alias.raku` run clean
under AddressSanitizer or die with a refusal of section 4.
`embedded-after-call.raku`: 17 before and after the call, and the struct's
bytes are 17. `t/04-nativecall/25-embedded.t`'s C function prints "Have 11".

**What changes for code that works today.**
- *CStruct in CStruct, the one combination that copies today.* After
  `$!inner := $value`, writes through `$value` no longer reach the struct,
  and `$outer.inner` is no longer `$value`. Code that keeps the bound object
  and writes through it must write through `$outer.inner`. This is the
  aliasing the review asks about: it is what OB87 is, it exists in this one
  combination, and no test of Rakudo relies on it [read].
- *The other struct-kind combinations.* Today the room holds a pointer or
  NULL and Raku reads its own value back until the next native call drops
  it (2.11). With the rule, values written before the bind are in the
  struct, C sees them, and they survive a call. Code that wrote through the
  kept `$value` after the bind changes as above.
- *An inlined array of a struct made in Raku.* Rakudo's construction keeps
  working with no change to Rakudo: the fresh empty array it binds copies 0
  bytes and is then an ordinary object the collector frees with its own
  block; `$s.b` is a view of the zeroed room. `$s.b[i]` reads and writes the
  room for any index, unchecked, as for a struct that came from C. **`.elems`
  on it throws** "Don't know how many elements a C array returned from a
  library" (CArray.c 455-463), where today it answers the highest index
  written plus one; so does anything that iterates it. Today such a struct
  aborts the process when the collector frees the array, or at a write at
  index 4 or above.
- *In a CPPStruct,* an `HAS` array is today in effect a pointer to an array
  of its own that grows; with the rule it is the room. In a CUnion it is a
  pointer today, and Q1e recommends refusing the declaration.
- A subclass instance or a type object bound to an inlined member is refused
  where today it overflows or writes 8 NULL bytes.

[read] A view holds no reference to its outer. That is safe today only
because the outer's C block is never freed (2.11); it is noted in section 6
for whoever fixes that leak.

**Where.** `get_attribute` and `bind_attribute` of CStruct.c (465-592,
594-722), CPPStruct.c (456-573, 575-691), CUnion.c (402-523, 525-629).

**Alternatives.** Keep and complete the aliasing: re-point the bound value
at the room in all twelve combinations. It needs an "I do not own my memory
any more" state in every value object (a managed CArray must stop freeing
and growing; the block the value had must be freed at the bind), it keeps a
wider value writing over the next members, and one value bound into two
structs still aliases them. It exists today in one combination of twelve.
Rejected; the owner can overrule in Q1.

**Callers.** The census counts every bind and get of an object member by
outer REPR, kind, inlined or not, concrete or type object, the value's type
against the member's, its size against the member's, and whether the
value's memory is its own or the room of an inlined member (a value bound
elsewhere before). By hand, in seven test files: two binds to an inlined
member, both concrete, both of the member's exact type, both with memory of
their own.

**Messages.** Section 4. **Format.** None: the room is computed from the
offsets and sizes the row has.

### P8. OB89 and row 8: an inlined array's dimension (new)

**Behaviour.** In the struct composes: a negative dimension is refused; the
width is computed in 64 bits and refused when the struct would pass
2147483647 bytes, the same limit for every member's running offset; the
dimension count is taken from the `dimensions` object as from any
positional (`MVM_repr_elems` of a concrete object; a type object or a null
is "no dimension"), not from P6opaque REPR data it may not have (row 8). A
dimension of 0 stays accepted (Q3). An inlined array whose elements are
structs or unions: Q1f. And CStruct's spesh hook leaves an access unspecialised when
the member's offset does not fit the 16-bit operand (OB92): above 65535, or
above 32767 until Task 5 has made the JIT read it unsigned.

Testable: `inline-array-negative.raku` and `inline-array-overflow.raku` die
at compose with the texts of section 4; `dimensions/dimensions-objects.nqp`:
every case as today (`absent` and `hash` no dimension, `list_i` three
elements, the others refused with the texts they have) but `opaque`, a
concrete object that is no positional, which is refused by its own REPR
("This type (%s) does not support elems") where today it is silently no
dimension;
`big-offset.raku`: none wrong at any size.

**Callers.** [read] Rakudo passes an `nqp::list_i` or the `Mu` type object
(`simple-declaration.rakumod` 726-735, `REPRComposeProtocol.nqp` 107-108).
[run] The census records the `dimensions` object's REPR and concreteness and
the first dimension of every inlined array: by hand, 81 type objects, one
VMArray of dimension 3.

**Messages.** Section 4. **Format.** None.

### P9. OB88: a struct type that is not composed (new)

**Behaviour.** The four sites of 2.12, and their twins in the other two
REPRs, refuse a type without REPR data: `MVM_nativecall_sizeof`; the three
`MVM_nativecall_make_*` (so `nativecast`, a native call's return value and
`cglobal`); the three `initialize`; and the compose of an inlined array of a
struct kind (not needed if Q1f is ruled as (i), which refuses such an array
altogether).
`MVM_nativecall_make_carray` gets CArray's existing refusal.

Testable: the four programs die with the texts of section 4, at compile
time, with no signal.

**Messages.** Section 4. **Format.** None.

## 4. Every message, word for word (revised after the review)

`%s` for a type is `MVM_6model_get_stable_debug_name` (`<anon>` without a
name). `CStruct` in a text stands for the REPR of the file it is in.

| Fix | Site | Text | Neighbour |
|---|---|---|---|
| P1 | P6int, P6num compose | none new | "MVMP6int: Type %s is already in use and cannot be composed with another width or signedness" |
| P2 | struct composes | `CStruct: Type %s is already composed` | P6opaque.c 753 "Type %s is already composed" |
| P2 | CArray compose | `CArray: Type %s is already composed with another element type` | VMArray.c 1537 "MVMArray: Type %s is already composed with another element kind" |
| P2 | MultiDimArray compose | `MultiDimArray: Type %s is already composed with another element type or number of dimensions` | the same |
| P2 | NativeRef compose | `NativeRef: Type %s is already composed with another referent type or reference kind` | the same |
| P3 (b) | `MVM_nativecall_sizeof` | `NativeCall op sizeof only supports native types that are a multiple of 8 bits wide (was passed: %d)` | CStruct.c 338; nativecall.c 884 "NativeCall op sizeof expected ..." |
| P3 (b) | `nativecall_cast` | `Native call cast only supports native types that are a multiple of 8 bits wide (was passed: %d)` | CStruct.c 338; nativecall.c 862 "Native call cast expected ..." |
| P4 | struct readers | `Serialization error: CStruct's number of attributes out of range (%"PRId64").` | P6opaque.c 1287, the same words |
| P4 | struct readers | `Serialization error: CStruct's number of classes out of range (%"PRId64").` | P6opaque.c 1349 |
| P4 | struct readers | `Serialization error: CStruct's struct size out of range (%"PRId64" bytes).` | P6opaque.c 1307 "... object size out of range (%"PRIu64" bytes)." |
| P4 | struct readers | `Serialization error: CStruct's struct alignment out of range (%"PRId64").` | the same form |
| P4 | struct readers | `Serialization error: CStruct's %s slot out of range (slot %"PRId64", %"PRId64" attributes).` with "child object" and "initialize" | P6opaque.c 1254, the same words |
| P4 | struct readers | `Serialization error: CStruct's initialize slot %d is not a flattened attribute.` | P6opaque.c 1501, the same words |
| P4 | struct readers | `Serialization error: CStruct's attribute %"PRId64" has an unknown kind (%"PRId64").` | new, in that form |
| P4 | struct readers | `Serialization error: CStruct's attribute %"PRId64" lies outside the struct (offset %"PRId64", struct size %"PRId64").` | new, in that form |
| P4 | struct readers | `Serialization error: CStruct's attribute %"PRId64" inlines a type that is not composed.` | new, in that form |
| P4 | CArray reader | `Serialization error: CArray's element kind out of range (%"PRId64").`, `Serialization error: CArray's element size out of range (%"PRId64" bytes).`, `Serialization error: CArray has no element type.` | the same form |
| P4 | MultiDimArray reader | `Serialization error: MultiDimArray's number of dimensions out of range (%"PRId64").` | P6opaque.c 1287 |
| P4 | NativeRef reader | `Serialization error: NativeRef's primitive type out of range (%"PRId64").`, `Serialization error: NativeRef's reference kind out of range (%"PRId64").` | the same form |
| P4 | NativeCall reader | `Serialization error: NativeCall's number of arguments out of range (%"PRId64").` | the same form |
| P6 | `MVM_nativecall_build`, a built body | `Native call site for symbol '%s' is already built and cannot be built again` | nativecall.c 558 "Cannot locate symbol '%s' in native library '%s'"; P6int's "... and cannot be composed ..." |
| P6 | `MVM_nativecall_build` | `Native call cannot have more than 32767 arguments (got %"PRId64")` | nativecall.c 66 "Cannot use 'void' type except for on native call return values" |
| P7 | bind, another type | `Can only store an object of the attribute's own type in an inlined CStruct slot in CStruct` (the first REPR is the member's, the second the outer's) | CStruct.c 637 "Can only store CStruct attribute in CStruct slot in CStruct" |
| P7 | bind, a type object | `Cannot store a type object in an inlined CStruct slot in CStruct` | the same |
| P7 | bind, an array of unknown length | `Cannot store a CArray of unknown length in an inlined CArray slot in CStruct` | the same; CArray.c 462 "Don't know how many elements a C array returned from a library" |
| P7 (Q1e) | CUnion compose | `CUnion: can't inline a CArray attribute` | CUnion.c 191 "CUnion: can't inline a CStruct attribute before its type's definition" |
| P7 (Q1f ii) | `get_attribute`, `bind_attribute` | `CStruct can't perform get on an inlined CArray attribute of struct elements yet`, `CStruct can't perform bind on an inlined CArray attribute of struct elements yet` | CStruct.c 485 "CStruct can't perform boxed get on flattened attributes yet", 614 |
| P7 (Q1f i) | struct composes | `CStruct: can't inline a CArray attribute whose elements are structs or unions` | CStruct.c 230 |
| P8 | struct composes | `CStruct: an inlined CArray attribute cannot have a negative dimension (%"PRId64")` | CStruct.c 177 "Only one dimensions supported in CStruct attribute" |
| P8 | struct composes | `While composing %s: struct too large (%"PRIu64" bytes); a CStruct can have %d at most` with 2147483647 | P6opaque.c 928 "While composing %s: Object too large (%"PRIu64" bytes); an object can have %d at most" |
| P9 | `MVM_nativecall_sizeof` | `CStruct: must compose %s before asking for its size` | P6opaque.c 2697 "P6opaque: must compose %s before asking for the offset of an attribute" |
| P9 | `initialize`, `MVM_nativecall_make_*` | `CStruct: must compose %s before allocating` | P6opaque.c 96, the same words |
| P9 | `MVM_nativecall_make_carray` | `CArray type must be composed before use` | CArray.c 112, the same text |
| P9 | struct composes, an inlined array of a stubbed struct | `CStruct: can't inline a CArray attribute before its element type's definition` (not needed under Q1f (i)) | CStruct.c 230 |
| Q5 (b) | struct composes | `CStruct: can't lay out an attribute of type %s before its type's definition` | CStruct.c 269 |
| Q7 | CArray `at_pos`, `bind_pos` | `CArray: Index out of bounds` | VMArray.c 162 "MVMArray: Index out of bounds" |

## 5. Questions for the owner (revised after the review)

Each is a choice with what the code and the runs say, and a recommendation.

**Q1. What is an inlined member?** (replaces the old Q5; C1, C2)

*(a) The rule.* Copy (P7: the room holds the bytes, a get is a view, a bind
copies and leaves the value alone), or alias (the bound value becomes the
member). Facts: today the bytes are in the room in one combination of
twelve, and that one aliases; the alias is what makes OB84, OB86 and OB87
memory-unsafe; C copies; a native call already drops the bound value in all
but one case; Rakudo's construction needs no change under copy and its
tests keep their meaning [read] (I could not run the new behaviour).
*Recommend: copy.* It costs the aliasing in CStruct-in-CStruct and `.elems`
on an inlined array of a Raku-made struct (P7, "What changes").

*(b) A value that is not of the member's own type.* Refuse (by STable), or
accept any value of the member's REPR and copy the smaller of the two
sizes. Under copy both are memory-safe; the second slices a subclass as C++
does and lets a narrower or unrelated struct's bytes in. *Recommend:
refuse.* The census counts such binds; by hand none to an inlined member.

*(c) A type object bound to an inlined member.* Refuse, or zero the room.
Today it writes 8 NULL bytes. An inlined member cannot be absent, so a type
object has no meaning there. *Recommend: refuse.* By hand: none.

*(d) An array of unknown length bound to an inlined array.* Refuse, or copy
the room's size from it as C's `memcpy` of the member would. The second
reads past a shorter source. *Recommend: refuse.*

*(e) An `HAS` array in a CUnion.* Today a pointer, silently (size 8 for
`char a[3]`). Refuse the declaration at compose; or lay it out inline as
CStruct does, with P8's checks; or leave it and register it. What works
today: a union whose array is no larger than a pointer and is not its widest
member has C's size by accident, and code that never touches the member from
Raku is right with it; a refusal breaks that declaration, laying out keeps
it and gives every other such union C's size, which is another size than it
has today. *Recommend: refuse*, a close call: the layout the declaration has
is not the one it asks for, a refusal can be lifted later and a layout
cannot be changed twice, and laying out is a feature with its own tests. The
census counts such declarations ("MEMBER CUnion ... CArray inlined"; by
hand none).

*(f) An inlined array whose elements are structs or unions.* Laid out as
the structs, which is C's layout, and read as pointers: a SEGV from Raku
[run]. What works today: a struct that came from C and whose such member
Raku never touches. (i) Refuse the declaration at compose: breaks that. (ii)
Keep the layout and refuse the access: `get_attribute` of such a member
throws, and `bind_attribute` accepts only an array with no counted element,
which is what Rakudo's construction binds, and copies nothing. (iii) Leave
it and register it. Making CArray read struct elements in place is a
feature in any case. *Recommend: (ii).* The census counts them (by hand:
one inlined array, its element a P6int).

**Q2. A type of 1, 2 or 4 bits in `nativesizeof` and `nativecast`** (the old
Q3; one question for both). (a) One byte for both, or (b) refuse both (P3).
For (a): the spec's "on the model of OB28: one byte", and P6opaque gives
such an attribute a byte. For (b): every storage REPR of this layer refuses
such a type (the three structs, CArray), so (a) sizes a type nothing here
can hold; and the byte is not masked to the width. *Recommend: (a), as the
spec says*, with (b) the smaller surprise if the owner thinks the layer
should speak with one voice. Either closes OB83.

**Q3. An inlined array's dimension** (I3). Negative is refused in both
choices. Dimension 0: keep accepting it (C's flexible array member; under
Q1's copy rule its construction writes nothing), or refuse it too.
*Recommend: accept 0.* And the limit: 2147483647 bytes, what the fields
hold, with the specialiser declining offsets its operand cannot hold (P8);
or a smaller limit of 65535 so that every offset fits the operand.
*Recommend: 2147483647*; a struct over 64 KiB is ordinary in C.

**Q4. A second build of a native-call body** (I4). Facts in 2.8. (a) Refuse
a second build of a *built* body; a body with data and no handle is freed
and built (P6). (b) Accept a second build that asks for what the body has
and refuse one that differs. (c) Free and rebuild: a use-after-free under a
concurrent call, and specialised code stays on the old function. All of (a)
and (b) need nqp's `01-basic.t` changed to build `$ptrprint`, a change in
the nqp repository. *Recommend: (a).* Nothing found builds a built body
twice but that test, and (b) is a comparison nobody asks for.

**Q5. P1's refusal from Raku** (I1). A native type stubbed, used in a struct
or CArray, then declared. (a) P1 as it is: the declaration is refused with
P6int's "already in use" text, as it already is for an ordinary class since
Task 1 [run]. (b) Refuse earlier, at the struct's compose, a flattened
member whose type is not composed, with the text of section 4: the error
then names the struct, where the mistake is, but it is a second rule beside
P6opaque's, and it refuses a struct made over a P6int type that is never
composed and means 64 bits (hand-built nqp types do that). *Recommend: (a).*
The census counts both lines.

**Q6. Structs and a second compose** (the old Q2, shortened). Structs refuse
any; CArray, MultiDimArray and NativeRef accept the same layout, defined by
the repossession's comparison (P2). Decided by me unless the owner wants all
six to refuse.

**Q7. In Task 4 or not.**
- OB91 (a negative index into a managed CArray): one line in `at_pos` and
  one in `bind_pos`, for a managed array only (a negative index into memory
  that came from C is C's to allow). *Recommend: in.*
- OB90 (a throwing native call leaks its call VM): there is no one-line
  fix; the throws are inside macros and inside functions the marshalling
  calls, so it needs an owner for the two blocks that outlives a throw.
  *Recommend: out, its own entry.*
- OB92 (the spesh hook's 16-bit offset): one condition at two places.
  *Recommend: in*, with P8.
- The layouts of an inlined array that are not C's (CPPStruct's alignment;
  an array with no shape): they change the size of declarations that exist.
  *Recommend: out, registered (OB95).*

**Decided by me**, each with one defensible answer: Q1's three "with it"
items (the child stored after the checks; CUnion's two missing arms;
CPPStruct's get); P1's sites and the place of the marks (m2); P2's
definition of "the same" (m4) and install-after-the-last-check; P4 whole
(the model is the owner's from Task 3; the bounds are what the writers
write, to be checked against the census); P5 (m1); P6's two MultiDimArray
frees (m3) and the build's "nothing installed before the last throw"; P8's
reading of the dimensions object (row 8); P9; every text that repeats a
neighbour's words. The new texts of section 4 are the owner's to change.

## 6. For the register (revised after the review)

Notes per entry (the register is not edited here):
- **OB39**: reachable from Raku by a stubbed native type [run]. Fix P1; the
  refusal it brings is the one an ordinary class has since Task 1.
- **OB41**: strike "a member of 1, 2 or 4 bits gets no room" in those words;
  the rest is OB89.
- **D12**, **OB83**: one decision (Q2). OB83 reproduced in both arms (696,
  755).
- **OB34**: fix narrowed to `_ulong` and `_ulonglong` by the box's
  signedness (P5).
- **OB48**, **OB55**, **OB59**: fix P4, two passes; the MultiDimArray reader
  reads no slot type and has its barrier; its defects are the negative count
  and the block allocated before three calls that throw.
- **OB57**: the third leak's lines are 571 (library name), 621, 622; the
  symbol name is leaked by a rebuild only when an entry point is handed in.
  The same leak happens on every
  load of a precompiled module whose native sub was called at compile time
  [run]. A rebuild keeps the old function whatever symbol is asked for
  [read].
- **OB58**, **OB85**: fix P2.
- **OB84**: reproduction kept (`inline-bind-wider.raku`), size 40 at 640.
- **OB86**: wider than registered. CPPStruct's `get_attribute` answers the
  type object for an inlined struct-kind member whose first 8 bytes are zero
  and takes the room's content as an inlined array's pointer; the interior
  pointer is freed and reallocated on ordinary builds [run]; the bound
  array's own block is leaked [run].
- **OB87**: fix P7; the aliasing goes.
- **OB88**: four sites by run, not two: also `initialize` (CStruct.c 426)
  and the compose of an inlined array of a stubbed struct (244).
  `MVM_nativecall_make_carray` makes an object of a stubbed CArray type
  [run]; what its `at_pos` then does was not run.
- **OB89**: fix P8; dimension 0 overflows at construction today for the
  reason of OB86, not its own.
- **OB90**: reproduced [run] under LeakSanitizer: 8352 bytes per throwing
  call, and 8 per variadic argument list. The line of the list is 922.
- **OB91**: reproduced [run] on `kb5-a4`: READ of size 8 before the block.
  `kb5-az` cannot show it (the element is read by the Zig P6int, which that
  build does not instrument).
- **row 8**: fix in P8.

New entries, from OB92:
- **OB92**: CStruct's spesh hook stores a member's offset, 32 bits, in the
  16-bit operand of `sp_get_*` / `sp_bind_*` (CStruct.c 1015, 1053): a
  member at offset 65536 or more of a struct is read and written at another
  offset by specialised code, in the interpreter and the JIT; between 32768
  and 65535 by the JIT (that half is OB63). Reproduced from Raku
  (`big-offset.raku`). With the JIT the write is before the struct's block.
  Fix P8.
- **OB93**: `bind_attribute` of the three struct REPRs stores the value as
  the member's cached child before it tests the value (CStruct.c 622,
  CPPStruct.c 603, CUnion.c 553): a refused bind leaves the refused value as
  what the member answers. Reproduced (`inline-bind-refused.raku`). Fix P7.
- **OB94**: an inlined CArray whose elements are structs is laid out as the
  structs (CStruct.c 243-245) and read as pointers (CArray's `at_pos`): a
  SEGV at an address taken from the struct's bytes, from Raku
  (`inline-struct-array.raku`). Q1f.
- **OB95**: layouts of an inlined array that are not C's: CUnion has no arm
  and makes it a pointer; CPPStruct aligns a numeric array as a pointer;
  CStruct gives an array with no shape one element's room at a pointer's
  alignment and then writes a pointer, 8 bytes, into it. Run for the sizes
  (`inline-layout.raku`). Q1e for the first; the others open.
- **OB96**: CUnion's `bind_attribute` has no arm for a CPPStruct or CUnion
  value at a pointer member and writes NULL (`union-pointer-bind.raku`
  [run]). Fix P7.
- **OB97**: the NativeCall REPR's `deserialize` (NativeCall.c 110-136): the
  argument count narrowed to 16 bits unchecked sizes two allocations; the
  argument infos and two references stored without a barrier. Read. Fix P4.
- **OB98**: `MVM_nativecall_build` narrows the argument count to 16 bits
  unchecked (620) and leaks its fresh blocks when a later step throws (593,
  628). Read. Fix P6.
- **OB99**: the C block of a CStruct, CPPStruct or CUnion made by Raku is
  never freed (`gc_cleanup` frees the child table only; the `free` is
  commented out, "XXX ... causes crashes"). Read. A leak per object; and the
  reason a view of an inlined member cannot dangle. Whoever frees the block
  must make a view keep its outer alive. Not Task 4's.
- **OB100**: CStruct's spesh hook tests `MVM_OP_getattrs_i` in the
  `bindattr_i`/`bindattrs_i` case (1031), so a `bindattrs_i` has its name
  register read as a string index. Read, not run. Not Task 4's unless the
  owner says so.
- **OB101**: `MVM_nativecall_refresh` compares, for a CStruct, the address
  of the member with the child's pointer (nativecall.c 965-996), so every
  cached child but an inlined array is dropped after each call, whether or
  not C changed it. Read, and seen in `embedded-after-call.raku`. Harmless
  under P7 (a view is made again); a cost, not a fault.

## 7. Runs for the evidence job (revised after the review)

**The census.** `kb-nativecall-raw/census-instrumentation.py apply|remove`
is written again. It instruments ten files (nativecall.c, the six REPRs of
this task, the NativeCall REPR, and the C P6int and P6num, which are the
code in a `-Dzig-reprs=false` build) and changes no behaviour. Every process
appends to the one file `MVM_KB4_CENSUS` names (`O_APPEND`, one `write` per
line), each line starting with the process's tag, the process's first line
being its command line. Rare events are written as they happen; frequent
ones are counted per process, with a line the first time each is seen and
the counts at exit. The head of the script lists every event and field.
What it counts, by fix:

| Fix | Event |
|---|---|
| P1 | `MEMBER`: every attribute of every struct compose, with the member type's "composed" and "used"; `ELEMENT`: every element or referent type the other three take a width from; `P6COMPOSE`: every compose of a type a layout was taken from earlier in the process, "would-refuse" or "same" |
| P2 | `COMPOSE`: first or second, and for a second "identical" or "differs", for all six |
| P3, P9 | `SIZEOF` and `CAST` by REPR, width, signedness, and whether a struct type has REPR data |
| P5 | `UNSIGNED_ARG`: every object argument at the five unsigned functions, by REPR, width, the box's signedness, the value's sign; `VARIADIC` |
| P6 | `SETDIM ok` and `cas-failed`; `MDCLONE`; `BUILD` with the body's state and "identical" or "differs"; `SETUP_FAILED` |
| P7 | `BIND` and `GET` of object members by outer REPR, kind, inlined, concrete, the value's type and size against the member's, and whose memory the value has |
| P8 | in `MEMBER`: the `dimensions` object's REPR and concreteness, the dimension, the width |
| P4 | `READ`: every struct row with its counts and largest offset, child slot and initialize slot; the rows of the other four readers by value |

**Verified** [run]. Built once (`kbt-census`, `-Dzig-reprs=false`, exit 0);
`remove` restored the tree (`git status --short` showed no `src/` line).
Against it, by hand:
- nqp `t/nativecall/01-basic.t`: three `BUILD` lines, the third "built
  differs sym=printf previous_sym=printf": the file's three builds.
- `t/04-nativecall/06-struct.t`: one bind of a concrete CArray of another
  type to a pointer member and one of a type object (the file's lines 25,
  29); two CStruct and two Str binds (71-72, 81-82); one `SIZEOF` of a
  CStruct (189); one bind to an inlined CArray, exact type, managed (the
  `.new` at 201); twelve builds, one per native sub.
- `12-sizeof.t`: 17 `SIZEOF`, the file's 17 tests. `13-union.t`,
  `25-embedded.t`, `26-varargs.t`, `09-nativecast.t`: the composes, the one
  inlined bind of 25, the variadic arguments of 26, the casts of 09 by
  width.
- `02-simple-args.t` fails tests 17 and 18 on the census build exactly as
  on `kb5-c4` (the known OB15a), so the instrumentation changes nothing
  there.
- The kept reproductions: `recompose.nqp` gives "second differs" and
  "second identical" for each of the six; `setdimensions-twice.nqp` one
  `SETDIM cas-failed`; `clone-multidim.nqp` one `MDCLONE`;
  `build-twice.nqp` two "built identical"; `variadic-unsigned.raku` one
  `UNSIGNED_ARG`; `stub-native-member.raku` one `MEMBER ... composed=0` and
  one `P6COMPOSE ... would-refuse`; a precompiled module of four struct
  types four `READ` rows with the right counts.

Not seen by hand, so unverified that the event is right when it fires: a
`BIND` with "another-room"; `UNCOUNTED` (more than 2048 distinct counted
keys in one process).

**Commands** (the build first; `<work>` is an absolute directory outside
every repository):
```
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
python3 traces/llm/bench/kb-nativecall-raw/census-instrumentation.py apply
PB_BUILD_MAX_LOAD=12 sh traces/llm/bench/pb-base-raw/build.sh "kbt-census -Dzig-reprs=false"
python3 traces/llm/bench/kb-nativecall-raw/census-instrumentation.py remove
git status --short        # no src/ line
sh traces/llm/bench/kb-nativecall-raw/run-census.sh \
    "$PWD/.superpowers/pb/kbt-census/lib" <work>
python3 traces/llm/bench/kb-nativecall-raw/summarise-census.py <work>/log/*.tsv
```
`run-census.sh` runs the nqp build, nqp's `make test`, the Rakudo build and
Rakudo's `make test` (which has `t/04-nativecall`, 31 files), one log per
stage. Roast is not in it; three roast files name `is native`
(`S12-attributes/native.t`, `S29-os/system.t`,
`S17-procasync/windows-print-raw-args.raku`) and two declare a struct REPR
(`S02-types/int-uint.t`, `S12-attributes/native.t`); they could be run
against the build by hand, on the latest upstream roast with its commit
recorded. Then remove the `kbt-census` prefix. The summary's figures
that must be zero for a fix to change nothing that works: "composes P1
would refuse", "second composes", "builds of a body that was built" (but
for nqp's test), binds to an inlined member "of a type object", "of a value
not of the member's own type" and "of a value whose memory is another
inlined member's room", `nativesizeof` and `nativecast` below 8 bits,
`nativesizeof` or `nativecast` of a struct type without REPR data, inlined
arrays with a dimension below 0, `MEMBER CUnion ... CArray inlined` (Q1e).
Inlined arrays of a struct element (Q1f) need not be zero under (ii); their
number says how many declarations (i) would refuse.

**The reproductions** take minutes and can be run again at any time:
```
sh traces/llm/bench/ob-repro/KB4-nativecall/run-raku.sh <out> kb5-zz kb5-c4
ASAN_OPTIONS=detect_leaks=0 KB4_SETTINGS=spesh \
  KB4_RAKUDO_BIN=$PWD/.superpowers/pb/kba-zz/bin/rakudo-m \
  sh traces/llm/bench/ob-repro/KB4-nativecall/run-raku.sh <out-asan> kb5-a4 kb5-az
```
Nothing else of this step is long. No suite was run and none is needed
before the rulings.

## 8. Not run, and unsure (revised after the review)

- **The proposed behaviour was run nowhere**: there is no code. Every
  "testable" above is a claim about code to be written. In particular that
  Rakudo's tests keep passing under P7 is argued from what the tests do
  (2.11), not shown.
- P4's use of `MVM_serialization_force_stable` on an inlined member's STable
  inside a struct reader is taken from MultiDimArray's reader; I did not
  check that it is safe at that point for a struct type, nor what a row that
  inlines itself does to it. The fallback is to check the member's size
  against the room where a view is first made.
- P4's two passes over an *object's* row (the NativeCall reader) assume the
  read position can be put back there as for REPR data; I read that only
  for REPR data (P6opaque.c 1272, 1368).
- Whether a half-read NativeCall body can be marked by the collector (its
  count is set before its arrays are filled) I could not settle by reading;
  I believe no collection can run inside the reader. P4's order (count
  last) makes the question moot.
- OB55, OB59, OB97, OB98, OB99, OB100: read only.
- The JIT: I read none of it. "The JIT reads the operand signed" is OB63's
  finding and what `big-offset.raku` shows at 40008; that the write lands
  before the block follows from it and was not seen (AddressSanitizer does
  not see JIT code).
- A second thread in any window (P6's build, P7's copy) is by reading.
- The libffi file: not read beyond what the review read, not run.
- The ecosystem: whether modules keep a bound value and write through it
  after binding it to a CStruct-in-CStruct member (the aliasing P7 ends),
  call `.elems` on an inlined array of a struct they made, stub native types
  before use, or build a native-call body twice. The census covers the nqp
  and Rakudo trees only.
- The census's `BIND ... another-room` and `UNCOUNTED` were not seen fire.
  The census build was made from a tree whose `traces` pointer was not yet
  moved; the instrumented sources are 240095695's.
- In 2.11 the CPPStruct and CUnion line numbers are from one reading each;
  the behaviour in the table is from the runs.
- Which rows are bugs, and Q1 to Q7, are the owner's.

## 9. Files

- `ob-repro/KB4-nativecall/`: `run.sh` and the nqp reproductions, unchanged;
  `run-raku.sh`, revised (cases with an environment, `KB4_SETTINGS`,
  `KB4_ONLY`, a shortener that keeps the frames of the native-call files);
  `raku/`, 31 programs with their `.cases` files and `modlib/`: the four of
  the first version, the review's ten (copies of `review/`), and 17 of the
  revision; `review/`, the reviewer's, untouched.
- `kb-nativecall-raw/`: `repro-raku-revised/` and
  `repro-raku-asan-revised/`, the new outputs with `summary.tsv`; the four
  directories of the first version, untouched; `census-instrumentation.py`,
  `run-census.sh`, `summarise-census.py`, written again or revised.
- `kb-nativecall-proposal.md`: this file.
