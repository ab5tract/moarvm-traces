# The other known bugs, Task 3: the fixes for P6opaque

Record of the fix agent, 2026-12-08. Branch `zig-known-bugs`, from `777ad9baa` to `aa0787fd8` (fourteen
commits, all in `src/6model/reprs/P6opaque.c` and its unit tests). The proposal is
`kb-p6opaque-proposal.md` (P1 to P10, section 5.1 the owner's answers), its review is in `kb-reviews.md`
("Task 3, the proposal before the owner's rulings": I1 to I3, m1 to m10). This file says what was changed,
how each change is shown, what is open, and what the evidence job still has to run.

Every statement about behaviour is marked **[run]** (I ran it and the output is kept under
`kb-p6opaque-raw/fix/`) or **[read]** (I read the code and ran nothing for it).

## 1. In short

- P1 to P8 and P10, OB69, OB70, OB71 and the class-count limit are fixed and committed. Each has a unit
  test that fails on the code before its fix and a row of the reproductions that changes.
- **P9 is open.** Its two halves cannot be committed apart, one of them is in `serialization.c`, and that
  file was not mine to edit: no word from the controller reached me. The assert is still in the reader.
  The design, a tested patch for the P6opaque half and the exact lines for the other half are in section 4.
- The 78 + 12 repossession rows print on the fixed builds what they print on `kb4-*`, but for the
  LeakSanitizer pass of one row, which reported P6opaque's reader and is clean now (P4) **[run]**.
- `zig build test` passes in the three selections (154 repr tests each) and `zig fmt --check` is clean
  **[run]**.
- Not run by me: the nqp and Rakudo suites, the spectest, the census, the cost measurements, valgrind
  (section 7).

## 2. What changed, by proposal item

All line references are to `P6opaque.c` at `aa0787fd8`. The C is the code of every `-Dzig-reprs`
selection: P6opaque has no Zig port, and no Zig source or comment mirrors what changed **[read]**.

| item | register | commit | what the code does now |
|---|---|---|---|
| P1 | OB43 | `4e2dafe1c` | the message for a second associative delegate prints the associative delegate's slot |
| - | OB66 | `d56ae135b` | the four "Duplicate box_target" messages print the second attribute's slot, not its index in its class |
| P3 (part) | OB71 | `b5b4d711c` | `compose` refuses a delegate attribute that is flattened (`inlined`), with the existing "must be a reference type" texts; it tested the boxed primitive before, which a flattened NativeCall or CPointer attribute passes |
| P2 | OB22 | `cb918374b` | `oslice` throws M11 for an object with a positional delegate; it passed its own P6opaque `dest` to the delegate's slice before |
| P5 | OB62, row 3 | `e8211b6d7` | `MVM_p6opaque_attr_offset` and `_and_arg_type` go through `repr_data_for_attr_offset`: M7 for another REPR, M8 for a type that is not composed; a missing name throws the existing "no such attribute ... when trying to get the offset of" |
| P6 | row 7 | `fa04cb853` | `is_attribute_initialized` answers 1 for a flattened attribute that is not a native string, without reading the slot; M13 for a type that is not composed |
| P4 | row 5; row 9 | `1f3ab385f` | `compose` makes every call of the protocol and every check in a first pass that allocates nothing, then allocates and fills in a second pass that cannot throw; the comment at the second pass names row 9's condition (references held by a block the collector does not know) and the locals that keep them alive |
| P4 | row 4, OB55's item | `51a0e1e26` | `deserialize_repr_data` reads the row twice: a checking pass that allocates nothing, then the read position is set back and the filling pass runs; inline auto-vivification values are temp-rooted across the reads of the second pass |
| P7 | OB65, row 10 | `972308381` | `compose` refuses M6b (more than 65,535 classes), M6 (more than 32,768 attributes), M5 (more than 65,528 bytes); the reader refuses the same with M4 and M4b, `deserialize_stable_size` the number of attributes and the size with M4; no field got wider |
| P3 | OB64, row 2 | `cb06d49bf` | the reader checks every slot number of a row (M3's forms), takes an unbox pair only when the attribute in that slot is flattened with that REPR id, skips the (0,0) padding, refuses any other pair with M2; box slots must be flattened attributes and delegates must not be |
| P8 | OB70 | `81ae10fdf` | `change_type` throws M12 for a new type that is not composed |
| P8 | `change_type` row | `63d873e2a` | `check_shared_class_layout`: for every class the two types share, the number of attributes and, per attribute, slot, name, offset and flattened STable are compared; M9 in its two forms; the object is untouched when it throws |
| P8 | OB69 | `6e44154e1` | after the resize, `change_type` calls `initialize` for every flattened attribute of the new type that the object did not hold |
| P10 | row 12 | `aa0787fd8` | the comment in `allocate_replaced_body` says why the copy needs no write barrier (review m9: the barrier is about which object holds a pointer, and that does not change); a unit test pins the bound of the copy |

Not changed, as ruled: `src/jit` (OB63: the row of 4,200 attributes still fails under the JIT, section
5.3); `serialization.c`, `containers.c`.

### 2.1 Things the commits do that the proposal does not spell out

- **`%PRId64` where the approved text shows `%d`.** The numbers of a row are compared as the 64-bit values
  that were read, and printed so: M1, M2, M3 and "repr id out of range" print with `%PRId64`. The printed
  text is the approved one for every value an `int` holds.
- **The unbox slot's range uses M3's form**, which for the word "unbox" is M1 character for character
  ("P6opaque's unbox slot out of range (slot 3, 3 attributes)"). The text at the tip was "(slot %d > %d
  attributes)"; the row `unbox: damage unbox-slot-past` shows the change.
- **A negative REPR id in an unbox pair is refused with M2** in the first pass (no attribute has one).
- **`unbox_slots` is allocated when the first pair is taken**; a row without a taken pair leaves it NULL,
  as `compose` does for a type without flattened attributes. Every reader of the field tests it **[read]**.
- **`mi` is stored as 0 or 1**, not as the low 16 bits of the number read.
- **`deserialize_stable_size` refuses an alignment of 0** of an inlineable flattened type with the
  existing text, as the reader does. It aligned to it unchecked before (`align_to` with 0) **[read]**; I
  know no type that reports it.
- **`gc_free_repr_data` calls `free_repr_data`**: the two had the same body, and the reader's refusals
  after the second pass need the function.
- **A per-class number of names is refused with M4's text** when it is negative or more than the type has
  attributes: section 6, Q1.

## 3. Tests

### 3.1 Unit tests **[run]**

`src/zig/6model/test/p6opaque_test.zig`, 18 tests, in `repr_test.zig`. A test that needs a throw or a
crash runs its body in a child process and reads what it printed. The types are made in the test (own
flattened types: the BOOT types belong to the core serialization context, and a row that refers to them
cannot be written without a frame).

The three selections at `aa0787fd8` (`fix/unit-after/unit.tsv`): default, `-Dzig-reprs=VMArray`,
`-Dzig-reprs=false`: each `repr-test 154 pass (154 total)`, 332 of 344 passed with 12 skipped, exit 0;
`zig fmt --check src/zig build.zig build/zig tools/zig` exit 0.

Each test fails on the code before its fix. Two kinds of evidence:

- `fix/unit-before/all-tests-on-777ad9baa.txt`: the final test file against the `P6opaque.c` of
  `777ad9baa`: `138 pass, 16 fail (154 total)`. The 16 are every test of a fix; the two of this file
  that pass are the control (`compose fills the REPR data ...`) and the read-bound test (its fix,
  `3bd9ddd23`, is older than this task). The file was put back afterwards (`git status` clean).
- `fix/unit-before/p*.txt`: the run of each new test on the commit before its fix, taken while the fixes
  were written.

| test | before | after |
|---|---|---|
| a second delegate of one kind (P1) | "-1 and 1" | "0 and 1" |
| a second box target of one kind (OB66) | "attributes 1 and 1" | "attributes 1 and 2" |
| a flattened attribute as a delegate (OB71) | composed: "state: 1 attributes, size 112" | refused, no REPR data |
| a slice with a positional delegate (P2) | "MVMArray: Unhandled slot type" (the delegate's slice ran on the P6opaque) | M11 |
| the offset of an attribute (P5) | "offset 0" for a name that is not there (the run ends at that first case; the other two are the `container` rows' exit 139) | the three refusals |
| is_attribute_initialized (P6) | 0 for a flattened int never bound | 1 |
| compose with a faulty protocol (P4) | "blocks left: about 288 KiB" after the refused compose of a type of 8,000 attributes | "about 0 KiB" |
| a row cut short (P4) | "about 192 KiB" | "about 0 KiB" |
| compose limits (P7) | "state: 8188 attributes, size 65536" | M5; M6 and M6b alike |
| reader limits (P7) | a count of -1 gave "Invalid dependencies table index" (the run ends at that first failing case; that 65,539 is cut to 3 is **[read]**) | M4, M4b |
| unbox pairs and slot numbers (P3) | "unbox slots: 0=0 8=1 13=2", no refusal | "8=1 13=2"; M1, M2, M3 |
| a refusal that needs the tables (P3) | no refusal | refused, "about 0 KiB" |
| change_type, layouts (P8) | "object: type changed, body changed" | M9, object as it was |
| change_type, not composed (OB70) | the child dies of SEGV | M12 |
| change_type adds a big integer (OB69) | the child dies of SEGV | 0, then the bound value |
| change_type's read bound (P10) | with the bound taken out: the new body holds the neighbour's header (`p8-read-bound-taken-out.txt`) | the object's bytes and zeroes |

### 3.2 Reproduction rows **[run]**

`ob-repro/KB3-p6opaque/run.sh` got four new groups after the `barrier` row (nothing an existing row does
was changed): `mixin:` (`rebless/rebless-mixin-type.nqp`: control, added-bigint for OB69, not-composed for
OB70), `flattened:` (`delegates/flattened-delegate.nqp`, OB71), `classes:` (`big/many-classes.nqp`, the
class-count limit).

Scratch prefixes `kbt-c4` (`-Dzig-reprs=false`), `kbt-zz`, `kbt-a4` (`-Dasan=true -Dzig-reprs=false`),
`kbt-az` (`-Dasan=true`), built at `aa0787fd8` and removed at the end. Before: `kb-p6opaque-raw/repro/`,
`repro-asan/`, `repro-raku/` (Step 0, on `kb3-*`) and, for the new rows, `fix/new-rows-before*/` (on
`kb4-*`). After: `fix/repro-after/`, `fix/repro-after-asan/`, `fix/repro-raku-after/`.
`fix/compare-rows.py BEFORE AFTER` prints the comparison; its outputs are `fix/compare-*.txt`.

Ordinary builds: 202 rows in both, 93 the same, 109 changed, 36 new. AddressSanitizer builds: 258 in both,
114 the same, 144 changed, 36 new; exit statuses before 168 x 0, 84 x 66, 4 x 1, 2 x 124; after 284 x 0,
8 x 1 (the two refused `big` programs), 2 x 66 (the 4,200 row under the JIT, OB63).

The rows that changed, each in all four (prefix, setting) pairs unless said:

| rows | before | after |
|---|---|---|
| `delegates: aa, paa, oaa` (P1) | "-1 and 1", "0 and 2", "-1 and 2" | "0 and 1", "1 and 2", "1 and 2" |
| `slice` (P2) | panic: could not allocate 2,251,765,453,946,888 bytes | M11; the delegate works afterwards and after a collection |
| `rebless: object-as-int, int-as-object, fewer, exchanged, moved` (P8) | reblessed; wrong reads or exit 139 | M9, "the object is as it was" |
| `container: missing-value, missing-descriptor` (P5) | accepted; "decont: null" | "no such attribute ... when trying to get the offset of" |
| `container: not-composed, not-p6opaque` (P5) | exit 139 | M8, M7 |
| `inited: values, narrow` (P6) | 0 for a flattened attribute that holds 0 | 1 |
| `big: 8188`, `big: 8200` (P7) | exit 124 (does not end), exit 139 | M5 at compose, exit 1 |
| `big: 32768 attributes of 8 bits` (P7) | composed; the string is gone after two collections | M6 |
| `unbox: the list ... in the file of the unit that repossesses it` (P3) | "(0,0) (19,0) (0,0)": the padding read as a pair and written back as one | "(19,0) (0,0) (0,0)", as in the unit's own file |
| `unbox: damage unbox-slot-equal` (P3) | exit 139 | M1 |
| `unbox: damage unbox-slot-past` (P3) | refused, "(slot 4 > 3 attributes)" | refused, "(slot 4, 3 attributes)" |
| `slots: box-slot-past, name-slot-past, delegate-past` (P3) | exit 139 | M3 |
| `throw: ... name-count` (new and repossessed STable, and their leak passes) (P4, P7) | "Attempt to read past end of compilation unit string heap" | "number of attributes out of range (126)" (Q1) |
| `throw: ... count-negative` (P7) | "Probable version skew ... no STable at index 864258" | "number of attributes out of range (-1)" |
| `leak compose: name-not-a-string, attribute-not-a-hash, class-entry-short, later-entry-short` (P4) | exit 66, LeakSanitizer | exit 0, no report |
| `leak throw: ...` (six rows, P4) | exit 66 | exit 0, no report |
| `big: 4200` on `zz`, specialiser on (1 pair) | exit 139 after three lines | exit 139 after two lines: OB63, not this task; the row dies where the JIT's wrong read takes it |

The new rows:

| row | before (`kb4-*`) | after |
|---|---|---|
| `mixin: control` | reblessed | the same |
| `mixin: added-bigint` (OB69) | exit 139 (ASan: SEGV) reading `$!big` | "0", then "after a bind of 2**40: 1099511627776" |
| `mixin: not-composed` (OB70) | exit 139 (ASan: SEGV) | M12, "the object is as it was" |
| `flattened: delegate p, type object` | composed, elems 2 | the same |
| `flattened: delegate p/a, type nativecall` (OB71) | composed, then exit 139 | "Positional/Associative delegate attribute must be a reference type" |
| `flattened: delegate p, type int` | refused (the old test caught a boxed int) | the same text |
| `classes: 65535` | composed | composed |
| `classes: 65536` | composed; such a type cannot be serialized: the writer counts classes in 16 bits (review m2, **[read]**) | M6b |

`run-raku.sh` (ordinary builds only; no rakudo runner linked with the sanitizer's runtime exists): 26
rows, 10 the same, 16 changed: `rebless: object-as-int, int-as-object` refused with M9; `delegates`
"0 and 1"; `big: 8200` is a compile-time error with M5. The M9 text there reads "for types  and ": the
types that program makes by hand have no debug name. The 4,200 rows are as before.

### 3.3 The repossession rows **[run]**

`KB2-repossession/run.sh` and `run-part2.sh` on the four scratch prefixes (`kbt-c3` was not built: three
selections of one C file), compared with `out-part2-rows78*/`, `out-part2-after*/` and the `kb4-*`
outputs `out-part2-final*/`:

| run | rows | the same as the reference |
|---|---|---|
| `run.sh`, `kbt-c4 kbt-zz` | 312 | 312 (`out-part2-rows78`), 312 (`out-part2-final`) |
| `run-part2.sh`, `kbt-c4 kbt-zz` | 48 | 48 (`out-part2-after`), 48 (`out-part2-final-new`) |
| `run.sh`, ASan, `kbt-a4 kbt-az` | 312 | 312 (`out-part2-rows78-asan`), 312 (`out-part2-final-asan`) |
| `run-part2.sh`, ASan with the leak pass, `kbt-a4 kbt-az` | 96 | 92 (`out-part2-after-asan`), 92 (`out-part2-final-new-asan`) |

The four that changed are one row in its four pairs, `leak cont: the row damaged behind the container
spec`: before exit 66 with "LeakSanitizer: Direct, 112 byte(s) ... in deserialize_repr_data P6opaque.c"
and 1,008 bytes indirect; after exit 0, the same printed lines and no report. That is P4's reader fix
(the throw comes from a read after the allocation; the checking pass meets it before anything is
allocated). P9, the one item that would move a `layout` row, is not in.

## 4. P9: open, with its design

### 4.1 Why it is not in

The brief: `serialization.c` is not mine until the controller says so, and when only P9's part there is
left and no word has come, hand back with that part open. No word came. `git log -3 --
src/6model/serialization.c` shows Task 2's commits (`17447ad80`, `39ab3df93`, `9d4b3f891`), `git status
--short` no foreign change; the ledger says a wave for the same file waits for this task to end.

The P6opaque half cannot go in alone. `deserialize_stable` gives the second STable of a repossessed row
the held type's size (`read_aside_st->size = st->size`, `serialization.c` 2842). With M10's equality in
the reader and that line in place, a repossessed row of another size is refused with M10 before
`repossessed_layout_differs` speaks: the `layout` rows of `KB2-repossession` would print M10 where they
print Task 2's "STable layout conflict detected ..." today, which is the opposite of what P9 says about a
repossessed row **[read]**. So the assert stays until both halves go in together.

What that leaves at `aa0787fd8`: a Debug build aborts at the assert where a release build refuses (review
M2 of Task 2), and a release build compares nothing. For a new STable the two sizes come from the same
row by two functions that agree **[read]**; the census found no row whose held size is not the computed
size in 2,851,813 reads (`kb-p6opaque-raw/census/summary.txt`, the evidence job's run).

### 4.2 The design (review I3, ruling K6)

The second STable gets its size from the row without any REPR reading REPR data twice, and the exchange
carries `size` where the row gives the type its first layout:

1. **`serialization.c`, `deserialize_stable`:** the line `read_aside_st->size = st->size;` goes. The
   second STable is allocated zeroed, so its size is 0: "not sized yet". (A new STable never reaches a
   REPR's `deserialize_repr_data` unsized: `stub_stable` refuses a size of 0, line 2241.) For the other
   REPRs the second STable then has a size of 0 until it is dropped; the one use of it as a type's STable
   is the type object made for a container spec's `post_deserialize` (2992), and a type object is
   allocated with `sizeof(MVMObject)`, not with the STable's size **[read]**. Whether a container spec's
   `post_deserialize` reads `st->size` I did not check.
2. **`P6opaque.c`, `deserialize_repr_data`:** the first pass has the size the row's layout comes to (it
   computes it for M4's size check). An STable with a size is refused with M10 when the two differ; an
   STable without one takes the row's size when the REPR data is installed. The assert goes.
3. **`serialization.c`, `exchange_with_read_aside_stable`:** when the held STable had no REPR data
   (`repossessed_layout_differs` answers 0 for it: "the row gives it its first"), `st->size =
   read_aside_st->size` if that is not 0. Today the type keeps the size it had with the row's layout,
   which is P9's "first layout" hole.

Rejected: calling the REPR's `deserialize_stable_size` on the second STable (the proposal's text). P6int
and P6num read their REPR data there when the STable has none, C and Zig alike, so the row's REPR data
would be read twice and the first block leak (I3). Rejected: a field or a flag that marks the second
STable: a size of 0 already says "not sized", and no REPR but P6opaque compares.

Other REPRs: none reads `st->size` in `deserialize_repr_data` **[read]** (`grep` over `src/6model/reprs`
and `src/zig/6model/reprs`: the uses are stores of `sizeof` in `deserialize_stable_size` and
`type_object_for`, and the spesh code of P6int, P6num, P6str, which runs on composed types). The Zig
comments that describe the second STable (`p6/int.zig` near 444, `p6/num.zig` near 353, `p6/shared.zig`
near 265 and 289) are to be read again by whoever applies step 1: I did not find one that states the
copied size, but I read them before the design was final.

### 4.3 What exists for it

- `fix/p9/p6opaque-half.patch`: step 2 and its unit test ("the reader compares the size a row's layout
  comes to with the size of the STable": held 56 read; held 64 and 48 refused with M10, nothing left
  allocated; held 0 takes 56), as a diff against `aa0787fd8`. Applied in the tree, run, and taken out
  again: `repr-test 155 pass (155 total)` in the default selection (`fix/p9/unit-with-the-patch.txt`);
  the test alone on the committed C fails ("read, size 64", `fix/p9/unit-test-without-the-check.txt`)
  **[run]**. Not run: the other two selections, any prefix build.
- Steps 1 and 3 are not written. They are one deleted line and three added ones.
- To show after both halves are in: the `layout` rows of `KB2-repossession/run.sh` unchanged on release
  builds; the same rows on a Debug build (`-Doptimize=debug -Dzig-reprs=false`, `KB2_ONLY=layout`) give
  the release outputs instead of an abort; a row for the first-layout case does not exist yet (the
  proposal's section 8 says so too).

## 5. What stays open

### 5.1 Decided on the way, for the reviewer to weigh

- **A row is decoded twice** (P4). Inline auto-vivification values (`REFVAR` entries that build an
  object) are built twice; the first is garbage. The cost is the evidence job's to measure (section 7).
- **`compose` trusts the protocol to be the same in its second pass.** The second pass reads the same
  arrays and hashes again and no longer checks (a name that was a string is taken as one). Another thread
  that changes the protocol between the passes gets a wrong layout or a NULL name where it got a throw or
  the same before **[read]**. Not run; no code of nqp or Rakudo shares a compose protocol between threads
  that I know of.
- **A REPR id in a file is this build's number.** A pair that names a REPR id whose attribute in that slot
  has another REPR is refused with M2 now, where it was stored silently. A file written by a process in
  which a dynamically registered REPR had another id than in the reading process is refused at load
  **[read]**. The census saw "other 0" pairs.
- **A stale object is not grown.** `change_type` between two types of equal size leaves an object that
  holds less than its type's size (made before a repossession gave the type a larger layout) as it is;
  unchanged by this task **[read]**.

### 5.2 Candidates for the register (texts for OB79 on; nothing is entered)

- **OB79. A class key read as NULL in the middle of a P6opaque row ends the name map early.**
  `P6opaque.c:deserialize_repr_data` (the second pass stores `MVM_serialization_read_ref`'s result as
  `class_key`, about line 1402); every walk of the map stops at the first NULL key (`try_get_slot` 62,
  `gc_mark_repr_data` 200, `free_repr_data` 215, `serialize_repr_data` 1194, `change_type` 1694). A row
  whose class key resolves to NULL (a reference to VMNull: damaged or crafted file) hides the later
  classes from every lookup, leaves their `names` unmarked, and leaks their `names` and `slots` blocks
  when the REPR data is freed. Read only. Not fixed; my change does not touch it (the reader's new
  refusals free through the same walk and leak the same blocks in that case).
- **OB80. An attribute name read as NULL makes lookups of that class throw.**
  `P6opaque.c:deserialize_repr_data` stores `MVM_serialization_read_str`'s result, which is NULL for
  string heap index 0; `try_get_slot` hands it to `MVM_string_equal`, which throws "requires a concrete
  string" for every lookup that reaches that entry, so the names behind it in the class cannot be found.
  The proposal's Step 0 called this a crash; it is a throw **[read]**. Not fixed; not touched.

### 5.3 Known and not this task's

- OB63 (the JIT reads the 16-bit offset as signed): the `big: 4200` rows fail as before unless
  `MVM_JIT_DISABLE=1`. With P7 the largest type is 65,528 bytes, so offsets of 32,768 and more still
  exist. The row of 8,187 attributes (the largest that composes) shows wrong reads under the JIT and
  "something that is no string" after a collection, as before.
- OB67 (`containers.c`), not touched.

## 6. For the owner

**Q1. The text for a class's number of names that is out of range.** The approved list has no text for
it. The number is read per class; at the tip it sized two allocations unchecked. I refuse a number that
is negative or larger than the type's number of attributes with M4's "Serialization error: P6opaque's
number of attributes out of range (%PRId64)." It is true for the case (the number is the class's number
of attributes) and it is the nearest approved text; it does not say "of a class". It changes the message
of the `throw: ... name-count` rows. Recommended: keep it, or approve "P6opaque's number of
attributes of a class out of range (%PRId64)." for a later commit. The alternative of the brief, leaving
the case as today, would keep an unchecked allocation size in the lines that were rewritten.

**Q2. P9** (section 4): to be applied by the wave that next edits `serialization.c`, or by me when that
file is free. Recommended: the wave's agent applies `fix/p9/p6opaque-half.patch` and steps 1 and 3 as two
commits (`serialization.c` first), then runs `KB2-repossession/run.sh` with `KB2_ONLY=layout` on a
release and a Debug build.

## 7. Runs for the evidence job

Not run by me. Prefixes of the fix are called F-c4 (`-Dzig-reprs=false`), F-c3 (`-Dzig-reprs=VMArray`),
F-zz, F-a4 (`-Dasan=true -Dzig-reprs=false`), F-az (`-Dasan=true`) here; the base is `kb4-*` (built at
`777ad9baa`). From the MoarVM checkout:

1. Unit tests: `sh traces/llm/bench/pb-evidence-raw/task7/unit.sh OUT` (expected: three times `repr-test
   154 pass`, fmt exit 0).
2. The reproductions, to compare with `kb-p6opaque-raw/fix/repro-after*/`:

   ```
   sh traces/llm/bench/ob-repro/KB3-p6opaque/run.sh OUT F-c4 F-zz
   ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 \
   KB3_LEAK_ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66 \
   KB3_NQP_BIN=$PWD/.superpowers/pb/kba-zz/bin/nqp-m \
     sh traces/llm/bench/ob-repro/KB3-p6opaque/run.sh OUT-asan F-a4 F-az
   sh traces/llm/bench/ob-repro/KB3-p6opaque/run-raku.sh OUT-raku F-c4 F-zz
   python3 traces/llm/bench/kb-p6opaque-raw/fix/compare-rows.py \
     traces/llm/bench/kb-p6opaque-raw/fix/repro-after/summary.tsv OUT/summary.tsv
   ```

   Expected: no row changed but, perhaps, where the `big: 4200` and `big: 8187` rows die (OB63).
3. The repossession rows, as in `kb-repossession-part2.md` section 12, on the F prefixes (with F-c3):
   expected 0 changed against `out-part2-final*/` and `out-part2-final-new*/`.
4. valgrind, in podman: the row of the proposal's 2.7 (`kb-valgrind-raw/kbv-run.sh` with
   `KBV_ENV="KB3_INITED=end"`): expected no read past the replaced body (P6); and the 90 repossession
   rows if that run is still owed for Task 2.
5. The suites against F-c4, F-c3, F-zz and the two sanitizer builds, as for Task 2: nqp's and Rakudo's
   `make test`, the spectest on the latest roast. P3, P7 and P8 are refusals that must refuse nothing
   there; P6 changes what `nqp::attrinited` answers for a flattened attribute (the census saw 0 such
   calls).
6. The cost of P8's comparison (base `kb4-c4`, fixed F-c4):

   ```
   for prefix in kb4-c4 F-c4; do for count in 1 8 64; do
     env LD_LIBRARY_PATH=$PWD/.superpowers/pb/$prefix/lib KB3_LOOP_ATTRIBUTES=$count \
       perf stat -x, -e instructions:u -r 5 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m \
       traces/llm/bench/ob-repro/KB3-p6opaque/rebless/rebless-loop.nqp
   done; done
   env LD_LIBRARY_PATH=... perf stat -x, -e instructions:u -r 5 <rakudo>/rakudo-m \
       -e 'my role R { }; my $s = 0; for ^200_000 { my $x = 42 but R; $s++ }; say $s'
   ```
7. The cost of the reader's two passes and of compose's: `python3
   traces/llm/bench/kb-repossession-raw/start-cost.py <rakudo> 20 base=<kb4-c4 lib> fixed=<F-c4 lib>` and
   `perf stat -e instructions:u -r 10 <rakudo>/rakudo-m -e ''` for both.
8. A census after the fix is not needed for a refusal count (a refusal now throws); if one is wanted,
   `census-instrumentation.py` was written against the code before the fix and will not apply.

## 8. Not run, and unsure

- The suites, the spectest, valgrind, the cost measurements, a census: not run (section 7).
- `kbt-c3` (`-Dzig-reprs=VMArray`) was not built as a prefix; that selection ran the unit tests only.
- Raku programs on the sanitizer builds: not run (no runner).
- The unit tests' leak figures come from walking mimalloc's heap and are rounded to 16 KiB; a leak of a
  few hundred bytes in one call would not show there. The `leak` rows under LeakSanitizer are the finer
  check, and they are clean.
- "The filling pass of `compose` cannot throw" and "the filling pass of the reader throws only where the
  first pass threw" are readings backed by the tests above, not proofs: the second pass of the reader
  calls the same read functions, which can throw for reasons outside the row (an allocation failure
  panics, it does not throw).
- The unit "before" outputs for OB66, OB71, P2, P5 and P6 exist only in the run of the whole final file
  against `777ad9baa`, not as runs on each commit's parent.
- One commit message was amended after I found a commit hash in it that I had written from memory and
  that did not exist (`aa0787fd8` now names `3bd9ddd23`, found with `git log -S`). The other hashes and
  figures in the messages were checked against the proposal and the log.

## 9. Files

- Code: `src/6model/reprs/P6opaque.c`; tests `src/zig/6model/test/p6opaque_test.zig`,
  `src/zig/6model/repr_test.zig`.
- Reproductions: `ob-repro/KB3-p6opaque/run.sh` (new groups), `rebless/rebless-mixin-type.nqp`,
  `delegates/flattened-delegate.nqp`, `big/many-classes.nqp`.
- Raw outputs, `kb-p6opaque-raw/fix/` (the home directory replaced by `<home>`): `unit-before/`,
  `unit-after/`, `new-rows-before/`, `new-rows-before-asan/`, `repro-after/`, `repro-after-asan/`,
  `repro-raku-after/`, `kb2-rows78/`, `kb2-part2/`, `kb2-rows78-asan/`, `kb2-part2-asan/`, `p9/`,
  `compare-rows.py`, `compare-*.txt`.
