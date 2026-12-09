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
  (*Added by the wave of 2026-12-08:* P9 is in since `e60e9d5f9` and `a96719895`; section 10.)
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

**Ruled by the owner, 2026-12-09 ("E1-E4: yes", E3 being this Q1): the text "Serialization error:
P6opaque's number of attributes of a class out of range (%PRId64)." for this case.**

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

## 10. P9, done in the wave

Record of the wave's agent, 2026-12-08 and the night after. Branch `zig-known-bugs`, from `a49d0cf53` to
`e8c4fe554` (nine commits). The wave had three parts: P9 (this section's 10.1 to 10.4), the minor findings
of the review of Task 2's second part (`kb-repossession-part2.md`, section 14) and the minor findings of
the review of this task's fix (`kb-reviews.md`, "Task 3, the fix, reviewed 2026-12-08"; 10.5 here). The
sections above are the fix agent's and are left as they were, but for one line in section 1.
**[run]** and **[read]** as above; raw outputs under `kb-p6opaque-raw/fix/p9/`.

| commit | what |
|---|---|
| `e60e9d5f9` | P9, `serialization.c`: the second STable of a repossessed row has no size; the exchange gives a type without REPR data the size the row's layout comes to |
| `a96719895` | P9, `P6opaque.c`: the reader compares (M10), an STable without a size takes the row's; the assert is gone; the unit test |
| `c51191956` | Task 2 part 2, m6: a comment of `deserialize_stable` |
| `0bb1a6ef1` | Task 2 part 2, m2: the unwinder's comment |
| `f4ce83272` | m1: `compose` refuses an attribute name that holds no string; unit test |
| `0bb59e94a` | m2: the comment at the head of `compose`'s first pass |
| `a1dfae9af` | m3: `compose`'s second pass stays within what the first pass counted |
| `5dba7e2c0` | m5: the reader roots the class keys of a row |
| `e8c4fe554` | m7: unit tests |

### 10.1 The design taken

The design of section 4.2, unchanged. I read the code again before writing and found nothing against it.

1. `deserialize_stable` no longer copies the held type's size to the second STable (`read_aside_st->size
   = st->size` is gone). The second STable is allocated zeroed: its size is 0, "not sized".
2. P6opaque's `deserialize_repr_data`: the first pass has the size the row's layout comes to. An STable
   with a size is refused with M10 when the two differ ("Serialization error: P6opaque's layout needs an
   object of %PRIu64 bytes and the type's size is %u."); an STable without one takes the row's size when
   the REPR data is installed. The assert is gone, so a Debug build and a release build do the same.
3. `exchange_with_read_aside_stable`: when the held STable had no REPR data and the second STable has a
   size, the held STable takes it, before it takes the REPR data. A type that had REPR data keeps its
   size.

So the comparison is made in every build, for the one case in which there are two sizes to compare: an
STable that `stub_stable` sized with `deserialize_stable_size` and whose row is then read by
`deserialize_repr_data`. For a repossessed row there is one size from the row and one layout in use, and
the comparison of the two layouts is `repossessed_layout_differs`'s, as Task 2 made it.

The two commits: after `e60e9d5f9` alone a release build behaves as before (the assert is compiled out;
nothing else reads the size, 10.2) and a Debug build no longer aborts on a repossessed row, because the
assert's right side, `st->size - sizeof(MVMObject)`, wraps for a size of 0 **[read]**; the type of the
first-layout case still keeps no size. `a96719895` closes both.

### 10.2 What was checked before writing: who reads the size of the second STable **[read]**

The second STable exists from its allocation in `deserialize_stable` to the exchange (or the refusal),
and is reachable only through the reader's local and, for a container spec's `post_deserialize`, through
the type object made for it.

| reader of `st->size` | does it see the second STable? |
|---|---|
| `stub_stable` (`serialization.c`, "STable with size zero after deserialization") | no. A repossessed STable is not stubbed: `stub_stable` runs for a new STable only, and it is the only caller of a REPR's `deserialize_stable_size` |
| the REPRs' `deserialize_repr_data`, C: P6opaque, P6int, P6num, VMArray, MultiDimArray, NativeRef, CArray, CStruct, CPPStruct, CUnion | it is their `st`. Only P6opaque read the size (the assert, now the comparison). None of the others reads or writes it |
| the same, Zig: P6int, P6num, P6str (`p6/int.zig`, `p6/num.zig`, `p6/shared.zig`), VMArray | none reads it. The comments there that describe the second STable (near `int.zig` 438-456, `num.zig` 347-363, `shared.zig` 262-296) do not state that it has the held size; nothing to change |
| the REPRs' `deserialize_stable_size`, C and Zig | not called for it (see `stub_stable`) |
| container specs' `deserialize` and `post_deserialize` (`containers.c`) | they get the second STable; none reads a size. `value_desc_cont`'s `post_deserialize` calls `MVM_p6opaque_attr_offset` on the type object of the STable it is given, which reads REPR data of other types, not a size |
| the type object made for `post_deserialize` (`17447ad80`) | `MVM_gc_allocate_type_object` allocates `sizeof(MVMObject)` and does not read the STable's size (`allocation.c`; `allocation.zig` the same) |
| the collector, the heap snapshot, the profiler, the debug server | they size an STable itself as `sizeof(MVMSTable)` and an object by its header; none reads `st->size` of an STable that has no objects. `MVM_gc_allocate_object` reads it, for an allocation |
| allocation from the second STable | nothing allocates from it: it has no type object but the temporary one, which no program can reach (it is never in a context's slots or a register) |
| `repossessed_layout_differs` | compares REPR data through the REPR's `layout_differs`; reads no size |
| spesh (`optimize.c`), `profiler/instrument.c` | read `st->size` of types that code names; the second STable is named by none |
| allocation from the held type while the exchange runs | the first-layout case only (the size of a type with REPR data is not written). The size is stored before the REPR data. Another thread sees (0, no REPR data): `allocate` refuses, as before the load; or (the row's size, no REPR data): `allocate` gives an object of the right size and `initialize` or any attribute access refuses "must compose"; or both. The stores are plain, as the rest of the exchange's (its comment says what that leaves) |

**Can 0 be taken for a size?** No object has a size of 0: a composed P6opaque type is 24 bytes at least,
and every other REPR sets `sizeof` of its object in `type_object_for`. A size of 0 exists in two places:
a P6opaque type that is not composed (`allocate` tests exactly that: "must compose %s before
allocating"), and an STable between its allocation and `stub_stable`. The held STable of the first-layout
case is the first of the two, and "0 = take the row's size" is what composing it would do. A row whose
layout came to 0 bytes cannot exist (the body's header is counted in).

**The order of the refusals.** A repossessed row with another layout must get Task 2's "STable layout
conflict detected ..." and not M10. It does: its second STable has size 0, so the reader's comparison is
not made, the row is read, and `repossessed_layout_differs` refuses. M10 can meet a repossessed row in no
case **[read]**; the `layout` rows show it for six cases, release and Debug (10.4).

**What a type with REPR data keeps.** `repossessed_layout_differs` lets a row through only when its
layout is the held one, attribute for attribute; the same layout comes to the same size, so there is
nothing to store.

### 10.3 Tests

Unit tests **[run]** (`fix/p9/unit/`): "the reader compares the size a row's layout comes to with the
size of the STable" (a row of 56 bytes: held 56 is read; held 64 and 48 are refused with M10 and nothing
stays allocated; held 0 takes 56).

| tree | default | `-Dzig-reprs=VMArray` | `-Dzig-reprs=false` |
|---|---|---|---|
| `e60e9d5f9` (the test not yet there) | `repr-test 154 pass`, exit 0 | the same | the same |
| `e60e9d5f9` with the test and without the P6opaque change | 154 pass, 1 fail ("read, size 64": no refusal), exit 1 | not run | not run |
| `a96719895` | `repr-test 155 pass (155 total)`, exit 0 | the same | the same |
| `e8c4fe554` with `if (st->size && cur_offset != st->size)` made `if (0)` | 158 pass, 1 fail (that test, case 1) | not run | not run |
| `e8c4fe554` without `if (!st->size) st->size = row_object_size;` | 158 pass, 1 fail (that test, case 3: "state: 3 attributes, size 0") | not run | not run |

The last two are rows of the mutation table of 10.5.

Rows **[run]**. `ob-repro/KB2-repossession/run.sh` has three new rows, `first:` (`first/write-first.nqp`,
`first/use-first.nqp`, `multidim/use-multidim-first.nqp`): a type that exists in the process without REPR
data and gets its first layout from a repossessed row. No compiler makes such a file from source (a type
that is not composed cannot be serialized: "Representation for KBFirst must be composed before it can be
serialized", which the row prints), so the program builds two serialization contexts by hand: the type is
made and put in the first, composed with three attributes while the second context is the compiling one
(which repossesses its STable), and the second is serialized to a file. The reading process makes the
type again in a context of the first's handle, does not compose it, and reads the file.

| row | before (`kb4-c4`, `kb4-zz`; Debug `kbt-d0` at `a49d0cf53`) | after (`a96719895` release and Debug; `e8c4fe554`) |
|---|---|---|
| `first: P6opaque, process not composed, repossession 3 attributes` | `loaded without an exception`, then `after : create: P6opaque: must compose KBFirst before allocating`, `objects made: 0`: the type has the row's layout and no size, and can never be used | `after : created; slot0=value0 slot1=value1 slot2=value2`, `objects made: 200000; of 200 kept, 200 read back`, `survived gc` |
| `first: P6opaque, control, process 3 attributes, repossession 3` | created before and after the load, 200000 objects | the same |
| `first: MultiDimArray, process not composed, repossession 2 dimensions of int8` | `before: ... refused (Cannot allocate a multi-dim array type before it is composed)`, `after : an array of 2 by 4: dimensions=2 element=9`, 100000 arrays | the same: the REPR of the row gives the second STable no size, and the type keeps the one it was made with |

"Before" for the first-layout row is not a crash and not a wrong read: the type stayed unusable. Exit 0
in every cell.

### 10.4 The `layout` rows on a release and a Debug build **[run]**

`KB2_ONLY=layout sh run.sh` (six rows, specialiser on and off), `fix/p9/layout-before-after/` and
`fix/p9/final/kb2-debug-layout/`. The Debug builds are `-Doptimize=debug -Dzig-reprs=false` (the brief's
`-Doptimize=Debug` is not a value the build takes).

| prefix | commit | build | the six rows |
|---|---|---|---|
| `kb4-c4` | `777ad9baa` | release | the reference: exit 0, 1, 1, 1, 0, 0; the four refusals are "STable layout conflict detected during deserialization of type KBLayout (P6opaque)." |
| `kbt-d0` | `a49d0cf53` | Debug, before | as the reference but `layout: process 1 attributes, repossession 4`: exit 134, `Assertion \`cur_offset <= st->size - sizeof(MVMObject)' failed` in `deserialize_repr_data` (`P6opaque.c:1508`), both settings |
| `kbt-d1` | `a96719895` | Debug, after | the reference's outputs and exit statuses, all 12 |
| `kbt-c1` | `a96719895` | release, after | the same, all 12 |
| `kbt-d4` | `e8c4fe554` | Debug, final | the same, all 12 |

So the row the review of Task 2 named (M2: a Debug build aborts where a release build refuses) gives
Task 2's refusal with exit 1 in both builds now. The whole of `run.sh` and `run-part2.sh` on the Debug
build `kbt-d4`: 10.6.

### 10.5 The minor findings of the review of the fix

| finding | what was done |
|---|---|
| m1 | `f4ce83272`. `compose`'s first pass takes the name's string (the name itself when it is a VM string, `get_str` of it otherwise) and refuses one that is null or not concrete with the existing text, "P6opaque: %s missing attribute name for attribute %PRId64". The text is true for both cases (the attribute has no name that could be looked up), so no new text was needed. Unit test "compose refuses a name that holds no string" (a P6str box that holds no string; the type object of the VM's string type), and the probe's rows `null-name` and `type-object-name` |
| m2 | `0bb59e94a`, comment only: the comment no longer says "in the same order"; it says that of a class the first pass reads the attributes and the parents before the key, that it makes calls the second pass does not, and that of two faults of a protocol the one reported is the first this pass meets. The message of `1f3ab385f` is as it was: see 10.7 |
| m3 | `a1dfae9af`. The second pass tests the count before it stores an attribute, and at its end compares the count and the size with the first pass's; a difference is an `MVM_oops` ("P6opaque: the attribute protocol of %s changed while the type was composed"). **Decided by me**, and why: (a) the review offered "say so or cap"; a cap costs one comparison an attribute. (b) `MVM_oops` and not an exception: the pass holds REPR data that is half filled, an exception would have to free it and would promise a type that can be composed again from a protocol that another thread is still changing; and a protocol that changes between the passes can differ in ways neither check sees (a name, a type of the same size), so the process cannot be said to be sound. (c) Not only "more": "fewer" leaves entries of the tables unset under the first pass's count, and "another size" gives the type a size no limit was checked on; both are the same fault and cost nothing more to see. The number of classes cannot grow between the passes: both use the one `mro_count`. **[read]**; no test: it needs a protocol that changes between the passes. On one thread only a function the passes call could change it, and they call functions of REPRs only (of the protocol's arrays and hashes, `get_str` of a name, `get_storage_spec` of an attribute's type), no code of the program's; a test would need a fake REPR that rewrites the protocol from one of them, and would then end the test's child with an abort, which is what it would show |
| m4 | **not written; a question for the owner (10.8).** The readers' text, "Serialization error: Storage Spec of P6opaque must not have align set to 0.", is false in `compose` (nothing is deserialized) and does not have the form of its neighbours there ("While composing %s: ..."). No REPR reports an inlined spec with an alignment of 0, so nothing reaches the division today **[read]** |
| m5 | `5dba7e2c0`: the class keys are rooted with the auto-viv values (the choice: rooting, not the comment). A class key that the row holds inline is an object only the half-filled REPR data refers to, like a value. One temporary root a class that has a key; they are popped with the values' at the end of the pass. `num_rooted_values` is `num_rooted_objects` now. **[read]**; no test (it needs a full collection inside the read of one row) |
| m6 | nothing changed. For an upstream branch: 10.7 |
| m7 | `e8c4fe554`, unit tests, and the probe as rows; below |
| m8 | waits for the owner (Q1 of section 6); left |

**m7, the unit tests [run]** (`p6opaque_test.zig`; `repr-test 159 pass (159 total)` at `e8c4fe554`):

- "change_type initializes what a second change adds, whatever the first did to the body": three cases.
  The first change added a reference attribute (a new body), or a big integer that the program then
  bound to 2^40 (a new body that holds an initialized attribute, which must keep its value), or an 8-bit
  attribute beside an 8-bit one (no new body: the size stays). The second change adds a class with a big
  integer; it reads 0 and takes a bind of 2^40 + 1; the earlier attributes keep their values.
- "change_type initializes an attribute of a shared class that lies past what the object holds": an
  object allocated for a small type says a larger type (as after a repossession that made its type
  larger) whose extra class has a big integer, and is changed to a mixin of that type: the big integer of
  the shared class reads 0.
- "the reader refuses a flattened type whose storage spec has an alignment of 0": for
  `deserialize_stable_size` and for `deserialize_repr_data`. No REPR reports such a spec, so the STable
  of a P6int type gets a copy of P6int's table of functions with another `get_storage_spec` for the test
  (and the real one back before the collector sees it).

Not added: a test of the rooting across a collection, and of the reader's `version < 24` branch (the
review calls both reading-only).

**Which test notices which change [run]** (`fix/p9/mutations/`: `mutations.sh` runs the default
selection on an export of `e8c4fe554` with one change of `P6opaque.c` taken out or bent at a time,
`mutate.py`):

| the C changed back | `repr-test` | the test that fails, and how |
|---|---|---|
| nothing (the control) | 159 pass | - |
| m1: the name check never refuses | 158 pass, 1 fail | "compose refuses a name that holds no string": `returned`, `state: 3 attributes, size 56` |
| OB69: every initialize slot of the new type is initialized, held or not | 157 pass, 2 fail | "change_type initializes the flattened attributes the new type adds" (the fix agent's) and the new one's second case: the bound 2^40 is lost |
| OB69: no initialize for a shared slot past what the object holds | 158 pass, 1 fail | "... that lies past what the object holds": SIGSEGV at the read of `$!big` |
| `deserialize_stable_size` without its alignment check | 158 pass, 1 fail | "the reader refuses ... alignment of 0": SIGFPE |
| P9: the reader compares nothing | 158 pass, 1 fail | the P9 test, case 1 |
| P9: an STable without a size keeps none | 158 pass, 1 fail | the P9 test, case 3 |

So m1's test fails before its fix, and each of m7's tests runs the lines it was written for. For m7's
tests there is no "before": they pass on the fix as it was (`aa0787fd8`'s C; the reviewer's finding was
that nothing ran those paths, not that they were wrong).

**m7, the reviewer's probe [run]** (`ob-repro/KB3-p6opaque/review-fix/rebless-replaced-body.nqp`, five
cases; they are rows of `KB3-p6opaque/run.sh` now, group `review`; `fix/p9/review-before/`,
`fix/p9/final/`):

| case | `kb4-c4` (before the fix) | `kbt-c1` (`a96719895`) | final builds (`e8c4fe554`: `kbt-c4`, `kbt-zz`, `kbt-d4`, sanitizer) |
|---|---|---|---|
| `twice-bigint` | `a=value of a`, exit 139 | `a=value of a`, `$!big: 0`, `$!big after a bind of 2**40+1: 1099511627777`, `end` | as `kbt-c1` |
| `bigint-twice` | exit 139 | `$!big1 after the first rebless: 0`, `a=value of a`, `$!big1 after the second rebless: 1099511627776`, `$!big: 0`, `$!big after a bind of 2**40+1: 1099511627777` | the same |
| `same-size-bigint` | `b=7 c=9`, exit 139 | `b=7 c=9`, `$!big: 0` | the same |
| `null-name` | `composed`, `lookup of $!after: equal requires a concrete string, but got null` | the same as before (m1 is a later commit) | `compose refused: P6opaque: KBOddName missing attribute name for attribute 0` |
| `type-object-name` | `composed`, `lookup of $!after: equal requires a concrete string, but got a type object` | the same as before | `compose refused: P6opaque: KBOddName missing attribute name for attribute 0` |

Exit 0 wherever no 139 is named; specialiser on and off alike; one output a case across `kbt-c4`,
`kbt-zz`, `kbt-d4`, `kbt-a4` and `kbt-az` (no report of AddressSanitizer).

The three rebless cases print what the controller's brief gives as the output of sound code: no defect in
OB69's fix was found.

### 10.6 The rows on the final builds, against the kept outputs

**[run]** The final builds are scratch prefixes at `e8c4fe554`, built from the checkout with
`pb-base-raw/build.sh` (`fix/p9/builds/final-builds.tsv`, all exit 0): `kbt-c4` (`-Dzig-reprs=false`),
`kbt-c3` (`-Dzig-reprs=VMArray`), `kbt-zz`, `kbt-d4` (`-Doptimize=debug -Dzig-reprs=false`), `kbt-a4`
(`-Dasan=true -Dzig-reprs=false`), `kbt-az` (`-Dasan=true`); removed after. `fix/p9/final/final-rows.sh`
ran everything below; the sanitizer runs with `KB2_NQP_BIN`/`KB3_NQP_BIN` at `kba-zz`'s `nqp-m`,
`ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66`, and the leak passes of
`run-part2.sh` and KB3's `run.sh` with `detect_leaks=1`. Compared with `compare-rows.py`
(`fix/p9/final/compare-*.txt`, `kb-repossession-part2-raw/wave/final/compare-*.txt`):

| script, builds | kept output | in both | changed | only in the new run |
|---|---|---|---|---|
| KB2 `run.sh`, `kbt-c4` `kbt-c3` `kbt-zz` | `out-part2-rows78/` | 468 | 0 | 18: the three `first:` rows |
| KB2 `run.sh`, `kbt-a4` `kbt-az` | `out-part2-rows78-asan/` | 312 | 0 | 12: the three `first:` rows |
| KB2 `run-part2.sh`, `kbt-c4` `kbt-c3` `kbt-zz` | `out-part2-after/` | 72 | 0 | 6: `demand: the reader's own refusal inside a demand` |
| KB2 `run-part2.sh`, `kbt-a4` `kbt-az` | `out-part2-after-asan/` | 96 | 4 | 8: the new `demand:` row and its `leak` form |
| the same | `fix/kb2-part2-asan/` (the fix agent's) | 96 | 0 | 8 |
| KB3 `run.sh`, `kbt-c4` `kbt-zz` | `fix/repro-after/` | 238 | 1 | 20: the five `review:` rows |
| KB3 `run.sh`, `kbt-a4` `kbt-az` | `fix/repro-after-asan/` | 294 | 0 | 20: the five `review:` rows |

The rows that differ, and why:

- **`leak cont: the row damaged behind the container spec`**, 4 of 4 sanitizer pairs, against
  `out-part2-after-asan/` only: exit 66 with LeakSanitizer's 112 and 1,008 bytes `in
  deserialize_repr_data P6opaque.c` there, exit 0 and no report now. `out-part2-after-asan/` was written
  before this task's fix; P4 (`51a0e1e26`) closed that leak, and section 3.3 names the same four rows.
  Against the fix agent's own output the row is unchanged. Not the wave's.
- **`big: 4200 object attributes, slot 4150 probed`** (the JIT on), 1 of 4 pairs (`kbt-zz`, specialiser
  on): exit 139 in both; the new run prints one line more before it dies ("300,000 reads of slot 4150
  through a method: some gave something else than the bound string"). OB63: the JIT reads the 16-bit
  offset as signed, and what the wrong read hits differs from run to run; `kb3-zz` printed that same line
  in the reproduction's first run (`kb-p6opaque-raw/repro/summary.tsv`). Section 7 expects it. Not the
  wave's.
- **The new rows** print one output each across their pairs. The `first:` rows: 10.3. The `review:`
  rows: 10.5. The `demand:` row: exit 139, `locks held 0`; under AddressSanitizer exit 66, `SEGV on
  unknown address, in enter_reader serialization.c` (OB72, recorded as it is;
  `kb-repossession-part2.md` 14.1).

No row prints M10 ("P6opaque's layout needs an object of", `grep -r` over the outputs): in none of these
cases does an STable's stubbed size differ from what its row's layout comes to.

**The Debug build.** `run.sh` (81 rows) and `run-part2.sh` (13 rows) whole on `kbt-d4`, specialiser on
and off: every one of the 162 + 26 rows has the output and the exit status of `kbt-c4`, the release build
of the same commit and selection (`fix/p9/final/kb2-debug-rows/`,
`kb-repossession-part2-raw/wave/final/kb2-debug-part2/`). The five `review:` rows of KB3 on `kbt-d4`:
as the release builds. The rest of KB3's `run.sh` was not run on the Debug build.

### 10.7 For whoever prepares an upstream branch

- **`1f3ab385f`'s message (m2).** Its sentence "The messages and their order are unchanged" overstates:
  the messages are unchanged; which of two faults of one protocol is reported can differ from the code
  before, because the first pass reads a class's attributes and parents before its key. The commit's
  message stays as it is on this branch; the sentence should be reworded when the commit is rewritten
  for upstream.
- **`1f3ab385f`'s message (m3).** "Not changed: a protocol that another thread changes between the passes
  is filled from what the second pass reads" understates what the code of that commit does in that case:
  a second pass that sees more attributes writes behind the tables. `a1dfae9af` ends the process there;
  for upstream the two belong together, or the sentence must say so.
- **`51a0e1e26` (m6).** The change of `gc_free_repr_data` to call `free_repr_data` rides in the reader's
  two-pass commit, and section 2.1's reason for it does not hold (the reader used `free_repr_data`
  before). For upstream it is a commit of its own. `deserialize_stable_size`'s alignment check
  (`972308381`) and `mi` stored as 0 or 1 (`cb06d49bf`) may stay where they are.

### 10.8 For the owner

**Q3. The text for an alignment of 0 in `compose` (m4).** Proposed, in the form of its neighbours:
"While composing %s: The type of attribute %PRId64 has a storage spec with an alignment of 0" (the number
is the attribute's slot, as in the "Duplicate box_target" messages). The check would stand in the first
pass, where the spec of a flattened type is read. Nothing reaches it today; it would make `compose`
agree with the two readers. Recommended: approve the text, or rule that `compose` needs none.

**Ruled by the owner, 2026-12-09 ("E1-E4: yes", E4 being this Q3): the check in `compose`'s first pass,
with the text above.**

### 10.9 Candidates for the register (texts for OB81 on; nothing is entered)

OB79 and OB80 of section 5.2 stand. With m1, OB80's state can no longer be reached from `compose`; a
damaged file still reaches it.

- **OB81. A repossessed row can give a new size to a type whose objects have the old one.**
  `serialization.c:exchange_with_read_aside_stable` (the store of `st->size` for a held STable without
  REPR data). An STable that `stub_stable` sized and whose row then threw outside the reader's own
  refusal (N9 of `kb-repossession-part2.md`: it keeps its size and has no REPR data; stub objects of that
  size can exist) and that a later unit repossesses with a row of another size takes the row's size.
  Before the wave it kept its old size with the new layout, which is as wrong the other way round: new
  objects then were too small for the layout. Reach: a load that threw in a REPR's function, the program
  going on, and a second unit that repossesses the same type with another layout; hand-made. Read only,
  not run. A fix would be the owner's Q2 of `kb-repossession-part2.md` (a throw removes the reader), or
  a refusal in the exchange when the held size is not 0 and differs.
- **OB82. `compose` divides by an alignment of 0.** `P6opaque.c:compose` (`align_to` in both passes)
  where both readers refuse it. Unreachable with the REPRs of the VM (m4). Read only. Q3 above.

### 10.10 Runs for the evidence job

Not run by me. Prefixes at `e8c4fe554` are called W-c4, W-c3, W-zz, W-a4, W-az, W-d4 here (options as in
10.6); the base is `kb4-*` (`777ad9baa`). From the MoarVM checkout:

1. Builds: `sh traces/llm/bench/pb-base-raw/build.sh "W-c4 -Dzig-reprs=false" "W-c3 -Dzig-reprs=VMArray"
   "W-zz" "W-a4 -Dasan=true -Dzig-reprs=false" "W-az -Dasan=true" "W-d4 -Doptimize=debug
   -Dzig-reprs=false"`.
2. Unit tests: `sh traces/llm/bench/pb-evidence-raw/task7/unit.sh OUT`; expected three times `repr-test
   159 pass (159 total)`, fmt exit 0.
3. The rows, to compare with `kb-p6opaque-raw/fix/p9/final/` and
   `kb-repossession-part2-raw/wave/final/` (expected: 0 changed, but for where `big: 4200` and `big:
   8187` die):

   ```
   cd traces/llm/bench/ob-repro/KB2-repossession
   A=<MoarVM>/.superpowers/pb/kba-zz/bin/nqp-m
   AO=detect_leaks=0:allocator_may_return_null=1:exitcode=66
   LO=detect_leaks=1:allocator_may_return_null=1:exitcode=66
   sh run.sh OUT/kb2-rows W-c4 W-c3 W-zz
   sh run-part2.sh OUT/kb2-part2 W-c4 W-c3 W-zz
   KB2_NQP_BIN=$A ASAN_OPTIONS=$AO sh run.sh OUT/kb2-rows-asan W-a4 W-az
   KB2_NQP_BIN=$A ASAN_OPTIONS=$AO KB2_LEAK_ASAN_OPTIONS=$LO sh run-part2.sh OUT/kb2-part2-asan W-a4 W-az
   sh run.sh OUT/kb2-debug-rows W-d4; sh run-part2.sh OUT/kb2-debug-part2 W-d4
   cd ../KB3-p6opaque
   sh run.sh OUT/kb3 W-c4 W-zz; sh run.sh OUT/kb3-debug W-d4
   KB3_NQP_BIN=$A ASAN_OPTIONS=$AO KB3_LEAK_ASAN_OPTIONS=$LO sh run.sh OUT/kb3-asan W-a4 W-az
   sh run-raku.sh OUT/kb3-raku W-c4 W-zz
   python3 ../../kb-p6opaque-raw/fix/compare-rows.py \
     ../../kb-p6opaque-raw/fix/p9/final/kb3/summary.tsv OUT/kb3/summary.tsv
   ```

   KB3's `run.sh` whole on a Debug build and `run-raku.sh` I did not run.
4. The suites against W-c4, W-c3, W-zz and the two sanitizer builds, as for Task 2 and for the fix
   (section 7, item 5): nqp's and Rakudo's `make test`, the spectest on the latest roast. P9's comparison
   is new in release builds: the logs must hold no "P6opaque's layout needs an object of" (`grep -r` over
   the suites' outputs); m1's refusal must refuse nothing there ("missing attribute name"); m3's
   `MVM_oops` must not appear ("changed while the type was composed").
5. nqp's suite and Rakudo's `make test` on the Debug build W-d4: before the wave a Debug build could
   abort in the reader's assert; whether it met it in the suites I do not know. Expected: the verdicts of
   W-c4.
6. valgrind, in podman (`kb-valgrind-raw/kbv-run.sh`): the three `first:` rows (`KB2_ONLY=first`) and the
   five `review:` rows (`KB3_ONLY=review`) on W-c4, and whatever of section 7, item 4 is still owed.
7. Cost: the reader makes one comparison a row more and one temporary root a class key (m5); `compose`
   one comparison an attribute (m3) and no call more (m1 tests the result of a `get_str` that the first
   pass made already). `python3
   traces/llm/bench/kb-repossession-raw/start-cost.py <rakudo> 20 base=<kb4-c4 lib> fixed=<W-c4 lib>`
   and `perf stat -e instructions:u -r 10 <rakudo>/rakudo-m -e ''` for both, as section 7, item 7.

### 10.11 Not run, and unsure

- Not run: the suites, the spectest, any Raku program, valgrind, the cost measurements, `run-raku.sh`
  (10.10).
- Unit tests ran in the three selections at `e60e9d5f9`, `a96719895` and `e8c4fe554` from the checkout;
  for the six commits between, the default selection only, each on an export of the commit
  (`fix/p9/unit/percommit/`: exit 0, `repr-test 155 pass` for the two comment commits, `156 pass` from
  `f4ce83272` on). The mutation runs: default selection only. No unit test ran in a Debug build of the
  tests.
- KB3's `run.sh` was not run on `kbt-c3` (the kept outputs have `c4` and `zz` only), and on the Debug
  build only its `review` group.
- The Debug build before the wave (`kbt-d0`) ran the `layout` and `first` rows only; that the other 75
  rows did not abort there before is not known from a run.
- m3's `MVM_oops` and m5's rooting are read, not run: no test makes a protocol change between the passes
  or a full collection inside the read of one row. Every row and unit test that reads a P6opaque row runs
  m5's push and pop (and the sanitizer rows are clean); none checks that the root keeps a key alive. A
  type of 65,535 classes that all have keys pushes that many temporary roots; the list grows by doubling
  **[read]**, and no row reads such a type back (`classes: 65535` composes one, it does not read one).
- 10.2 is a reading. I went through the readers named there; a REPR outside the checkout (a
  dynamically registered one) whose `deserialize_repr_data` reads `st->size` would see 0 for a
  repossessed row where it saw the held type's size before. I know none.
- The first-layout rows use contexts made by hand. That no compiler makes such a file from source is
  what the serializer's refusal says; I did not look for another way into the case (a type that is not
  composed and is repossessed), and the census of this task did not count it.
- OB81 is read only.
- The wave's builds were made beside the evidence job, at loads of 2 to 8: no time in this section is a
  measurement.

### 10.12 Files

- Code: `src/6model/serialization.c`, `src/6model/reprs/P6opaque.c`; tests
  `src/zig/6model/test/p6opaque_test.zig`.
- Reproductions: `ob-repro/KB2-repossession/run.sh` (group `first`), `first/write-first.nqp`,
  `first/use-first.nqp`, `multidim/use-multidim-first.nqp`; `ob-repro/KB3-p6opaque/run.sh` (group
  `review`; the program is the reviewer's `review-fix/rebless-replaced-body.nqp`);
  `ob-repro/KB2-repossession/run-part2.sh` and `part2/damage-own.py` (one row,
  `kb-repossession-part2.md` section 14).
- Raw outputs, `kb-p6opaque-raw/fix/p9/` (the home directory replaced by `<home>`): `unit/` (per commit; `percommit/` with
  its script), `builds/` (the scratch builds of `a49d0cf53` and `a96719895` from exports, with
  `export-build.sh`; `final-builds.tsv`), `layout-before-after/` (`kb4-c4`, `kbt-d0`, `kbt-d1`,
  `kbt-c1`), `first-before/` (`kb4-c4`, `kb4-zz`), `first-before-after/` (`kbt-d0`, `kbt-d1`, `kbt-c1`),
  `review-before/` (`kb4-c4`, `kbt-c1`), `mutations/` (with `mutations.sh`, `mutate.py`), `final/` (with
  `final-rows.sh` and the comparisons). `p6opaque-half.patch` and the two `unit-*.txt` beside them are
  the fix agent's.


## 11. Evidence at the tip (2026-12-09)

One job, `kb-repossession-raw/evidence-tip.sh`, at `240095695` (the code of Task 2's second part, Task 3
and the wave; no `src/` commit after it), 2026-12-09 00:30 to 03:20 CET. Prefixes `kb5-c4`
(`-Dzig-reprs=false`), `kb5-c3`, `kb5-zz`, AddressSanitizer `kb5-a4` and `kb5-az`, Debug `kb5-d4`
(`-Doptimize=debug -Dzig-reprs=false`). Outputs, the home directory replaced: `kb-p6opaque-raw/tip/`.
Everything here is **[run]**. It covers Task 2's second part as well (`kb-repossession-part2.md` 15).

| Stage | Result |
|---|---|
| build, six prefixes | exit 0 |
| unit tests, three configurations (`-Dzig-reprs` default, `VMArray`, `false`) | 337 of 349 pass, 12 skipped, each; `repr-test` 159 of 159 |
| reproduction rows of Task 2 (`KB2-repossession/run.sh`) | ordinary 486 of 486, AddressSanitizer 324 of 324, Debug 162 of 162 the same as the kept outputs |
| rows of Task 2's second part (`run-part2.sh`) | ordinary 78 of 78, AddressSanitizer 104 of 104, Debug 26 of 26 the same |
| rows of Task 3 (`KB3-p6opaque/run.sh`) | AddressSanitizer 314 of 314 the same; ordinary 257 of 258: `big-4200.nqp` on `kb5-c4` with spesh exits 139 before and after and printed one line more before it (OB63, the JIT's signed offset, Task 5); Debug 129 rows, each equal to `kb5-c4`'s |
| rows of Task 3 from Raku (`run-raku.sh`) | 26 of 26 the same |
| OB44's reproductions (`ob-repro/OB44-*`, three runners) | every row exit 0, as after its fix |
| start of `rakudo-m -e ''`, 60 runs | median 94.4 ms (`kb3-zz` 94.1, `kb4-zz` 93.8); peak RSS medians within 70 KiB |
| instruction counts | `tip/cost/`: section 11.1 |
| differential C against Zig (`kb5-c4`, `kb5-zz`), and each against `kb4`'s | identical, three runs a side, both settings, both directions of the serialization read; exit 0 each |
| the same three for `kb4` (Task 2's second part alone; base `kb3`) | identical, exit 0 each |
| nqp `make test` | PASS on `kb5-c4`, `kb5-zz`, `kb5-d4` (150 files, 13,746 tests) |
| Rakudo `make test`, `kb5-c4` and `kb5-zz` | the base's verdict lists (`pb0-zz`): OB15a's file only |
| Rakudo `make test`, Debug `kb5-d4` | two files differ from the base's list: `t/04-nativecall/02-simple-args.t` passes there (OB15a does not show on a Debug build), and `t/02-rakudo/26-channel-closed-promise-race.t` is a SIGSEGV after 4 of its 10 tests, the crashing thread in `run_handler` from `MVM_exception_throwobj`: OB56's race (`tip/debug-suite-crash-26-channel.txt`), not a path of this campaign's fixes |
| the new refusal texts in the suites' outputs | 0 lines each ("P6opaque's layout needs an object of", "missing attribute name", "changed while the type was composed", "Incompatible attribute layouts", "out of range") |
| AddressSanitizer suites (`kb5-az`: nqp build, test, install; Rakudo build, test) | nqp PASS, no report; Rakudo: one report, OB56's (`run_handler`, exceptions.c 401, `tip/asan-suites/report-26-channel.txt`), and OB15a's file; the verdict lists equal those of Task 2's final evidence but for `t/12-rakuast/sub.rakutest`, which passed this time (OB61, 1 run) |

The two stage exits that are not 0 in `tip/evidence.log`: `rows` (the job asked for the Raku reference
under the wrong file name, `summary.tsv` for `summary-raku.tsv`; compared by hand afterwards,
`tip/rows/compare-kb3-raku.txt`, with the Debug comparison `compare-kb3-debug-with-c4.txt`; and the one
OB63 row above) and `suites` (the Debug build's list, above).

### 11.1 Cost, `kb4-c4` to `kb5-c4`, user instructions

A rebless (`change_type`) in a loop of 500,000, the two types with distinct name objects: 1 attribute
1,206.9M to 1,293.7M (+174 a rebless); 8 attributes 1,249.3M to 1,788.0M (+1,077); 64 attributes
1,367.3M to 5,679.6M (+8,625, about 135 an attribute: the comparison of the names as strings). With the
same name objects (`rebless/rebless-loop-same-names.nqp`): +46, +262, +1,768 (about 27 an attribute).
200,000 `42 but R` in Raku: 50,335M to 50,393M (+0.12%, about 290 a mixin). `rakudo-m -e ''`: 822.7M to
832.3M (+1.2%). The census before the fix saw 123,462 `change_type` calls in the builds and suites, all
between types of one layout.

### 11.2 Not run

The spectest (Task 8, on the latest roast); the full-cleanup runs (Task 8). Valgrind on the rows at this
commit was run afterwards: 11.3.

### 11.3 Valgrind on the rows (2026-12-09)

Run by an agent on 2026-12-09, 03:24 to 07:02 CET, with the container recipe of `kb-valgrind.md` (image
`localhost/kbv-ubuntu2404`, not rebuilt; valgrind 3.22.0; the command line of its section 5, `-q` for a
case, every compilation plain). Everything here is **[ran]**. Outputs, the home directory written
`<home>`: `kb-p6opaque-raw/tip/valgrind/` (one directory per set below with the scripts' report files,
`summary.tsv`, `reports.tsv` from `kbv-summarise.py`, `compare.txt`, `times.tsv` and the logs; the drivers
`build.sh`, `runs.sh`, `runs2.sh`, `runs3.sh`, `collect.sh` and their outputs).

**Result: no valgrind report outside two known open entries, OB72 and OB63.** Every run of every other
row has 0 errors, among them every row that ends in a refusal (the reader's, the compose limits,
`change_type`'s, the delegates', the `layout`/`width`/`kind` rows of Task 2). Each row that reports does
so on `kbw-*` (`d38ddd6d8`) too: nothing is new.

**Builds** (`builds.tsv`): `kbx-zz` (default options) and `kbx-c4` (`-Dzig-reprs=false`) under
`.superpowers/kbv/`, `./kbv-build.sh kbx-zz b367d1693` and `./kbv-build.sh kbx-c4 b367d1693
-Dzig-reprs=false`, then `./kbv-nqp.sh` for each (nqp `0a9a097f8`): exit 0, 66 and 67 s, nqp 22 s each.
`moar --version` of both: "This is MoarVM version 2026.11-567-gb367d1693 built with JIT support".
`b367d1693` has the code of `240095695` (`git diff --stat 240095695 b367d1693`: the `traces` pointer only).

**The reproductions**: `git archive` of traces `0f53500` (`.superpowers/kbv/repro/0f53500/`). Task 2's
`run.sh` through `kbv-kb2.sh`; `run-part2.sh` and `KB3-p6opaque/run.sh` through `kb-valgrind-raw/kbv-rows.sh`,
new: `kbv-kb2.sh` for any script of that form (its runner variable `KB2_NQP_BIN`/`KB3_NQP_BIN`, the
selectors, the extra environment), with `KBV_CASE_TIMEOUT` to replace the scripts' per-case limit of 120 s
through `kb2-shims-timeout/timeout`. `kbv-rows-compare.py`, new, compares a set's `summary.tsv` with the
ordinary build's kept summary (`kb-p6opaque-raw/tip/rows/*.summary.tsv`, `kbx-zz` against `kb5-zz`,
`kbx-c4` against `kb5-c4`); `--without-valgrind` leaves valgrind's own lines and the line "Segmentation
fault (core dumped)" out of the valgrind side (the shim starts valgrind as a child when it times a case,
and its shell reports the child's signal). The commands:

    cd traces/llm/bench/kb-valgrind-raw; export KBV_TRACES_COMMIT=0f53500
    ./kbv-kb2.sh kbx kbx-zz kbx-c4
    ./kbv-rows.sh kbx-part2 KB2-repossession/run-part2.sh kbx-zz kbx-c4
    ./kbv-rows.sh kbx-kb3 KB3-p6opaque/run.sh kbx-zz kbx-c4
    KBV_KB2_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-kb2.sh kbx-blocking kbx-zz kbx-c4
    KBV_ROWS_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-rows.sh kbx-part2-blocking KB2-repossession/run-part2.sh kbx-zz kbx-c4
    KBV_ROWS_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-rows.sh kbx-kb3-blocking KB3-p6opaque/run.sh kbx-zz kbx-c4
    KBV_ROWS_ONLY=big KBV_CASE_TIMEOUT=1800 ./kbv-rows.sh kbx-kb3-big-long KB3-p6opaque/run.sh kbx-zz kbx-c4
    (the same with MVM_SPESH_BLOCKING=1 and KBV_KB2_SPESH_ONLY=1: kbx-kb3-big-long-blocking)
    ./kbv-rows.sh kbw-part2 KB2-repossession/run-part2.sh kbw-zz kbw-c4
    KBV_ROWS_ONLY=big KBV_CASE_TIMEOUT=1800 ./kbv-rows.sh kbw-kb3-big-long KB3-p6opaque/run.sh kbw-zz kbw-c4
    [KBV_ENV=MVM_SPESH_BLOCKING=1] KBV_TIMEOUT=1800 ./kbv-run.sh PREFIX nqp-m big-4200.nqp   # whole output, four prefixes

| set (directory) | runs under valgrind | same exit and output as the ordinary build | valgrind errors | wall |
|---|---|---|---|---|
| Task 2 `run.sh`, 81 rows, both settings (`kb2/`) | 324 (162 a prefix) | 324 of 324 | 0 in 324. The 78 rows of the last run (312 runs, as on `kbw-*`): 0; the three `first` rows (12 runs): 0; the 60 runs that end in a refusal (exit 1): 0 | 391 + 392 s |
| the same, specialiser on, `MVM_SPESH_BLOCKING=1` (`kb2-blocking/`) | 162 | 162 of 162 | 0 | 250 + 251 s |
| `run-part2.sh`, 13 rows, both settings (`part2/`) | 52 | 52 of 52 apart from valgrind's report | 16 runs report, all OB72; 36 runs 0 | 101 + 101 s |
| the same, blocking (`part2-blocking/`) | 26 | 26 of 26 apart from valgrind's report | 8 runs report, OB72; 18 runs 0 | 59 + 59 s |
| `KB3-p6opaque/run.sh`, 129 rows a prefix, both settings (`kb3/`) | 250 (258 rows; the 8 `unbox: the list ...` rows are `p6opaque-row.py`, no VM) | 247 of 258 | 2 runs report, OB63 (`big-4200`, specialiser on, both prefixes: exit 99); 248 runs 0 | 1290 + 1299 s |
| the same, blocking (`kb3-blocking/`) | 126 (130 rows with the specialiser on, 4 of them `p6opaque-row.py`) | 128 of 130 (and the 4 `p6opaque-row.py` rows of the other setting) | 2 runs report, OB63 (`big-4200`, both prefixes: exit 139 as on the ordinary build, one line of output fewer) | 370 + 370 s |
| KB3's `big` rows again, case limit 1800 s (`kb3-big-long/`) | 30 | 26 of 30 | 3 runs report, OB63 (`big-8187` both prefixes, exit 139; `big-4200` on `kbx-c4`, exit 99); `big-4200` on `kbx-zz` exit 0 without a report | 1531 + 1550 s |
| the same, blocking (`kb3-big-long-blocking/`) | 16 | 14 of 16 | 2 runs report, OB63 (`big-4200`) | 193 + 193 s |

The 11 KB3 rows that differ in `kb3/`: 9 ended at `run.sh`'s limit of 120 s under valgrind (exit 124:
`big-8187` in all four prefix-settings, `big-8188` in three, `big-8200` in two); with 1800 s every one of
them gives the ordinary build's exit and output and 0 errors (`kb3-big-long/`; the slowest, `big-8187`
without the specialiser, 307 s). The other 2 are OB63's. So **every KB3 row other than OB63's two gives
the ordinary build's verdict under valgrind, with 0 errors**; none was left out.

**The reports.**

- **OB72** (the null reader; `cfix-open-bugs.md`, open), the four rows "demand: the reader's own refusal
  inside a demand", "load: the reader refuses a damaged row, then the context's slots", "load: the reader
  refuses another layout, then the context's slots", "fresh: an empty slot of a context that was never
  read", in both settings, on both prefixes, with and without blocking (24 runs): `Invalid read of size
  8` at `enter_reader (serialization.c:3173)` < `MVM_serialization_demand_object (serialization.c:3259)` <
  `MVM_sc_get_sc_object (sc.h:36)` / `sc.c:222` < `MVM_interp_run` (`interp.c:3020` for the first row,
  `2927` for the others) < `main`, "Address 0xe8 is not stack'd, malloc'd or (recently) free'd", then
  SIGSEGV; exit 139 and the program's lines as on the ordinary build. **On `kbw-*` the same four rows
  report the same read** (16 runs, `kbw-part2/`), one function earlier: `MVM_serialization_demand_object
  (serialization.c:3129)`, as the register says (the read moved into `enter_reader` with `76fdc99f5`). Not
  new. The full output is in the scripts' report files (`part2/kbx-*.txt`: `run-part2.sh` keeps valgrind's
  lines whole).
- **OB63** (the JIT's signed 16-bit offset; open, Task 5), the `big` rows of 4,200 and 8,187 object
  attributes with the specialiser on, both prefixes; never with the JIT off (`big-4200 ..., the JIT off`:
  exit 0, 0 errors in every run) or the specialiser off. What valgrind sees depends on when the
  specialiser's thread is done, which differs from run to run:
  - without blocking, `big-4200`: in `kb3/` both prefixes exit 99, an `Invalid read of size 8` and an
    `Invalid write of size 8` in JIT code (`???` < `MVM_interp_run (interp.c:6537)`), the address "16 bytes
    after a block of size 32 free'd" (`kbx-zz`, an `MVMCapture`'s) or "112 bytes inside an unallocated
    block of size 1,136" (`kbx-c4`); the program goes on and prints "slot 4150 something that is no
    string". In `kb3-big-long/` `kbx-c4` reports the same, `kbx-zz` prints the same wrong value without a
    report (the access fell inside a valid block). Run alone (`big-4200-whole/*.spesh.txt`) on all four
    prefixes the JIT-compiled code was not reached: right values, "ERROR SUMMARY: 0 errors".
  - with blocking, `big-4200`, and without, `big-8187` (`kb3-big-long/`): the wrong value read through the
    bad offset is passed on as an object: `Invalid read of size 8` at `MVM_spesh_log_return_type
    (log.c:198)` < `MVM_args_set_result_obj (args.c:671)` < `???` < `MVM_interp_run (interp.c:6537)`, a
    general protection fault, exit 139. The whole output, without `-q`, for `big-4200` with blocking on
    all four prefixes (`big-4200-whole/*.spesh-blocking.txt`): the same stack on each, address
    `0x28000000000011`, "ERROR SUMMARY: 1 errors from 1 contexts", exit 139. With blocking `big-8187`
    exits 0 with OB63's wrong reads, as on the ordinary build, and no report.
  - **On `kbw-*` the same rows report the same** (`kbw-kb3-big-long/`, `big-4200-whole/kbw-*`): not new.
- **Before the fix, for comparison** (`kbw-kb3-big-long/`): `big-8188` and `big-8200` (objects past
  65,535 bytes, row 10) crash on `kbw-*` in all eight runs with reports (`markCollectable
  (gc/collect.zig:581)`, `MVM_spesh_log_type (log.c:154)`, `MVM_interp_run (interp.c:2873)`); at this
  commit they are the compose refusal "Object too large", exit 1, 0 errors. The other rows that differ on
  `kbw-*` from this commit's ordinary output (`kbw-part2/compare.txt`: the `cont` damaged row, the two
  REPR throws inside a demand and a load; `big: 32768 attributes`) are the code before these tasks' fixes
  and have 0 errors.

**Leaks**: the recipe checks leaks only on request (`--leak-check=full` with the runner's
`--full-cleanup`, `kb-valgrind.md` section 5); for the reproduction rows it does not, and a case runs with
`-q` and valgrind's default leak summary, which is no error. So the refusal rows show 0 errors and no leak
check; one was not run here.

**What a set does not see** **[read]**: `write-first.nqp` (Task 2's `first` rows) and `print-handle.nqp`
(`run-part2.sh`) run through the shim under valgrind but are not cases: a failure of the first would be a
line "write-first.nqp failed" in the report (none), and the second's standard error is thrown away by the
script (its handle was printed in each of the 6 runs that ran it, `the handle of KBP2LoadB's context`).
`KB3-p6opaque/run.sh` writes valgrind's "==<pid>==" as "==PID==" and long addresses as "ADDRESS"; for
`reports.tsv` of the KB3 sets `collect.sh` puts the marker back and gives each such frame a made-up address,
so frames inlined at one address are listed one by one there. `kbv-summarise.py` counts a fatal signal as
two blocks (the invalid read and "Process terminating"); valgrind's own summary says 1 error.

**Wall time**: the builds 03:24 to 03:33; the sets on `kbx-*` 03:35 to 04:57 and 04:59 to 05:57; on `kbw-*`
05:57 to 06:53; the whole-output runs 06:53 to 07:02. About 2 h 20 min of valgrind on `kbx-*`.

**Not run**: a leak check of any row; the rows from Raku (`KB3-p6opaque/run-raku.sh`) under valgrind (Rakudo
is installed in `kbv-zz` only); `run.sh` of Task 2 on `kbw-*` again (its last run, `kb-repossession.md`
13, had 0 errors in 312 and 156).

**Unsure**: whether OB63's rows report under valgrind is a matter of the specialiser thread's timing: the
same row gave exit 99, 0 and 139 in different runs on one prefix. The scripts added here (`kbv-rows.sh`,
`kbv-rows-compare.py`, `kb2-shims-timeout/`) are not yet in `kb-valgrind.md`'s table of scripts.
