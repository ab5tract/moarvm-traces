# Ported-bugs interlude: the marker for "composed" and the flag for "instantiated" (Task 1, Step 5)

A proposal for the controller's ruling, no code. It rests on `pb-survey.md` (the allocation paths, the
composes of a run through the nqp build, nqp's tests, the Rakudo build, Rakudo's tests and a spectest).
Line numbers are of MoarVM `ba905bb5a`.

**Note of 2026-12-06 (Task 2 Step 0): where this proposal is overruled.** The owner ruled after Task 1
(spec, "Amendments after task 1"): **the flag is a byte of `MVMSTable`**, alternative Q of section 3, not
a field of the REPR data as 1.1 and 1.2 propose. It means "this type has been used" and is set by the
`allocate` of P6int, P6num and VMArray (with no test for REPR data: the byte is in the STable, so a stub
has it), where a fast allocation of the type is emitted, by P6opaque where it lays an attribute slot out
from the type (U3, way (b)), and when the type's REPR data is read from a precompiled file. It is tested
before it is stored. The "composed" marker stays in the REPR data of P6int and P6num as 1.1 has it; a type
read from a precompiled file counts as composed and as used (1.3, confirmed). Section 4's questions are
settled: 1 by the above; 2: the message is `MVMArray: Type %s already has instances and cannot be composed
with another element kind` (note 2026-12-07, Task 7: changed by the owner to `... is already in use and cannot be composed with another element kind`; the spec's "Amendment after the hand-back"), after the refusal of a sub-byte element type; 3: a second compose that leaves
`unsigned` out keeps the type's signedness and is the same result; 4: area H is dropped; 5: the
deserializer reads any non-zero `unsigned` as 1. The refusals are not airtight between threads; that is
entered in `cfix-open-bugs.md` as a known limit. What follows is the proposal as Task 1 wrote it.

## 1. The proposal

### 1.1 Fields

In the REPR data, as the spec allows, and as separate bytes (not bits of one byte: the flag is written by
whatever thread allocates and by the specialiser's thread, the marker by a compose; a `|=` on a shared byte
could lose the other's write, two byte stores cannot):

| struct | today | added | size after |
|---|---|---|---|
| `MVMP6intREPRData` (`P6int.h:30`) | `bits`, `is_unsigned` (2 + 2), `storage_spec` (12): 16 bytes | `MVMuint8 composed; MVMuint8 has_instances;` | 18: the allocator's next block size (24 instead of 16 bytes with mimalloc), once per type, not per object |
| `MVMP6numREPRData` (`P6num.h:19`) | `bits` (2), `storage_spec` (12): 14 bytes | the same two | 16, the same block |
| `MVMArrayREPRData` (`VMArray.h:68`) | `elem_size` (8), `slot_type` (1), 7 bytes of padding, `elem_type` (8): 24 bytes | `MVMuint8 has_instances;` in the padding | 24, unchanged |

(Sizes from a compile of the three layouts; `MVMStorageSpec` is five 16-bit fields and a byte, 12 bytes.)

VMArray needs no marker for "composed": `elem_type != NULL` is the one #2081's rule already uses.

### 1.2 Where they are set

- **`composed`** (P6int, P6num): at the end of a `compose` whose key was present (`integer`, `float`, the
  value not null) and whose reads and checks all passed, with the stores of area A. A compose without the
  key does not set it (the class HOWs compose types of these REPRs with the key `attribute` only; the run
  has 13 such composes in nqp's tests).
- **`has_instances`**:
  1. in an own `allocate` of each REPR, in C and in Zig (the slot is `MVM_gc_allocate_object` itself today
     in all six places): `if the STable has REPR data, set the byte; return MVM_gc_allocate_object(tc, st)`.
     The test for REPR data is needed: `stub_object` allocates on stub STables (U1 of the survey; VMArray in
     4,286 of the run's 4,289 processes).
  2. where the REPR's `spesh` function emits a fast allocation: `P6int.c:223-224` and `:249-250`
     (`sp_fastbox_i[_ic]`, `sp_fastbox_u[_ic]`; Zig `p6/int.zig:549-550`, `boxRewrite`), `P6num.c:161`
     (`sp_fastcreate`; Zig `p6/shared.zig:400`), `VMArray.c:1701` (`sp_fastcreate`; Zig
     `vmarray/spesh.zig:41`). These are in the REPRs' own files.
  3. **the one place in the specialiser:** `src/spesh/args.c:1129`, inside
     `if (REPR(array_type)->ID == MVM_REPR_ID_VMArray && !REPR(array_type)->initialize)`, before
     `param_sp_ins->info = MVM_op_get_op(MVM_OP_sp_fastcreate)`: set the byte in `array_type`'s REPR data.
     One line (and the include of `VMArray.h` if `args.c` does not have it through `moar.h`).
- **both**, in `deserialize_repr_data` of P6int and P6num, and `has_instances` in VMArray's: see 1.3.

Nothing is set where a fast allocation runs (`interp.c:93`, the JIT's templates): those files are closed
by the spec, and a store there would be paid on every fast allocation.

### 1.3 What a type read from a precompiled file counts as

**Composed and instantiated**, from the moment its REPR data is read. Why:

1. The file can hold objects of the type that the process has not asked for yet (deserialization is lazy),
   and other files can; no flag set at allocation knows them (U2).
2. Objects allocated before the STable's REPR data was read (U1) have nowhere to set a flag; this rule
   covers them without one.
3. A class of the same or another file may have been laid out from the type's spec.
4. The writer's process did compose the type or decided not to; the marker is not in the file, and adding it
   would change the serialization format (Task 2's stop rule).
5. The run: no type of the three REPRs that was read from a file is composed with its key, in any of the
   five stages (flag 16: none of 19,829 composes).

What it refuses that today passes: a type written without ever having been composed and composed for the
first time in the reader to something other than the default (P6int: 64 bits signed; P6num: 64; VMArray:
object). No caller does this in the run; by reading, both native HOWs compose in the compilation that
declares the type. A compose to what the type is stays accepted.

### 1.4 The checks that use them (areas D and G)

- P6int, P6num `compose` with the key present: work out the result (area A's 64-bit locals); if `composed`
  or `has_instances` is set and the result's width or signedness differs from what the REPR data holds,
  throw area D's message; otherwise store (a no-op when equal) and set `composed`.
- VMArray `compose` with a `type`: #2081's rule as today when `elem_type` is set; when it is not and
  `has_instances` is set and the new kind is not object: refuse (OB11).

### 1.5 Files touched

C: `P6int.h`, `P6int.c`, `P6num.h`, `P6num.c`, `VMArray.h`, `VMArray.c`, `src/spesh/args.c` (one line).
Zig: `p6/int.zig`, `p6/num.zig`, `p6/shared.zig`, `vmarray/spesh.zig`, `VMArray.zig` and the file of the
array's compose, plus the layout checks of the three REPR data structs. `serialization.c` is not touched:
its direct allocations are of boot types that are either composed with a type at VM start (BOOTIntArray,
BOOTStrArray) or have instances through the slot from VM start (BOOTArray, BOOTInt); `pb-survey.md` 1.2.

### 1.6 Cost on the allocation path

- An allocation through the slot (interpreter `create` and `clone`, boxing of arguments, return values and
  native-call results, `MVM_repr_alloc*`, the JIT's `create`): one load of `st->REPR_data`, one test, one
  byte store, and the slot is a small function that ends in a tail call instead of
  `MVM_gc_allocate_object` itself. A handful of instructions per allocation; the instruction counts of
  `pb-base.md` 2.5 with the specialiser off (`box_i`, `box_u`, `box_n`) are where it will show.
- A fast allocation (`sp_fastcreate`, `sp_fastbox_*`, interpreter and JIT): nothing; the store happens once,
  when the specialiser emits the instruction.

## 2. What the proposal does not cover

**Attribute slots of a type that was never composed (U3).** The spec expects decision 1's flag to know
about "attribute slots that exist"; it cannot, because a slot allocates no object of the REPR. With the
proposal:

- a type composed before a class used it: covered by `composed` (the differential's `opaque.retyped.*`);
- a type read from a file: covered by 1.3;
- a type made in the process, never composed, used as an attribute type, then composed for the first time
  to another width: **not refused** (`PB-D-recompose.nqp`, the line "open"). No caller in the run does it
  (flag 64: none).

Ways to close it, for the ruling:

- (a) leave it open and say so in the record (a new register entry);
- (b) P6opaque marks the type when it lays a slot out from it. The three places are the ones area E gives
  one function (`P6opaque.c` 1021, 1064, 1290); with the flag in the REPR data that function has to know
  P6int's and P6num's structs, or the flag moves to the STable (alternative Q below);
- (c) seal the type when its spec is asked: **not workable**, a real caller would be refused. A native type
  declared through a hand-built RakuAST has its spec asked before its first compose
  (`t/12-rakuast/class.rakutest`; with `nativesize(8)` the compose then changes the width:
  `pb-survey-raw/ast-native.txt`).

## 3. Alternatives considered

**Q. The flag as a byte of `MVMSTable`** (`6model.h:265`; the struct ends in two `MVMuint8`, so there are 6
bytes of padding and its size does not change), the marker still in the REPR data. Sets it in the same
places, with no test for REPR data in `allocate`, and it works on a stub STable. `serialization.c`'s direct
allocations and P6opaque's layout function could set it in one line each without knowing the REPR, which
closes U3 by (b). `deserialize_repr_data` still has to set it (U2). Against it: it changes a struct every
file sees for the sake of three REPRs, which is a larger thing to offer upstream than a field of a REPR's
own data, and the spec named the REPR data.

**R. Set the flag where the fast allocation runs** instead of where it is emitted: in `interp.c` and the
JIT, which the spec closes, and paid on every allocation.

**S. No flag on the specialiser's side: the REPR's `spesh` declines the fast form unless the type is
already marked.** No write from the specialiser's thread, but every type whose first box is made by
specialised code would stay on the slow path: a change of generated code, which the spec's non-goals rule
out.

## 4. Questions the builder cannot settle

1. U3: (a), (b) with the proposal, or Q.
2. OB11's message: the spec gives none. A text on the model of the existing one:
   `MVMArray: Type %s already has instances and cannot be composed with another element kind`. And its
   order against the existing refusal of a sub-byte element type: if OB11's check runs first, the 705
   `<kind>.late.*` lines and `u4.late.serialize` of the array differential take the new text
   (`pb-expected/generate.py`, assumption 4, assumes the width refusal still comes first).
3. Area D, a second compose that names the type's width and leaves `unsigned` out, on an unsigned type:
   "the same result" (accepted; the proposal and `pb-expected` assume this, because `unsigned` absent means
   "keep" in today's code) or "signed" (refused)?
4. Area H against the builds of the branch's start: a source that is not a VMArray is already refused
   (`MVMArray: Can only splice from a VMArray, got a %s`), no null is dereferenced; the spec's definition
   (ask the source for its elements) would replace that refusal by a copy for sources that can answer and
   by the source's own message for those that cannot. And string into object is allowed on purpose today
   ("a string is an object"); decision 2 as written makes it throw. The run found no caller of either in
   nqp or Rakudo.
5. Area A's deserializer and `unsigned`: decision 3 (stored as 0 or 1) is written for `compose`. Should a
   file that holds another value be read as 1, or refused?
