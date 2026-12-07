# The other known bugs, Task 1: OB44, a stubbed P6int or P6num type answers its own width

```
Date:      2026-12-07
Branch:    zig-known-bugs (MoarVM), from 8ca3f7528, the tip of zig-hash-engine
Register:  cfix-open-bugs.md, OB44 (closed in the port by this task), OB38 (a note), OB47 and OB48 (new)
Builds:    <MoarVM>/.superpowers/pb/  pb2-c4 pb2-c3 pb2-zz  the branch's start (code of e866e80ad)
                                      kb1-c4 kb1-c3 kb1-zz  the fix (7e465eaca)
           c4: -Dzig-reprs=false (every REPR in C), c3: -Dzig-reprs=VMArray, zz: the default
Raw files: kb-ob44-raw/ (this task's scripts and outputs), kb-expected/ (the lists written before the fix),
           ob-repro/OB44-mixin-stub-layout/ (out-base-kb/, out-fixed/, out-repossess/)
```

Marks: **[ran]** was run in this task, with the file that holds the output; **[read]** is from reading the
code and was not run. The home directory is written `<home>` in the raw files.

## 1. What was wrong

When serialized data is read, an STable is first *stubbed* (`stub_stable`, serialization.c): allocated, given
its REPR and its size by the REPR's `deserialize_stable_size`, and put on a worklist. The rest of it, the REPR
data included, is read when the worklist comes to it (`deserialize_stable`, which calls
`deserialize_repr_data` last). Until then a P6int or P6num type had no REPR data, and `get_storage_spec`
answered an STable without REPR data with the default: 64 bits, signed, alignment 8.

P6opaque lays a class that is read from serialized data out from what the types of its inline attributes
answer at that moment: the object's size in its `deserialize_stable_size`, the offsets in its
`deserialize_repr_data`. Reading the class stubs its attribute types, and the worklist is last in, first out,
so it comes to the class before those types. A class and a native type narrower than 64 bits that are in one
compilation unit therefore gave the class, read from the precompiled file, eight bytes for each attribute of
that type. Everything made in the process from the same types when they are whole has the real widths. Two
ways the two layouts meet:

- **A mixin** (the register's entry). A mixin type composed from the class has the real widths.
  `change_type` compares the classes of the two types, not their layouts, and copies the old body, which is
  the larger, into the new block (`allocate_replaced_body`): a write past a heap block, and the attributes
  are then read at other offsets.
- **A repossession** (found by this task's survey, section 7.1). A later compilation unit that changes the
  class's STable repossesses it. serialization.c reads its REPR data again and P6opaque works the offsets
  out again, from types that are whole by then; the STable keeps its size. The offsets move under the
  objects that exist: wrong values, and the collector takes integer bytes for an object attribute.

Both end in a segmentation fault, from nqp and (the first) from a Raku module that declares a native type
with `is nativesize` and a class with attributes of it in one file.

## 2. The design

The stub answers its own width. `stub_stable` calls `deserialize_stable_size` with the reader at the STable's
serialized REPR data (the offset of the STable's row, field 8) and restores the reader afterwards. So
`deserialize_stable_size` of P6int and of P6num can read the REPR data there and then. In the C and in the
Zig alike:

- `deserialize_stable_size` sets `st->size` and then, if the STable has no REPR data, calls
  `deserialize_repr_data`: the same reads, checks and messages, one function for both moments. The type
  counts as composed and as used from then.
- `deserialize_repr_data`, when the worklist comes to the STable, reads the same integers again and stores
  them in the block the STable has. It allocates only for an STable without REPR data. No second block, and
  no write through a stale pointer:
- `gc_free_repr_data` frees the block and clears the pointer. serialization.c frees the REPR data of a
  repossessed STable through it and goes on with the STable; `deserialize_repr_data` then finds no block and
  makes one.

The format of serialized data is unchanged, and neither `serialization.c`, `P6opaque.c` nor `6model.h` is
touched. In the Zig, `deserializeStableSize` of P6int and P6num moved from the shared constant-size function
(which P6str keeps) into each REPR's `TypeHooks`, with the other functions that use the REPR's allocator;
`ReprDataStore.gcFreeReprData` clears the pointer.

**Why not the alternatives** (the register listed them under "Not fixed here"; the decision was the
controller's, a prototype of this design had passed the reproductions before the task started):

- *P6opaque forces its attribute types whole* (as VMArray and MultiDimArray do with
  `MVM_serialization_force_stable`). It changes P6opaque.c and the order in which every class's types are
  read, from inside `stub_stable`, where the reader's position is saved by the caller. It also fixes only
  P6opaque: every other reader of a stub's spec would still get 64 bits (section 7.2).
- *The offsets in the serialized REPR data.* A format change: every precompiled file would have to be
  written again, and a reader for the old format kept or refused.
- *A guard in `change_type`*, or a bound on the copy. It closes the write past the block and leaves the two
  layouts: the class read from a file still wastes seven bytes an attribute, the repossession form of
  section 7.1 is not touched, and the next reader of the two layouts is open.

The stub's wrong answer is the root, and it is corrected where it is given.

**Which STables still answer the default** [read]: one without REPR data, and after this change that is

- a repossessed STable from the free of its old REPR data (the top of `deserialize_stable`) until its
  `deserialize_repr_data` has run (the end of it): section 8;
- a stub whose stub-time read threw (a width no type can have, or data that ends early). It stays in its
  slot of the context with its size set and without REPR data, and is not put on the worklist. Before, the
  same data threw from the end of `deserialize_stable` in the work loop, with the STable's HOW, WHAT, WHO,
  type check cache, mode flags and debug name already read; now the throw comes from inside `stub_stable`
  and the STable has its REPR, its context and its size only (WHAT is NULL). When the stub is being made
  for a P6opaque class that is itself being stubbed, that class's stub is left half-made too (size 0, the
  reader's positions not restored), where before it was completed. Either way the load is broken, with the
  context's mutex held and `working` raised, as after any throw under a demand: the effect is the same, the
  state is not (corrected 2026-12-07 after the review of this task, finding M2).

An STable made by `type_object_for` has its REPR data from the start, as before.

**A second stub of one STable** [read]. `stub_stable` can be called for a slot that is already filled: by
`MVM_serialization_demand_stable` when `read_param_intern`, which it calls between its test of the slot and
the stub, has demanded the same STable inside. The stub-time read is skipped for an STable that has REPR
data, and the STable's second `deserialize_repr_data` fills the block it has (before the fix it allocated a
second block and dropped the first). A repossessed STable is never passed to `stub_stable`: its slot is
filled by `repossess`, and `demand_stable` returns a filled slot.

## 3. The commits

MoarVM, branch `zig-known-bugs`, on `8ca3f7528`:

| commit | what |
|---|---|
| `4cc604094` | Tests for the width of a stubbed P6int or P6num type (unit tests and differential cases; no library change) |
| `5284efcb0` | P6int, P6num: a stubbed type answers its own width (P6int.c, P6num.c) |
| `8e0013c8c` | Zig P6int, P6num: a stubbed type answers its own width (`reprs/p6/int.zig`, `num.zig`, `shared.zig`) |
| `7e465eaca` | docs: a stubbed P6int or P6num type has its width (`docs/zig-build.md`) |

and the pointer commit that brings this record in. traces: `a9c33b0` (the evidence before the fix: the
reproduction scripts' new cases, `out-base-kb/`, the lists of `kb-expected/`, the pre-fix run of the new
cases, the unit run with the tests alone) and the commit that holds this file.

Nothing was pushed and nothing merged.

## 4. Tests first

### 4.1 Unit tests [ran]

`pb-evidence-raw/task7/unit.sh` (`zig build test --summary all` in the three selections, then `zig fmt
--check src/zig build.zig build/zig tools/zig`), three times:

| at | default | `-Dzig-reprs=VMArray` | `-Dzig-reprs=false` | raw |
|---|---|---|---|---|
| the branch's start (the interlude's last run, code of `e866e80ad`) | 308 of 320 passed, 12 skipped | the same | the same | `pb-evidence-raw/task7/unit-3-tip/` |
| the tests alone (`8ca3f7528` with the two test files of `4cc604094` not yet committed: `commit.txt` there; the differential programs' new cases were not in that tree, which the unit tests do not need) | 303 of 323 passed, 12 skipped, **8 failed** | the same | the same | `kb-ob44-raw/unit-1-tests-only/` |
| after the C commit (`5284efcb0`) | 303 of 323, 12 skipped, 8 failed | the same | the same | `kb-ob44-raw/unit-2-after-c/` |
| after the Zig commit (`8e0013c8c`) | **311 of 323 passed, 12 skipped, 0 failed** | the same | the same | `kb-ob44-raw/unit-3-zig-fix/` |

`zig fmt --check` exits 0 in all three runs. The commit after `8e0013c8c` changes one file under `docs/`.

Three tests are new (320 to 323; `repr-test` 130 to 133) and five existing ones changed what they expect.
The eight that fail without the fix, four in `p6int_test.zig` and four in `p6num_test.zig`:

- "REPR data is allocated and freed through the REPR's allocator": `gc_free_repr_data` leaves the STable
  without a pointer;
- "deserialize_stable_size reads the type's REPR data, and deserialize_repr_data then fills the same block"
  (in place of P6int's "deserializeStableSize sets the size of an MVMP6int"; new for P6num): on the Zig table
  over the testing allocator and on the linked library's table, the stub has the width, the signedness, the
  spec, the composed byte and the used byte; a second stub reads nothing; `deserialize_repr_data` keeps the
  pointer (the testing allocator would report a second block as a leak); after `gc_free_repr_data` the
  STable answers the default and `deserialize_repr_data` allocates again;
- "deserialize_stable_size checks what it reads as deserialize_repr_data does, and the two make one block"
  (new): in forked children, ten rows for P6int and nine for P6num, each on both sides: a width no type can
  have and data that ends early throw the deserializer's messages at stub time with the size set and (counted
  on the Zig side) no allocation; a stub followed by a compose to another width is refused as composed; stub
  and `deserialize_repr_data` together allocate once;
- "the table's three deserialize slots hold the functions of their names": the stub slot reads.

After the C commit alone the count does not move: four of the eight tests are of the Zig table only, and
the other four check the Zig table before the library's and stop at the first check that fails. The C
library's side is shown by the last row: in the selection `-Dzig-reprs=false` the linked library's P6int and
P6num are the C files.

### 4.2 The differential programs can show it in one process [ran]

The task asked whether `p6int-diff.nqp` and `p6num-diff.nqp` can express the defect without a file. They
can. A class and its attribute type are put into one serialization context (the class at index 0),
serialized and read back in the same process, and the class is asked for first: its STable is stubbed, its
size is worked out while the type is a stub, and the worklist comes to the class first. New cases
(`4cc604094`):

- `opaque.stub.<bits>.read.spec`, `.read.bound`, `.mixin`, `.mixin.bound`, for P6int at 1, 2, 4, 8, 16, 32
  and 64 bits and P6num at 32 and 64: the type read back answers its width; two attributes bound through
  the class read back are read back after a collection; a mixin type composed in the process from the class
  read back, with one 64-bit integer attribute of its own, is mixed in and the three attributes are read;
  then the mixin's attribute and one of the class's are bound and read.
- `loop.opaque.stub.<bits>.create` and `.read.create` (P6int): a specialised loop that creates objects of
  the class composed in the process and of the class read back, so that the spesh census holds both sizes.

They are safe on a build without the fix: no attribute is an object, and without the fix the class read
back (two attributes of eight bytes: 48 bytes) and the mixin type (two narrow attributes, padding, one of
eight bytes: 48) have one size for every width under 64 bits, so nothing is copied and only integers are
read from other places.

**The expected lines were written from the definition before the fix** (`kb-expected/generate-OB44.py`;
committed in traces `a9c33b0` before the library changed, except the census rows of the loops' inlined
copies, added after the base's census showed those lines and before any build had the fix):

| list | rows | what |
|---|---|---|
| `OB44-new-cases.tsv` | 50 | every line the two programs gain, with the fix (42 of p6int, 8 of p6num) |
| `OB44-without-the-fix.tsv` | 7 | the lines a build without the fix prints differently: `.mixin` of P6int at 1, 2, 4, 8, 16, 32 bits and of P6num at 32 (`b` reads 0 and `extra` reads what was bound to `b`) |
| `OB44-census.tsv` | 28 | the census lines of the 14 creating routines and the 14 loops that inline them; 12 differ between the columns (the class read back: 48 bytes without the fix, 40 with it, for the six widths under 64) |

Held against the base before the fix was built (`kb-ob44-raw/pre-fix/pre-fix-new-cases.txt`,
`kb-expected/hold-new-cases.py without`): on `pb2-c4` and on `pb2-zz`, 42 + 8 new cases, 0 not as the lists
(7 of them held to the text for a build without the fix); the two builds print the same bytes; without the
new cases' lines each output is byte-identical to the kept output of the program as it was (2642 and 543
lines). The base's census of the new program (`pb2-zz`): 28 routines held to the column "without the fix", 0
not as the list.

## 5. The reproductions [ran]

`ob-repro/OB44-mixin-stub-layout/run.sh` and `run-rakudo.sh`, each on three builds and both specialiser
settings. The scripts gained what the register listed as not run: the widths of 1, 2 and 4 bits, and a role
with no attribute (`no-attribute.usemix`, `.inproc`, `sizes.no-attribute`; `use-narrow.no-attribute` for
Rakudo).

| | nqp rows (`summary.tsv`) | Rakudo rows (`rakudo-summary.tsv`) |
|---|---|---|
| the start, `pb2-c4`, `pb2-c3`, `pb2-zz` (`out-base-kb/`) | 162 (27 a build and setting): 108 exit 0, **54 exit 139** | 36 (6 a build and setting): 18 exit 0, **18 exit 139** |
| the fix, `kb1-c4`, `kb1-c3`, `kb1-zz` (`out-fixed/`) | 162: **162 exit 0** | 36: **36 exit 0** |

Every row is the same on the three builds of its side and with the specialiser on and off.

At the start, the nine cases a setting that end in a segmentation fault: `same-file.usemix`,
`values.usemixtwo` (after `after:  a=1 b=0`), `widths.P6int.<1|2|4|16>.usemix` (after `before:`),
`widths.P6int.32.usemix` and `widths.P6num.32.usemix` (after `after:  a=1 b=0 c=2 d=0`),
`no-attribute.usemix`; for Rakudo `use-narrow.first`, `use-narrow.second`, `use-narrow.no-attribute`. So the
three sub-byte widths fail as 8 bits does, and a role without an attribute fails too: its mixin type has 48
bytes against the class's 72.

With the fix every one of those prints the bound values (`after:  a=1 b=2 c=3 d=4`, `obj: hello`,
`survived gc`; `after:  a=1 b=2` for `values`). The sizes a heap snapshot records:

| objects of | start | fix |
|---|---|---|
| `MixBase` read from the file with its type (`sizes.same-file`) | 72 bytes | **48** |
| its mixin type | 56 | 56 |
| `MixBase` with the type in a file of its own, or all in one process | 48 | 48 |
| `MixBase`, role without attribute (`sizes.no-attribute`): class / mixin type | 72 / 48 | **48** / 48 |
| Rakudo: the module's `Holder` / `Holder+{Extra}` | 72 / 56 | **48** / 56 |
| Rakudo: CORE's `Hyper` / `Hyper+{Extra}` | 48 / 56 | 48 / 56 |

The class read from the file has the size of the class composed in the process.

## 6. The differential comparisons [ran]

`tools/bench/repr/diff.sh --programs=all` (nine programs, three runs a side and setting, the serialization
cross-read, the spesh census), three times, with the programs of `4cc604094`. Raw: the outputs are under
`<MoarVM>/.superpowers/pb/kb1/diff-*/` (not committed: 266 files a comparison); the logs and the checks are
in `kb-ob44-raw/master/`. Every `.err` file is empty (116 a comparison, 0 bytes); the 1-minute load before
the runs was 0.99 to 1.97.

| comparison | `diff.sh` | what differs |
|---|---|---|
| `pb2-c4` against `kb1-c4` (all C: without and with the fix) | exit 1 after 453 s | the listed lines, nothing else |
| `pb2-zz` against `kb1-zz` (default: without and with the fix) | exit 1 after 450 s | the listed lines, nothing else |
| `kb1-c4` against `kb1-zz` (the fix: C against Zig) | **exit 0, identical**, after 452 s | nothing: 11128 + 2497 + 205 + 10 + 2684 + 551 + 195 + 956 + 178 lines a setting, cross-read identical, census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines) |

The lines that may differ between a build without the fix and one with it were listed before the fix
(section 4.2): the seven `.mixin` lines of `OB44-without-the-fix.tsv`, in both settings, and the twelve
census lines of `OB44-census.tsv` whose columns differ. The checks (`compare-diff-base-c4.txt`,
`compare-diff-base-zz.txt`, `compare-diff-c4-zz.txt`; 23, 23 and 19 checks, every one exit 0, no finding):

- **The base against the head** (`pb-expected/compare-tips.py` with the base's files named as a head's, and
  `OB44-without-the-fix.tsv`), for each of the two comparisons across the fix: p6int 6 lines changed a
  setting, p6num 1, 7 rows read, **0 findings** (no line changed without a row, no row unchanged, none with
  another text). The census (`kb-expected/census-check.py between`), each of the three runs: 1855 lines a
  side, 12 only in the base and 12 only in the head, the 12 routines of the list, 0 not as the list. Every
  other pair of files `diff.sh` compares: **113 pairs identical, 0 differ** (the seven other programs in
  both settings, the cross-reads, the censuses of p6num, p6str and p6-raku).
- **The head against the tip before this task** (the kept outputs of `pb2-zz` with the programs as they
  were, `.superpowers/pb/task7/diff-c4`; `compare-tips.py` with `OB44-new-cases.tsv`), for the head of all
  three comparisons: p6int 2642 lines before and 2684 now, 0 changed, 42 added; p6num 543 and 551, 0
  changed, 8 added; 50 rows read, **0 findings**. So no line that existed before this task changed on a
  fixed build, in C or in Zig.
- **The new cases of every run** (`hold-new-cases.py`, three runs, both settings, both sides): 0 not as the
  lists, the base held to the text without the fix and the head to the text with it.
- **The census of every run** (`census-check.py`): 28 routines, 0 not as the list, each side held to its
  column.

No difference outside the lines listed beforehand.


## 7. The survey: who else reads an STable that is not whole, during deserialization

The task asked which other places ask a possibly stubbed STable for its storage spec or its REPR data while
serialized data is read, and lay memory out from the answer. Read at MoarVM `7e465eaca`; what was run says
so. Nothing here was fixed.

### 7.1 P6opaque: a repossessed STable keeps its size while the offsets are worked out again [ran]

A repossessed STable is never stubbed again, so P6opaque's `deserialize_stable_size` does not run for it and
`st->size` stays; `deserialize_stable` frees its REPR data and `deserialize_repr_data` works the offsets out
again from what the attribute types answer then. The only check of the two against each other is an
`assert` (P6opaque.c 1312), which a release build does not have.

Without OB44's fix that is a second way into OB44, with no mixin and no `change_type`: the class was sized
and laid out with eight bytes an attribute when it was read from its file, and the repossession lays it out
again with the real widths, under the objects that exist. `ob-repro/OB44-mixin-stub-layout/run-repossess.sh`
(new): `same-file/MixOne.nqp` is loaded, an object is made and bound, and then `repossess/MixLater.nqp` is
loaded, whose compilation set the class's type check cache in a `BEGIN` block.

| builds, both settings (`out-repossess/repossess-summary.tsv`) | rows | result |
|---|---|---|
| `pb2-c4`, `pb2-c3`, `pb2-zz` | 6 | `before: a=1 b=2 c=3 d=4`, `after:  a=1 b=0 c=0 d=0`, segmentation fault (exit 139) |
| `kb1-c4`, `kb1-c3`, `kb1-zz` | 6 | `after:  a=1 b=2 c=3 d=4`, `obj: hello`, a new object as bound, `survived gc`, exit 0 |

With the fix the two layouts are one, so this is closed with OB44 and has no entry of its own; the register's
OB44 has it as a second form. What is left is a repossession after which an attribute type answers another
width than at the first layout: that is OB40 (a repossession that changes a native type's width), whose
consequences now include a class whose offsets leave its size [read], and the window of OB47.

### 7.2 Every REPR's `get_storage_spec` [read]

Of the 47 `get_storage_spec` functions of the C REPRs, three read the STable's REPR data and answer a default
without it: P6int, P6num and P6opaque. The other 44 return a static spec (the Zig VMArray and P6str return theirs the same way).

- **P6int, P6num**: this task. The default (64 bits) differs from a narrow type's answer in `bits`, `align`
  and `is_unsigned`.
- **P6opaque**: the default and the real spec are both a reference (`inlineable` is never set), so no layout
  is made from the difference; the real one adds `can_box`. A stub of a P6opaque class answers "boxes
  nothing". The readers of `can_box` are `coerce.c` (smart numify), `nativecall.c` and `interp.c`, on live
  objects, not during deserialization. No defect seen.

### 7.3 The readers of a possibly incomplete STable's spec during deserialization [read]

| reader | what it lays out | guard | what a stub of a native type gave it before the fix |
|---|---|---|---|
| P6opaque `deserialize_stable_size` (1067-1097), `deserialize_repr_data` (1290-1310) | the object's size; the attribute offsets | none | OB44 |
| VMArray `deserialize_repr_data` (1574-1595) | the element kind and size of the array type | `MVM_serialization_force_stable` on the element type first | the default only where the guard does nothing: below |
| MultiDimArray `deserialize_repr_data` (444-468) | the same | the same | the same |
| CStruct, CPPStruct, CUnion `deserialize_repr_data` | nothing from a spec: the struct's size, alignment and every offset are read from the blob; the member STables are stored and asked only when a member is read or written | - | nothing at this point |
| CArray, NativeRef `deserialize_repr_data` | nothing from a spec: element size and kind, or primitive type, are read from the blob | - | nothing |
| the `deserialize_stable_size` of every REPR but P6opaque (and now P6int, P6num) | a constant size | - | nothing |

`MVM_serialization_force_stable` (serialization.c 3002) does something only for an STable without a WHAT
that is on the *calling reader's* worklist. Two kinds of STable pass it unread:

- one of another serialization context whose reader is in the middle of its own work (a demand on a reader
  that is already working only stubs). An array type read then took its element kind from the stub: 64-bit
  signed for an `int8` type, before the fix; the type's own kind now. Whether two readers can be at work on
  each other's data in a real program (it needs two contexts that refer to each other) was not examined,
  and nothing was run.
- a repossessed STable that has not been read again yet (it has a WHAT). It answers what it was before the
  repossession, which is the type's width unless the repossession changes it: OB40 and OB45.

P6opaque's `deserialize` (the objects) and the native-call REPRs call the box functions of the inline
attribute types, which read `st->REPR_data` without a test. For a stub of the same reader that cannot
happen (the work loop reads every STable on its list before any object); for a stub of another reader that
is at work it was a null pointer before the fix and is the type's REPR data now.

### 7.4 What the survey adds to the register

- **OB47** (new): a repossessed STable is reachable and in use between the free of its REPR data and the
  store of the new one, with no throw involved (OB38 is the throw). The collector reads the freed block
  through `gc_mark_repr_data` and `gc_mark` if a collection runs then (upstream's own comment in
  `deserialize_stable` says one can); and a class stubbed in the window is sized from the repossessed
  type's spec, which for P6int and P6num is the default since this task's change (section 8). Read only.
- **OB48** (new): `deserialize_repr_data` of CStruct, CPPStruct and CUnion uses three counts from the blob
  unchecked (a count of -1 allocates nothing and then writes the list's end marker) and leaks its blocks
  when a later read throws. Seen while reading those functions for 7.3; damaged or crafted data only. Read
  only.
- OB44's entry gains the repossession form (7.1), run.


## 8. What the cleared pointer changes for OB38's window [read]

OB38: `deserialize_stable` frees a repossessed STable's REPR data through `gc_free_repr_data` before it reads
anything else of the STable and leaves the pointer; the new pointer is stored by the last statement of
`deserialize_repr_data`. OB38 is not fixed by this task (it is `serialization.c`, a later task). For P6int
and P6num, in the C and the Zig, the window is different now, because their `gc_free_repr_data` clears the
pointer (it has to: `deserialize_repr_data` fills the block an STable has):

| in the window, a repossessed P6int or P6num STable | before | now |
|---|---|---|
| `get_storage_spec` | reads the freed block | answers the default: 64 bits, signed for P6int |
| the box functions, `copy_to`, `spesh`, `compose`, `MVMP6int_is_unsigned` (they read `st->REPR_data` without a test) | read the freed block | a null pointer |
| a throw in the window (OB38 itself) | the STable keeps the pointer to the freed block: use after free, and a second free when the STable is collected | the STable has no REPR data: it answers the default, the functions above meet a null pointer, and nothing is freed twice |
| `deserialize_repr_data` at the end of the window | allocates a block and stores it | the same |

So for these two REPRs OB38's use after free and double free are gone, and what is left is an STable
without REPR data: defined for `get_storage_spec`, a null pointer for the functions that take a block for
granted. Every other REPR is as OB38 says.

One consequence to know, not a regression of memory safety: a class that is *stubbed inside the window* and
has an inline attribute of the repossessed type is sized from the default, 64 bits, where it was sized from
whatever the freed block held. If the type is narrower, the class has the two layouts of OB44. That needs
an object named directly by the repossessed type's own row whose class is in the same context and not yet
stubbed; no file nqp or Rakudo writes is known to have that shape. It is form 2 of the new entry OB47.

## 9. The other verifications [ran]

One script ran them in order, one job at a time, each stage after the 1-minute load was under 2.0:
`kb-ob44-raw/master.sh` (log `kb-ob44-raw/master/master.log`; the tree and the commits at its start in
`start-*.txt`). The unit tests are in section 4.1, the reproductions in 5, the comparisons in 6.

### 9.1 The builds and the exported symbols

`master/builds/builds.tsv`: `kb1-c4` (46 s), `kb1-c3` (38 s) and `kb1-zz` (37 s), each exit 0, each
"MoarVM version 2026.11-508-g7e465eaca". `master/exports/` (`nm -D --defined-only`, names and types):

| build | exported symbols | against | `cmp` | `.text`, start and fix |
|---|---|---|---|---|
| `kb1-c4` | 3037 | `pb2-c4` | exit 0 | 2369637, 2369957 bytes |
| `kb1-c3` | 3037 | `pb2-c3` | exit 0 | 2361525, 2361845 |
| `kb1-zz` | 3037 | `pb2-zz` | exit 0 | 2361701, 2362021 |
| `kb1-zz` | | `kb1-c4`, `kb1-c3` | exit 0, exit 0 | |

The fix adds 320 bytes of code to each of the three libraries and no symbol.

### 9.2 Formatting

`zig fmt --check src/zig build.zig build/zig tools/zig` at `7e465eaca` with Zig 0.17.1: no output, exit 0
(`master/zig-fmt.txt`).

### 9.3 The suites of nqp and Rakudo

`pb-maketest-driver.sh` (the interlude's driver: for nqp the `prove` command of nqp's CI over the checkout's
tests, for Rakudo `make test`; each with the prefix's library mapped, which a probe before each run printed:
`master/suites/*.probe`). nqp checkout `0a9a097f8`, Rakudo `96e42c25eb`.

| suite | build | files | tests | result | time | verdict list against the base's (`pb-base-raw/suites/<project>-pb0-zz.list`) |
|---|---|---|---|---|---|---|
| nqp | `kb1-c4` | 150 | 13746 | PASS, exit 0 | 18 s | `cmp` exit 0 |
| nqp | `kb1-zz` | 150 | 13746 | PASS, exit 0 | 17 s | `cmp` exit 0 |
| Rakudo | `kb1-c4` | 600 | 11182 | FAIL, exit 2 | 151 s | `cmp` exit 0 |
| Rakudo | `kb1-zz` | 600 | 11182 | FAIL, exit 2 | 154 s | `cmp` exit 0 |

Rakudo's one file that fails is `t/04-nativecall/02-simple-args.t`, on both builds, as on the base and on
every build of this port (OB15a). No verdict of any file changed (`master/suites/summary.tsv`,
`lists-cmp.txt`, the four `.list` and `.out` files).

### 9.4 Precompiled files stay readable, and nqp and Rakudo build under the fixed library

The format is unchanged [read]: the fix reads at stub time the integers `deserialize_repr_data` reads later,
from the same place. What was run:

- *Files written without the fix, read with it.* The runner (`/tmp/claude-1000/tune-zig-prefix`, read only)
  and its nqp stage files, and the Rakudo checkout's `CORE` and `blib` files, were written by libraries
  without the fix. Every run of this task on a `kb1` build read them: the boot probe
  (`master/exports/boot.txt`: the runner's nqp prints 42 through each of the three `kb1` libraries), the
  reproductions, the three comparisons (nqp and Rakudo programs), the two suites.
- *Files written with the fix, read with it.* `pb-survey-raw/run-survey.sh` built nqp and then Rakudo in
  copies of the two checkouts with the fixed library mapped, for `kb1-zz` and for `kb1-c4`
  (`master/builds-under-kb1-zz/`, `-kb1-c4/`: `stages.log`, the configure and build outputs). All four
  builds exit 0 (nqp 18 s each, Rakudo 222 s and 219 s); each stage's line names the `kb1` library as the
  one mapped. A Rakudo build loads its own freshly written `CORE.c`, `CORE.d` and `CORE.e` settings to go
  on.
- *Files written with the fix, read without it* [ran; corrected 2026-12-07 after the review, finding M1,
  this line said "not run"]: `diff.sh` reads each side's serialization on the other side. In the pairs
  (`pb2-c4`, `kb1-c4`) and (`pb2-zz`, `kb1-zz`) the base, without the fix, reads what the head, with it,
  wrote, for `serial` and `p6-serial` in both settings (`master/diff-base-c4.log` 113-120, and the same in
  `diff-base-zz.log`); those pairs are among the identical ones of section 6. Not run: a precompiled
  `.moarvm` file written under the fix and loaded by a library without it. Nothing in the files differs
  [read].

### 9.5 The stub-time read throws nowhere

The task's stop rule: the stub-time read must not throw in the nqp build, the Rakudo build or the suites.
`master/throws.txt` searches the outputs of the two builds under each library, the four suite outputs, the
reproductions' outputs (`out-fixed/`), the three `diff.sh` logs and the `.err` files of the comparisons (464
with the two copies the check of the base against the head makes; 0 bytes in all) for what the read can
throw and for the two refusals of a second compose:

| text | files with it |
|---|---|
| `Unsupported int size` | 0 |
| `Unsupported num size` | 0 |
| `Read past end of serialization data buffer` | 0 |
| `already composed with another width` | 0 |
| `already in use and cannot be composed with another width` | 0 |

The search sees what reaches a process's output. A throw that a program catches and does not print would
not be in it; the differential programs print what they catch, and none of their lines changed (section 6).

### 9.6 How many STables the stub-time read touches (the census)

`kb-ob44-raw/stub-census.sh` builds the default configuration twice with an uncommitted counter in
`serialization.c` (`census-instrumentation.py`: three counters per kind of REPR, written when the process
exits if `MVM_KB_STUB_CENSUS` names a file): `kbs-new`, the tree of `7e465eaca`, and `kbs-old`, the same
tree with the fix's diff of the REPR files applied in reverse. The tree was put back and `git diff --quiet
-- src` said so (`master/stub-census/tree.txt`). That the two builds are the two sides: `p6int-diff.nqp`
prints the six `.mixin` lines of `OB44-without-the-fix.tsv` differently on them and nothing else. Both
scratch prefixes are removed.

`master/stub-census/census.tsv`, one process each; "stubbed" is an STable `stub_stable` allocated, "read" is
one `deserialize_stable` read whole, "repossessed" the ones of those that were being repossessed:

| program | P6int stubbed / read / repossessed | P6num | every other REPR |
|---|---|---|---|
| the runner's `nqp-m -e ''` | 10 / 10 / 0 | 3 / 3 / 0 | 239 / 239 / 0 |
| `nqp-m p6int-diff.nqp` | 17 / 17 / 0 | 3 / 3 / 0 | 260 / 260 / 0 |
| `rakudo-m -e ''` | 22 / 22 / 0 | 4 / 4 / 0 | 4916 / 4986 / 70 |
| `rakudo-m -I lib -e 'use Test; use NativeCall; ok 1; done-testing'` | 29 / 29 / 0 | 6 / 6 / 0 | 5227 / 5297 / 70 |
| `rakudo-m p6-diff.raku` | 22 / 22 / 0 | 6 / 6 / 0 | 5415 / 5485 / 70 |

The ten rows of the file are five pairs: `kbs-old` and `kbs-new` have the same numbers for every program.
So the fix changes which STables are stubbed and read for none of these programs, and what it adds is one
more read of the REPR data (two integers for P6int, one for P6num) for each stubbed P6int or P6num STable:
26 STables in a start of Rakudo, 13 in a start of nqp. Every stubbed STable of the two REPRs was read whole
later, and none was repossessed in these programs (the 70 repossessions of a Rakudo start are of other
REPRs), so the path "a repossession frees the block and `deserialize_repr_data` allocates again" was not
taken in them. It is taken in the unit tests and, for P6opaque, in `run-repossess.sh`.

### 9.7 Instruction counts of a start

`kb-ob44-raw/instructions.sh` (the method of `pb-bench-instructions.sh`): `perf stat -e instructions:u` of
the whole process, pinned to one CPU, five runs a build and setting in alternating order, for the runner's
`nqp-m -e ''` and the Rakudo checkout's `rakudo-m -e ''`. A probe before the runs showed each runner mapping
the prefix's library (`master/instructions/probe.log`); load 0.87 to 1.20 before the runs
(`load.log`); every run exit 0. `master/instructions/instructions.tsv`:

| setting | program | `kb1-c4` / `pb2-c4` | spread of the two | `kb1-zz` / `pb2-zz` | spread of the two |
|---|---|---|---|---|---|
| specialiser off | nqp start (116.3 M instructions) | 1.00060 | 0.161 %, 0.215 % | 0.99990 | 0.175 %, 0.097 % |
| specialiser off | Rakudo start (779.8 M) | 0.99991 | 0.078 %, 0.109 % | 0.99979 | 0.070 %, 0.067 % |
| specialiser on | nqp start (155.1 M) | 1.00014 | 0.065 %, 0.065 % | 1.00054 | 0.128 %, 0.092 % |
| specialiser on | Rakudo start (811.6 M) | 1.00006 | 0.056 %, 0.087 % | 0.99980 | 0.061 %, 0.070 % |

The ratio is of the medians, the fix over the start; the spread is (max - min) / median of each side's
five runs. Every ratio is within 0.07 % of 1 and inside the spread of its two sides: no change that these
runs can see, which agrees with the census (26 small reads more in a start of some 780 million
instructions).

A first run of this stage is not a result and is not in the record: an edit of mine had put `<home>` for
the home directory into the script's paths, so its runs mapped the runner's own library and Rakudo did
not start (`master.log` has that stage's exit 1 at 19:41:27). The paths were put back, the probe was
added, and the stage was run again (19:42:05, exit 0). The census script had the same paths: its first run
gave only the nqp rows, and the five programs were run again on the two builds as built
(`SKIP_BUILDS=1`); the table is that run.

## 10. Not run

- **The spectest** and **the full-cleanup stress runs**: not in this task, by the task's own scope.
- The safe build (`-Doptimize=ReleaseSafe`), a debug build, an upstream MoarVM build, AddressSanitizer and
  valgrind: nothing of this task was run under them.
- Nothing was run for OB47 or OB48, and nothing for the two-reader case of section 7.3; they are from
  reading.
- A precompiled `.moarvm` file written by a library with the fix and loaded by one without it; the
  serialization cross-reads of `diff.sh` do cover that direction (section 9.4).
- `diff.sh` for the pair (`pb2-c3`, `kb1-c3`): the task asked for three pairs and `c3` was not one. `kb1-c3`
  was built, its exports compared, and both reproduction scripts and `run-repossess.sh` run on it.
- A stubbed type whose serialized width is refused, from a file: the unit tests cover the throw at stub
  time on both sides (section 4.1); no program was written that loads such a file.
- More than one thread.

## 11. Unsure, for the owner or the controller to rule on

1. **The window of a repossession now answers the default for P6int and P6num** (section 8, OB47 form 2).
   Before the fix a repossessed P6int or P6num STable answered, between the free of its REPR data and the
   store of the new one, from the freed block: undefined, and in practice most often the old, right width.
   It now answers 64 bits. Clearing the pointer was the design ordered (and `deserialize_repr_data` needs
   it to know whether the STable has a block). A class stubbed inside that window with an inline attribute
   of the type would get the two layouts of OB44. I know no file of nqp or Rakudo with that shape and none
   was seen: the reproductions, the comparisons, the suites and the two builds show no sign of it, and the
   census has no repossessed P6int or P6num STable in five programs. Whether this needs more than the
   register entry before OB38 and OB47 are fixed is not my call.
2. **OB47's reach** is from reading: that a collection can run inside `deserialize_stable` rests on
   upstream's comment and on the mutex path, not on a run.
3. **OB48** is outside what the survey was asked (it is not about a stub's spec). It was seen on the way
   and entered rather than left out.
4. **The two-reader case** of section 7.3 (an STable of another context whose reader is at work passes
   `MVM_serialization_force_stable` unread): whether real programs get there was not examined.
5. **The nqp suite** was run with the `prove` command of nqp's CI, as the interlude ran it, not with
   nqp's `make test`; the base's list it is compared with was made the same way.
6. **The C side of the unit tests after the C commit alone** is not shown by a count that moved (section
   4.1): it is shown at the tip by the selection `-Dzig-reprs=false`, where the library's P6int and P6num
   are the C files and the eight tests pass.
7. **The census rows of the loops** were added to `OB44-census.tsv` after the first commit of the lists
   (`a9c33b0`), when the base's census showed that the loops inline the creating routines; that was before
   any build with the fix existed, but it is not the order "every expected line first".
8. **The type counts as composed and used from the stub-time read** [read], earlier than before (both
   were set by `deserialize_repr_data` in the work loop). A compose of a type that is still a stub read
   `repr_data->is_unsigned` through a null pointer before the fix; it now meets a composed, used type and
   is refused if it would change the width. I found no path that composes an STable that is still on a
   reader's worklist, and ran none.

## 12. The register

`cfix-open-bugs.md`, this task's changes: OB44 has a dated status (fixed in the port, the commits, the runs),
the form by repossession, its row in the table of states and its summary row's evidence; OB38 has a dated
note (section 8 in short); OB47 and OB48 are new, each with a section, a summary row and a row in the table
of states; the paragraph of items says where they came from. No entry is fixed upstream by this task, and
no upstream pull request was opened.
