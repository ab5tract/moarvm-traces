# P6opaque in Zig, everything but the hook (Task 4)

```
Date:      2026-12-14
Campaign:  P6opaque in Zig, Task 4 "P6opaque in Zig, everything but the hook" (plan
           traces/llm/plans/2026-12-11-zig-p6opaque-repr.md; spec
           traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, sections 3.1-3.8)
Measured:  MoarVM 5ee2908fd + the held-back line (branch zig-p6opaque). The branch's tip after the task is
           b28bfe3db, which adds 20 lines of header comment to P6opaque.zig and no code (section 6).
C reference: P6opaque.c of f95602a80 (unchanged since; no C file of the library changes in this task)
Prefixes:  .superpowers/pb/po-c-base  -Dzig-reprs=VMArray,P6int,P6num,P6str           (the control: P6opaque is C)
           .superpowers/pb/po-o-base  -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque  (the head: P6opaque is Zig)
           both built at 5ee2908fd + the held-back line (po-raw/builds.tsv, rows of 2026-12-14 11:24 and 11:25)
nqp:       /tmp/claude-1000/tune-zig-prefix/bin/nqp-m with LD_LIBRARY_PATH=<prefix>/lib
Raw:       traces/llm/bench/po-raw/port-5ee2908fd/, po-raw/unit-before-port/, po-raw/unit.sh
Commits:   MoarVM ee56a12f8 (moar.allocZeroed), 3845fb5d0 (the port), f31c3b2bc (the tests), 5ee2908fd (the
           root import), b28bfe3db (header comment), all on 7c7a5a710
After the review: MoarVM 3e08f1f5d, abbf7a87e, 0e7b92710; everything measured again at 0e7b92710 + the
           held-back line (section 7; raw po-raw/port-0e7b92710/)
```

## 1. Result

Every check of Step 4 passes.

| Check | Result | Raw |
|---|---|---|
| `po-raw/unit.sh`, four selections | exit 0; repr-test 221 pass of 221 in each | `port-5ee2908fd/unit/` |
| the same with `-Doptimize=safe -Dstrip=false` | exit 0; repr-test 221 pass of 221 in each; no panic | `port-5ee2908fd/unit-safe/` |
| twin tests in the control selection (the Zig functions against the C) | pass (they are 8 of the 221, and the 41 older tests run on both sides) | the two rows `VMArray,P6int,P6num,P6str` |
| boot, `nqp-m -e 'say(42)'` under po-o-base | prints 42, exit 0 (po-c-base too) | `port-5ee2908fd/boot.txt` |
| exported dynamic symbols, po-o-base against po-c-base | equal: 3049 names each, `cmp` silent | `port-5ee2908fd/exports*.txt` |
| nqp `make test` under po-o-base | PASS: Files=150, Tests=13746 | `port-5ee2908fd/maketest/` |
| `diff.sh --settings=nospesh --programs=p6opaque` | exit 0, identical | `port-5ee2908fd/diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --settings=nospesh --programs=all` | exit 0, identical | `port-5ee2908fd/diff-all.log`, `diff-all/` |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean (at 5ee2908fd and at b28bfe3db) | |

That po-o-base holds the Zig P6opaque and po-c-base the C one: the string `P6opaque copy_to: no REPR data`,
which only the Zig file has, is in po-o-base's `libmoar.so` once and in po-c-base's not at all
(`port-5ee2908fd/which-p6opaque.txt`; the libraries are stripped, so no symbol tells them apart).

## 2. The steps

### Step 1: the tests, failing first

`src/zig/6model/test/p6opaque_test.zig` was rewritten before any port file existed, and
`po-raw/unit.sh unit-before-port` (control selection only) shows it failing to compile at 7c7a5a710:
`compile test repr-test ... 6 errors`, five of them `unable to load ...: FileNotFound` for `attrs.zig`,
`box.zig`, `delegate.zig`, `layout.zig` and `table.zig` of `reprs/p6opaque/` (the sixth, a local that
shadowed the new `delegate` import, was the test file's own and is fixed). Raw: `po-raw/unit-before-port/`.

What the test file holds now (52 tests; 41 before):

- **The 41 older tests, on both sides.** Each runs once on the Zig table built in the test binary
  (`test_table`, from `p6opaque/table.zig`) and once on the table the linked library has, which is C in
  the selections `false` and `VMArray,P6int,P6num,P6str` and Zig in the two with P6opaque. They include
  Review Focus 1's crafted rows; the rows that are refused run in forked children, on both sides.
- **Eight twin tests** over twelve shapes of type (every kind of attribute with multiple inheritance; no
  class; a class without attributes; three classes of single inheritance; an int, a uint, an int and a
  uint, a num, a str and a big-integer box target; a positional delegate without a value to vivify; bytes
  between wider attributes with a NativeCall site). One protocol is composed on the two sides, with the
  same class keys, names, flattened types and auto-vivification values, so the two REPR data are compared
  pointer for pointer:
  - compose: every scalar field, the nine pointer fields NULL on one side exactly where the other has
    NULL, every entry of every table, the name map with its `names`/`slots` NULL-ness, the three slot
    lists, the storage spec;
  - a type that is not composed: no REPR data, a size of 0, the default storage spec;
  - the row: each side writes its type's row, and the two rows are asserted byte-identical; each side
    then reads its own row (with the stub's size held and without) into REPR data equal to the composed
    one and to what the other side read from its row. No side is handed bytes the other side wrote: that
    the bytes are the same is what makes the two reads one case. Each side's `gc_free_repr_data` then
    frees what the other side read and leaves `st->REPR_data` as it was;
  - the attribute functions and the six functions of P6opaque.h, the box functions, the delegate
    functions, `copy_to` / `serialize` / `deserialize` / `change_type` (to a mixin with a replaced body,
    then a clone of it and a full collection), and a collection that moves an object: each as a text
    transcript per side, and the two transcripts must be equal. `P6OPAQUE_TEST_TRANSCRIPTS=1` prints them.
- **The table test.** `p6opaque_vtable_intended.tsv` (the one row `spesh null`) applied to
  `p6opaque_vtable_c.tsv` is exactly `repr.dumpOps` of the Zig table.
- **The four `MVM_REPR_DEFAULT_*_NO_MULTIDIM` slots** by address, and `ass_funcs.get_value_storage_spec`,
  `gc_cleanup`, `unmanaged_size` and `describe_refs` NULL as in the C table.
- **The layout test.** All 31 probes of `layout_probe.c` for the three structs against translate-c's
  `@offsetOf`/`@sizeOf`, `moar_probe_offsetof_p6opaque_body_replaced` (the offset of `replaced` within the
  object, 24) among them; the test also counts the 19 fields of `MVMP6opaqueREPRData`, so a field added to
  the header without a probe fails it.

Three assumptions of the new tests were wrong and were corrected while the port was brought up, none of
them a difference between the sides: a type object's size is the header's (24), not `sizeof(MVMP6opaque)`;
two reads of one row make two copies of an inline auto-vivification value, so the read REPR data are
compared by the values' types there; and a full collection in one side's transcript freed the other
side's type, so the types are held by a rooted list.

### Step 2: the port

The line counts are at b28bfe3db, the task's tip (`P6opaque.zig` has 157 lines at the measured 5ee2908fd; the
other files are the same at both):

| File | Lines | Holds |
|---|---|---|
| `src/zig/6model/reprs/P6opaque.zig` | 177 | header (conventions, owners, the NULL table), the allocator line, the table, `initialize`, the seven exports |
| `p6opaque/layout.zig` | 320 | the structs' aliases, limits, comptime layout asserts, `Cursor` (the one layout step), the two sentinel walkers, `tryGetSlot`, `Blocks(Source)` |
| `p6opaque/compose.zig` | 419 | `compose`, both passes, every refusal |
| `p6opaque/serial.zig` | 546 | `deserialize_stable_size`, the writer and the reader of the REPR data, `serialize`, `deserialize` |
| `p6opaque/body.zig` | 333 | `type_object_for`, `allocate`, `initialize`, `copy_to`, the four collector hooks, the replaced body, `change_type` |
| `p6opaque/attrs.zig` | 324 | the five attribute functions, the three offset functions of P6opaque.h |
| `p6opaque/box.zig` | 225 | the nine box functions, the storage spec, `MVM_p6opaque_box_keeps_value`, `MVM_p6opaque_get_bigint_offset` |
| `p6opaque/delegate.zig` | 210 | the fourteen delegate functions, `MVM_P6opaque_at_pos` |
| `p6opaque/table.zig` | 129 | the declaration and the table (`Repr(Source)`) |
| **Zig, the port** | **2683** | P6opaque.c without its hook and dump is about 2,430 lines |
| `src/zig/moar.zig` | +10 | `allocZeroed` |
| `src/zig/root.zig` | +1 | the import |
| `src/zig/6model/test/p6opaque_test.zig` | 3982 (was 2705; +2437 -1160) | the tests |
| `src/zig/6model/repr_test.zig` | +3 -2 | its header |

- **The NULL table** is in the header of `src/zig/6model/reprs/P6opaque.zig`, section "Where the REPR data
  is NULL": one row per field, one column for compose and one for the reader, then the exchange (which
  changes no field: it swaps the `REPR_data` pointers, so a type's block is whichever maker's it now
  holds), what `p6opaque_layout_differs` reads without a test, and which function goes by which NULL. It
  was written from P6opaque.c and serialization.c before the code, and the twin tests compare the NULL-ness
  of every pointer field after compose and after the reader.
- **NULL REPR data (R7).** A check with the C's answer where the C has one: `initialize`, `gc_mark`,
  `gc_free`, `gc_mark_repr_data`, `gc_free_repr_data`, `get_attribute`, `bind_attribute`,
  `is_attribute_initialized`, `attribute_as_atomic`, `hint_for`, `get_storage_spec`,
  `serialize_repr_data`, `serialize`, `change_type` (the new type), the two `attr_offset` functions,
  `box_keeps_value`, `get_bigint_offset`. An unwrap with the panic `P6opaque <function>: no REPR data`
  where the C dereferences: `copy_to`, the eight box functions and `get_boxed_ref`, `deserialize`,
  `change_type` (the object's own type), the fourteen delegate functions, `MVM_p6opaque_offset_to_attr_idx`
  (`layout.requireReprData`, the C function's name in the message).
- **`gc_free_repr_data`** frees and does not clear `st->REPR_data` (R8); a twin test holds both sides to
  it.
- **Allocation.** One allocator line in the root (`moar.mvm_allocator`), reached by the directory's
  functions through `Source` as in the P6 family; `moar.allocZeroed` for the three kinds of block the C
  allocates with `MVM_calloc` (the REPR data block, compose's zeroed tables, a replaced body);
  `moar.freeAtSafepoint` for a replaced body that is replaced again. No `MVM_malloc`, `MVM_calloc`,
  `MVM_realloc` or `MVM_free` call under `src/zig/6model/reprs/`.
- **The shared step.** `layout.Cursor.place` is the align-and-advance of compose's two passes,
  `deserialize_stable_size`, and the reader's first pass and derived layout; each site keeps its own
  checks and messages.
- **Messages.** Every format string is the C's; `p6opaque-errors` (132 lines) and the older tests'
  refusals in children are identical on the two sides.
- **Exports.** `MVMP6opaque_initialize` and the six functions of P6opaque.h 137-144 through
  `shared.exportSymbols`, each checked at comptime against translate-c's extern of its name.

### Step 3: the held-back line and the builds

The line `src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c` is in `[zig-reprs]` of
`build/sources.list` in the working tree and in no commit. `git -C <MoarVM> diff --stat` after the last
commit of the task shows `build/sources.list | 1 +` and nothing else.

The tree as committed, without the line, was checked on its own before the commits (the line taken out of
the working tree, `zig build unit-test --summary all` with the default selection, the line put back):
93/93 steps, 399 of 411 tests passed and 12 skipped, repr-test 221 of 221, and the same with
`-Doptimize=safe -Dstrip=false`.

`po-raw/builds.tsv` had four rows of this task when this was written; the fix wave added two (12:04 and 12:05,
0e7b92710, section 7). The two of 2026-12-14 10:58 name 7c7a5a710 and were
development builds of the uncommitted port; the two of 11:24 and 11:25 are the builds at 5ee2908fd + the
held-back line that everything below was measured on. The first boot of the head was clean; no debug
build was needed.

### Step 4: verification

All at 5ee2908fd + the held-back line (`port-5ee2908fd/verify.log` has the times).

`po-raw/unit.sh`, each selection built into a fresh cache directory so that no root is reported as cached
(`PO_UNIT_CACHE_DIR`):

| Selection | Fast | Safe (`-Doptimize=safe -Dstrip=false`) |
|---|---|---|
| `false` | exit 0; 616 of 632 passed, 16 skipped; repr-test 221/221 | exit 0; 616 of 632, 16 skipped; repr-test 221/221 |
| `VMArray,P6int,P6num,P6str` (control) | exit 0; 399 of 411, 12 skipped; repr-test 221/221 | exit 0; 399 of 411, 12 skipped; repr-test 221/221 |
| `VMArray,P6int,P6num,P6str,P6opaque` (head) | exit 0; 399 of 411, 12 skipped; repr-test 221/221 | exit 0; 399 of 411, 12 skipped; repr-test 221/221 |
| `P6opaque` | exit 0; 399 of 411, 12 skipped; repr-test 221/221 | exit 0; 399 of 411, 12 skipped; repr-test 221/221 |

(The first selection of a fresh cache also runs the roots that do not depend on the selection, hence 632;
the later ones find those cached. The skips are the other roots', none in repr-test.) No log of the eight
has the word "panic".

One panic was met on the way and fixed, in the tests and not in the port: the older helper
`expectSameReprData` sliced `auto_viv_values`, `attribute_offsets` and a class's `slots` of REPR data that
has them NULL (compose without attributes, a row without auto-vivification values), which the twin cases
reach and the older cases did not. A safe build panicked there with "attempt to use null value". The
helper now reads entry by entry and only tables both sides have (in f31c3b2bc).

`diff.sh --settings=nospesh --base=po-c-base --head=po-o-base`, 3 runs a side:

| Set | Exit | Lines compared |
|---|---|---|
| `--programs=p6opaque` | 0, identical, cross-read identical | attrs 1520, autoviv 63, box 719, mixin 34, serial 52, errors 132 |
| `--programs=all` | 0, identical, cross-read identical | diff-nqp 11128, diff-raku 2497, serial 205, devirt 10, p6int 2684, p6num 551, p6str 195, p6-raku 956, p6-serial 178 |

The run outputs are kept as checksums (`diff-*/sha256.txt`; every stderr file is empty) with `diff.sh`'s
log, `libmoar.log` and `load.log`. The six P6opaque outputs also have the checksums of the C baseline's
recorded outputs at f95602a80 (`po-raw/base-review/p6opaque-*.out`, six files, each checksum found six times
in `diff-p6opaque/sha256.txt`): the head prints what the C reference printed when the baseline was taken.

nqp `make test` under po-o-base (`maketest-driver.sh`, the probe names po-o-base's `libmoar.so`):
`Files=150, Tests=13746, Result: PASS`.

## 3. What `repr.zig` needed

Nothing. The declaration uses what the builder had: function-valued slots, pointer-valued slots (the four
`&c.MVM_REPR_DEFAULT_*_NO_MULTIDIM`), a slot declared `null` (`ass_funcs.get_value_storage_spec`, where
the builder would fill in a default), nested tables, and slots left undeclared (`spesh`, `gc_cleanup`,
`unmanaged_size`, `describe_refs`: NULL; the five `pos_funcs` after `set_dimensions`: the defaults).
`repr.zig` is unchanged.

## 4. Built differently from the spec

1. **The declaration and the table are in `p6opaque/table.zig`, not in the root file** (spec 3.2, item 20
   of the file list). A test cannot import a REPR's root file, whose exported symbols the linked library
   defines too, and the table test and every twin test need the table that ships, not a copy of its
   declaration. So `table.zig` has `Repr(Source)` with `declaration` and `table`, as `p6/int.zig` has for
   P6int; the root keeps the allocator line, `Source`, `initialize` and the exports, and takes
   `&Repr(Source).table`. Consequence for Task 5: the `spesh` slot is set in `table.zig`.
2. **The name lookup (`try_get_slot`) is in `layout.zig`, not `attrs.zig`** (spec 3.2). It walks the name
   map with the sentinel walker, and `attrs.zig` is not its only caller's file: the hook will call it too
   (spec 3.9), and a file of the directory should not import `attrs.zig` for it.
3. **The root header also states the sentinels and the owners** (b28bfe3db, after the measured commit):
   item 20 asks for the interface contracts there; the sentinels were in `layout.zig`'s header only. The
   commit changes a comment and no code; `zig build unit-test -Dzig-reprs=P6opaque` passes on it
   (399 of 411, 12 skipped) and `zig fmt --check` is clean. The prefixes were not rebuilt for it.

Nothing else differs: no `spesh.zig` and no `dump.zig` in this task, as planned.

## 5. The standing rule: defects of the fixed C found while porting

None. Nothing in P6opaque.c of f95602a80 was found to be wrong, and nothing was left out or changed in
the port on that ground.

One observation for the author's eyes, which no REPR of the tree reaches today:
`deserialize_stable_size` lays a type out from `sizeof(MVMP6opaque)` (32), and compose and the REPR-data
reader from `sizeof(MVMP6opaqueBody)` (8), adding the header afterwards. The two give the same size for
every alignment that divides 24, so for 1, 2, 4 and 8, which is every alignment an inlined storage spec
of the tree reports (P6int 1 to 8, P6num 4 or 8, with 8 for a long double too, P6str, P6bigint and
NativeCall 8). Nothing bounds a spec's `align`, though, and a flattened type can report 16. Then the two
disagree, whatever else the type has. The example: one attribute of 16 bytes aligned to 16.

- compose and the reader: the cursor goes from 8 to 16, the attribute ends at 32, and the size is
  32 + (32 - 8) = **56**;
- `deserialize_stable_size`: 32 is aligned already, the attribute ends at 48, and the size is **48**.

So the stub of such a type gets 48 bytes, and the reader refuses the type's row with its own check
("P6opaque's layout needs an object of 56 bytes and the type's size is 48."): the type can be composed and
written and not loaded again. And neither layout aligns the attribute in memory: compose's is relative to
the body, so the attribute lies at offset 16 of the body, which is offset 24 + 16 = **40** of the object,
not a multiple of 16 (and an object's own address is aligned to 8 only). The port keeps the two starting
points as they are (`Cursor.at_instance_start`, `Cursor.at_body_start`); whether this is a defect of the
C is the author's ruling. **Ruled R33**: not a bug (no alignment above 8 exists), recorded only; the Zig keeps
both starts (spec rulings table, Errata E6).

## 6. State at hand-back

(As of the fix wave, section 7.)

- MoarVM `zig-p6opaque` at 0e7b92710 plus the traces pointer commit after it; nothing pushed, nothing
  merged.
- The held-back line: in the working tree of `build/sources.list`, in no commit.
- Prefixes `po-c-base` and `po-o-base` are at 0e7b92710 + the held-back line.
- Task 4 is complete; Task 5 (the hook) starts from `p6opaque/table.zig`'s undeclared `spesh` slot.

## 7. Fix wave after the review

The review of Task 4 (read-only) found nothing Critical and nothing Important; its seven Minors and one
note are taken here. Three commits on 91a218700, then everything of Step 4 again.

| Item | What | Where |
|---|---|---|
| M1 | The NULL table said "never NULL" for the reader's `attribute_offsets` and `gc_obj_mark_offsets`. They are allocated with the three slot lists after the reader's table checks (P6opaque.c 1586-1590, the checks at 1539-1583), so a row those checks refuse has its block freed with all five NULL. One note in the table for the five. | abbf7a87e, `P6opaque.zig` header |
| M2 | Nothing held the library side of the twin tests to the selection: the table test accepted the linked table as the C's or as the Zig one. It now expects the linked table to dump as the C's exactly when the build's selection does not name P6opaque. **Plumbing added:** the repr-test root could not see the selection, so `build.zig` puts `zig_reprs` (the names `-Dzig-reprs` selected, as the library's root gets them) into the options module the test roots already import as `zig_options`; three lines. A side effect: the other roots that import that module (hash-str-test, gc-test, the stats roots) are rebuilt per selection, so `unit.sh` no longer reports them as cached after the first selection. | 0e7b92710, `build.zig`, `p6opaque_test.zig` |
| M3 | Twin cases for the narrow natives: five cases (17 now) with P6ints of 16 and 32 bits, unsigned ones of 8, 16 and 32 bits and a P6num of 32 bits, as attributes between wider ones over two classes and as box targets (int16 after a byte; int32 with uint8; uint16; uint32 with num32), bound with values that fit and values that do not. They run through every twin test: compose, the row, the attribute, box and copy transcripts, the collection. | 0e7b92710, `p6opaque_test.zig` |
| M4 | Section 5 rewritten: a flattened type can report an alignment of 16, the example (56 by compose, 48 by `deserialize_stable_size`), and the attribute at object offset 40. | this file |
| M5 | The deferred note below. | this file |
| M6 | compose's four duplicate-box-target arms are one unrolled loop over `layout.box_slot_kinds`, the table the reader's checks use too (it was `serial.zig`'s); the same messages in the same order, each still its own format string. | 3e08f1f5d, `layout.zig`, `compose.zig`, `serial.zig` |
| M7 | Section 2's wording of the row test corrected: the two rows are asserted byte-identical and each side reads its own. | this file |

**Deferred, for the Zig-allocator campaign (M5).** `layout.allocZeroed` (`p6opaque/layout.zig`) allocates
through `moar.allocZeroed`, which is `MVM_calloc`, and does not go through `Source`; `Blocks(Source).free`
and `freeReprData` free every block, the zeroed ones too, through `Source`'s allocator. That is correct
only because `Source` is the VM's allocator (`moar.mvm_allocator`), which frees with `MVM_free`. The same
holds for a replaced body: `body.allocateReplacedBody` allocates it with `moar.allocZeroed`, `gc_free`
frees it through `Source`, and `moar.freeAtSafepoint` frees an earlier one with the VM's free. An
allocator of another kind behind `Source` would free blocks it did not allocate. Before one is tried, the
zeroed allocations have to go through `Source` too (an `alloc` followed by `@memset`, or a zeroing entry
on `Source`), and the exchange in serialization.c and `MVM_free_at_safepoint` have to free with the same
allocator.

**Noted: the port is 64-bit only at compile time.** `layout.zig`'s comptime block asserts
`pointer_alignment == 8 and pointer_bits == 64`, beside the struct layouts it asserts. The C compiles for
a 32-bit target and the Zig port does not: its arithmetic was written and tested for 8-byte references
only. A 32-bit build of the port needs that assertion lifted and the layout tests run there.

### Results at 0e7b92710 + the held-back line

Both prefixes were rebuilt (M6 changes library code): `po-raw/builds.tsv`, rows of 2026-12-14 12:04 and
12:05. Raw: `po-raw/port-0e7b92710/`.

| Check | Result |
|---|---|
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 616 of 632 passed, 16 skipped; repr-test 221 of 221 |
| the same with `-Doptimize=safe -Dstrip=false` | exit 0; in each 616 of 632 passed, 16 skipped; repr-test 221 of 221; no "panic" in any of the eight logs |
| M2's assertion | holds in all four selections: the linked table is the C's in `false` and in the control, the Zig one in the two selections with P6opaque |
| boot under po-o-base (and po-c-base) | 42, exit 0 |
| exported dynamic symbols | equal, 3049 names each |
| `diff.sh --settings=nospesh --programs=p6opaque` | exit 0, identical, cross-read identical (1520, 63, 719, 34, 52, 132 lines); the six checksums are still those of the C baseline's outputs |
| `diff.sh --settings=nospesh --programs=all` | exit 0, identical, cross-read identical |
| nqp `make test` under po-o-base | PASS, Files=150, Tests=13746 |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean |

repr-test still has 221 tests: the wave adds cases to the twin tests and an assertion to the table test,
no test.

Lines after the wave: the port 2684 (`P6opaque.zig` 183, `layout.zig` 336, `compose.zig` 406, `serial.zig`
538, the others as in section 2); `p6opaque_test.zig` 4095; `build.zig` +3.
