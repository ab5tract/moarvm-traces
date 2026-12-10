# P6int, P6num, P6str: where the widths and the three REPRs differ in the C

```
Date:      2026-12-04; D10 reworded, D12 extended, D13 to D15 and OB30 to OB34 added 2026-12-05 (fix round of
           Task 2; the outputs named below are the control's of that day); D9 and D12 extended later that day
           (Task 3 Step 0: an own type in the int cache, the unit test of MVMP6int_is_unsigned)
Campaign:  P6 family in Zig, Task 2 Step 6 (plan traces/llm/plans/2026-12-04-zig-p6-family-reprs.md;
           spec traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md, sections 5.3 and 5.5)
C read:    src/6model/reprs/P6int.c, P6num.c, P6str.c and their headers at MoarVM 5d2d09091 (unchanged since)
Run on:    .superpowers/p6/p6-c-base (-Dzig-reprs=VMArray, built at 5d2d09091): the three REPRs are C
Outputs:   traces/llm/bench/p6-differential-raw/ (p6int.out, p6num.out, p6str.out, p6-raku.out,
           p6-serial.out, and the spesh censuses p6int.census, p6num.census, p6str.census, p6-raku.census)
```

Every place found where the widths of one REPR, or two of the three REPRs, do different things. The Zig port
writes one body per operation over the width (spec 5.3); each entry below is something that body has to
keep. The decision for every entry is **kept**: the port does what the C does, accidents included.

**2026-12-07.** The ported-bugs interlude (spec `traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md`)
fixed, in the C and in the Zig alike, what the entries C1, C3, C4, C6, C8, D4, D5, D7, D11, D13, D14 and D15
describe, and changed what D3's cases print. Each of those entries has a dated line under its decision with
the commits; the text above that line is the C as it was until then, and the line numbers in it are of that C.

**State of every entry at the interlude's end (2026-12-07, Task 5).** "The decision for every entry is kept"
above was the P6 family campaign's and no longer holds: the owner's rule since 2026-12-06 is that no detected
bug is ported. Each entry has a dated line that says the same as its row here.

| entry | state | by |
|---|---|---|
| C1 | fixed | area A: `06da51ea0` (C), `0f59bb09c` (Zig) |
| C2 | kept | the owner's ruling, 2026-12-06 |
| C3 | fixed | area A: `06da51ea0`, `0f59bb09c` |
| C4 | fixed | area B: `d9d291a3b` (C), `3a918559c` (Zig) |
| C5 | kept | the owner's ruling, 2026-12-06 |
| C6 | fixed for a width of 0 (the arm is gone); the answer for missing REPR data stays, it is reached through stub STables | area A: `06da51ea0`, `0f59bb09c` |
| C7 | kept | the owner's ruling, 2026-12-06 |
| C8 | fixed (no type has a width of 0; the arm is gone) | area A: `06da51ea0`, `0f59bb09c` |
| C9 | fixed | area F: `344b517a2` (C), `099c3fc96` (Zig) |
| D1 | the one-byte store is kept; what it did inside a P6opaque object (OB28) is fixed there; the same in CStruct, CPPStruct, CUnion and `nativecallsizeof` (OB41): its member half struck (the struct REPRs refuse such a member at compose; the remainder, OB89, fixed by `f6f736a15`), its `nativecallsizeof` half fixed with D12 (`2995079a3`), "the other known bugs", Task 4 | area E: `bacb2bd5e`, `3431d45ce` (C, P6opaque.c; no Zig side) |
| D2 | kept | the owner's ruling, 2026-12-06 |
| D3 | the rule stays (a compose without `unsigned` keeps the signedness); a composed type can no longer be changed, so nothing is sticky that a caller can see | areas A and D: `58f1ce770` (C), `57d6ee2d9` (Zig) |
| D4 | fixed | area A: `06da51ea0`, `0f59bb09c` |
| D5 | fixed | area D: `43a7c6fa0`, `58f1ce770` (C), `1bbb6e31e`, `57d6ee2d9` (Zig); not airtight between threads (OB37, a known limit by the owner's ruling) |
| D6 | kept | the owner's ruling, 2026-12-06 |
| D7 | fixed | areas A and B: `06da51ea0`, `0f59bb09c`, `d9d291a3b`, `3a918559c` |
| D8 | kept | the owner's ruling, 2026-12-06 |
| D9 | fixed on `zig-known-bugs` (C and the lego JIT: `box_u` of 0 to 14 gives the int cache's object on every path, tested as unsigned; no Zig twin; evidence Task 8, `kb-evidence.md` 8 and 9) | "the other known bugs", Task 5, 2026-12-09: `769c141bd` (`kb-spesh.md`); the owner's ruling "bug, but later", 2026-12-06, and Q2 (i) |
| D10 | kept | the owner's ruling, 2026-12-06 |
| D11 | fixed | area A: `06da51ea0`, `0f59bb09c` |
| D12 | fixed on `zig-known-bugs` (`nativesizeof` of a type of 1, 2 or 4 bits is one byte, `(bits + 7) / 8`, and the cast reads one byte; with OB83 and the `nativecallsizeof` half of OB41; evidence Task 8, `kb-evidence.md` 3.1) | "the other known bugs", Task 4, 2026-12-09: `2995079a3` (`kb-nativecall.md`, Q2 (a)); the owner's ruling "bug, but later", 2026-12-06 |
| D13 | fixed | area A: `06da51ea0`, `0f59bb09c` |
| D14 | fixed | area A: `06da51ea0`, `0f59bb09c` |
| D15 | fixed (OB30) | area A: `06da51ea0`, `0f59bb09c` |

The evidence that the fixed entries print the fixed behaviour on the C build and on the Zig build alike, and
that nothing else changed, is indexed in `pb-evidence.md`.

How to read an entry: the file and line of the C; what happens; the case of the differential programs that
shows it, with the line it prints on the control (`p6int.out` for `p6int-diff.nqp`, and so on); "run" when
the case was run, "read" when the behaviour is only read in the C and no program shows it.

Section 1 goes through the nine candidates of spec 5.3 in the spec's order: each is confirmed or corrected.
Section 2 lists what was found beyond them. Section 3 is the search of spec 5.5. Section 4 lists the defects
of shared C that the programs ran into or that reading for them found (OB28 to OB34).

## 1. The candidates of spec 5.3

### C1. Compose narrows `bits` to 16 bits before the check and stores it before the check: confirmed, and the storage spec is left stale

- P6int.c 137 (`repr_data->bits = MVM_repr_get_int(tc, bits_o)`, an int64 into the `MVMint16` of P6int.h 31),
  the check at 154-156, `mk_storage_spec` only at 165-166, after the throw. P6num.c 98, 105-107, 110-111 the
  same.
- Run. Narrowing: `compose.narrowed.65544.spec: prim=1 bits=8 unsigned=0` (65544 is 8 after narrowing);
  `compose.narrowed.65535.spec: prim=1 bits=8 unsigned=0` (65535 is -1, the C type code of `char`);
  `compose.narrowed.131072.compose: DIED MVMP6int: Unsupported int size (0bit)`;
  `compose.narrowed.32768.compose: DIED MVMP6int: Unsupported int size (-32768bit)`. P6num:
  `compose.narrowed.65568.spec: prim=2 bits=32 unsigned=0`, `compose.narrowed.65535.spec: prim=2 bits=32
  unsigned=0` (-1, `float`), `compose.narrowed.65533.compose: DIED MVMP6num: Unsupported num size (128bit)`
  (-3, `long double`), `compose.narrowed.32768.compose: DIED MVMP6num: Unsupported num size (-32768bit)`.
- Run. The type after a failed compose: the rejected width is in the REPR data, the storage spec is the one
  from before. A 16-bit unsigned type composed to 3 bits:
  `compose.rejected.after16u.3.spec: prim=10 bits=16 unsigned=1` and
  `compose.rejected.after16u.3.stores: unbox_i=-17 unbox_u=239` (a box of 0x0123456789ABCDEF holds one byte:
  the `default:` arm). A 32-bit num type composed to 16: `compose.rejected.after32.16.spec: prim=2 bits=32
  unsigned=0`, `compose.rejected.after32.16.stores: unbox_n=3fb999999999999a` (0.1 unrounded: 64 bits
  stored). A later legal compose repairs both (`*.then32.*`).
- The candidate did not say that the spec goes stale. Decision: kept.
- 2026-12-07, fixed (ported-bugs interlude, area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): compose reads
  `bits` into a 64-bit local, checks it there and stores the width, the signedness and the spec together after
  every check passed. 65544 is refused with its own value in the message; a compose that throws leaves the
  type as it was, so the spec cannot go stale. Record: `pb-p6.md`.

### C2. `integer` without `bits` resets P6int to 64 bits; `float` without `bits` leaves P6num alone: confirmed

- P6int.c 157-159 (`else { repr_data->bits = default_storage_spec.bits; }`); P6num.c 97-108 has no `else`.
- Run. `compose.nobits.after8.spec: prim=1 bits=64 unsigned=0` (p6int); `compose.nobits.after32.spec: prim=2
  bits=32 unsigned=0` (p6num). A `bits` key holding a null counts as absent in both
  (`compose.nobits.bits.null.spec: prim=1 bits=64 unsigned=0`, `compose.nobits.bits.null.after32.spec: prim=2
  bits=32 unsigned=0`). Without the `integer` key nothing changes (`compose.nointeger.empty.after8u.spec:
  prim=10 bits=8 unsigned=1`).
- Decision: kept.
- 2026-12-06, kept by the owner's ruling ("Keep": `traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's
  decisions after the review (2026-12-06)"; spec `2026-12-06-ported-bugs-interlude-design.md`, "Kept, by the
  owner's ruling"). Not changed by the ported-bugs interlude; the C and the Zig do this alike at its tip.

### C3. `is_unsigned` is 16 bits in the REPR data and 8 in the storage spec: confirmed

- P6int.c 162 (an int64 into `MVMint16 is_unsigned`, P6int.h 32); `mk_storage_spec` 9-15 takes it as
  `MVMuint16`, sets `boxed_primitive` from its truth and stores it into `MVMuint8 is_unsigned` (6model.h 77).
- Run. `compose.unsigned.256.spec: prim=10 bits=16 unsigned=0` (unsigned primitive, spec says signed);
  `compose.unsigned.2.spec: prim=10 bits=16 unsigned=2`; `compose.unsigned.m1.spec: prim=10 bits=16
  unsigned=255`; `compose.unsigned.65536.spec: prim=1 bits=16 unsigned=0` (0 after narrowing: a signed type).
  The serialized REPR data carries the 16-bit value: `int.unsigned256.roundtrip` reads back `prim=10 bits=16
  unsigned=0`, `int.unsigned2.roundtrip` `unsigned=2` (p6-serial.out).
- Decision: kept.
- 2026-12-07, fixed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): `unsigned` is stored as 0 or 1
  (compose: any non-zero value is 1; the deserializer reads any non-zero value as 1), so the REPR data, the
  spec and `MVMP6int_is_unsigned` agree. `compose.unsigned.256.spec` is now `prim=10 bits=16 unsigned=1`.
  Record: `pb-p6.md`.

### C4. P6num's `deserialize_repr_data` accepts the integer widths and says "int size": confirmed

- P6num.c 132-137: the list 1, 2, 4, 8, 16, 32, 64 and the message `MVMP6num: Unsupported int size (%dbit)`.
- Run (p6-serial.out). Types left at 16, 8 and 1 bits by a failed compose serialize and deserialize:
  `num.failed16.roundtrip: objects=20 type(P6num prim=2 bits=16 unsigned=0 stores=3fb999999999999a) ...`,
  likewise `num.failed8`, `num.failed1`. Widths outside the list throw: `num.failed3.roundtrip: DIED
  MVMP6num: Unsupported int size (3bit)`, `num.failed0` (0bit), `num.failed128` (128bit).
- Decision: kept.
- 2026-12-07, fixed (area B; MoarVM `d9d291a3b` (C), `3a918559c` (Zig)): P6num's deserializer accepts 32 and
  64 only, by the function compose uses, and says `MVMP6num: Unsupported num size (%dbit)`. Since area A no
  compose writes another width; a crafted blob reaches the check (`num.crafted.*` of `p6-serial.nqp`). Record:
  `pb-p6.md`.

### C5. The long double code composes to 128 bits and throws: confirmed

- P6num.c 103 (`8 * sizeof(long double)`), 105-107.
- Run. `compose.ctype.m3.compose: DIED MVMP6num: Unsupported num size (128bit)`; the type is left at 128 bits
  with the old spec (`compose.ctype.m3.spec: prim=2 bits=64 unsigned=0`, a new type) and stores 64 bits.
- Decision: kept (the number is the platform's; the port takes it from the C compiler's `long double`).
- 2026-12-06, kept by the owner's ruling ("Keep": `traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's
  decisions after the review (2026-12-06)"; spec `2026-12-06-ported-bugs-interlude-design.md`, "Kept, by the
  owner's ruling"). Not changed by the ported-bugs interlude; the C and the Zig do this alike at its tip.

### C6. `get_storage_spec` returns a static default when the REPR data is NULL or `bits` is 0: confirmed for `bits` 0; NULL is read only

- P6int.c 119-124 with the default at 108-115 (64 bits, signed); P6num.c 81-86 with 70-77.
- Run, `bits` 0 (left by a failed compose). An unsigned 16-bit type composed to 0:
  `compose.rejected.after16u.0.spec: prim=1 bits=64 unsigned=0` (the default: signed, 64) while
  `compose.rejected.after16u.0.stores: unbox_i=-17 unbox_u=239` (one byte stored).
  P6num: `compose.rejected.after32.0.spec: prim=2 bits=64 unsigned=0`. The whole matrix runs on such types
  (`value.failed0.*`, `clone.failed0`, `loop.failed0` in both programs).
- Read, REPR data NULL: no program reaches it. `type_object_for` always allocates the data; a deserializer
  that throws leaves the STable without data, and the objects of that context are never handed out.
- Decision: kept.
- 2026-12-07, changed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): the test for a width of 0 is
  removed from `get_storage_spec` of P6int and P6num, in the C and in the Zig. No path stores a width of 0 any
  more (compose and the deserializer check before they store; `type_object_for` stores 64). The test for a
  NULL REPR data stays: a stub STable has none. Record: `pb-p6.md`.

### C7. `serialize` calls the getter with a NULL root: confirmed (read; run without a visible effect)

- P6int.c 206 (`MVMP6int_get_int(tc, st, NULL, data)`), P6num.c 150 (`get_num(tc, st, NULL, data)`). The
  getters do not use `root`.
- Run: every case of `p6-serial.nqp` goes through both lines (boxes as objects of the context, and the
  attributes of `opaque.natives`, where `data` points into a P6opaque body). Nothing in the output depends on
  the NULL.
- P6str.c 68-70 does not call its getter: it reads the body itself.
- Decision: kept (the port's getter takes a root it may not touch).
- 2026-12-06, kept by the owner's ruling ("Keep": `traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's
  decisions after the review (2026-12-06)"; spec `2026-12-06-ported-bugs-interlude-design.md`, "Kept, by the
  owner's ruling"). Not changed by the ported-bugs interlude; the C and the Zig do this alike at its tip.

### C8. P6num's unbox rewrite also fires for `bits` 0, P6int's does not: confirmed

- P6num.c 186 (`repr_data->bits == 64 || !repr_data->bits`); P6int.c 266-270 and 289-293 (64, 32, 16 and 8
  only; any other width, 0 included, keeps the general instruction).
- Run (the spesh censuses `p6num.census` and `p6int.census`): `census_failed0_unbox_n #1: sp_get_n ... #
  unbox_n from a failed0` and the `decont_n` line are there; P6int's are `census_failed0_unbox_i #1: unbox_i
  ... # not rewritten, type failed0` and the same for `unbox_u`, `decont_i`, `decont_u`. `loop.failed0`
  prints the same line with and without the specialiser in both programs.
- Decision: kept.
- 2026-12-07, fixed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): no type has a width of 0 any more,
  and P6num's unbox rewrite tests `bits == 64` alone. Record: `pb-p6.md`.

### C9. P6str has a reference in its body and no `describe_refs`: confirmed (the table; the effect is read only)

- P6str.c: `gc_mark` is set (54-56), the table's `describe_refs` is NULL (163). P6str.h: the body is one
  `MVMString *`.
- The dump `src/zig/6model/test/p6str_vtable_c.tsv` has `gc_mark own` and `describe_refs null`. What a heap
  snapshot then shows for a P6str box was not run.
- Decision: kept.
- 2026-12-07, fixed (ported-bugs interlude, area F; MoarVM `344b517a2` (C), `099c3fc96` (Zig), the tests
  first in `46fc2304a`): P6str has a `describe_refs` that reports the box's string under the name "Boxed
  string"; the dump has `describe_refs own`. What a snapshot showed before was run now
  (`ob-repro/PB-F-p6str-describe-refs.nqp`): the string was in the snapshot all along, through the `gc_mark`
  fallback, as a reference of kind unknown; it is now a reference of kind string with that name. Record:
  `pb-layout.md` section 2.

## 2. Found beyond the candidates

### D1. Every width that is not 64, 32 or 16 is stored as one byte (P6int); every width that is not 32 as 64 bits (P6num)

- P6int.c: the `default:` arms of `copy_to` 55, `set_uint` 65, `get_uint` 75, `MVMP6int_set_int` 85,
  `MVMP6int_get_int` 95 and of `mk_storage_spec` 20 (alignment of one byte). P6num.c: `copy_to` 45,
  `set_num` 53, `get_num` 61, `mk_storage_spec` 15.
- Run. The legal widths 1, 2 and 4: `value.i1.minus1.box_i: unbox_i=-1 unbox_u=255 decont_i=-1
  decont_u=255`, `value.u4.minus1.box_i` the same, while `spec.i1.type: prim=1 bits=1 unsigned=0`. The widths
  a failed compose leaves (3, 0, and in `p6-serial.nqp` 128): `value.failed3.*`, `value.failed0.*`. P6num:
  `value.failed16.tenth: boxed=3fb999999999999a unbox_n=3fb999999999999a decont_n=3fb999999999999a`.
- So the spec's `bits` and the bytes written differ for 1, 2 and 4 (spec: 1, 2, 4 bits; written: 8). What
  that does inside a P6opaque object is OB28 (section 4).
- Decision: kept.
- 2026-12-07 (ported-bugs interlude, area E; MoarVM `3431d45ce`, on the one function of `bacb2bd5e`): the
  one-byte store stays, in the C and in the Zig, and P6opaque now gives an attribute of 1, 2 or 4 bits the
  byte that store writes (`(bits + 7) / 8`), so OB28 is fixed without a change of P6int. The spec's `bits`
  still says 1, 2 or 4. Still open where another REPR takes the room from `bits / 8`: CStruct, CPPStruct,
  CUnion and `nativecallsizeof` (OB41). Record: `pb-layout.md` section 3.

### D2. `is_unsigned` changes the spec only; the signed functions sign-extend an unsigned type's value

- P6int.c 79-97: `MVMP6int_set_int` and `MVMP6int_get_int` use the signed members whatever `is_unsigned`
  says; `set_uint` and `get_uint` (59-77) the unsigned ones. `is_unsigned` is read by `mk_storage_spec`,
  `serialize_repr_data` and `MVMP6int_is_unsigned` only.
- Run. `value.u8.minus1.box_u: unbox_i=-1 unbox_u=255 decont_i=-1 decont_u=255`: the same line as
  `value.i8.minus1.box_u`. In a P6opaque object `getattr_i` of a `uint8` attribute holding 255 is -1 and
  `getattr_u` is 255 (`opaque.u8.*` lines; in the Raku half `ref.u8.m1.assign_i: decont_i=-1 decont_u=255`).
  `serialize` writes through the signed getter (P6int.c 206), so an unsigned 8-bit 255 is written as -1 and
  read back through `MVMP6int_set_int` to the same byte (`int.u8.roundtrip`).
- Decision: kept.
- 2026-12-06, kept by the owner's ruling ("Keep": `traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's
  decisions after the review (2026-12-06)"; spec `2026-12-06-ported-bugs-interlude-design.md`, "Kept, by the
  owner's ruling"). Not changed by the ported-bugs interlude; the C and the Zig do this alike at its tip.

### D3. `unsigned` is sticky: a compose without the key keeps the old value

- P6int.c 160-163: `is_unsigned` is assigned only when the key is present.
- Run. `compose.unsigned.sticky.spec: prim=10 bits=32 unsigned=1` (composed unsigned at 16 bits, then
  `bits => 32` alone); `compose.unsigned.cleared.spec: prim=1 bits=32 unsigned=0` (`unsigned => 0` given);
  `compose.nobits.unsigned.only.spec: prim=10 bits=64 unsigned=1`.
- P6num and P6str have nothing like it.
- Decision: kept.
- 2026-12-07 (areas A and D): the rule stays (a compose without `unsigned` keeps the type's signedness; the
  owner's ruling of 2026-12-06 makes that "the same result" for a second compose), but a later compose can no
  longer change the width or the signedness of a composed type: `compose.unsigned.sticky.spec` and
  `compose.unsigned.cleared.spec` now print the refusal of area D (MoarVM `58f1ce770` (C), `57d6ee2d9` (Zig),
  on the bytes of `43a7c6fa0` (C), `1bbb6e31e` (Zig)). `compose.second.same.unsigned.omitted` is the accepted
  case. Record: `pb-p6.md`.

### D4. What a throw in the middle of compose leaves

- P6int.c 133-134 reads both keys before anything is stored; 137 stores `bits`; 162 stores `is_unsigned`;
  165-166 remakes the spec. A throw from `MVM_repr_get_int` on `bits` (137) leaves the type as it was; one on
  `unsigned` (162) comes after `bits` is stored and before the spec is remade.
- Run. `compose.badinfo.bits.str.compose: DIED This representation (P6str) cannot unbox to a native int (for
  type BOOTStr)` with `.spec: prim=10 bits=16 unsigned=1` and `.stores: unbox_i=-12817 unbox_u=52719`
  (untouched: 16 bits); `compose.badinfo.unsigned.str.compose` the same message with `.spec: prim=10 bits=16
  unsigned=1` and `.stores: unbox_i=-17 unbox_u=239` (the new width 8 is in, the spec is stale);
  `compose.badinfo.unsigned.str.nobits.stores: unbox_i=81985529216486895 ...` (`bits` absent: reset to 64
  before the throw). These messages are not from the three files (they are the default box functions of
  whatever object the hash held).
- P6num has one key: a throw at P6num.c 98 leaves the type as it was (`compose.badinfo.bits.str.*` in
  p6num.out).
- Decision: kept.
- 2026-12-07, fixed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): a compose that throws, at either read
  or at the check, leaves the type as it was: the width, the signedness and the spec are stored after the last
  place that can throw. Unit tests "a compose that throws leaves the type as it was" (P6int, P6num); the
  `*.failed*` and `compose.rejected.*` lines of the differential (pb-expected/A.tsv). Record: `pb-p6.md`.

### D5. Compose can be repeated, and the boxes that exist are read through the new width

- No guard in either compose. `copy_to` copies only the current width's bytes (P6int.c 51-56, P6num.c 43-46).
- Run. `compose.second.8.then.32`, `compose.second.64.then.1.then.16u` (p6int), `compose.second.32.then.64.
  then.32` (p6num). A box made at 64 bits, read after its type is composed to 8:
  `compose.live.8.signed.read: unbox_i=-17 unbox_u=239 ...`; composed back to 64 it reads the whole value
  again (`.back`); a clone made while the type was 8 bits wide has one byte and zeros
  (`compose.live.8.signed.clone: unbox_i=239 unbox_u=239 ...`). P6num: `compose.live.64.read.at.32`,
  `compose.live.32.read.at.64`. An attribute type recomposed narrower after its class was laid out writes
  only the narrow bytes of the slot: `opaque.retyped.8.signed.127.narrow`, `.wide` (p6int),
  `opaque.retyped.narrow`, `.wide` (p6num).
- Not driven: an attribute type recomposed wider than its slot (a write past the slot).
- Decision: kept.
- 2026-12-07, fixed (area D; MoarVM `58f1ce770` (C), `57d6ee2d9` (Zig), on the bytes of `43a7c6fa0` (C),
  `1bbb6e31e` (Zig)): a compose that would give a type another width or signedness is refused once the type is
  composed or has been used (an object allocated, a fast box emitted by the specialiser, a slot laid out from
  it by P6opaque, or the type read from a serialized blob): `MVMP6int: Type %s is already composed with
  another width or signedness`, `MVMP6num: Type %s is already composed with another width`. A compose to what
  the type is stays accepted. Not airtight between threads: `cfix-open-bugs.md` OB37. Record: `pb-p6.md`.
- 2026-12-07 (Task 7, after the hand-back): a type that was never composed and is in use is refused with a text of its own, `... is already in use and cannot be composed with another width or signedness` (P6num: `... another width`); the text above stays for a composed type (MoarVM `cb2293623` (C), `0d5e680cc` (Zig); `pb-evidence.md` section 16).

### D6. The C type codes

- P6int.c 139-152: -1 `char`, -2 `short`, -3 `int`, -4 `long`, -5 `long long`, -6 `size_t`, -7 `bool`
  (`MVM_BOOL` when defined, else `char`), -8 `AO_t`. P6num.c 100-104: -1 `float`, -2 `double`, -3 `long
  double`. Any other negative value goes to the width check and is in the message with its sign.
- Run. `compose.ctype.m1` to `m8` (p6int: 8, 16, 32, 64, 64, 64, 8, 64 bits on this platform),
  `compose.rejected.m9.compose: DIED MVMP6int: Unsupported int size (-9bit)`; p6num `compose.ctype.m1`,
  `m2`, `m3` (C5). In the Raku half `type.long.spec`, `type.bool.spec` and the others, with their
  `nativesizeof`.
- Decision: kept (sizes from the C compiler's types).
- 2026-12-06, kept by the owner's ruling ("Keep": `traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's
  decisions after the review (2026-12-06)"; spec `2026-12-06-ported-bugs-interlude-design.md`, "Kept, by the
  owner's ruling"). Not changed by the ported-bugs interlude; the C and the Zig do this alike at its tip.

### D7. The deserializers and compose disagree about what is legal

- P6int: both accept 1, 2, 4, 8, 16, 32, 64 (P6int.c 154-155 and 189-190). But compose can leave any 16-bit
  value in the type (C1), `serialize_repr_data` writes it (177), and the deserializer then throws (193):
  `int.failed3.roundtrip: DIED MVMP6int: Unsupported int size (3bit)`, `int.failed0` (0bit), `int.failed128`
  (128bit). The type serializes; it cannot be read back.
- P6num: compose accepts 32 and 64, the deserializer also 1, 2, 4, 8 and 16 (C4).
- P6int's deserializer makes the storage spec unconditionally (196); P6num's has `if (repr_data->bits)`
  (139), which cannot be false after the check at 132-133.
- After deserialization the spec is made from the stored width, so a type whose spec was stale when it was
  written comes back with a spec that matches: the writer of `num.failed16` composes 32 and then 16, which
  leaves `prim=2 bits=32` (`compose.rejected.after32.16.spec` in p6num.out; the serial program does not print
  the writer's spec), and its reader prints `prim=2 bits=16`.
- P6str has no REPR data: `serialize_repr_data` and `deserialize_repr_data` are NULL (P6str.c 150-151).
- Decision: kept.
- 2026-12-07, fixed (areas A and B; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig); MoarVM `d9d291a3b` (C),
  `3a918559c` (Zig)): compose and the deserializer of each REPR ask one function whether a width is legal
  (`width_is_supported`; Zig: `isOneOf` over one list), on the 64-bit value. Record: `pb-p6.md`.

### D8. The spesh hooks: which widths are rewritten

| Operation | P6int | P6num | P6str |
|---|---|---|---|
| box | 64 bits only, and not a type with a finalizer (P6int.c 213, 239): `sp_fastbox_i`/`_u`, or `_ic` when the type is an int cache type | 64 bits only, not with a finalizer (P6num.c 157): `sp_fastcreate` + `sp_bind_n` | always, not with a finalizer (P6str.c 75): `sp_fastcreate` + `sp_bind_s_nowb` |
| unbox, decont | 64, 32, 16, 8 (P6int.c 266-270, 289-293); not 1, 2, 4, and no other value | 64 and 0 (P6num.c 186); not 32 | always (P6str.c 102-118): `sp_get_s` |

- Run (the census files `<program>.census`, which `diff.sh` now compares between the sides;
  p6-differential.md section 7 has the instruction per type and operation): `p6int`: `box_i into a` and `box_u into a` only for 64-bit types (own, BOOTInt,
  nqp's int), none for `finalized64`; `unbox_i from a`/`decont_i from a` and the `_u` forms for the 8, 16, 32
  and 64-bit types of either signedness, none for `i1`, `i2`, `i4`, `u1`, `u2`, `u4`, `failed3`, `failed0`.
  `p6num`: `box_n into a n64`, `BOOTNum`, `num`; `unbox_n from a n64`, `failed0`, `finalized64`, none for
  `n32` or `failed16`. `p6str`: `box_s into a` every type but `finalized`.
- An unbox of a 1, 2 or 4-bit box is therefore always the function call, and reads one byte (D1).
- Decision: kept. P6int's box rewrite and its four unbox rewrites differ only in the instruction chosen.
- 2026-12-06, kept by the owner's ruling ("Keep": `traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's
  decisions after the review (2026-12-06)"; spec `2026-12-06-ported-bugs-interlude-design.md`, "Kept, by the
  owner's ruling"). Not changed by the ported-bugs interlude; the C and the Zig do this alike at its tip.

### D9. The int cache is P6int's box rewrite's business, and only `box_i` in the interpreter uses it

- P6int.c 215 and 241: `MVM_intcache_type_index(tc, st->WHAT)` chooses `sp_fastbox_i_ic`/`sp_fastbox_u_ic`.
- Run, interpreter and specialised alike in these cases: `intcache.m1.bootint: 1 value -1` to
  `intcache.14.bootint: 1 value 14` (two boxes of the same value are one object), `intcache.m2.bootint: 0`,
  `intcache.15.bootint: 0`; `box_u` of the same values, nqp's own `int` and an own 64-bit type never share
  (`intcache.*.bootint.box_u: 0`, `.nqpint: 0`, `.own64: 0`). An own 64-bit type that is in the cache (made
  the `int_box` of an HLL configuration, which puts it in the cache's second slot) shares like BOOTInt:
  `intcache.m1.own64.cached: 1 value -1 type 1` to `intcache.14.own64.cached: 1 value 14 type 1`, and
  `intcache.m2.own64.cached: 0 ...`, `intcache.15.own64.cached: 0 ...`; its census lines carry the slot
  (`sp_fastbox_i_ic ... liti16(1) # box_i into a own64_cached`; added 2026-12-05, Task 3 Step 0). The
  serializer's reader goes through the cache too (`boot.list` in p6-serial.out; serialization.c 1927-1936).
- Read, and counted but not printed by a case: specialised code with a `box_u` into BOOTInt takes
  `sp_fastbox_u_ic` (`census_bootint_box_u #1: sp_fastbox_u_ic r4(2), liti16(32), sslot(0), liti16(24),
  r2(1), liti16(0) # box_u into a BOOTInt` in p6int.census), which returns the cache's object for a value under 15 (interp.c 6392-6397); the
  interpreter's `box_u` always allocates (interp.c 4779, reprconv.c 764). So two unsigned boxes of 7 into
  BOOTInt are two objects interpreted and one object specialised. The `intcache.*.box_u` cases above are not
  specialised at the place of the box and print 0 with both settings. The loops count the identity of the
  `box_i` pairs only (`loop.bootint: ... same.signed=83478 ...`, 0 for every other type, with both
  settings) and leave the `box_u` pairs' identity out of what they print, for this reason; the type of
  every box is counted (`types=720000`).
- Decision: kept.
- 2026-12-06, ruled "bug, but later" by the owner (`traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's decisions
  after the review (2026-12-06)"): it is in `interp.c`'s
  `box_u`, outside the REPR files. **Open, for the next campaign** ("the other known bugs"). Not changed by the
  ported-bugs interlude (its spec, "Non-goals").

### D10. What the three do with a null and with the collector

- P6str: the body is a reference. Three places store it with `MVM_ASSIGN_REF` (the write barrier):
  `copy_to` (P6str.c 24), `MVMP6str_set_str` (28) and `deserialize` (64-65). `gc_mark` adds the slot (55).
  The box rewrite binds without a barrier into the new object (`sp_bind_s_nowb`). A null string is a legal
  value: `value.own.null: unbox_s=<null> decont_s=<null>`, a new object holds it (`value.own.create`).
- P6int and P6num hold no reference: `gc_mark` NULL; `initialize` NULL in all three (a new box is zero:
  `kind.create` in p6num.out, `opaque.fresh`).
- What a case has to do to see a missing barrier or mark. A reference the collector was not told about keeps
  pointing at the string's place in the nursery from before the collection, and that place keeps its bytes
  until something else is allocated there. A case that collects and reads straight away prints the right
  string on a build without the barrier. The `overwritten` cases and the serialization reader therefore
  collect, allocate about 70 MB (the nursery is 16 MB), collect again and then read.
- Run, and checked against a build with the defect (p6-differential.md, "The mutation check", says which
  mutation each case caught and in how many runs):
  - the mark: `gc.boxes.overwritten` (3,000 boxes of an own type, their strings referred to by nothing
    else);
  - `MVMP6str_set_str`'s barrier, the root an old P6opaque object: `gc.barrier.set_str.overwritten.round.1`
    to `3` (`bindattr_s` into 2,000 old objects; P6opaque's `bind_attribute`, native form). A `bindattr_s`
    whose object type the specialiser knows becomes `sp_p6obind_s`, which has its own barrier and does not
    call P6str; in these cases the type is not known at the bind (the census line of `bind_new_strings` is
    the general `bindattr_s`), so the function is called with both settings. On the build without the
    barrier the older `gc.barrier.round.1` already kills the VM, before these rounds;
  - `copy_to`'s barrier: `gc.barrier.copy_to.overwritten.round.1` to `3` (`bindattr`, the object form, of a
    new box of the attribute's own type into the old objects: P6opaque.c 402-404 calls the box type's
    `copy_to` with the old object as root). A box of another P6str type is refused there
    (`gc.barrier.copy_to.other.type: DIED P6opaque: representation mismatch when storing value (of type
    BOOTStr) to attribute (of type collected)`);
  - `deserialize`'s barrier: every `str.*.read` line of the cross-read (`p6-serial.nqp --read`: the objects
    are allocated old, their strings come from the reader's string heap, which is young; the reader asks for
    every object, collects, writes the nursery over, collects and then describes). The reader's inline boot
    string box (serialization.c 1944) goes through `MVMP6str_set_str` the same way (`boot.list.read`).
- Not tested: `copy_to` called by a clone of a P6opaque object with the *clone* old (a clone is a new, young
  object: `gc.barrier.clones`, `gc.clones.of.old.boxes` run it without needing the barrier); a second
  thread; a collection in the middle of one of the three functions (none of them allocates).
- Decision: kept.
- 2026-12-06, kept by the owner's ruling ("Keep": `traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's
  decisions after the review (2026-12-06)"; spec `2026-12-06-ported-bugs-interlude-design.md`, "Kept, by the
  owner's ruling"). Not changed by the ported-bugs interlude; the C and the Zig do this alike at its tip.

### D11. The two messages of the width check differ in the C format's argument

- P6int.c 156 and P6num.c 107 pass `repr_data->bits` (an int16) to `%d`; the deserializers (193, 136) a
  local int16 read before the data is freed. All four print the narrowed value with its sign
  (`(-32768bit)`, `(-9bit)`, `(128bit)`).
- Run: C1, C4, D6, D7.
- Decision: kept, byte for byte.
- 2026-12-07, fixed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): both messages of each REPR print the
  64-bit value that was given or read, with `PRId64`. Record: `pb-p6.md`.

### D12. Readers of the REPR data outside the three files (read only)

- nativecall.c 874 and 876: `nativesizeof` is `bits / 8` read from the REPR data, not from the storage spec
  (so it follows a width a failed compose left, and is 0 for 1, 2 and 4 bits). Run for the legal types only:
  `type.*.nativesizeof` in p6-raku.out.
- P6opaque.c 2346 (`MVM_p6opaque_attr_offset_and_arg_type`): `storage_spec.boxed_primitive` of a flattened
  P6int, read from the REPR data, decides whether a tracked attribute is an int or a uint argument. Its one
  caller is `MVM_disp_program_record_track_attr` (disp/program.c 1068), the syscall `dispatcher-track-attr`.
  Every attribute that nqp's and Rakudo's dispatchers track is an object attribute, so the P6int branch is
  reached only by a dispatcher written for it. Run with two such dispatchers: `opaque.tracked.i64: results
  [int -81985529216486896] ... recorded primspec=1 value=-81985529216486896`, `opaque.tracked.u64: results
  [uint -3] [uint -3] [uint -3] recorded primspec=10 value=-3` (primspec 1 is int, 10 uint; the first call
  records, the others run the recorded program), `opaque.tracked.i64.value` (the same through boot-value).
  Only 64-bit attributes: the tracker reads 64 bits whatever the width (OB31); boot-value with the unsigned
  one ends the process (OB32).
- nativecall.c 136: `MVMP6int_is_unsigned`, asked by `determine_type_from_arg` for a variadic argument of a
  native call that arrives as an object of the P6int REPR. Rakudo unboxes a variadic argument that is an
  `Int`, so only a P6int type that is not an `Int` gets there. Run: `native.variadic.*` in p6-raku.out (two
  such types of 8 bits given to the C library's `snprintf`); that the objects reach the function was
  checked under gdb (`p6-differential-raw/native-variadic/`). The function's answer does not change what is
  printed: an unsigned long and a long are read by the same signed getter and passed the same way (OB34), so
  `native.variadic.unsigned8.255.ld: length=2 text=-1` and `native.variadic.signed8.255.ld: length=2 text=-1`.
  A port whose function answered wrongly would pass the differential; the answer is held by the unit test
  "MVMP6int_is_unsigned answers with the 16 bits the REPR data holds" (`src/zig/6model/test/p6int_test.zig`,
  added in Task 3 Step 0), not here.
- P6opaque.c 1706, 1733, 1831, 1859 (P6int), 1759, 1887 (P6num, `bits == 64`), 1781, 1910 (P6str) and
  CStruct.c 1000, 1039: these REPRs' own spesh hooks treat an attribute by the REPR ID and width of its type.
  Further tests of the three REPR IDs in P6opaque.c at 1997, 2029, 2186, 2215, 2345-2351, 2447 and 2461:
  found by `grep`, not gone through one by one.
- These fix the layout of `MVMP6intREPRData` and `MVMP6numREPRData` (spec 5.5's comptime asserts) and the
  three exported functions.
- Decision: kept.
- 2026-12-06, ruled "bug, but later" by the owner (`traces/llm/egm/p6opaque-port/concepts_brief.md`, "Author's decisions
  after the review (2026-12-06)"): `nativesizeof` in
  `nativecall.c` (the `bits / 8` of line 874), with OB31, OB32 and OB34. **Open, for the next campaign.** Not
  changed by the ported-bugs interlude (its spec, "Non-goals"); the same division in CStruct, CPPStruct and
  CUnion is OB41.

### D13. A compose without the key, after a failed one, makes the spec from the rejected width

- P6int.c 165-166 and P6num.c 110-111: `mk_storage_spec` runs at the end of every compose that does not
  throw, from whatever `repr_data->bits` holds. P6int.c 130-164: without the `integer` key (or with a null
  info hash, or a null under the key) nothing is read and nothing is checked; P6num.c 94-109 the same for
  `float`. So after a compose that threw (C1: the rejected width is in the REPR data, the spec is the old
  one), a compose that names no width succeeds and publishes the rejected width in the spec.
- Run. P6int, a 16-bit unsigned type composed to 3 bits (throws) and then with an empty hash:
  `compose.nointeger.after3.spec: after the failure prim=10 bits=16 unsigned=1 then prim=10 bits=3 unsigned=1
  unbox_i=-17 unbox_u=239`. With a null info hash after a failed 128:
  `compose.nointeger.after128.spec: after the failure prim=1 bits=32 unsigned=0 then prim=1 bits=128
  unsigned=0 unbox_i=-17 unbox_u=239`. With a null under `integer` and with only a `float` key the same
  (`compose.nointeger.integer.null.after3.spec`, `compose.nointeger.float.after3.spec`: `prim=1 bits=3`).
  P6num, a 32-bit type composed to 16 (throws) and then with an empty hash: `compose.nofloat.after16.spec:
  after the failure prim=2 bits=32 unsigned=0 then prim=2 bits=16 unsigned=0 unbox_n=3fb999999999999a`;
  after a failed -3 (long double, 128): `compose.nofloat.after128.spec: ... then prim=2 bits=128 unsigned=0`;
  `float` without `bits` (C2: P6num leaves the width alone): `compose.nobits.after16.spec: prim=2 bits=16
  unsigned=0`; a null under `float`: `compose.nofloat.float.null.after16.spec` the same.
- So `mk_storage_spec`'s `default:` arm of the alignment switch (P6int.c 16-21, P6num.c 12-16) is reached
  from compose as well as from `deserialize_repr_data`, with any 16-bit value.
- P6int with an `integer` key that has no `bits` does not do this: it resets the width to 64 first (C2).
- Decision: kept.
- 2026-12-07, fixed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): no rejected width is left in the
  type, and a compose without the key does nothing at all (it made the spec again from the REPR data before).
  Record: `pb-p6.md`.

### D14. `deserialize_repr_data` narrows the width to 16 bits before it checks it

- P6int.c 186: `repr_data->bits = MVM_serialization_read_int(tc, reader)` assigns an int64 to the `MVMint16`
  field, and the check at 189-190 looks at the field. P6num.c 130 and 132-133 the same. A serialized width of
  65544 is 8 after the narrowing and passes; 65568 passes for P6num as 32.
- Read only. `serialize_repr_data` writes the 16-bit field (P6int.c 177, P6num.c 121), so the programs, which
  only read what a build serialized, cannot produce a blob with a width outside 16 bits; one would have to be
  edited by hand. Not done.
- The same narrowing as compose's (C1), at the other entrance.
- Decision: kept (the port reads into a 16-bit field before the check).
- 2026-12-07, fixed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): the deserializers read into 64-bit
  locals and check them before anything is allocated or stored (which also closes OB36, area C).
  `int.crafted.65544.read` prints `DIED MVMP6int: Unsupported int size (65544bit)`. Record: `pb-p6.md`.

### D15. P6opaque's spesh hook goes by the spec's width, P6int's functions by the REPR data's

- P6opaque.c 1706-1707, 1733-1734 (reads), 1831-1832, 1859-1860 (binds): an attribute of a P6int type is
  rewritten to `sp_p6oget_i`/`_i32`/`_u`/`_u32` or `sp_p6obind_*` when `get_storage_spec(...)->bits` is 64 or
  32. The interpreter's attribute access ends in P6int's `set_int`/`get_int`/`set_uint`/`get_uint`, which
  switch on `repr_data->bits` (P6int.c 59-97). P6num: the hook takes `bits == 64` from the spec (1759, 1887)
  and P6num's functions `repr_data->bits`.
- The two are the same value except after a compose that threw (C1). Then an attribute of such a type is
  written and read with one width interpreted and another specialised. Confirmed by reading and by a run:
  `ob-repro/OB30-attribute-width-spec-against-repr-data.nqp` binds and reads 0x12345678 through an attribute
  whose type has `bits=32` in the spec and 3 in the REPR data: 120 interpreted, 305419896 specialised.
- The two settings print different lines, so this is **not** in the compared output: it is OB30 in
  `cfix-open-bugs.md`, with the probe and both outputs. The differential has no attribute of such a type.
- What the port has to keep: `get_storage_spec` returns the spec as compose left it, and the four functions
  switch on the REPR data's `bits`. Both are covered where the two agree (`opaque.*`, `loop.opaque.*`), and
  for a box, where only the functions matter, also where they disagree (`compose.rejected.*.stores`).
- Decision: kept.
- 2026-12-07, fixed (area A; MoarVM `06da51ea0` (C), `0f59bb09c` (Zig)): the spec and the REPR data are stored
  together or not at all, so P6opaque's spesh hook and P6int's functions cannot go by different widths (OB30;
  `ob-repro/OB30-attribute-width-spec-against-repr-data.nqp` prints `same`). Record: `pb-p6.md`.

## 3. The search of spec 5.5

`grep -rn 'MVMP6intREPRData\|MVMP6numREPRData' src/ 3rdparty/` over `*.c`, `*.h`, `*.zig`, `*.dasc`, `*.expr`
and `*.tile`, without the two REPRs' own files: the two typedefs in `src/types.h` (142, 145) and three
**reads** (nativecall.c 874, 876; P6opaque.c 2346; D12). **No code outside P6int.c and P6num.c allocates or
frees a `MVMP6intREPRData` or a `MVMP6numREPRData`.** Inside: `MVM_malloc` in `type_object_for` (P6int.c 32,
P6num.c 26) and in `deserialize_repr_data` (P6int.c 183, P6num.c 127), `MVM_free` in the deserializers' throw
path (P6int.c 192, P6num.c 135) and in `gc_free_repr_data` (P6int.c 105, P6num.c 67), which the STable's
free calls through the table. P6str allocates nothing.

Functions of the three files called by name from elsewhere: `MVMP6int_set_int` (serialization.c 1934),
`MVMP6str_set_str` (serialization.c 1944), `MVMP6int_is_unsigned` (nativecall.c 136), and the three
`*_initialize`. `MVMP6int_get_int` and `MVMP6str_get_str` are exported and have no caller outside their
files (`grep -rn` for the five names over `src/`). debugserver.c 2756 reads a `MVMP6strBody` directly.

## 4. Defects of shared C the programs ran into, or that reading for them found

None is in the three files. Each is in `traces/llm/bench/cfix-open-bugs.md` with a reproduction under
`traces/llm/bench/ob-repro/`, and each is kept out of the compared output.

State 2026-12-07 (ported-bugs interlude, Task 5): **OB28 is fixed** (area E, `3431d45ce`: the cases
`opaque.subbyte.*` now print each attribute's own value, and the differential has classes that end in a
narrow attribute) and **OB30 is fixed** (area A, `06da51ea0` / `0f59bb09c`: the spec's width and the REPR
data's cannot differ any more). **OB29, OB31, OB32, OB33 and OB34 are open**, for the next campaign with D9
and D12; the differential still keeps them out of its output as described below. The bullets are the state
of 2026-12-05 and are not rewritten.

State 2026-12-10 (after the final review of "the other known bugs"): OB29 (`5ca80115c`), OB31 (`3d3e24aaf`),
OB32 (`17873bb99`), OB33 (`6a87528d8`), OB34 (`8faa5b78e`), D9 (`769c141bd`) and D12 (`2995079a3`) are fixed
on `zig-known-bugs`; the register's state table has each one's evidence. Whether the differential still
keeps them out of its output was not checked for this note; `kb-evidence.md` 4 shows the D9 and OB34 lines
it now prints.

- **OB28.** P6opaque gives an attribute of 1, 2 or 4 bits no room (`cur_alloc_addr += bits / 8`,
  P6opaque.c 1021) and P6int writes one byte for it (D1). The byte is shared with the next attribute
  (`opaque.subbyte.*` in p6int.out, which the differential keeps: `opaque.subbyte.after4.200: ... four=-56/200
  after4=-56/200 ...`), and for the last attribute it is the first byte after the object. The differential
  has no class that ends in such an attribute.
- **OB29.** The specialiser replaces `unbox_*`/`decont_*` of a box made in the same routine by the value that
  was boxed (optimize.c 2545-2594, called from 2651-2660), whatever the width of the box type: `unbox_i(box_i(128, <8-bit type>))`
  is -128 in the interpreter and 128 once specialised. The differential programs read every box through
  `hide()` (an array slot) so that both spesh settings print the same lines; the loops call one routine per
  operation.
- **OB30.** P6opaque's spesh hook and P6int's functions take an attribute's width from different places,
  which differ after a failed compose (D15). No attribute of such a type in the differential.
- **OB31.** A dispatcher that tracks a native attribute reads 64 bits at its offset whatever its width
  (disp/program.c 1076-1082, 3456-3462). The differential tracks 64-bit attributes only (D12).
- **OB32.** A dispatch whose outcome is a uint value ends the process with "Unknown result kind in dispatch
  value outcome" (disp/program.c 2985-3000, 3137-3152). The first draft of `opaque.tracked.u64` did that on
  the C build; the case now gives the attribute to a routine instead of to boot-value.
- **OB33.** `captureposarg_u` refuses a uint argument (MVMCapture.c 249-250). The tracker cases read with
  `captureposarg_i`.
- **OB34.** A native call reads an unsigned long argument with the signed getter (nativecall.c 386-392), so
  `MVMP6int_is_unsigned`'s answer has no visible effect (D12). The `native.variadic.*` cases print what
  arrives, which is the C's behaviour on both sides.

With `diff.sh --programs=p6` a program that prints different lines with the two spesh settings now fails the
run (exit 1), so a case that walked into OB29 or OB30 would not pass unnoticed.
