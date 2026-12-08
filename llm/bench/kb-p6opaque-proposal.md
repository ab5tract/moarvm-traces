# P6opaque: the known defects at the tip, and a proposal

Step 0 of Task 3 of "the other known bugs" (spec `traces/llm/specs/2026-12-07-known-bugs-design.md`).
Written 2026-12-08 at MoarVM `5d1498624` (branch `zig-known-bugs`), nqp `0a9a097f8`, Rakudo `96e42c25eb`.
This step fixes nothing: no change under `src/` is committed, and the tree was restored after the two
scratch builds (`git status --short` shows no `src/` line). The document ends in questions for the owner
(section 5); which row is a bug and what a refusal says is the owner's ruling.

Every statement of fact is marked **[run]** (a program ran here and its output is kept, with the path) or
**[read]** (the source was read, nothing ran). Line numbers of `P6opaque.c` are those of the tip. "Decided
by me" marks a choice that has one defensible answer in my reading; the owner can overrule any of them.

P6opaque is not ported: `src/6model/reprs/P6opaque.c` is the one implementation, linked into the C control
(`kb3-c4`) and into the port (`kb3-zz`) alike. A fix here is one change that both builds get. **[read]**

The entries: OB43 (row 1 of the P6opaque table of `traces/llm/egm/p6opaque-port/concepts_brief.md`), OB22
(row 13), rows 2, 3, 4 (with OB55's P6opaque item), 5, 7, 9, 10, 11 (with review finding M2 of
`kb-reviews.md`) and 12, and the check ruled in for `change_type` on 2026-12-07 (with review finding M3).

Paths below are relative to `traces/llm/bench/`. The reproductions are in `ob-repro/KB3-p6opaque/`, their
outputs in `kb-p6opaque-raw/`: `repro/` (`kb3-c4`, `kb3-zz`), `repro-asan/` (`kb3-a4`, `kb3-az`),
`repro-raku/` (the Raku programs), `valgrind/`, `debug-assert/`, `jit/`, `m3-write-bound/`, `census-try/`.
A "row" of an output
is a line of the directory's `summary.tsv`, named by its case; every case ran with the specialiser on and
off.

## 1. In short

- Of the eleven entries, eight reproduce at the tip by a run, on the C control and on the port alike: OB43,
  OB22, rows 2, 3, 4, 5, 7 and 10. **[run]** Row 11 is confirmed by reading (no file I can make lets a
  release build show it), and what review finding M2 says about it by a run on a Debug build. Section 2.
- Two do not hold as registered. Row 12 (no write barrier after the copy of a body) is not a defect: the
  barrier is about the object, and the object is the same before and after. Row 9 (a string held only by
  REPR data that is not installed yet) needs a collection inside `compose`, and nothing `compose` calls
  with the lists and hashes that nqp and Rakudo pass can start one. Both are proposed for striking, with a
  comment in the code that says why. **[read]**, with a run that supports row 12. Sections 2.9 and 2.11.
- The mismatch of layouts in `change_type`, which the spec says no test program can reach, is reached: by
  an nqp program, and by a Raku program without `nqp::` ops (through `Metamodel::Primitives`). It reads an
  object pointer as an integer, an integer as a pointer (segmentation fault), or exchanges two attributes
  without a word. **[run]** Section 2.12.
- Row 10 is wider than registered. The 16 bits of `attribute_offsets` are one of four 16-bit limits, and
  the tightest is not that one: an object's size is 16 bits in its header (a class of 8,188 object
  attributes gets objects whose header says size 0), slot numbers are signed 16-bit in three lists (the
  attribute in slot 32,768 is not marked), and the JIT reads the 16-bit offset of a specialised attribute
  access as a signed number (attribute 4,092 and later of a class of object attributes are read and
  written at a negative offset once the code is JIT-compiled). **[run]** Section 2.8.
- Seven defects were met on the way and are not in the register (section 6.3, OB62 to OB68).
- The proposal (section 3) is ten changes, P1 to P10. None changes the serialization format or a
  structure's layout. Two principles carry most of it: *check everything first, then allocate, then fill
  without throwing* (rows 4 and 5, OB55, and the limits of row 10), and *a number read from a file is
  compared with what it indexes before it is used* (rows 2 and 3, OB62, OB64).
- No prototype was built. The proposed behaviour is defined so that the reproductions are its tests: for
  each, section 3 says what the row must print after the fix.
- Seven questions for the owner (section 5), each with a recommendation; every new or changed message is in
  section 4, word for word.

## 2. Each entry at the tip

| entry | what | at the tip | how it is shown | from Raku without `nqp::` ops |
|---|---|---|---|---|
| OB43, row 1 | the message of a second associative delegate names the positional delegate's slot | reproduced **[run]** | `delegates` rows | yes, through the meta-object (`Attribute.new(..., :associative_delegate)` twice): `repro-raku` |
| OB22, row 13 | `nqp::slice` of an object with a positional delegate | reproduced **[run]** | `slice` row: panic, a size of 2,251,765,453,946,888 bytes | no: `slice` is an nqp op, and no code of nqp or Rakudo slices such an object |
| row 2 | the unbox list is padded with (0,0); a slot equal to the number of attributes passes | reproduced **[run]** | `unbox` rows: the padding shown; a damaged file reads past the offsets table | no: needs a damaged file |
| row 3 | `MVM_p6opaque_attr_offset` indexes with -1 | reproduced **[run]** | `container` rows on `kb3-a4`: heap-buffer-overflow, 2 bytes before the table | no: `nqp::setcontspec` only |
| row 4, OB55 | `deserialize_repr_data` allocates before it reads | reproduced **[run]** | `leak throw` rows on `kb3-a4`: the blocks left behind, by line | no: needs a damaged file |
| row 5 | `compose` frees its REPR data only where it throws itself | reproduced **[run]** | `leak compose` rows on `kb3-a4`: 112 bytes and more per compose | no: needs a hand-made compose protocol (`nqp::composetype`) |
| row 7 | `is_attribute_initialized` reads a flattened slot as a pointer | reproduced **[run]** | `inited` rows; `valgrind/`: a read past a replaced body | no: `nqp::attrinited` only; Rakudo on MoarVM does not call it |
| row 9 | a string held only by REPR data not yet installed | not a defect that the lists and hashes of nqp and Rakudo can reach **[read]**; no run can show it | section 2.9 | no |
| row 10 | `attribute_offsets` is 16 bits | reproduced **[run]**, and three more 16-bit limits with it | `big` rows | yes: a class of 8,200 attributes; `repro-raku` |
| row 11, M2 | an assert is the only check that the layout fits the size | confirmed **[read]**; M2 reproduced **[run]**: a Debug build aborts where a release build refuses | `debug-assert/` | no: needs two builds of a module, and a Debug libmoar |
| row 12 | no write barrier after the copy in `allocate_replaced_body` | not a defect **[read]**; a run supports it | `barrier` row | - |
| `change_type` | layouts of shared classes are not compared | reproduced **[run]** | `rebless` rows; `repro-raku` | yes, through `Metamodel::Primitives` |

The C control and the port fail alike: `kb3-c4` against `kb3-zz`, and `kb3-a4` against `kb3-az`, differ in
no row but in how the corrupted `big` cases die (section 2.13). **[run]**

### 2.1 OB43 (row 1)

- `compose`, 1009-1017: the block for a second associative delegate saves `repr_data->pos_del_slot` for the
  message. **[read]**
- `delegates` rows (attributes in order: `o` ordinary, `p` positional delegate, `a` associative delegate):
  `aa` gives "Duplicate associative delegate attributes: -1 and 1" (0 and 1 are meant), `paa` "0 and 2" (1
  and 2), `oaa` "-1 and 2" (1 and 2); `pp` gives "Duplicate positional delegate attributes: 0 and 1", which
  is right; `opa` composes. **[run]** `repro/summary.tsv`.
- From Raku: no trait sets a delegate, but `Attribute.new` takes `:associative_delegate` and the class HOW
  passes it on. `delegates/two-delegates.raku` (no `nqp::` op) prints "refused: While composing
  KBTwoAssociative: Duplicate associative delegate attributes: -1 and 1". **[run]** `repro-raku`.
- Seen beside it (OB66): the four "Duplicate box_target" messages (910-950) print the first attribute's
  slot and, for the second, `i`, its index within its class. For a class without attributed parents the two
  are the same number; with a parent that has attributes they are numbers of two kinds. **[read]**

### 2.2 OB22 (row 13)

- As registered: the `slice` op allocates the result from the source's type and `oslice` (1524-1532) hands
  that P6opaque object to the delegate's `slice`, which treats it as an array. **[read]**
- `slice` row: "elems through the delegate: 4", "atpos 1 through the delegate: b", then "MoarVM panic:
  Memory allocation failed; could not allocate 2251765453946888 bytes", exit 1; on the AddressSanitizer
  builds "AddressSanitizer failed to allocate" the same size first. **[run]**
- No caller: the register's reading of the 58 `nqp::slice` sites of nqp and Rakudo stands (none slices a
  P6opaque). nqp's JVM backend has the same shape (`P6OpaqueBaseInstance.slice` hands `dest` on). **[read]**

### 2.3 Row 2

- The writer (1134-1148) writes a pair (REPR id, slot) for every entry of `unbox_slots` that is set and then
  pairs (0,0) until it has written as many pairs as the type has attributes. The reader (1214-1230) reads
  that many pairs and stores every one: a pair (0,0) sets `unbox_slots[0] = 0`. **[read]**
- `unbox` rows, the file as nqp wrote it (`p6opaque-row.py ... show`): a class with a P6bigint box target
  and two more attributes has the list "(19,0) (0,0) (0,0)". The same class written again by a unit that
  repossesses it has "(0,0) (19,0) (0,0)": the padding of the first file has become an entry of the second.
  **[run]**
- REPR id 0 is MVMString. Nothing asks `get_boxed_ref` for id 0 (its two callers ask for P6bigint and
  MVMNativeCall: `bigintops.c` 34, `nativecall.c` 12; `MVM_p6opaque_get_bigint_offset` reads the P6bigint
  entry), so the stored padding changes no behaviour today. **[read]**
- The bound: `if (slot > repr_data->num_attributes)` (1219) lets a slot equal to the number of attributes
  through. With that one byte of a file changed (`unbox-slot-equal`), the load succeeds and the first
  big-integer operation reads `attribute_offsets[3]` of a table of three: segmentation fault on `kb3-c4` and
  `kb3-zz`; on `kb3-a4` "heap-buffer-overflow ... READ of size 2 ... 0 bytes after 6-byte region ... in
  get_boxed_ref P6opaque.c:682". One more (`unbox-slot-past`) is refused: "Serialization error: P6opaque's
  unbox slot out of range (slot 4 > 3 attributes)." **[run]**
- The other slot numbers of a row are not checked at all (OB64, section 6.3): the four box slots, the two
  delegate slots and every slot of the name map. `slots` rows: each, set three past the attributes, loads
  and then faults at the first use: exit 139 on `kb3-c4` and `kb3-zz`; on `kb3-a4` a SEGV in `set_int`
  (P6opaque.c:551) for the box slot, "heap-buffer-overflow ... READ of size 2 ... in bind_attribute
  P6opaque.c:425 ... 6 bytes after 6-byte region" for a name's slot, and the same kind of read in `elems`
  for the delegate slot. **[run]**

### 2.4 Row 3, and its two siblings (OB62)

- `MVM_p6opaque_attr_offset` (2347-2352) puts `try_get_slot`'s answer, -1 for a name the class does not
  have, into a `size_t` and indexes `attribute_offsets` with it. Its one caller outside the tests is the
  container spec `value_desc_cont` (`containers.c` 201-206), when the spec is set (`nqp::setcontspec`) and
  after an STable with that spec is deserialized. **[read]**
- `container` rows: with a value attribute the class does not have, `setcontspec` succeeds and a later
  `decont` gives null (`kb3-c4`, `kb3-zz`); on `kb3-a4` "heap-buffer-overflow ... READ of size 2 ... located
  2 bytes before 4-byte region ... in MVM_p6opaque_attr_offset P6opaque.c:2351". The same for the
  descriptor attribute. **[run]**
- Siblings, one line above (OB62): the function reads `type->st->REPR_data` as P6opaque's without asking
  whether the type is composed or is a P6opaque at all. `not-composed`: segmentation fault (a NULL REPR
  data). `not-p6opaque` (a VMArray type): segmentation fault; on `kb3-a4` "heap-buffer-overflow ... READ of
  size 8 ... 0 bytes after 20-byte region ... P6opaque.c:2350", the array's REPR data read as P6opaque's.
  **[run]**
- From Raku: `setcontspec` is reached through `nqp::` only; Rakudo sets the spec twice, for `Scalar` and
  `ScalarVAR` (`BOOTSTRAP.nqp` 2695, 2709), with names `Scalar` has. **[read]**

### 2.5 Row 4 and OB55's P6opaque item

- `deserialize_repr_data` allocates the REPR data (1181) and, as it reads, up to ten more blocks, and
  installs them last (1319). Its own two checks free them; a throw from a read (`MVM_serialization_read_*`)
  does not, and the exception leaves by `longjmp`. The first block is sized from the number of attributes
  cut to 16 bits (1183) before anything was checked. **[read]**
- For a new STable a damaged *count* is read first by `deserialize_stable_size`, when the STable is
  stubbed, and usually throws there, where nothing of P6opaque's is allocated. The leak needs damage that
  only `deserialize_repr_data` reads, or a repossessed STable (which is not stubbed again). **[read]**
- `leak throw` rows on `kb3-a4` and `kb3-az` (LeakSanitizer when the process ends; the rows with damage
  `none` report nothing): **[run]** `repro-asan/summary.tsv`
  - `auto-viv-ref` (one reference of the row gets a kind no reference has): "Serialization Error:
    Unimplemented case of read_ref" is caught; reported are 112 bytes allocated at P6opaque.c:1181 (the
    REPR data) and, behind it, 24 bytes each from 1185 and 1199 (the tables of flattened STables and of
    auto-vivification values);
  - `name-count` (the name map's first class claims 126 names): "Attempt to read past end of compilation
    unit string heap" is caught; the same three and 128 bytes from 725 (`allocate_unbox_slots`), 96 from
    1236 (the name map), 1,008 from 1244 and 252 from 1245 (126 names and slots);
  - `count-negative` (the number of attributes is -1): `deserialize_stable_size` computes a size for no
    attributes, and `deserialize_repr_data` takes 65,535 attributes: 112 bytes from 1181 and 524,280 bytes
    (65,535 pointers) from 1185 are reported, after "no STable at index 864258" is caught;
  - the same two damages in the row of a repossessed STable (a copy of `KBUnboxB.moarvm`, loaded after
    `KBUnboxA.moarvm`): the same exceptions are caught and the same blocks reported.
- Every such row also reports one or two blocks of 512 bytes that are not P6opaque's: the reader's work
  lists (OB68). **[run]** All lines: `repro-asan/leaks.txt`.

### 2.6 Row 5

- `compose` allocates the REPR data at 759, before its first pass over the protocol, and the arrays at
  790-798; it installs at 1063. Every throw of its own frees them. A throw of something it calls does not:
  `MVM_repr_at_pos_o`, `MVM_repr_at_key_o`, `elems`, `exists_key`, `MVM_repr_get_str` (the name). **[read]**
- `leak compose` rows on `kb3-a4` and `kb3-az`, 100 composes each, every one caught: **[run]**
  - `control` (100 composed) and the two throws of `compose` itself (`own-duplicate`, `own-missing-name`):
    no report;
  - `name-not-a-string` ("This representation (VMArray) cannot unbox to a native string"),
    `attribute-not-a-hash` ("... does not support associative access"), `class-entry-short` ("This
    representation (Null) does not support elems"), `later-entry-short` ("MVMArray: atpos with an object
    register, but array type 2 is not MVM_ARRAY_OBJ"): "Direct leak of 11200 byte(s) in 100 object(s)", the
    REPR data's own block allocated at P6opaque.c:759. The first two throw in the second pass and leave
    ten more blocks per compose behind it (790-798, 830, 831: 14,200 bytes in 1,000 blocks); the last two
    throw in the first pass, when only the block of 759 exists. `repro-asan/leaks.txt`.
- Reach: a compose protocol that is not lists of hashes with string names. nqp's and Rakudo's HOWs build
  theirs from their own attribute objects; a hand-made one needs `nqp::composetype` (or, from Raku without
  `nqp::`, `Metamodel::Primitives.compose_type`, which takes the caller's protocol). **[read]**

### 2.7 Row 7

- `is_attribute_initialized` (477-495) answers `NULL != get_obj_at_offset(...)` for every slot: for a
  flattened attribute it reads eight bytes at the attribute's offset, whatever the attribute's width, and
  compares them with zero. **[read]**
- `inited` rows: **[run]**
  - `values`: an `int` attribute answers 0 before a bind, 1 after a bind of 7 and 0 after a bind of 0; a
    `num` attribute 1 after 1.5 and 0 after 0.0. The answer is "are these bytes not zero".
  - `narrow`: the first of two 8-bit attributes answers 0, and 1 after *the second* was bound to 5: the
    read takes seven bytes that are not the attribute's.
  - `end`: the last 8-bit attribute of a replaced body of 32 bytes, at offset 25. AddressSanitizer reports
    nothing (an unaligned load that is partly inside the block is a known blind spot of it). Under valgrind
    on `kbw-c4`: "Invalid read of size 8 at is_attribute_initialized (P6opaque.c:491) ... Address is 25
    bytes inside a block of size 32 alloc'd ... allocate_replaced_body (P6opaque.c:1333) ... change_type
    (P6opaque.c:1440)", with the specialiser on and off. `valgrind/kbw-c4.*.inited-end.txt`.
- Callers: `nqp::attrinited` is in nqp's `NQPMu.nqp` (34, in BUILDALL's code 400, which is produced only
  for an attribute object that can `build`; nqp's own attribute class cannot) and in nqp's tests, on object
  attributes. Rakudo on MoarVM compiles `p6attrinited` to the dispatcher `raku-is-attr-inited`, which looks
  at container descriptors and does not call the REPR function. nqp's JVM backend answers 1 for every
  flattened attribute (`P6Opaque.java` 512-516). **[read]**

### 2.8 Row 10, and the limits beside it (OB63, OB65)

A P6opaque type has four 16-bit limits, and `compose` checks none: **[read]**

| what | where | holds |
|---|---|---|
| an object's size in its header | `MVMCollectable.size` is `MVMuint16`; `obj->header.size = (MVMuint16)st->size` (`gc/allocation.c` 88, and the port's allocation); `st->size` is 32 bits | 65,535; sizes are multiples of 8, so 65,528 |
| an attribute's offset in the body | `attribute_offsets`, `gc_obj_mark_offsets`: `MVMuint16 *` | 65,535 |
| a slot number | `initialize_slots`, `gc_mark_slots`, `gc_cleanup_slots`: `MVMint16 *`, ended by -1; the box and delegate slots: `MVMint16` | 32,767 |
| the offset operand of a specialised attribute access | `sp_get_*`, `sp_bind_*`, `sp_getvt_o`, `sp_p6oget_*`, `sp_p6obind_*`: `int16` in the oplist; the interpreter reads it unsigned (`GET_UI16`), the JIT signed (`MVMint16 offset = ins->operands[..].lit_i16` in `emit.dasc`, for `sp_getvt_o` 781, `sp_bind_o` 890, `sp_get_s` 918, `sp_get_o` 927, `sp_get_i32` 941, `sp_p6obind_o` 980 and others; `MVM_operand_int16` in `expr.c` 234) | 65,535 interpreted, 32,767 JIT-compiled |

`big` rows (`big/make-big-class.py`: a class of N object attributes, one of them bound, read back, read
300,000 times through a method, read after a collection). An object attribute takes 8 bytes, the object 32
+ 8 N: **[run]**

| attributes | object size | specialiser on | specialiser off |
|---|---|---|---|
| 100 | 832 | all reads right | all reads right |
| 4,200 (slot 4,150 at object offset 33,232) | 33,632 | exit 139; before it `kb3-zz` and the AddressSanitizer builds print that some of the 300,000 reads gave something else than the bound string, `kb3-c4` dies earlier (OB63). With `MVM_JIT_DISABLE=1`: all right | all right |
| 8,187 | 65,528 | some reads give something else; after the collection the attribute is no string; exit 0 | all right |
| 8,188 | 65,536: the header says 0 | reads wrong as above; then, where the collection is asked for, `kb3-c4` and the AddressSanitizer builds do not end (exit 124 after 120 s) and `kb3-zz` ends with exit 139 | the reads are right; the collection does not end on `kb3-c4` and `kb3-zz` (exit 124) and is a SEGV in the collector on the AddressSanitizer builds (`moar.worklistAdd`) |
| 8,200 (slot 8,191 at body offset 65,536: 0 in the table, the place of the pointer to a replaced body) | 65,632 | exit 139 at the binds | exit 139 at the binds |

- So row 10's own limit, the offset 65,536 that becomes 0, is real (the last row), and it is reached only
  by types whose objects are already broken by the size in the header (the row before it). **[run]**
- `big/many-slots.nqp` (N attributes of 8 bits, then a `str` attribute, composed by hand): with N = 32,767
  the string in slot 32,767 survives two collections; with N = 32,768 the string in slot 32,768 is "not the
  text any more": its slot number is negative in `gc_mark_slots`, which ends the list there. **[run]**
- The JIT (OB63): the specialiser log of the 4,200 case has `sp_getvt_o r7, r5, liti16(-32304)`: 33,232 as
  a signed 16-bit number. `jit/spesh-log-excerpt.txt`. The interpreter adds 33,232, the JIT-compiled code
  subtracts 32,304: it reads, and `sp_getvt_o` and the binds write, before the object. The first attribute
  there is the one in slot 4,092 of a class of object attributes (object offset 32 + 8 x 4,092 = 32,768):
  a class needs 4,093 of them. **[run]** for the read, **[read]** for the writes.
- From Raku: a class with 8,200 `has` declarations compiles and `KBBig.new` works; the assignments that
  follow end the process (exit 139), the specialiser on or off. With 4,200 the process ends with exit 139
  when the specialiser and the JIT are on, and every read is right with `MVM_JIT_DISABLE=1` or with the
  specialiser off. **[run]** `repro-raku/summary-raku.tsv`.

### 2.9 Row 9

- The window is there: `compose` stores names, class keys, flattened STables and auto-vivification values
  into the REPR data from 827 on, and the STable gets the REPR data at 1063. In between the collector does
  not know the block: it would neither mark nor update those pointers. All of them are also reachable from
  the protocol the caller holds, so they stay alive; the harm would be a *moved* young object whose old
  address stays in the block. **[read]**
- A collection needs a safe point in this thread: an allocation from the collector's heap, or the thread
  marking itself blocked. Between 827 and 1063 `compose` calls `MVM_repr_at_pos_o`, `MVM_repr_at_key_o`,
  `exists_key`, `elems`, `MVM_repr_get_str`, the attribute types' `get_storage_spec`,
  `MVM_6model_note_type_used`, the write barrier and `mk_storage_spec`. With VMArray lists, MVMHash hashes
  and names that are strings or P6str boxes, which is what nqp and Rakudo pass, none allocates from the
  collector's heap and none blocks. **[read]** (the functions named; not every REPR's version of them)
- A protocol whose lists have a REPR that allocates in `at_pos` (a native array's elements read as objects
  are refused, not boxed; a CArray of structures makes a wrapper object per read, `CArray.c` 313) would
  open the window. That needs a
  hand-made protocol; no such thing exists in nqp or Rakudo. No run can show the defect with ordinary
  inputs, and I did not build the extraordinary one.
- The same shape in `deserialize_repr_data` is harmless for another reason: everything it stores is owned
  by a serialization context or the compilation unit and was allocated in the second generation, which
  does not move. **[read]**

### 2.10 Row 11 and review finding M2

- `assert(cur_offset <= st->size + sizeof(MVMP6opaqueBody) - sizeof(MVMP6opaque))` (1312) is the only place
  where the layout that `deserialize_repr_data` computes meets the size the STable has; a release build
  compiles it out. For a new STable the size came from `deserialize_stable_size` reading the same row.
  **[read]**
- M2, on a scratch Debug build of the C control (`kbt-dbg`, `-Doptimize=debug -Dzig-reprs=false`, removed
  afterwards) with Task 2's `layout` rows (`KB2_ONLY=layout`): the row "process 1 attributes, repossession
  4" ends with "nqp-m: ./src/6model/reprs/P6opaque.c:1312: void deserialize_repr_data(...): Assertion
  `cur_offset <= st->size + sizeof(MVMP6opaqueBody) - sizeof(MVMP6opaque)' failed.", exit 134, where `kb3-c4`
  gives Task 2's refusal "STable layout conflict detected during deserialization of type KBLayout
  (P6opaque).", exit 1. The other five rows are the same on both. **[run]** `debug-assert/summary.tsv`.
- The reason: the row of a repossessed STable is read into a second STable whose size is a copy of the
  held type's (`serialization.c` 2817), so the assert compares the *row's* layout with the *held* size,
  before `repossessed_layout_differs` is asked. **[read]**
- The assert is `<=`: a row whose layout is smaller than the size passes it. **[read]**
- No run shows row 11 on a release build: it needs a row whose layout does not fit the size that
  `deserialize_stable_size` computed from the same row. Since Task 1 the two functions give a flattened
  attribute of an inlineable type the same width. They still differ for a row that flattens a type that is
  *not* inlineable (1077-1086 take a pointer's width, 1289-1309 the bits of the type's storage spec);
  `compose` never writes such a row, and I did not craft one. **[read]** The census counts rows whose two
  sizes differ in real files (section 7).

### 2.11 Row 12

- `allocate_replaced_body` copies the body with `memcpy` and says "XXX Need more care here, as may have to
  re-barrier pointers" (1336). **[read]**
- The write barrier is not about where a pointer is stored but about which object holds it:
  `MVM_gc_write_barrier_hit` (`gc/wb.c` 10-19) puts the *object* on the list of old objects that may point
  to young ones, and a young-generation collection marks every object of that list through its REPR
  (`MVM_gc_root_add_gen2s_to_worklist`, `roots.c` 330-), which for a P6opaque follows `body->replaced`. The
  copy stores no pointer the object did not hold, and the object is the same: if it is old and held a
  young pointer, it is on the list already; the pointers of the new block are found through it. A body
  that grows gets zeroes, not pointers. **[read]**
- `barrier` row: an object that survived two full collections gets two strings made at run time bound to
  its attributes, then a role with an attribute is mixed in (the body is copied), then 400,000 short-lived
  strings are made (young-generation collections), then a full collection: the three attributes read back
  right every time, on all four builds, the specialiser on and off. **[run]** A run cannot prove a
  barrier unnecessary; the reading does, and the run is the case the comment worries about.

### 2.12 `change_type`

- `change_type` (1397-1445) walks the two types' name maps in step, from the first class of each that has
  attributes, and compares the class keys. It then copies the body if the sizes differ and switches the
  STable. Whether a shared class has the same attributes in the same slots at the same offsets with the
  same flattened types is not asked. **[read]**
- nqp's and Rakudo's mixin types get their protocol from the same HOW as the base type, so a shared class
  is laid out the same way. A hand-made type need not be: `nqp::newmixintype` and `nqp::composetype` take
  any protocol, and so do `Metamodel::Primitives.create_type(:mixin)` and `.compose_type`. **[read]**
- `rebless` rows (`rebless/rebless-layouts.nqp`: a type with class KBShared, and a mixin type whose protocol
  gives KBShared another layout): **[run]**

| case | KBShared in the object's type / in the mixin type | after `nqp::rebless` |
|---|---|---|
| `control` | `a:obj` / `a:obj` | `a` reads right |
| `object-as-int` | `a:obj` / `a:int` | "a read as an integer is not 0: the address of the string object" |
| `int-as-object` | `a:int` / `a:obj` | the integer is read as an object: exit 139 (`kb3-a4`: SEGV) |
| `fewer` | `a,b,c,d:obj` / `a:obj` | `b`, `c`, `d` are gone ("no such attribute") |
| `exchanged` | `a,b:obj` / `b,a:obj` | "a=value of b b=value of a" |
| `moved` | `pad:int, a:obj` / `a:obj, pad:int` | exit 139 |

- `rebless/rebless-layouts.raku` does `object-as-int` and `int-as-object` with `Metamodel::Primitives` and
  free-standing `Attribute` objects, no `nqp::` op: the first prints an address, the second ends with exit
  139; its `control` is right. **[run]** `repro-raku`.
- `fewer` is also the failing test review finding M3 asked for (the write bound of
  `allocate_replaced_body`): P8, "The bounded copy". **[run]**

### 2.13 The four builds

To be read with `repro/summary.tsv` and `repro-asan/summary.tsv`:

- `kb3-c4` and `kb3-zz`: exit status and output are the same in every row but two `big` rows with the
  specialiser on, where both builds fail and differ in how: 4,200 attributes (exit 139 on both; `kb3-zz`
  prints the line of the wrong reads first, `kb3-c4` dies before it) and 8,188 (`kb3-c4` does not end,
  `kb3-zz` exit 139). **[run]** (`repro/compare.txt`)
- `kb3-a4` and `kb3-az`: exit status and output are the same in every row, but for the line of shadow
  memory in an AddressSanitizer report and, in the two `delegate-past` rows, the link-time suffix of a
  function's name (`elems.5783`, `elems.5501`). **[run]** (`repro-asan/compare.txt`, made by
  `kb-p6opaque-raw/summarise-repro.py`, which leaves the shadow line out)
- The specialiser changes the `big` rows only (the table of 2.8). **[run]**
- The leaks, as LeakSanitizer names them: `repro-asan/leaks.txt` (per `leak` row the bytes and blocks per
  place; made by the same script). **[run]**

## 3. The proposal

Common to all ten: the change is in `src/6model/reprs/P6opaque.c` unless said, so the C control and the
port get it alike; no serialization format changes (files written before stay readable, files written
after are readable by a libmoar from before); no structure's layout changes; no REPR function's signature
changes. Tests: each reproduction case named is a row of `ob-repro/KB3-p6opaque/run.sh` that must print
what is said; "unit test" means a test in a new `src/zig/6model/test/p6opaque_test.zig`, built on the
hand-made classes of `p6int_test.zig` (`opaqueClass`, `classInfo`, `attributeList`, `opaqueParentAndChild`,
and `childRun` for what throws), run in both selections as the other REPR tests are.

### P1. The message of a second associative delegate names the associative delegates (OB43)

- **Behaviour.** A class with two associative delegates in slots S1 < S2 is refused with "While composing
  T: Duplicate associative delegate attributes: S1 and S2". Test: `delegates` rows print `aa` "0 and 1",
  `paa` "1 and 2", `oaa` "1 and 2"; `pp` and `opa` as today.
- **Where.** 1014: the slot saved for the message is `repr_data->ass_del_slot`.
- **Alternatives.** None.
- **Callers.** No file of nqp, Rakudo or roast contains the message (`grep -rI "Duplicate associative"` over
  the three, without MoarVM: nothing). **[read]**
- **Messages.** The text stays; a number in it changes. Decided by me.
- **Open.** OB66 (the box_target messages' second number): question 7.

### P2. `nqp::slice` of an object with a positional delegate (OB22)

What the op returns is a choice (question 1). The three candidates:

- **A, refuse (recommended).** `oslice` throws for every P6opaque: an object without a positional delegate
  as today ("This type (T) does not support positional operations"), an object with one "This type (T)
  does not support slice: its positional operations are delegated". Test: the `slice` row prints that
  message and "end", exit 0, on all four builds. One function changes; nothing is allocated; no caller
  exists that could miss the old behaviour, which was a panic.
- **B, an object of the source's type whose delegate holds the slice.** `oslice` allocates a list of the
  delegate's type, slices the delegate into it and binds it to the delegate attribute of `dest`. This is
  what "a slice has the type of its source" would mean here; the other attributes of the result are as
  `initialize` left them. It allocates inside a REPR function (roots for three objects) and invents a
  meaning nobody asked for.
- **C, the delegate's slice.** The op and `MVM_repr_pos_slice` (and with them the JIT's path) allocate
  `dest` from the delegate's type when the source delegates. P6opaque's knowledge moves into two places of
  the core; the result is not of the source's type.

- **Callers.** None in nqp or Rakudo (2.2). **Format, layout.** Unchanged in all three.

### P3. The reader takes an unbox pair for what it names; every slot number of a row is checked (row 2, OB64)

- **Behaviour.**
  1. A pair (REPR id, slot) of the unbox list is *taken* when the slot is below the number of attributes
     and the attribute in that slot is flattened and its type's REPR has that id. A pair (0,0) that is not
     taken is padding and is skipped. Any other pair is refused. After a read the REPR data's `unbox_slots`
     is what `compose` would have made: an entry per box target, nothing else.
  2. Each box slot (int, uint, num, str) is -1 or the slot of a flattened attribute; each delegate slot is
     -1 or the slot of an attribute that is not flattened; every slot of the name map is below the number
     of attributes. Anything else is refused.
- **Why this reads every file written so far.** `compose` enters a pair only for a box target, inside the
  branch that flattens the attribute (957-962), under the id of the attribute type's REPR: every pair a
  sound file holds is taken. The padding (0,0) is never taken: REPR id 0 is MVMString, whose storage is
  not inlineable, so no attribute is flattened with it. A file written after a round trip has the padding
  as its first pair (2.3): skipped as well. **[read]** The writer does not change, so a libmoar from before
  reads what a fixed one writes: the same pairs, the same padding, minus a (0,0) entry that only a round
  trip produced.
- **Tests.** `unbox` rows: `none` boxes and adds as today; `unbox-slot-equal` and `unbox-slot-past` are both
  caught at the load with the new text and print "end"; a unit test reads the row of a boxing type and
  finds `unbox_slots[0]` unset and the P6bigint entry set; a second writes that REPR data again and finds
  no pair (0,0) before the real one. `slots` rows: each of the three is caught at the load.
- **Where.** `deserialize_repr_data`, in the checking pass of P4.
- **Alternatives.** (a) Only the bound (`>=` for `>`): leaves the padding stored and the other slot numbers
  unchecked. (b) The writer stops padding and writes a count: a format change, which the spec excludes.
  (c) The reader stops at the first (0,0): wrong for the file of a round trip, whose first pair is (0,0).
- **Callers.** A caller that asked `get_boxed_ref` for REPR id 0 on a deserialized type got attribute 0 and
  now gets the refusal a freshly composed type always gave. There is no such caller (2.3). A file with a
  slot number outside its attributes loaded and failed at the first use; it is now refused at the load.
- **Messages.** Section 4, M1 to M3: the existing text says "slot %d > %d attributes", which is wrong for
  a slot equal to the number.
- **Open.** A REPR id is only a number of this build: a file written by a libmoar with another numbering of
  its REPRs is not detected by this (nor by anything else today). **[read]**

### P4. Check everything first, then allocate, then fill without throwing (rows 4 and 5, OB55's item)

The owner's ruling on OB36 was "read first, then allocate"; the P6 family's readers follow it. P6opaque's
two builders of REPR data get the same order.

- **`deserialize_repr_data`.**
  1. *Checking pass.* The row is read once with nothing allocated. Every call that can throw is made here
     (every `MVM_serialization_read_*`, the flattened types' `get_storage_spec`), and every check: the
     number of attributes (P7), an alignment of 0, the size the layout comes to (P7, P9), the slot numbers
     (P3) as far as they need no table, the number of classes and of names.
  2. The read position goes back to the row's start (`*(reader->cur_read_offset)`, as `stub_stable` and
     `deserialize_stable` do around their own reads).
  3. *Filling pass.* The blocks are allocated and the row is read again into them: the code of today
     without its throws. The two checks of P3 that need the filled tables (is the attribute in this slot
     flattened, and with which REPR) run on the complete data, which is still not installed, and free it
     before they throw, as today's own checks do.
  4. The REPR data is installed.
- **Why the filling pass cannot throw.** It makes the calls of the checking pass again, on the same bytes:
  a reference that was resolved a moment ago is found resolved. **[read]**
- **`compose`.** The same: a checking pass over the protocol that makes every call into the protocol's
  objects and every check of today's second pass (a name is there, duplicates, a delegate is a reference
  type, the alignment) and the limits of P7, and computes the number of attributes and the size; then the
  allocations and today's second pass. The REPR data is allocated after the checking pass (today: before
  the first).
- **`deserialize_stable_size`** allocates nothing and stays one read; it gets P7's check of the count.
- **Tests.** `leak compose` rows on `kb3-a4` and `kb3-az`: exit 0 and no report. `leak throw` rows:
  LeakSanitizer reports no block that `deserialize_repr_data` or `allocate_unbox_slots` allocated (what
  stays are the reader's own two work lists, OB68, which are not P6opaque's). `count-negative` is refused
  with M4 (at the stub) on all builds. Unit tests in a child: a compose whose protocol throws in
  the last class leaves the type without REPR data and composable again; a row whose last reference is
  damaged leaves the STable without REPR data.
- **Alternatives.**
  - *A second STable that owns the block while it is built* (Task 2's device: after a throw the collector
    frees it). No double read, and it would close row 9's window too. It costs an STable allocation per
    type read, at every start of Rakudo, where the double read costs a second decode of bytes already in
    the cache; and the collector could then see the block half filled, so every table would have to be
    valid at every allocation in between, which today's code (uninitialised `MVM_malloc` blocks) is not.
  - *Install the block on the STable first and fill it there.* No leak, but a throw leaves the type with
    half a layout that looks composed.
  - *Free in a handler.* C has no handler for `MVM_exception_throw_adhoc`'s `longjmp`; the P6 family's
    readers avoid the need by the order of work, and that is what this does.
- **Cost.** A row is decoded twice. One start of Rakudo (`rakudo-m -e ''`) reads 1,948 P6opaque rows, the
  largest of 98 attributes (**[run]** `kb-p6opaque-raw/census-try/summary.txt`). What the second decode of
  those costs is measured after the fix (section 7, run 3; `kb-repossession-raw/start-cost.py`).
- **Callers.** No behaviour changes for input that does not throw. For input that throws, an exception
  leaves as today, now with nothing allocated. Which one, when a protocol has two faults: the checking
  pass walks the classes and attributes in the order of today's second pass and makes the calls and checks
  of an attribute together, so it meets the fault today's second pass meets. The one difference: today's
  first pass (the count, 767-785) throws for a class entry that is not a list before the second pass looks
  at any attribute; the checking pass reports an earlier class's attribute fault first. Both are
  refusals of a protocol that was refused before. **[read]**
- **Format, layout.** Unchanged.
- **Open.** Another thread that changes the protocol's lists between the passes: today's two passes have
  the same exposure (the first counts, the second fills what was counted). Not addressed.

### P5. `MVM_p6opaque_attr_offset` refuses what it cannot answer (row 3, OB62)

- **Behaviour.** For a type that is not a P6opaque, a type without REPR data, or a name the class does not
  have, the function throws (M7, M8, and the text every other attribute function gives for a missing name,
  with the action "get the offset of"). Test: `container` rows `missing-value`, `missing-descriptor`,
  `not-composed`, `not-p6opaque` print "setcontspec refused: " and the message, exit 0, and nothing from
  AddressSanitizer; `control` as today. The two unit tests of `p6int_test.zig` that call the function
  stay as they are.
- **Where.** `MVM_p6opaque_attr_offset`. Its sibling `MVM_p6opaque_attr_offset_and_arg_type` already checks
  the slot; it gets the same two type checks.
- **Alternatives.** Check in `containers.c` instead: the function stays a trap for its next caller.
- **Callers.** `calculate_attr_offsets`, at `setcontspec` and after an STable with the spec is read. A call
  that named a missing attribute got an offset read from before the table and a container that read
  somewhere else; one that named an uncomposed or foreign type crashed. Rakudo's two calls name what
  `Scalar` has. A serialized STable whose spec names an attribute its class does not have is now refused
  when it is read; the census (section 7) counts such calls in the builds and tests (expected: none).
- **Messages.** Section 4, M7 and M8.

### P6. `is_attribute_initialized` of a flattened attribute (row 7)

What it answers is a choice (question 2). Recommended: **1**, as nqp's JVM backend answers: a flattened
attribute has no state "not bound"; it holds a value from the moment the object exists.

- **Behaviour (recommended).** For an attribute that is flattened the function returns 1 and reads nothing
  of the body; for a reference attribute as today. Test: `inited` rows print 1 in every line about an `int`,
  `num` or 8-bit attribute, 0 and 1 for the object attribute as today; valgrind reports nothing for `end`.
- **Alternative.** Throw ("cannot ask whether a native attribute is initialized"): honest too, but a
  second answer for the same op on nqp's two backends.
- **Callers.** None asks about a flattened attribute (2.7); the census counts the calls (section 7).
  A caller that did got "are the eight bytes at the offset not zero".
- **Where.** 490-491.

### P7. A type has limits, and `compose` and the reader enforce them (row 10, OB65; OB63 by question 3)

- **Behaviour.** A type is refused when its layout needs an object of more than 65,535 bytes (in effect
  65,528) or has more than 32,768 attributes (slot numbers 0 to 32,767). `compose` refuses in its checking
  pass (M5, M6), before anything is allocated; `deserialize_stable_size` and `deserialize_repr_data` refuse a
  row with such a count or such a size (M4), so that the number of attributes is never cut to 16 bits
  unchecked (OB55's "sized from an unchecked count"). With the size bounded, every offset fits the 16 bits
  of `attribute_offsets` and of the interpreter's operands: row 10's wrap cannot happen.
- **Tests.** `big` rows: 8,188 and 8,200 attributes end with M5 and exit 1 where the class is compiled
  (nqp's and Rakudo's HOWs compose the REPR when the class declaration closes, so the refusal is a
  compile-time error of the program); 32,768 narrow attributes and a `str`, composed by hand at run time,
  print "compose refused: " and M6, exit 0; 8,187 and 32,767 as today. `count-negative`: M4. A unit test
  composes the largest type that fits and one byte-attribute more.
- **The alternative the task names: wider fields.** Widening `attribute_offsets` and `gc_obj_mark_offsets`
  to 32 bits costs 4 more bytes per attribute of every type (and the same for the slot lists if they are
  widened too), touches `spesh/deopt.c` 181 and `debug/debugserver.c` 2352, and the specialiser's operands
  stay 16 bits, so specialised access needs a guard or new ops. And it buys nothing by itself: the object's
  size in the header is 16 bits, so an object above 65,535 bytes needs `MVMCollectable` changed, which is
  every object's header. Refusing costs: a class of more than 8,187 object attributes, which "worked" until
  its 8,188th attribute was touched or the collector met an object, is refused when composed. I found no
  such class; the census (section 7) gives the largest type of the builds and tests.
- **The JIT (OB63)** is the one limit that is not P6opaque's own. Question 3: (a) fix the JIT's reading of
  the operand (unsigned, as the interpreter), in `emit.dasc` and `expr.c`, outside this task's file, and
  the limit stays 65,535; or (b) refuse above 32,767 bytes in `compose`, no JIT change, and classes of
  4,092 to 8,187 object attributes, which work when the JIT is off or absent, are refused. Recommended:
  (a), as a task of its own or in Task 5, with the 4,200 row as its test (today wrong with the JIT on,
  right with it off).
- **Callers.** None found that composes such a type (the largest class of Rakudo's core is far below; the
  census gives the number).
- **Format, layout.** Unchanged.

### P8. `change_type` compares the layouts of the shared classes (ruled in 2026-12-07)

- **What is compared.** For every class that the two types' name maps hold in common, that is every entry
  the existing loop pairs (1430-1436): the number of attributes; and per attribute, in order: the slot
  number; the name (the same string object, or else equal by `MVM_string_equal`); and for that slot the
  offset in the body (`attribute_offsets`) and the flattened STable (`flattened_stables`, by identity; NULL
  for a reference attribute). These are the fields Task 2's `p6opaque_layout_differs` compares, restricted
  to the shared classes. Not compared: what the new type adds (later classes), the box and delegate slots,
  auto-vivification values, the sizes (they follow).
- **When.** In every `change_type` that got past the existing checks, inside the loop that compares the
  class keys, before `allocate_replaced_body` and before the STable is switched. The hot path (a mixin) is
  included: there is no cheaper test that tells a hand-made type from one of nqp's or Rakudo's.
- **A mismatch** throws (M9). The object is as it was: its type, its body, its values.
- **Cost.** Per shared attribute two loads and compares from each of four tables, all in the two REPR
  data blocks; the string comparison runs only when the two name objects differ. Per call that is of the
  order of the number of attributes of the object's type. Against it stands what a `change_type` does
  today in the common case: an allocation of the new body and a copy. A first look, not the census: 1,000
  `42 but R` in Raku are 1,000 calls that would compare one attribute each; one start of Rakudo makes 7
  calls of 51 attributes each. **[run]** `kb-p6opaque-raw/census-try/summary.txt`.
- **How it is measured.** (1) Before the fix, the census (section 7): every `change_type` of the builds and
  tests with the number of classes and attributes the check would compare and its verdict. This says how
  much work the check is in real programs, and whether it would refuse anything that works today (it must
  not). (2) After the fix, instruction counts (`perf stat -e instructions:u`) of two loops, base against
  fixed: `ob-repro/KB3-p6opaque/rebless/rebless-loop.nqp` (500,000 mixins into objects of a class of 1, 8
  and 64 attributes) and the Raku one-liner of section 7 (`42 but R` in a loop). The numbers are the
  evidence agent's.
- **Tests.** `rebless` rows: `control` as today; the five others print "rebless refused: " and M9, then the
  attribute as it was before, exit 0, on all four builds; the Raku twin the same. Unit test "change_type
  refuses another layout of a shared class and leaves the object": the six cases on hand-made types, each
  in a child, comparing the message and, after the refusal, the object's STable and its body's bytes.
- **The bounded copy (M3).** `allocate_replaced_body` copies "no more than the one holds and the other
  takes" since Task 2, and no failing test showed either bound.
  1. *The write bound* has its failing test in the `fewer` row: the mixin type is smaller than the
     object's type, and the copy of the object's body does not fit the new block. On `kba-c4` (`69e71d642`,
     the last AddressSanitizer build before the bound): "heap-buffer-overflow ... WRITE of size 40 ... in
     allocate_replaced_body P6opaque.c:1334 ... 0 bytes after 24-byte region"; on `kb3-a4`, the tip: no
     report, the rebless goes through. **[run]** `kb-p6opaque-raw/m3-write-bound/summary.tsv`. After P8
     the row is refused before the copy, and the write bound is no longer reachable through `change_type`
     at all: a new type that is smaller than the object's type cannot have every class of it laid out the
     same way (for an object whose size is its type's). The bound stays as a guard; `deserialize`'s call
     passes the object's own type.
  2. *The read bound*, in the unit test file, on hand-made types and an object whose `st` the test sets by
     hand (the state Task 2's row 6 was about: an object allocated smaller than its type now says). An
     object allocated for a small type, with a pattern-filled object allocated right after it in the
     nursery, has its `st` set to a large type that has the small type's classes, and is reblessed to a
     mixin type of the large type, which is larger still (a copy runs only when the two sizes differ): the
     new body must hold the small object's bytes and then zeroes, none of the neighbour's pattern. Fails
     on the code before Task 2, which copied as many bytes as the large type has.
- **Alternatives.** (a) Compare sizes only: misses every case of 2.12 but `fewer`. (b) Compare at the
  creation of a mixin type instead of at every rebless: a mixin type does not know its base type until an
  object is reblessed to it. (c) A flag on the pair of STables that passed once: a cache to keep correct,
  for a cost not yet shown to matter; to be reconsidered if the measurement says so.
- **Callers.** `nqp::rebless` in Rakudo: `Mixins.nqp` 59, `ast/type.rakumod` 1188, `Grammar.nqp` 1467 and
  1508, `Array/Jagged.rakumod` 44, `Metamodel/Primitives.rakumod` 68-69; in nqp: `NQPClassHOW.nqp` 970. All
  rebless to a type the same HOW composed from the base type's own attributes. **[read]** The census
  verifies it by run.
- **Format, layout.** Unchanged.

### P9. The size a layout comes to is compared in every build (row 11, M2)

- **Behaviour.** `deserialize_repr_data` computes, in its checking pass, the size the row's layout comes to
  (as `compose` does: the last offset, aligned to a pointer, plus the header) and refuses the row when it
  is not the STable's size (M10). The assert goes. Equality, not `<=`: for a new STable both numbers come
  from the same row by two functions that must agree, and a difference in either direction is a fault of
  the file or of the two functions.
- **A repossessed row.** `deserialize_stable` gives the second STable the size of the *row*: it calls the
  REPR's `deserialize_stable_size` on it at the row's REPR data, as `stub_stable` does for a new STable,
  instead of copying the held type's size (`serialization.c` 2817). P6opaque's check then compares the row
  with itself, in every build, and a row with another layout than the held type reaches
  `repossessed_layout_differs`, which refuses with Task 2's text: Task 2's refusal speaks for a repossessed
  row in a Debug build as in a release build. When the held type has no REPR data yet (the row gives it its
  first layout), the STable takes the row's size with the row's REPR data; today it keeps the size it had.
  Task 2's census saw no such row in the builds and tests (all 102,581 were "same":
  `kb-repossession-raw/census-fix/summary.txt`). **[run, Task 2]**
- **Tests.** `debug-assert`: Task 2's `layout` rows on a Debug build give the outputs of `kb3-c4` (the row
  "process 1 attributes, repossession 4": the refusal, exit 1). A unit test hands `deserialize_repr_data` a
  row and an STable whose size is 8 more, and 8 less: refused with M10, nothing allocated.
- **Where.** `P6opaque.c` (the check), `serialization.c` (the size of the second STable; the positioning
  code of `stub_stable` becomes a function both use).
- **Alternatives.** (a) A size of 0 on the second STable meaning "do not compare": a special value in a
  field every REPR reads. (b) Keep the assert and add the check: two statements of one condition, one of
  which aborts.
- **Risk, and how it is measured.** Equality refuses a file whose two computations differ today without
  harm (the layout smaller than the size). After Task 1 I see no way for a file that `compose` and the
  writer made to have that: both walk the same attributes with the same widths (2.10). **[read]** The
  census line READ carries both numbers for every row read (section 7); `census-try/` has them for one
  start of nqp and of Rakudo and four reproductions: 5,015 rows, all equal. **[run]**
- **Callers.** None can depend on an assert of a Debug build.

### P10. `allocate_replaced_body`: the comment says why no barrier is needed (row 12 struck)

- The "XXX" becomes the two sentences of 2.11. No code changes. Decided by me, subject to the strike.

## 4. Every message, word for word

New texts follow the neighbours they stand beside. `%s` in a "While composing" text is the type's debug
name, as in the existing ones.

| | where | today | proposed |
|---|---|---|---|
| M1 | reader, an unbox pair's slot | `Serialization error: P6opaque's unbox slot out of range (slot %d > %d attributes).` | `Serialization error: P6opaque's unbox slot out of range (slot %d, %d attributes).` |
| M2 | reader, an unbox pair that names no box target (new) | - | `Serialization error: P6opaque's unbox slot %d holds no attribute of REPR id %d.` |
| M3 | reader, a box slot, a delegate slot, a name's slot (new) | - | `Serialization error: P6opaque's %s slot out of range (slot %d, %d attributes).` with `%s` one of `int box`, `uint box`, `num box`, `str box`, `positional delegate`, `associative delegate`, `attribute name`; and `Serialization error: P6opaque's %s slot %d is not a flattened attribute.` (the four box slots), `Serialization error: P6opaque's %s slot %d is a flattened attribute.` (the two delegates) |
| M4 | reader, the count and the size (new) | - | `Serialization error: P6opaque's number of attributes out of range (%PRId64).` and `Serialization error: P6opaque's object size out of range (%PRIu64 bytes).` |
| M5 | `compose`, the size (new) | - | `While composing %s: the attributes need an object of %PRIu64 bytes, and an object can have 65535 at most` |
| M6 | `compose`, the count (new) | - | `While composing %s: %PRId64 attributes, and a type can have 32768 at most` |
| M7 | `MVM_p6opaque_attr_offset`, another REPR (new) | - | `P6opaque: cannot get the offset of an attribute of %s, a type of the representation %s` |
| M8 | `MVM_p6opaque_attr_offset`, not composed (new) | - | `P6opaque: must compose %s before asking for the offset of an attribute` (the neighbours say "must compose %s before using bind_attribute_boxed", naming a function; this one has no op's name to give) |
| M9 | `change_type`, layouts (new) | - | `Incompatible attribute layouts in P6opaque rebless for types %s and %s (class %s, attribute %s)`; for another number of attributes: `Incompatible attribute layouts in P6opaque rebless for types %s and %s (class %s has %u and %u attributes)` |
| M10 | reader, the size (new; in place of the assert) | - | `Serialization error: P6opaque's layout needs an object of %PRIu64 bytes and the type's size is %u.` |
| M11 | `oslice`, a delegating object (new; candidate A of P2) | a panic | `This type (%s) does not support slice: its positional operations are delegated` |
| - | OB43 | `While composing %s: Duplicate associative delegate attributes: %d and %PRId64` | the same text, the first number right |
| - | row 3, a missing name | (none) | the existing `P6opaque: no such attribute '%s' on type %s in a %s when trying to get the offset of` |

M9 follows its neighbour "Incompatible MROs in P6opaque rebless for types %s and %s". The class is named
because the two types are usually a type and its mixin, whose names say nothing about which parent
differs.

No file of nqp, Rakudo or roast matches any existing P6opaque text that changes (M1); two comments of roast
quote "P6opaque: no such attribute", which stays. **[read]** (`grep -rI` over `src`, `t`, `lib`, `nqp/src`,
`nqp/t`.)

## 5. Questions for the owner

Only where a caller could depend on the old behaviour, a message changes, or a file's meaning changes.

1. **OB22: what is `nqp::slice` of an object with a positional delegate?** A: refused with M11. B: an
   object of the source's type whose delegate holds the slice. C: the delegate's slice.
   *Recommendation: A.* No caller exists; A is one function and invents no meaning; B or C can replace it
   when someone needs one.
2. **Row 7: what does `nqp::attrinited` answer for a native or otherwise flattened attribute?** 1 always,
   or an exception. *Recommendation: 1*, which nqp's JVM backend answers.
3. **OB63, the JIT's signed offset:** (a) fix the JIT's reading of the operand outside Task 3 and keep the
   limit of 65,535 bytes, or (b) refuse types above 32,767 bytes in `compose` and leave the JIT.
   *Recommendation: (a)*, in Task 5 or a task of its own; until then classes of 4,093 to 8,187 object
   attributes stay wrong under the JIT, as they are today, and the entry stays open in the register.
4. **P7: the limits are refusals** (M5, M6, M4), not wider fields. *Recommendation: yes*; the cost of
   wider fields is in P7, and they do not lift the limit of the header.
5. **P3 and OB64: a file whose slot numbers are outside its attributes, or whose unbox pair names no box
   target, is refused at the load** (M1 to M3), where it loaded and failed later or not at all.
   *Recommendation: yes*, and OB64 is fixed with row 2 because the checking pass of P4 reads those numbers
   anyway.
6. **The texts M1 to M11**, and for P8 whether the message names the class and the attribute (as proposed)
   or the two types only. *Recommendation: as proposed.*
7. **OB66 (met on the way): the four "Duplicate box_target" messages print the second attribute's index
   within its class.** Fix with P4, which rewrites those lines: print the slot. *Recommendation: yes.*

Decided by me (one defensible answer each; listed so that they can be overruled): P1; the order of work of
P4 and its choice against a second STable; P5's refusals; P9's equality and the row's own size for a
repossessed row; P10; that row 9 gets a comment and no code; that P8 runs in every `change_type`.

### 5.1 The owner's answers, 2026-12-08

The questions were put to the owner twice: as above, and then amended by the review of this proposal
(`kb-reviews.md`, "Task 3, the proposal before the owner's rulings"). The owner's words: "1. refuse; 2.
your recommendation; 3. refuse; 4. your recommendation; 5. yes; 6. yes; 7. yes; 8. your recommendation;".
The numbers are those of the controller's message, which differ from this section's:

| asked | answer | what it means |
|---|---|---|
| 1. `nqp::slice` of an object with a positional delegate (OB22) | refuse | candidate A of P2, text M11 |
| 2. `nqp::attrinited` of a flattened attribute (row 7) | the recommendation | 1 for every flattened attribute except `str`; a `str` attribute keeps today's test of its pointer (review m7) |
| 3. Oversized types (OB65; this section's question 4) | refuse | P7: no wider fields; refused above 65,528 bytes, 32,768 attributes, and (review m2) 65,535 classes, at compose and at the load |
| 4. The JIT's signed offset (OB63; this section's question 3) | the recommendation | (a): the JIT is fixed in Task 5, the offset operands and (review m1) the size operand of `sp_fastcreate`; the limit stays 65,528 bytes; OB63 stays open until then |
| 5. Damaged files (OB64) | yes | P3: refused at the load; every number is compared before it is narrowed to 16 bits (review m3) |
| 6. The "Duplicate box_target" messages (OB66; this section's question 7) | yes | they print the slot |
| 7. Strike rows 9 and 12 | yes | struck; row 12's comment by P10 with the review's m9; row 9 gets the comment that states the condition (the protocol's lists and hashes must not allocate from the collector's heap) |
| 8. The texts | the recommendation | as proposed in section 4, with the changes below |

Not answered: the controller's question 9, whether OB69, OB70 and OB71 (the review's I1, I2 and m4) are
fixed in this task. The controller takes them in (each is a crash in the code this task rewrites) and has
told the owner so; the owner can strike that.

The texts as approved, where they differ from section 4:

```
M5   While composing %s: Object too large (%PRIu64 bytes); an object can have 65528 at most
M6   While composing %s: Too many attributes (%PRId64); a type can have 32768 at most
M6b  While composing %s: Too many classes (%PRId64); a type can have 65535 at most
M4b  Serialization error: P6opaque's number of classes out of range (%PRId64).
M9   Incompatible attribute layouts in P6opaque rebless for types %s and %s (class %s, attribute %d: %s and %s)
M12  P6opaque: must compose %s before using change_type
M13  P6opaque: must compose %s before using is_attribute_initialized
```

M9's `%d` is the attribute's position in its class, the two `%s` its name in the object's type and in
the new type; its form for another number of attributes is section 4's. M12 is OB70's refusal. M13
replaces line 482's "before using bind_attribute_boxed". OB71 uses the existing "Positional delegate
attribute must be a reference type" and its associative twin.

Controller's rulings on the review (K6): P9's part for a repossessed row is designed again when the fix
is written (the second STable gets the row's size without any REPR reading its REPR data twice; the
exchange carries `size` where the row gives a first layout); the code of this task comes after the second
part of Task 2, because its new throws inside the reader leave the reader's state raised until OB53 is
fixed (review m6).

## 6. For the register

Text for `cfix-open-bugs.md`; that file is not edited in this step.

### 6.1 Notes per entry

- **OB43.** Reproduced at `5d1498624` on `kb3-c4`, `kb3-zz`, `kb3-a4`, `kb3-az`: `aa` "-1 and 1", `paa` "0
  and 2", `oaa` "-1 and 2". Reachable from Raku without `nqp::` ops through `Attribute.new(...,
  :associative_delegate)`. Reproduction `ob-repro/KB3-p6opaque/delegates/`. Fix: P1.
- **OB22.** Reproduced at `5d1498624` on the four builds (the panic and the size as registered).
  Reproduction `ob-repro/KB3-p6opaque/slice/`. Fix: P2, by the owner's answer to question 1.
- **OB55, the P6opaque item.** Reproduced: `leak throw` rows; the count -1 gives 65,535 attributes and
  524,280 bytes left behind. Fix: P4 and P7.
- **Rows 2, 3, 4, 5, 7, 10, 11** of the P6opaque table have no entries of their own; if the owner wants
  them in the register, section 2 is their text. Rows 3, 5 and 10 were "inferred" in the brief and are now
  reproduced by runs.

### 6.2 To strike

- **Row 12** (no write barrier after `allocate_replaced_body`'s copy): not a defect. The barrier records the
  object, not the place of a pointer; the copy stores nothing the object did not hold; the collector reaches
  the new block through the object. Section 2.11. The "XXX" comment is replaced (P10).
- **Row 9** (a string held only by REPR data not yet installed during `compose`): not reachable with the
  lists and hashes nqp and Rakudo pass, because nothing `compose` calls between its first store and the
  installation reaches a safe point. Section 2.9. Proposed: strike, with a comment at the first store that
  states the condition (the protocol's REPR functions must not allocate from the collector's heap). If the
  owner prefers to keep it open: it is closed for good only by building the data under an object the
  collector knows (P4's first alternative).

### 6.3 New entries

- **OB62. `MVM_p6opaque_attr_offset` reads the REPR data of any type as a composed P6opaque's.** P6opaque.c
  2347-2352. A type that is not composed: NULL dereference. A type of another REPR: that REPR's data read as
  `MVMP6opaqueREPRData`. Reach: `nqp::setcontspec(type, 'value_desc_cont', ...)` on such a type. Run:
  `container` rows `not-composed`, `not-p6opaque` (exit 139; `kb3-a4`: heap-buffer-overflow at 2350). Not
  from Raku without `nqp::`. Shared C. Fix: P5.
- **OB63. The JIT reads the 16-bit offset of a specialised attribute access as a signed number.**
  `src/jit/x64/emit.dasc` (`MVMint16 offset = ins->operands[..].lit_i16`: 781, 890, 918, 927, 941, 980 and
  others), `src/jit/expr.c` 234-236 (`MVM_operand_int16`); the interpreter reads the same operands with
  `GET_UI16`. An attribute at an object offset of 32,768 or more (slot 4,092 and later of a class of object
  attributes) is read and written 65,536 bytes lower by JIT-compiled code. Run: `big` row 4,200 (wrong
  reads, exit 139; right with `MVM_JIT_DISABLE=1`), `jit/spesh-log-excerpt.txt`; from Raku: `repro-raku`.
  Whether upstream's JIT is the same was not checked here (the port does not change `src/jit`). Not fixed
  by Task 3 (question 3).
- **OB64. Slot numbers of a P6opaque row are used unchecked.** `deserialize_repr_data` 1206-1212, 1250,
  1259-1260: the four box slots, every slot of the name map and the two delegate slots index
  `attribute_offsets` and `flattened_stables` later without having been compared with the number of
  attributes. Needs a damaged file. Run: `slots` rows (exit 139 at the first use). Shared C. Fix: P3.
- **OB65. A P6opaque type can be composed larger than an object can be.** `compose` and the reader check
  neither the size against the 16 bits of `MVMCollectable.size` nor the number of attributes against the
  signed 16 bits of the slot lists. 8,188 object attributes: the header says size 0 and the program does
  not end; 32,769 attributes: the last is not marked. Run: `big` rows. From Raku: a class with that many
  attributes. Shared C; the header's width is upstream's. Row 10 is the same family (the offset table's 16
  bits) and is closed with it. Fix: P7.
- **OB66. The "Duplicate box_target" messages name the second attribute by its index within its class.**
  P6opaque.c 910-950: `unbox_*_slot` (a slot) and `i` (an index in the class's attribute list). Read only.
  Fix: with P4, by question 7.
- **OB67. A `value_desc_cont` container is read at its own body even when the body was replaced.**
  `containers.c` 208-216, 366: `(char *)cont + data->value_offset`, without `MVM_p6opaque_real_data`. Reach:
  a type with that container spec whose objects got a replaced body (a mixin type with the spec set by
  `nqp::setcontspec`; Rakudo's mixin of a `Scalar` has no container spec: `$x.VAR does Role` leaves a
  variable that "Cannot assign to an immutable value" **[run]**, not kept as a reproduction). Read only,
  not run for the defect itself. Not fixed by Task 3.
- **OB68. A load that throws leaves the reader's work lists behind.** `serialization.c` 3013
  (`worklist_add_index`, called from `MVM_serialization_demand_object` 3183 and
  `MVM_serialization_demand_stable` 3240): one or two blocks of 512 bytes are reported by LeakSanitizer for
  every load of the reproductions that an exception ends, and for none that succeeds. Run: `leak throw` rows ("elsewhere" and
  "deserialize_stable_size P6opaque.c:1075" in `repro-asan/leaks.txt`; the stacks were read in a run that
  is not kept). Needs a file whose load throws. Shared C, not P6opaque's. Not fixed by Task 3.

## 7. Runs for the evidence agent

None of these was run in full here (the scope of this step is seconds per program).

1. **The census** (before any fix; answers: would P8 refuse anything that works, how much it compares; would
   P9's equality or P3's reader refuse a file of the builds; the largest type; calls of
   `is_attribute_initialized` on flattened attributes and of `MVM_p6opaque_attr_offset` for missing names).
   From the MoarVM checkout, at `5d1498624`:

   ```
   python3 traces/llm/bench/kb-p6opaque-raw/census-instrumentation.py apply
   sh traces/llm/bench/pb-base-raw/build.sh "kbt-census -Dzig-reprs=false"
   python3 traces/llm/bench/kb-p6opaque-raw/census-instrumentation.py remove
   git status --short            # no src/ line
   work=$(mktemp -d /tmp/claude-1000/kb3-census.XXXXXX)
   sh traces/llm/bench/kb-p6opaque-raw/run-census.sh "$PWD/.superpowers/pb/kbt-census/lib" "$work"
   python3 traces/llm/bench/kb-p6opaque-raw/summarise-census.py "$work"/log/*.tsv
   rm -rf .superpowers/pb/kbt-census "$work"
   ```

   Expected, and what a surprise means: CHANGE verdicts all "same" (anything else is a type of nqp or
   Rakudo that P8 would refuse: P8 must then be reconsidered before it is written); READ "held size not the
   computed size: 0 rows" (else P9's equality refuses a sound file), "other 0" pairs and "rows with a slot
   number outside: 0" (else P3 does); INITED and OFFSET 0 calls. A spectest stage is not in `run-census.sh`;
   if the owner wants the census over roast, `pb-survey-raw/run-survey.sh` has the stage to copy.
   What ran here, as a check of the instrumentation only: section 8, `census-try/`.
2. **The cost of P8** (after the fix; base `kb3-c4`, fixed prefix F):

   ```
   for prefix in kb3-c4 F; do for count in 1 8 64; do
     env LD_LIBRARY_PATH=$PWD/.superpowers/pb/$prefix/lib KB3_LOOP_ATTRIBUTES=$count \
       perf stat -x, -e instructions:u -r 5 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m \
       traces/llm/bench/ob-repro/KB3-p6opaque/rebless/rebless-loop.nqp
   done; done
   env LD_LIBRARY_PATH=... perf stat -x, -e instructions:u -r 5 <rakudo>/rakudo-m \
       -e 'my role R { }; my $s = 0; for ^200_000 { my $x = 42 but R; $s++ }; say $s'
   ```

   The difference of instructions divided by the number of mixins is the check's cost per call.
3. **The cost of P4's double read** (after the fix): `python3
   traces/llm/bench/kb-repossession-raw/start-cost.py <rakudo> 20 base=<kb3-c4 lib> fixed=<F lib>`, and
   `perf stat -e instructions:u -r 10 <rakudo>/rakudo-m -e ''` for both.
4. **The reproductions after the fix**, on the four prefixes of the fix:

   ```
   sh traces/llm/bench/ob-repro/KB3-p6opaque/run.sh OUT F-c4 F-zz
   ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 \
   KB3_LEAK_ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66 \
   KB3_NQP_BIN=$PWD/.superpowers/pb/kba-zz/bin/nqp-m \
     sh traces/llm/bench/ob-repro/KB3-p6opaque/run.sh OUT-asan F-a4 F-az
   sh traces/llm/bench/ob-repro/KB3-p6opaque/run-raku.sh OUT-raku F-c4 F-zz
   ```

   then `python3 traces/llm/bench/kb-p6opaque-raw/summarise-repro.py compare OUT/summary.tsv F-c4 F-zz` (and
   for the other pair) and `... leaks OUT-asan/summary.tsv`; and the valgrind row of 2.7
   (`kb-valgrind-raw/kbv-run.sh`, with `KBV_ENV="KB3_INITED=end"`).
5. **The suites** (nqp's and Rakudo's `make test`, the spectest) against the fixed builds, as for Task 2:
   P7, P8 and P9 are refusals that must refuse nothing there.

## 8. Not run, and unsure

- **No prototype.** Unlike Task 2's Step 0, nothing of the proposal was built. The claims "the filling
  pass cannot throw" (P4) and "every pair of a sound file is taken" (P3) are readings.
- **The census ran only as a check of the instrumentation** (`kb-p6opaque-raw/census-try.sh`): on a scratch
  build (`kbt-census`, removed), one start of nqp, one of Rakudo, 1,000 mixins in Raku and four of the
  reproductions; 5,015 rows read and 1,036 `change_type` calls in all. Figures in `census-try/summary.txt`:
  no row whose held size is not the computed size, no unbox pair that P3 would refuse (73 taken, 84
  padding), no slot number outside, and the one `change_type` the check would refuse is the reproduction's
  (`exchanged`: "differs-name"). They say the instrumentation logs each kind of line and that these few
  programs meet no surprise; they say nothing about the builds and tests.
- **Row 9** is struck by reading only. I did not read every REPR's `at_pos`, `at_key`, `elems` and
  `get_storage_spec`; the claim is for VMArray, MVMHash, MVMString, P6str and P6opaque.
- **Row 12** is struck by reading; the run is one program.
- **Row 5 from Raku** (`Metamodel::Primitives.compose_type` with a faulty protocol) was not run.
- **OB63's writes** (`sp_bind_*`, `sp_getvt_o`'s store) were read, not run; the read is run. Whether the
  expression JIT and the template JIT are both affected: the wrong reads were seen with and without
  `MVM_JIT_EXPR_DISABLE=1` in a scratch run that is not kept; the kept rows are default and
  `MVM_JIT_DISABLE=1`.
- **The 8,188 row does not end** once a collection is asked for (its last line printed is the one before
  `nqp::force_gc`), or ends there with a SEGV in the collector's `worklistAdd` (the AddressSanitizer builds,
  specialiser off). Where the collector spins I did not find out (a size of 0 in a walk of the nursery is
  my guess, not a finding).
- **Raku programs on the AddressSanitizer builds** were not run: no rakudo runner linked with the runtime
  exists here.
- **OB67** is a reading; the defect itself was not run.
- **P9's "first layout" case** (the STable takes the row's size) was not seen by Task 2's census and is not
  covered by a reproduction.
- **M2 on the port** (`kbt-dbg` was the C control only): P6opaque is shared, so a Debug build of the port
  has the same assert; not run.
- **A REPR id read from a file** is trusted to be this build's numbering (P3, "Open").

## 9. Files

- `kb-p6opaque-proposal.md`: this document.
- `ob-repro/KB3-p6opaque/`: `run.sh` (the nqp cases, form of `KB2-repossession/run.sh`), `run-raku.sh` (the
  Raku cases), `p6opaque-row.py` (shows and damages the REPR data of a P6opaque row in a `.moarvm` file),
  `delegates/`, `slice/`, `rebless/` (with `rebless-loop.nqp` for the cost of P8), `container/`, `inited/`,
  `compose/`, `big/` (`make-big-class.py`, `many-slots.nqp`), `unbox/`, `barrier/`.
- `kb-p6opaque-raw/`: `repro/`, `repro-asan/`, `repro-raku/` (outputs; `summary.tsv`, one file per prefix
  and setting, `compare.txt`, `leaks.txt`), `summarise-repro.py` (makes the last two), `valgrind/`,
  `debug-assert/`, `jit/`, `m3-write-bound/`, `census-instrumentation.py`, `summarise-census.py`,
  `run-census.sh` (the census, for the evidence agent), `census-try.sh` and `census-try/` (the check of the
  instrumentation that ran here).
