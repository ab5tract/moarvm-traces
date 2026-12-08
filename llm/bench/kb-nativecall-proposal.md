# The native-call REPRs and nativecall.c: a proposal (Step 0 of Task 4)

This is the proposal for the known defects of the five native-call REPRs
(CStruct, CPPStruct, CUnion, CArray, MultiDimArray), of NativeRef and the
NativeCall REPR, and of `src/core/nativecall.c`, at the tip of
`zig-known-bugs` (240095695). Nothing under `src/` is changed in this step;
the code is the owner's to rule on. The form is that of
`kb-p6opaque-proposal.md`.

Every statement is marked **[run]** (a run showed it) or **[read]** (the code
says it). The runs are on the kb5 prefixes, the code at the tip, under the
specialiser on (`spesh`) and off (`nospesh`): the ordinary C control `kb5-c4`
(`-Dzig-reprs=false`), the default build `kb5-zz`, and the AddressSanitizer
builds `kb5-a4` and `kb5-az`. The programs are under
`ob-repro/KB4-nativecall/` with `run.sh` and `run-raku.sh`; the kept outputs
are under `kb-nativecall-raw/` (`repro/`, `repro-asan/`, `repro-raku/`,
`repro-raku-asan/`). The native-call REPRs are the same C in the kb4 and kb5
sets.

## 1. In short

Reproduced by a run: OB39 (the five REPRs lay storage out from another
type's spec without marking it used), OB58 (six REPRs accept a second
compose with another layout; a second compose CArray itself refuses frees its
REPR data and nulls the pointer, so the existing array then segfaults), OB48
(the three struct REPRs' `deserialize_repr_data` reads three counts unchecked
and leaks on a throw), OB34 (a variadic unsigned argument narrower than 64
bits is read with the signed getter), D12 (`nativesizeof` of a 1/2/4-bit type
is 0), OB57 (three genuine VM leaks: `set_dimensions` on a failed CAS,
`clone`'s `copy_to`, and a rebuilt native-call body), and two new findings
(a `nativecast` to a 1/2/4-bit type reads 8 bytes past the source; binding a
wider subclass to an inlined CStruct member copies the value's size).

Confirmed by reading, with the reason no run can show it: OB55 (CArray and
MultiDimArray readers trust `elem_size`/`elem_kind`/counts) and OB59 (the
struct readers store member types and name maps without a write barrier) are
the reader-soundness and barrier analogues of OB64/OB48; a run would need a
hand-built serialization context whose object is in the nursery of the
loading process, which was not built.

Proposed to be struck as registered: the OB41 "member gets no room" half —
the three struct REPRs already **refuse** a 1/2/4-bit member at compose (the
"multiple of 8 bits wide" guard), so no member ever gets `bits / 8 == 0`
room. D12 (the `nativesizeof` half) stays and is real.

## 2. Each entry at the tip

| Entry | REPR / file | At the tip | Raku reach |
|---|---|---|---|
| OB39 | CStruct, CPPStruct, CUnion, CArray, MultiDimArray compose + reader | **reproduced** [run]: a member/element type composed to 8 bits *after* the struct/array laid out from it at 64 bits is accepted; values then wrong | none (the HOWs compose a type in its declaring unit; no path composes a member type late) [read] |
| OB58 | CArray, MultiDimArray, NativeRef, CStruct, CPPStruct, CUnion compose | **reproduced** [run]: a second compose with another layout is accepted by all six; CArray's own refusal path nulls `REPR_data` and the existing array then segfaults | yes, CArray: `Metamodel::Primitives.compose_type` [run] |
| OB48 | CStruct, CPPStruct, CUnion `deserialize_repr_data` | **reproduced** [run]: an unchecked attribute count asks `MVM_malloc` for ~2^64 bytes (process ends); a read that throws leaks the REPR data and its arrays | a crafted/damaged `.moarvm` (`rows/struct-row.py`); no ordinary Raku program [read] |
| OB34 | nativecall.c unmarshal | **reproduced** [run]: a uint8 box of 255 passed variadically as `%lu` prints 18446744073709551615 | yes: `nativecast` to an unsigned narrow P6int type, passed to a variadic `is native` sub [run] |
| OB41 (member) | CStruct, CPPStruct, CUnion compose | **not a defect** [run]: a 1/2/4-bit member is refused ("multiple of 8 bits wide"); none reaches `bits / 8` | n/a |
| D12 | nativecall.c `MVM_nativecall_sizeof` | **reproduced** [run]: `nativesizeof` of a 1/2/4-bit type is 0; Pointer arithmetic over it moves 0 bytes | yes: `nativesizeof`, `Pointer[T].add` [run] |
| row 8 | CStruct, CPPStruct compose | **reproduced** [run]: the object under an attribute's `dimensions` key is read as P6opaque REPR data (its `pos_del_slot`), whatever its REPR | yes, but only through a hand-built attribute hash; Rakudo always passes `nqp::list_i` [read] |
| OB57 | MultiDimArray, nativecall.c | **reproduced** [run]: three VM leaks, each persisting under `--full-cleanup` | yes: a shaped array given dimensions twice or cloned; a native sub whose body is rebuilt [run] |
| OB55 | CArray, MultiDimArray `deserialize_repr_data` | **read**: `elem_size`/`elem_kind`/counts trusted, block allocated before the reads | a crafted `.moarvm` [read] |
| OB59 | CStruct, CPPStruct, CUnion `deserialize_repr_data` | **read**: `member_types` and name-map refs stored by plain assignment, no write barrier (unlike the `flattened_stables` line just above) | a hand-built SC with a nursery object [read] |
| new: sub-byte cast | nativecall.c `nativecall_cast` | **reproduced** [run]: a cast to a 1/2/4-bit type reads 8 bytes (the `default` arm) past a 1-byte source; heap overflow under AddressSanitizer | yes: `nativecast(nibble, ...)` [run] |
| new: inlined bind | CStruct `bind_attribute` | **reproduced** [run]: binding a wider subclass to an inlined CStruct member copies the value's `struct_size`, past the member's room | yes: a `HAS Inner $.inner` bound a `Bigger is Inner` [run] |

### 2.1 OB39 — storage laid out from a type whose composition is not fixed

[run] `layout/late-compose.nqp` on `kb5-zz`/`kb5-c4`: a P6int element type is
left uncomposed, used as the element of a CArray or a flattened member of a
CStruct/CPPStruct/CUnion (which lays out 8 bytes from its 64-bit default
storage spec), and *then* composed to 8 bits. The late first compose is
**accepted**. The struct member then reads `a=8` where it held
72623859790382856; the CArray reads elements `8,2,3` where it held
`72623859790382856,2,3`. [run] On `kb5-az` the CArray, after a bind of -1 to
an 8-bit element, shows the element's 8 bytes as 255 (the byte the narrowed
element wrote, read back wide) — a value confusion, not a memory fault,
because a first compose can only narrow.

[read] The layout-taking sites, each of which should mark the type used:
- CStruct/CPPStruct/CUnion compose, a flattened int/num member:
  `flattened_stables[i] = STABLE(type)` with `bits`/`align` from the member
  type's storage spec (CStruct.c ~182-197, the same in the other two).
- an inlined CArray member: `elem_size`, `elem_kind` and the element type's
  size/align (CStruct.c ~219-256).
- an inlined CStruct/CPPStruct/CUnion member: the member type's
  `struct_size`/`struct_align` (CStruct.c ~258-311).
- CArray compose: `elem_size` and `elem_kind` from the element type's storage
  spec or `struct_size` (CArray.c).
- MultiDimArray compose: the slot kind and `elem_size` from the element type's
  storage spec (MultiDimArray.c).
- NativeRef compose: `primitive_type`/`ref_kind`/`is_unsigned` from the
  referenced type's storage spec (NativeRef.c).

[read] Not reachable from a plain Raku program: a native type's HOW
(`NativeHOW`, `NativeRefHOW`) composes the REPR in the unit that declares the
type, before it can be a member elsewhere; no caller composes a member type
after the enclosing struct. The defect is reached only by hand-built
`nqp::composetype` ordering, as the reproduction does.

### 2.2 OB58 — a second compose with another layout

[run] `recompose/recompose.nqp`, `KB4_SECOND=other`, on `kb5-zz`: with an
object of the type already made, a second compose giving another layout is
**accepted** by all six — CArray `1,2,3`→`1,0,0`; MultiDimArray then throws
"Cannot access 1 dimension array with 2 indices"; NativeRef accepted;
CStruct/CPPStruct size 16→2 (`a=8 b=7`); CUnion size 8→1. [run]
`KB4_SECOND=same` (the identical layout) is accepted everywhere. [run]
`KB4_SECOND=fails` on CArray (a second compose of an element width CArray
itself refuses) exits 139: CArray's compose stores the new REPR data pointer
*before* its width check (CArray.c ~31) and on failure does
`MVM_free(repr_data); st->REPR_data = NULL;` (CArray.c ~36-41), so the
existing array's next access dereferences NULL. The other five leave the old
REPR data block leaked when they overwrite the pointer.

[run] From Raku, `raku/carray-recompose.raku` on `kb5-zz`/`kb5-c4`:
`Metamodel::Primitives.compose_type(CArray[int64], { array => { type =>
int8 } })` is a public path with no `nqp::` op; an array made before reads
`1,2,3` and after reads `1,0,0`.

[read] No HOW of nqp or Rakudo composes a REPR twice: `REPRComposeProtocol`
guards on `$!composed_repr`, `NativeRefHOW` on `$!repr_composed`, `NativeHOW`
on `is_composed`, nqp's `NQPClassHOW`/`NQPNativeHOW` on `$!composed`. So a
refusal in the REPR changes no ordinary path.

### 2.3 OB48 — the struct readers trust three counts and leak on a throw

[run] `rows/struct-row.py` damages a serialized CStruct type in place, then
`rows/use-struct.nqp` uses it, on `kb5-zz`/`kb5-c4`/`kb5-a4`/`kb5-az`:
- `count-negative` (the attribute count -1): `MoarVM panic: Memory
  allocation failed; could not allocate 18446744073709551612 bytes` — the
  four `MVM_malloc(sizeof(...) * num_attributes)` take the count unchecked
  (CStruct.c 890-893).
- `member-ref-throw` (the first member_type reference's kind byte set to
  127): `Serialization Error: Unimplemented case of read_ref`, and on
  `kb5-az` LeakSanitizer reports 136 bytes in 5 allocations — the REPR data
  (882) and the four arrays (890-893) — leaked because the throwing read runs
  after they are allocated.

[read] `num_classes` and `num_slots` are read likewise and size
`MVM_malloc(sizeof(...) * (1 + count))`; a -1 there gives a 0-byte block into
which the end marker is written (CStruct.c 909-924). The script does not
reach those two counts (the name map between them is a nested hash the script
does not parse), so they are confirmed by reading only.

### 2.4 OB34 — a variadic unsigned argument read with the signed getter

[run] `raku/variadic-unsigned.raku` on `kb5-zz`/`kb5-c4`: a uint8 box of 255,
made by `nativecast(OwnUnsigned8, CArray[uint8].new(255))` (no `nqp::` op),
passed to a variadic `is native` sub as `%lu`, prints
18446744073709551615; a `uint8` *variable* of 255 prints 255. The box is not
an `Int`, so Rakudo's dispatcher does not unbox it and it reaches
`determine_type_from_arg` as an object, where the unsigned unmarshal
functions (`MVM_nativecall_unmarshal_ulong` etc.) read it with
`MVM_repr_get_int`, which sign-extends (nativecall.c ~354-392).

### 2.5 OB41 (member half) — not a defect at the tip

[run] `subbyte/subbyte-members.nqp` on `kb5-c4`: a member of 1, 2 or 4 bits
is **refused** at compose — "CStruct only supports native types that are a
multiple of 8 bits wide (was passed: 4)" (and the CPPStruct/CUnion wordings);
8 bits composes (CStruct size 2, CUnion size 1). The `bits % 8` guard
(CStruct.c ~334) fires before the `cur_size += bits / 8` the entry cites, so
no member reaches zero room. The "member gets no room" claim is **proposed to
be struck** for all three struct REPRs. (This half was registered "read only;
not run"; the run shows the guard.)

### 2.6 D12 — nativesizeof of a sub-byte type is 0

[run] `subbyte/subbyte-members.nqp` `KB4_SUBBYTE=sizeof` on `kb5-c4`:
`nqp::nativecallsizeof` of a P6int type is 0 at 1, 2 and 4 bits, 1 at 8, 2 at
16, 4 at a 32-bit P6num. [run] `raku/nativesizeof.raku`: `nativesizeof`
(which is `nqp::nativecallsizeof`, NativeCall.rakumod 478) of a 4-bit `nibble`
is 0, and `Pointer[nibble].add(2) - $pointer` is 0 bytes (8 expected): the
`MVM_nativecall_sizeof` returns `((MVMP6intREPRData *)...)->bits / 8`
(nativecall.c ~874). [read] The "reads REPR data not the spec" half of D12 is
no longer observable since OB30 (compose stores `bits` only after the
checks), so only the `/ 8` truncation to 0 remains.

### 2.7 Row 8 — the dimensions object read as P6opaque REPR data

[run] `dimensions/dimensions-objects.nqp` on `kb5-zz`, CStruct and CPPStruct:
with the object under an attribute's `dimensions` key being
- `list_i` (what Rakudo passes for `HAS int32 @.a[3]`): composed, size 16
  (three elements inline) — works by luck, VMArray's `elem_size` low bytes
  read as `pos_del_slot` happen to be non-negative;
- `absent`, `opaque` (a class with no positional delegate), `hash`:
  composed, size 8 — the dimensions silently ignored;
- `list`, `delegate`: refused inside with "MVMArray: atpos expected object
  register";
- `int-box`, `num-box`: refused "This representation (P6int/P6num) does not
  support elems";
- `multidim`: refused "Only one dimensions supported in CStruct attribute".

[read] The cast is CStruct.c 165-169: it reads
`((MVMP6opaqueREPRData *)STABLE(dimensions)->REPR_data)->pos_del_slot` of any
`dimensions` object. `pos_del_slot` is an `MVMint16` at offset 2 of P6opaque's
REPR data; for a VMArray the bytes at offset 2 fall inside `elem_size`
(`size_t`), so a small array reads a non-negative delegate slot and the count
is taken. The silent-ignore cases are the quiet harm.

### 2.8 OB57 — three VM leaks

[run] All three persist under `--full-cleanup` (so they are not live objects
the final sweep would free), under both `kb5-a4` and `kb5-az`, leak detection
on:
- `leaks/setdimensions-twice.nqp`: 32 bytes at `set_dimensions`
  (MultiDimArray.c:700) — the storage is `MVM_calloc`'d before the atomic
  compare-and-set and, when the CAS fails (a second `setdimensions`), is not
  freed before the "can only set dimensions once" throw.
- `leaks/clone-multidim.nqp`: 16 bytes at `allocate` (MultiDimArray.c:62) —
  `clone`'s `copy_to` (MultiDimArray.c:701) overwrites `body->dimensions`
  with a fresh `MVM_malloc` without freeing the block `allocate` made.
- `leaks/build-twice.nqp`: the argument-type array (622), the argument-info
  array (621) and the symbol name (571) of `MVM_nativecall_build`, once per
  rebuild — building a native call on a body built before overwrites those
  fields without freeing the earlier allocations.

[read] This is whose leak: all three are the VM's, not the tests'. The two
nqp test files of OB57 (`t/nqp/102-multidim.t`, `t/nativecall/01-basic.t`)
only exercise these paths — a second `setdimensions`, a clone, and (the
test's own slip) a native-call body built twice. The register's "not
triaged" is resolved.

### 2.9 OB55 and OB59 — read only

[read] OB55: `CArray` `deserialize_repr_data` (CArray.c 493-501) allocates the
REPR data, then reads `elem_size`, `elem_type`, `elem_kind` with no check and
no barrier on `elem_type`; `MultiDimArray` (MultiDimArray.c 444-468) reads
`num_dimensions` and the slot type likewise. [read] OB59: in the three struct
readers the `flattened_stables[i]` store uses `MVM_ASSIGN_REF` with
`&(st->header)` (CStruct.c 901), but the very next line
`member_types[i] = MVM_serialization_read_ref(...)` (906) and the name-map
`class_key`/`name_map` stores (911-913) are plain assignments with no barrier.
A run would need a hand-built serialization context whose stored object is in
the loading process's nursery while the STable is in gen2; that was not built.

### 2.10 The two new findings

[run] Sub-byte `nativecast`: `raku/nativecast-subbyte.raku` on `kb5-az`:
`nativecast(nibble, CArray[uint8].new(7))` gives a heap-buffer-overflow READ
of size 8 at `nativecall_cast` (nativecall.c:696), "0 bytes after a 4-byte
region" allocated in `CArray.c:114` — the `switch (ss->bits)` has cases 8,
16, 32 and a `default` that reads `*(MVMint64 *)`, so a 1/2/4-bit target hits
`default` and reads 8 bytes. On `kb5-zz` it prints 7 (the extra bytes are 0).
Memory-unsafe from pure Raku.

[run] Inlined-struct bind: a `class Bigger is Inner` bound to a `HAS Inner
$.inner` member copies the value's type's `struct_size` (CStruct.c 640-642
check only the REPR id): on `kb5-zz` `tail` 7→0; on `kb5-az` a
heap-buffer-overflow WRITE of size 40 at `bind_attribute` (CStruct.c:640), "0
bytes after an 8-byte region". Memory-unsafe from pure Raku.

## 3. The proposal

Each fix gives the behaviour as a testable definition, where it goes,
alternatives, callers, the messages word for word, and the serialization /
in-memory effect. "Decided by me" marks what needs no owner ruling; the open
questions are gathered in section 5.

### P1 — OB39: mark a type used where its layout is taken

**Behaviour.** When a native-call REPR lays storage out from another type's
storage spec, it calls `MVM_6model_note_type_used(STABLE(that_type))`, as
P6int/P6num do on their own type and VMArray does on an element type whose
kind it takes. A later *first* compose of that type to another width or
signedness is then refused with the P6int/P6num texts already shipped (OB-era
"already in use"): a type already laid into a struct, array, multi-dim array
or native reference may no longer change shape.

Testable: compose a P6int element/member type after it is laid into a
CStruct/CPPStruct/CUnion/CArray/MultiDimArray/NativeRef, to another width —
refused with "MVMP6int: Type %s is already in use and cannot be composed with
another width or signedness"; a first compose of a type *not* yet laid in
still succeeds; composing to the *same* width still succeeds (a no-op first
compose).

**Where.** The sites in 2.1: CStruct/CPPStruct/CUnion compose (each flattened
int/num member, each inlined-array element type, each inlined-struct member
type), CArray compose (the element type), MultiDimArray compose (the element
type when its kind is taken, i.e. not an object slot), NativeRef compose (the
referenced type). The same calls go in each REPR's `deserialize_repr_data`
once P4 (the reader) runs, so a loaded type marks what it uses too.

**Alternatives.** (a) Mark only in compose, not the reader — a loaded module
would not mark, and a late compose after load would slip through; rejected.
(b) A new "already laid out" refusal distinct from P6int's — needless, the
existing "already in use" text is exactly true. (c) Do nothing and accept the
value confusion — rejected, it is a silent wrong-answer bug.

**Callers.** [read] No nqp or Rakudo path composes a member/element type
after the enclosing type (2.1). The census (section 7) counts every type that
would be marked and every first compose that a mark would then refuse across
the nqp and Rakudo suites; the expectation is many marks and zero new
refusals.

**Messages.** None new; the P6int/P6num "already in use" texts are reused.

**Format / layout.** None. `type_has_been_used` is a runtime STable flag, not
serialized.

### P2 — OB58: a second compose is refused (structs) or must match (arrays, ref)

**Behaviour.** From the first successful compose:
- CStruct, CPPStruct, CUnion refuse *any* second compose, on P6opaque's
  model (a struct's layout, once fixed, is identity).
- CArray, MultiDimArray, NativeRef accept a second compose that asks for the
  identical layout (a harmless re-run) and refuse one that differs, on
  VMArray's model.
- CArray's compose validates the element width *before* it stores the REPR
  data pointer, so a refused compose leaves the existing REPR data in place
  (fixing the exit-139 crash of 2.2).

Testable: make an object of a composed type; a second compose with another
layout is refused and the object still reads its first-layout values; for
CArray/MultiDim/NativeRef a second compose with the same layout is accepted.

**Where.** A guard at the top of each REPR's `compose`, reading a "composed"
mark (see "Format"). For CArray, move the `st->REPR_data = repr_data`
assignment below the width check.

**Alternatives.** (a) All six refuse any second compose — simpler, but
VMArray and P6int allow an identical re-compose and the array REPRs should
match their neighbour; put to the owner (Q2). (b) All six allow same-layout —
but a struct's name map and child layout make "same" expensive to compare and
no caller needs it; structs refuse outright.

**Callers.** [read] None second-composes (2.2); the change is observable only
through `Metamodel::Primitives.compose_type` and direct `nqp::composetype`.

**Messages.** Word for word in section 4. The struct refusal follows
P6opaque's "Type %s is already composed"; the array/ref "another layout"
refusal follows VMArray's "already composed with another element kind".

**Format / layout.** A composed type needs a mark the guard reads. The
struct/CArray/NativeRef REPR data already distinguishes "no REPR data yet"
(`st->REPR_data == NULL`) from composed, so the guard is `if (st->REPR_data)`
— no new field, no format change. (MultiDimArray likewise.) A written file
stays readable: the flag is not serialized; a loaded type is composed by its
reader, which sets `REPR_data`, and is never composed again.

### P3 — D12 and the sub-byte cast: one byte, not zero; one-byte reads

**Behaviour.** `MVM_nativecall_sizeof` of a native integer/number type of 1,
2 or 4 bits answers 1, not 0 (OB28's model, where P6opaque rounds a sub-byte
attribute up to a byte). `nativecall_cast` of a 1/2/4-bit target reads one
byte, not eight.

Testable: `nativesizeof` of a 4-bit `nibble` is 1; `Pointer[nibble].add(1)`
moves 1 byte; `nativecast(nibble, <one byte>)` reads one byte and never past
the source.

**Where.** `MVM_nativecall_sizeof` (nativecall.c ~866-886): round
`bits / 8` up for a sub-byte width (`(bits + 7) / 8`). `nativecall_cast`
(nativecall.c ~696, ~755): a `case` for sub-byte widths that reads one byte,
or a refusal (Q3).

**Alternatives.** (a) Refuse a sub-byte `nativesizeof`/`nativecast` outright —
cleaner in C terms (C has no sub-byte stand-alone type) but breaks the
Pointer-arithmetic the register expects fixed; put the cast half to the owner
(Q3). (b) Leave `nativesizeof` 0 and fix only the cast — Pointer arithmetic
stays broken; rejected.

**Callers.** [read] NativeCall.rakumod calls `nativecallsizeof` for `bool`,
`size_t`, `ssize_t` (all ≥ 8 bits, unaffected) and NativeCall/Types.rakumod
for Pointer arithmetic `nativecallsizeof(TValue) * $off` — the sub-byte case
is exactly D12's harm, fixed by the one-byte answer.

**Messages.** None, unless the owner chooses a cast refusal (Q3), whose text
is drafted in section 4.

**Format / layout.** None.

### P4 — OB48, OB55, OB59: sound struct/array readers

**Behaviour.** The three struct readers and the CArray/MultiDimArray readers
(a) read every count, then compare it before any array is sized from it (a
negative or oversize count is a serialization error, not a `MVM_malloc` of
~2^64), (b) allocate and fill so that a throw frees what was allocated (no
leak on a malformed file), and (c) store every object reference with
`MVM_ASSIGN_REF` on `&(st->header)` (the `member_types`, name-map and
CArray/MultiDim `elem_type` stores join `flattened_stables`, which already
does).

Testable: a damaged file (negative/oversize count, or a reference that
throws) is refused with a serialization error and leaks nothing under
LeakSanitizer; a sound file still loads byte-for-byte as before.

**Where.** `deserialize_repr_data` of CStruct, CPPStruct, CUnion (the OB64
model used for P6opaque), CArray, MultiDimArray.

**Alternatives.** (a) Check only the counts, not the barrier — leaves OB59;
(b) barrier only — leaves OB48. Both halves are the same reader; do both.

**Callers.** A reader runs on every load of a module that holds such a type;
the change refuses only malformed data and must leave every sound file
reading identically (argued from the writer: `serialize_repr_data` writes the
same counts the reader will now bound-check against the data actually
present).

**Messages.** A serialization error in the neighbours' words; drafted in
section 4.

**Format / layout.** None. The bytes written are unchanged; only malformed
bytes are now refused rather than trusted.

### P5 — OB34: the unsigned getter for unsigned unmarshalling

**Behaviour.** The five unsigned unmarshal functions (`uchar`, `ushort`,
`uint`, `ulong`, `ulonglong`) read the boxed argument with
`MVM_repr_get_uint`, which does not sign-extend, so a narrow unsigned box
arrives as its unsigned value.

Testable: a uint8 box of 255 passed variadically as `%lu` prints 255.

**Where.** `MVM_nativecall_unmarshal_u*` (nativecall.c ~354-392).

**Alternatives.** (a) Also change how `determine_type_from_arg` chooses
ARG_ULONG vs ARG_LONG — not needed; on a 64-bit `long` the two C calls are
the same width, so only the getter's sign-extension is the bug. (b) Unbox in
the dispatcher so the value never reaches here as an object — a Rakudo
change, out of this REPR's scope.

**Callers.** [read] The getter change is invisible to a correctly-signed box
and corrects the wrong-signed one; no caller depends on the sign extension.

**Messages / format.** None.

### P6 — OB57: free what a failed path or a rebuild drops

**Behaviour.**
- `set_dimensions`: on a failed CAS, free the freshly allocated storage
  before the "can only set dimensions once" throw (or test `slots.any`
  before allocating).
- `copy_to`: free (or reuse) the `dimensions` block `allocate` made before
  overwriting it.
- `MVM_nativecall_build`: free the body's existing `arg_types`, `arg_info`,
  symbol name and library name before overwriting them (and reset
  `entry_point`), so a rebuilt body leaks nothing.

Testable: the three `leaks/` programs leave no LeakSanitizer report under
`--full-cleanup`.

**Where.** MultiDimArray.c `set_dimensions` (~700) and `copy_to` (~701);
nativecall.c `MVM_nativecall_build` (~571, 621, 622).

**Alternatives.** For the native-call rebuild, (a) free-and-rebuild (above) or
(b) refuse a second build on an already-built body — the nqp test
`01-basic.t` would then need its slip fixed (build the fresh `$ptrprint`, not
`$printf` again); put to the owner (Q4). Free-and-rebuild changes no
behaviour and is the safe default.

**Messages / format.** None (unless Q4 chooses a refusal).

### P7 — the two new findings

**Behaviour.** (a) `nativecall_cast` reads one byte for a sub-byte target
(folded into P3). (b) `bind_attribute` of an inlined CStruct member copies at
most the member's own room, so binding a wider subclass cannot write past it
— it copies `min(value struct_size, member struct_size)`, or refuses a value
whose type is not the member's exact type.

**Where.** CStruct.c `bind_attribute` (~640-642), and the matching
CPPStruct/CUnion arms if present.

**Alternatives.** Copy the member's size (safe, silently truncates the extra)
vs refuse a non-exact type (strict). Put to the owner (Q5).

**Messages / format.** A refusal text drafted in section 4 if Q5 chooses
strict.

## 4. Every message, word for word

| Fix | Site | Proposed text | Neighbour it follows |
|---|---|---|---|
| P2 | CStruct compose, 2nd compose | `CStruct: Type %s is already composed` | P6opaque "Type %s is already composed" |
| P2 | CPPStruct compose | `CPPStruct: Type %s is already composed` | as above |
| P2 | CUnion compose | `CUnion: Type %s is already composed` | as above |
| P2 | CArray compose, differing 2nd | `CArray: Type %s is already composed with another element type` | VMArray "MVMArray: Type %s is already composed with another element kind" |
| P2 | MultiDimArray compose, differing 2nd | `MultiDimArray: Type %s is already composed with another element type or dimension count` | as above |
| P2 | NativeRef compose, differing 2nd | `NativeRef: Type %s is already composed with another referent type` | as above |
| P4 | struct/array readers, bad count | `Serialization error: %s REPR data of type %s has an out-of-range count` | serialization.c "Serialization error: ..." |
| P3 (Q3) | nativecall_cast, sub-byte refusal | `Cannot cast to a native type narrower than one byte` | nativecall.c adhoc throws |
| P6 (Q4) | build, 2nd build refusal | `Cannot build a native call on a routine that is already built` | nativecall.c adhoc throws |
| P7 (Q5) | inlined struct bind, wrong type | `Can only store a value of the inlined member's exact type` | CStruct.c bind adhoc throws |

The struct refusal uses `MVM_6model_get_stable_debug_name` for `%s` (as
P6opaque's does), which prints `<anon>` when there is no debug name.

## 5. Questions for the owner (with a recommendation each)

**Q1 — OB41 strike.** The three struct REPRs refuse a 1/2/4-bit member at
compose, so the "member gets no room" half of OB41 does not reproduce. Strike
that half (keep D12)? *Recommend: strike; note in the register that the
`bits % 8` guard forecloses it. No struct layout or offset changes, so no
ecosystem/ABI effect. (In C a bit-field member shares a storage unit and the
struct's size is the compiler's; MoarVM's CStruct never modelled bit-fields
and this change keeps it that way — it simply keeps refusing them.)*

**Q2 — OB58 structs vs arrays.** Refuse any second compose on the three
structs, but let CArray/MultiDimArray/NativeRef accept an identical re-compose
(VMArray's model) and refuse a differing one? Or refuse any second compose on
all six? *Recommend: structs refuse outright, arrays/ref match-or-refuse —
mirrors each neighbour (P6opaque vs VMArray) and the "same layout is a no-op"
rule the register names. From the first successful compose.*

**Q3 — the sub-byte cast.** `nativecast` to a 1/2/4-bit type: read one byte,
or refuse? *Recommend: read one byte, matching the one-byte `nativesizeof` of
P3, so Pointer arithmetic and casts agree; a refusal would be safe too but
removes a (narrow) capability.*

**Q4 — a rebuilt native-call body.** Free-and-rebuild (no behaviour change),
or refuse a second build? *Recommend: free-and-rebuild; it fixes the leak
without touching the nqp test. If the owner prefers a refusal, the test's slip
(`$ptrprint` built then `$printf` rebuilt) must be corrected in nqp first.*

**Q5 — inlined struct bind of a wider value.** Copy the member's own size
(truncate silently), or refuse a value whose type is not the member's exact
type? *Recommend: copy the member's size — it is memory-safe and matches how
an inlined member is laid out; a strict type refusal is a larger behaviour
change for little gain.*

Everything else (P1 mark sites, P4 reader soundness and barriers, P5 unsigned
getter, P6 `set_dimensions`/`copy_to` frees, the exact wording that reuses a
shipped text) is decided by me.

## 6. For the register

Notes per entry (do not edit `cfix-open-bugs.md` here):
- **OB39**: confirmed [run]; the layout-taking sites and the "mark used" fix
  are P1. Reachable only by hand-built compose ordering, not plain Raku.
- **OB41**: the "member gets no room" half does **not** reproduce — the three
  struct REPRs refuse a sub-byte member at compose. Propose to strike that
  half (Q1).
- **D12**: confirmed [run]; `nativesizeof` of 1/2/4 bits is 0; fix one byte
  (P3). The "reads REPR data not spec" half is no longer observable (OB30).
- **OB34**: confirmed from Raku [run]; fix the unsigned getter (P5).
- **OB48**: confirmed [run] (huge alloc; leak on throw); fix P4.
- **OB55**: read; CArray/MultiDim readers trust `elem_size`/`elem_kind`/count
  and do not barrier `elem_type`; fix P4.
- **OB57**: both reports are the VM's leaks — three root causes (P6); the
  register's "triage first" is resolved.
- **OB58**: confirmed for all six [run]; plus the CArray refusal-path NULL
  crash; fix P2.
- **OB59**: read; `member_types` and the name map stored without a barrier;
  fix P4.
- **row 8**: confirmed [run]; the `dimensions` object's REPR data is read as
  P6opaque's; silent-ignore for `absent`/`opaque`/`hash`. Fold the fix into
  reading the count from a concrete positional object (or refusing a
  non-positional one) — a design note for the implementation task.

New entries (numbered from OB83, the next free number as of 2026-12-07):
- **OB83** — nativecall.c `nativecall_cast`: a cast to a P6int/P6opaque target
  of 1, 2 or 4 bits reads 8 bytes (the `default` arm of the `switch` on the
  storage spec's bits, nativecall.c ~696 and ~755) past a source as small as
  one byte. Memory-unsafe from pure Raku (`nativecast(nibble, ...)`).
  Reproduced [run] (`raku/nativecast-subbyte.raku`, heap-buffer-overflow READ
  of size 8 on `kb5-az`). Fix P3.
- **OB84** — CStruct `bind_attribute` of an inlined CStruct member copies the
  *value's* type's `struct_size` (CStruct.c ~640-642 check only the REPR id),
  so binding a wider subclass writes past the member's room. Memory-unsafe
  from pure Raku. Reproduced [run] (ASan WRITE of size 40 on `kb5-az`). Fix
  P7.
- **OB85** — CArray `compose` stores `st->REPR_data` before its element-width
  check and, on refusal, frees it and sets it NULL (CArray.c ~31, ~36-41), so
  a refused second compose leaves an existing array with NULL REPR data and
  the next access segfaults (exit 139, [run]). Fold into P2 (validate before
  installing).

## 7. Runs for the evidence job

I run nothing here that is longer than a few minutes; the census, the suites
and the cost runs are left to the evidence job. The instrumentation is
`kb-nativecall-raw/census-instrumentation.py apply|remove` (uncommitted
instrumentation of the native-call REPRs and nativecall.c at the tip, for
scratch C-control builds, changing no behaviour — one `MVM_KB4_CENSUS` line
per event), driven by `kb-nativecall-raw/run-census.sh` over the nqp and
Rakudo builds and `make test`. It answers:
- OB39: how many native types each suite would mark used, and how many first
  composes a mark would then refuse (expected: many marks, zero refusals).
- OB58: how many second composes of any native-call REPR occur (expected: 0).
- D12/OB83: how many sub-byte native types exist (`nativesizeof` 0 today) and
  how many `nativecast`/`nativesizeof` of them occur.
- OB34: how many variadic unsigned arguments narrower than 64 bits are
  marshalled.
- OB48/OB55/OB59: the counts every struct/CArray/MultiDim reader reads.
- OB57: how many failed `set_dimensions` CASes, `copy_to` clones and
  native-call rebuilds occur.
- row 8: the REPR of every `dimensions` object a struct compose sees.

Exact commands (the scratch build needs `.superpowers/pb/kb5/tree-free`,
which exists):
```
python3 traces/llm/bench/kb-nativecall-raw/census-instrumentation.py apply
PB_BUILD_MAX_LOAD=12 sh traces/llm/bench/pb-base-raw/build.sh "kbt-census -Dzig-reprs=false"
python3 traces/llm/bench/kb-nativecall-raw/census-instrumentation.py remove
sh traces/llm/bench/kb-nativecall-raw/run-census.sh \
    <MoarVM>/.superpowers/pb/kbt-census/lib <WORK_DIR outside every repo>
python3 traces/llm/bench/kb-nativecall-raw/summarise-census.py <WORK_DIR>/log/*.tsv
```
(and then remove the `kbt-census` prefix). The suites use the latest upstream
roast, fetched and detached before the comparison, the commit recorded.

## 8. Not run, and unsure

- OB55 and OB59 are read only (2.9): no run was built for the barrier or the
  CArray/MultiDim reader counts, because a barrier run needs a hand-built
  serialization context with a nursery object. The damage script
  `rows/struct-row.py` covers only CStruct and only two of OB48's three
  counts (the name map between the class and slot counts is a nested hash the
  script does not parse); the class-count and slot-count halves are read only.
- The census instrumentation was written but **not build-verified** (a
  scratch build was not run while the evidence job held the machine); its
  `apply`/`remove` round-trip restores the files byte-for-byte (verified at
  the text level), but whether it compiles is for the evidence job to confirm.
- Whether a given row is a bug, which of OB41/the two new findings to adopt,
  and the Q1-Q5 choices are the owner's.

## 9. Files

- `ob-repro/KB4-nativecall/` — the reproductions: `subbyte/`, `layout/`,
  `recompose/`, `dimensions/`, `rows/` (with `struct-row.py`), `leaks/`,
  `raku/`, `run.sh`, `run-raku.sh`.
- `kb-nativecall-raw/` — kept outputs (`repro/`, `repro-asan/`, `repro-raku/`,
  `repro-raku-asan/`, each with `summary.tsv`) and the census instrumentation.
- `kb-nativecall-proposal.md` — this file.
