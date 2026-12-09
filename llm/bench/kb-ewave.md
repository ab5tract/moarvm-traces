# The other known bugs: the E wave (the owner's rulings E1 to E4 of 2026-12-09)

```
Date:      2026-12-09
Branch:    zig-known-bugs (MoarVM), from 240095695 (code; "the tip" below; later commits moved only traces)
Rulings:   "E1-E4: yes" (2026-12-09): E1 = Q1 and E2 = Q2 of kb-repossession-part2.md section 9;
           E3 = Q1 of kb-p6opaque.md section 6; E4 = Q3 of kb-p6opaque.md 10.8
Register:  cfix-open-bugs.md: OB72 and OB82 (fixed here; notes in section 9, the register is not edited)
Commits:   542683e4d  A demand of an empty slot of a context without a reader throws          (E1, OB72)
           3a656277e  Every exception that leaves the serialization reader removes it         (E2)
           1002953da  P6opaque: a class's number of names out of range has a text of its own   (E3)
           ab8bcec29  P6opaque: compose refuses a flattened type with an alignment of 0        (E4, OB82)
Builds:    <MoarVM>/.superpowers/pb/  kbe-c4 (-Dzig-reprs=false), kbe-zz (the default),
           kbe-a4 (-Dzig-reprs=false -Dasan=true), all three at ab8bcec29 (builds.tsv; 0 warnings)
Raw files: kb-ewave-raw/  rows.sh and rows/ (the rows and their comparisons), unit/ (the unit stage at
           ab8bcec29), unit-dev/ (the runs that show each test failing first), suites/ (nqp's suite)
```

Marks: **[ran]** was run, with the file that holds the output; **[read]** is from reading the code. "Decided
by me" marks a choice the rulings did not make.

## 1. In short

- **E1 (OB72)**: the three demands throw for an empty slot of a context that has no reader, with the
  ruled texts, after releasing the context's mutex. Six rows that ended in a segmentation fault (139) on
  the tip now throw the new exception [ran].
- **E2**: the unwinder of Task 2's second part removes the reader of every entry an exception leaves, as
  `fail_deserialize` does, with one function for the frees (`free_reader`). A load or a demand that
  throws in any function is refused whole; later lookups of the context's empty slots meet E1's
  exception. Two rows that read on after a REPR's throw now meet it [ran].
- **E3**: the class's number of names out of range is refused with "Serialization error: P6opaque's
  number of attributes of a class out of range (%PRId64)." The `name-count` rows change their message
  [ran].
- **E4 (OB82)**: `compose`'s first pass refuses a flattened type whose storage spec has an alignment of 0,
  with "While composing %s: The type of attribute %PRId64 has a storage spec with an alignment of 0".
  Unit test only (no REPR reports such a spec) [ran].
- Every other row is as at the tip, but `big: 4200 ...` on `kbe-zz` with the specialiser, which dies
  (139, as before) one line earlier: OB63's known variation (section 7).
- Unit tests: section 6. nqp's suite on `kbe-zz`: section 8.

## 2. E1 (OB72): a demand of an empty slot without a reader

**What changed** (`src/6model/serialization.c`, 542683e4d). A new `throw_empty_slot_without_reader`
throws "No %s at index %PRId64 of serialization context '%s': the slot is empty and the context has no
reader (a load of it failed, or nothing was stored there)" with "object", "STable" or "code object",
which gives the three ruled texts word for word. In the three demands, after the mutex is taken:

- `MVM_serialization_demand_object` and `_stable`: the slot is checked as before (`root_objects[idx]`,
  `root_stables[idx]`, returned when filled); then the reader is read, and when there is none the mutex
  is released and the exception thrown, before `enter_reader`.
- `MVM_serialization_demand_code`: its slot check read through the reader (`sr->codes_list`). Without a
  reader it looks in the context's own list (`sc->body->root_codes`, which is the same list as
  `sr->codes_list` while there is a reader: `MVM_sc_set_code_list` at the start of
  `MVM_serialization_deserialize`), returns the code object when the slot holds one, and otherwise
  releases the mutex and throws. **Decided by me**: the check is guarded by the list's length, and the
  list is a VMArray, so nothing under the mutex can throw.

**The context's name (decided by me).** `%s` is the description, as in `sc.c`'s version-skew texts. A
context the program made with `nqp::createsc` has no description, and the encode of a null string
throws "chars requires a concrete string, but got null" (section 9, OB140 candidate), so the context is
named by its handle when the description is null or not concrete. The `fresh` row shows the handle.

**Callers that reach a demand with a null reader** [read]: `MVM_sc_get_object` (`src/6model/sc.c`
216-222), `MVM_sc_get_stable` (289-292) and `MVM_sc_get_code` (348-357) send an empty slot to the demand
(with no reader `sc_working` is false, so only an empty slot); `MVM_sc_disclaim` (`sc.c` 429) calls
`MVM_serialization_demand_code` for every null code slot. Inside `serialization.c` the demands are
called only with a reader (`!MVM_SERIALIZATION_LAZY` branch of `MVM_serialization_deserialize`). No
Zig code calls a demand (`grep -rn demand_ src/zig`: two comments and a test comment).

**Test** (`src/zig/6model/test/serialization_demand_test.zig`, new, in the `repr-test` root): in a
forked child, a context without a reader holds something in slot 2 (object, STable, or code); slot 2 is
looked up (returned), then slot 1; each of the three kinds with and without a description: six rows,
each expecting the exact message and "locks held 0" at exit. Failing first [ran,
`kb-ewave-raw/unit-dev/unit-e1-without.log`]: with the change taken out of the tree, `repr-test` 159
pass, 1 fail, the child of row 0 dying of SIGSEGV; with it, 160 pass (`unit-e1.log`).

## 3. E2: every exception that leaves the reader removes it

**What changed** (3a656277e):

- `free_reader(reader)` frees what `fail_deserialize` freed: the data when `data_needs_free`, the
  `contexts` array, `root.dependent_scs`, both work lists' index arrays, the reader. `fail_deserialize`
  clears `reader->root.sc->body->sr` as before and calls it.
- `MVM_serialization_unwind_reader_entries`, for each entry innermost first: the allocation count and the
  cleared `param_intern_st_lookup` entry are put back as before; then, if the context's reader is still
  the entry's reader (`sc_body->sr && sc_body->sr == entry->reader`), `sc_body->sr` is cleared and
  `free_reader` called; then the mutex of a demand is released, after the removal, so a demand that
  waited for it sees no reader and throws E1's exception.
- The entry record (`MVMSerializationReaderEntry`) loses `saved_working` and the three saved read-position
  pointers: nothing reads a removed reader, so they were dead. `enter_reader` no longer fills them. The
  comments of the record, `enter_reader`, the unwinder, `fail_deserialize` and `threadcontext.h`'s field
  say what is done now.

**No double free, for each of the four entries** [read]:

| entry | the throw comes from `fail_deserialize` | the throw comes from any other function |
|---|---|---|
| `MVM_serialization_deserialize` (no mutex) | `fail_deserialize` cleared `sr` and freed the reader before the throw; the unwinder finds `sc_body->sr == NULL` and leaves it | the unwinder clears `sr` and frees it |
| `MVM_serialization_demand_object` / `_stable` / `_code` (mutex held) | the same; the mutex is released | the same; freed, then the mutex released |

The comparison never dereferences `entry->reader`, only compares the pointer with the context's, which
is null once anyone removed it. Two entries of one reader (a demand of the same context inside its load,
or a demand nested in a demand of that context) are removed once: the inner one removes it, the outer
finds `sr` null. The freed block cannot come back as the context's reader between the removal and the
outer entry's check: the unwinder allocates nothing, and between `fail_deserialize`'s free and the
unwinder only the exception's own allocations run, none of which stores a reader. A demand that threw
E1's exception made no entry (it throws before `enter_reader`). The unit test has three entries of two
readers, the innermost a second entry of the outer reader.

**What stays in the context after a removal** (as after `fail_deserialize`, which the ruling asks to
match): the stubs and half-read objects and STables the reader had put into slots stay there, so a
lookup of such a slot returns the stub, not the exception. The load's later steps (repossessions not
reached, the work loop, the clearing of the compilation unit's `serialized` pointer) do not run.

**Which exceptions remove the reader now** [read]:

- **Every exception thrown by C code inside an entry.** C code throws only through
  `MVM_exception_throw_adhoc_free_va` (the `MVM_exception_throw_adhoc*` family and `fail_deserialize`), and
  its `longjmp` is the only one in `src/` (`grep -rn longjmp src`: `src/core/exceptions.c` 1024, the rest
  are comments); the unwinder is called just before it. That covers the reader's own refusals, every REPR
  and container-spec function the reader calls (`deserialize`, `deserialize_repr_data`,
  `deserialize_stable_size`, `post_deserialize`, `set_container_spec`, ...; the Zig REPRs' functions too,
  which throw through the same C function), `MVM_sc_get_*` (version skew, and now E1's exception from a
  nested demand of another context), `MVM_cu_string`, and the rest of `kb-repossession-part2.md` section 5.
- **`MVM_exception_throwobj`, `_throwcat`, `_throwpayload`, `_die`** (an exception object, or a Raku
  exception thrown by code): called only by the interpreter's ops and the JIT (`src/core/interp.c`
  1288-1334, 4943-4951; `src/jit/graph.c` 144-152). They do not leave C frames: they set the interpreter
  up to run the handler and return. They reach the reader only if the reader runs bytecode, which it does
  through `MVM_interp_run_nested` only, and that sets the list of entries aside. The reader runs no code
  today: `post_deserialize` and the other hooks it calls are C functions of the REPRs and container
  specs, and it calls no method of a type. So no such exception leaves the reader today.
- **Not removing the reader, and why**: (1) a panic or an oops (the process ends); an exception on the
  specialiser's or the event loop's thread is treated as an oops (`exceptions.c` 946-957), the process
  ends too. (2) An exception thrown inside a nested runloop and caught there does not leave the reader:
  the entries below the runloop are set aside, as they should be. (3) If the reader ever ran code through
  `MVM_interp_run_nested`, a throw from `initial_invoke` before the nested runloop's `setjmp` would jump
  to the outer runloop with the list still set aside, and the entries below would be neither unwound nor
  removed (the reviewer's m3 of part 2, `kb-repossession-part2.md` 13; no path today, not changed).

**The four entries after the change** [ran, unless marked]:

| entry | a throw inside it, then | shown by |
|---|---|---|
| the load | the reader is gone; the context's empty slots throw E1 | row `load: a REPR's throw inside the load, then the context's slots`; the refusal rows `... then the context's slots` |
| a demand of an object | the reader is gone, the mutex free; another class of the context throws E1, on this thread (caught) and on a second (not caught: exit 1) | rows `demand: a REPR's throw inside a demand` (the throw is in a demand of the STable inside the demand of the type object), `demand: the reader's own refusal inside a demand` |
| a demand of an STable | as the object's | the same rows, inner entry; the unit test's middle and inner entries |
| a demand of a code object | the same code path in the unwinder | [read]; no row throws inside a code demand |

**Test** (`src/zig/6model/test/serialization_unwind_test.zig`, rewritten): "entries one inside the
other: the readers are removed once each, the rest is put back": a load of context A (no mutex), inside
it a demand of an STable of context B (B's mutex, a cleared lookup entry), inside that a demand of an
STable of A (A's mutex, a cleared lookup entry, the count raised once more than the entries raise it).
The readers are `MVM_calloc`ed with both work lists `MVM_malloc`ed, as the reader's own. After the
unwinder: no entry, the count back, both lookups back, both contexts' readers null, the VM allocator's
live bytes (mimalloc's heap walk, `p6opaque_test.zig`'s `liveAllocatedBytes`, now `pub`) equal to what
they were before the readers were made (skipped without mimalloc), both mutexes free. "a reader that a
failed deserialization took off its context is not touched": a stack reader, so a write or a free of it
would show. "without an entry the unwinder changes nothing": unchanged. Failing first [ran,
`unit-dev/unit-e2-without.log`]: with the new test and the unwinder of the tip, `repr-test` 159 pass, 1
fail (the first test); with the change 160 pass (`unit-dev/unit-e2.log`).

**Zig** [read]. The Zig REPRs' `deserialize*` functions (`src/zig/6model/reprs/p6/shared.zig`,
`vmarray/serial.zig`) take the reader as an argument and use it for the call only (the
`MVM_serialization_read_*` functions and `MVM_serialization_force_stable`); none keeps it or calls a
demand. The collector (`src/zig/gc/`) does not mark the reader: the context's reader is marked by
SCRef's `gc_mark`, which is C and looks at `sc->body->sr`, null after the removal, and the entry records
hold no collectable. What can be left after a removal, an STable stubbed without REPR data, is what
`fail_deserialize` left before; the Zig VMArray already handles such an STable's objects
(`vmarray/storage.zig` `derefReprData` and its test). Nothing in Zig relies on the reader staying after a
throw.

## 4. E3: a class's number of names out of range

**What changed** (1002953da): `deserialize_repr_data`'s first pass (`src/6model/reprs/P6opaque.c` 1361-1364
at ab8bcec29) refuses a class's number of names that is negative or larger than the type's number of attributes
with "Serialization error: P6opaque's number of attributes of a class out of range (%PRId64)." The other
two uses of "number of attributes out of range" (the type's count, in `deserialize_stable_size` and the
first pass) are unchanged.

**Test**: the three `written_name_count` rows of "the reader refuses a row beyond the limits of a layout"
(`p6opaque_test.zig`) expect the new text. Failing first [ran, `unit-dev/unit-e3e4-without.log`, the
tests of E3 and E4 together on the C of 3a656277e]: that test failed at row 15 (the old text, exit 1).
The commit 1002953da itself was not built and run alone: the tree run passed with E3 and E4 together
(`unit-dev/unit-e4.log`).

## 5. E4 (OB82): an alignment of 0 in compose

**What changed** (ab8bcec29): in `compose`'s first pass, where the spec of a flattened type is read
(`spec->inlineable == MVM_STORAGE_SPEC_INLINED`), an alignment of 0 throws "While composing %s: The type
of attribute %PRId64 has a storage spec with an alignment of 0" with the type's debug name and
`cur_slot`, the number the "Duplicate box_target" messages use. The first pass allocates nothing, so
nothing is left behind. The second pass's matching place has a comment that the first pass refused 0.

**Test** (`p6opaque_test.zig`, "compose refuses a flattened type whose storage spec has an alignment of
0"): in a child, a type `Composed` of a class with a reference attribute and an attribute of a P6int
type whose STable is given a copy of P6int's table with another `get_storage_spec` (the trick of
`e8c4fe554`'s reader test; its setup is one function now, `typeWithoutAlignment`, used by both tests),
and a parent class whose attribute takes slot 0: expects the message with attribute 2 and "state: no
REPR data". Failing first [ran, `unit-dev/unit-e3e4-without.log`]: the child died of SIGFPE.

## 6. Unit tests [ran]

During development, default selection only (`unit-dev/`): see sections 2 to 5.

At ab8bcec29, `pb-evidence-raw/task7/unit.sh` (three selections, `zig fmt --check`), `kb-ewave-raw/unit/`:

| selection | exit | tests | `repr-test` | at the tip (`kb-p6opaque-raw/tip/unit/`) |
|---|---|---|---|---|
| default | 0 | 339 of 351 passed, 12 skipped | 161 of 161 | 337 of 349, `repr-test` 159 of 159 |
| `-Dzig-reprs=VMArray` | 0 | 339 of 351 passed, 12 skipped | 161 of 161 | the same as default |
| `-Dzig-reprs=false` | 0 | 339 of 351 passed, 12 skipped | 161 of 161 | the same as default |

`zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0. Two tests more than the tip: the new
`serialization_demand_test.zig` test (E1) and E4's compose test; the unwinder's tests are three as before
(one rewritten), E3 changed rows of an existing test. The `shim-test` root: 13 of 13 in each.

## 7. The rows, before and after [ran]

`kb-ewave-raw/rows.sh` (kept beside the outputs): KB2 `run.sh` and `run-part2.sh`, KB3 `run.sh`, on
`kbe-c4` and `kbe-zz`, and with `ASAN_OPTIONS=detect_leaks=0:...` on `kbe-a4` (the part-2 rows and KB3 also
in a leak pass, `detect_leaks=1`), specialiser on and off; each compared with the tip's kept outputs
`kb-p6opaque-raw/tip/rows/*.summary.tsv` (the `kb5-*` builds at 240095695) by `compare-rows.py`
(`rows/compare-*.txt`):

| rows | pairs compared | the same | changed |
|---|---|---|---|
| KB2 `run.sh`, `kbe-c4` `kbe-zz` | 324 | 324 | 0 |
| KB2 `run.sh`, `kbe-a4` | 162 | 162 | 0 |
| KB2 `run-part2.sh`, `kbe-c4` `kbe-zz` | 52 | 28 | 24: six cases, below |
| KB2 `run-part2.sh`, `kbe-a4`, plain and leak | 52 | 28 | 24: the same six cases and their `leak` forms |
| KB3 `run.sh`, `kbe-c4` `kbe-zz` | 258 | 249 | 9: the two `name-count` cases (8), `big: 4200` (1) |
| KB3 `run.sh`, `kbe-a4`, plain and leak | 157 | 149 | 8: the two `name-count` cases and their `leak` forms |

The changed cases, each in every (prefix, setting) pair it runs in, one output across them; the long
lines are cut after the part that changes (the full lines are in `rows/compare-*.txt`):

| case | fix | before (tip) | after |
|---|---|---|---|
| `fresh: an empty slot of a context that was never read` | E1 | exit 139 (ASan: exit 66, `SEGV ... in enter_reader`): `slots: 4 \| slot 3: the object` | exit 0: `... \| slot 1: caught: No object at index 1 of serialization context 'kbp2-a-context-that-was-never-read': the slot is empty and the context has no reader (a load of it failed, or nothing was stored there) \| end` |
| `load: the reader refuses a damaged row, then the context's slots` | E1 | exit 139 (ASan 66, `SEGV ... in enter_reader`) after `survived gc` | exit 1: `... \| survived gc \| No object at index 0 of serialization context 'KBP2LoadB.nqp': the slot is empty and ...` (the program's loop over the slots has no `try`) |
| `load: the reader refuses another layout, then the context's slots` | E1 | the same 139 / 66 | the same exit 1 and text |
| `demand: the reader's own refusal inside a demand` | E1 | exit 139 (ASan 66) after `caught: Invalid dependencies table index encountered (index 24) \| after : locks held 0, ...: some` | exit 1: `... \| thing: caught: No object at index 5 of serialization context 'KBP2LazyB.nqp \| Unhandled exception: No object at index 8 of serialization context 'KBP2LazyB.nqp': the slot is empty and ...` (the second thread's lookup is not caught, and its exception ends the process) |
| `demand: a REPR's throw inside a demand` | E2 | exit 0: `caught: MVMP6int: Unsupported int size (3bit) \| after : locks held 0, ... some \| thing: seven \| the second thread: other: other \| another unit: good \| end ...` | exit 1: `caught: MVMP6int: Unsupported int size (3bit) \| after : locks held 0, ... some \| thing: caught: No object at index 5 ... \| Unhandled exception: No object at index 8 ...` |
| `load: a REPR's throw inside the load, then the context's slots` | E2 | exit 0: `... \| the context of the failed load: 36 object slots asked for, 1 class meta-objects, 1 of them read: KBP2LoadThing \| end` | exit 1: `... \| survived gc \| No object at index 0 of serialization context 'KBP2LoadB.nqp': the slot is empty and ...` |
| `throw: a new STable, damage name-count` | E3 | exit 0: `caught: Serialization error: P6opaque's number of attributes out of range (126). \| end` | exit 0: `caught: Serialization error: P6opaque's number of attributes of a class out of range (126). \| end` |
| `throw: a repossessed STable, damage name-count` | E3 | exit 0: `before: 41 + 1 = 42 \| caught: ... number of attributes out of range (126). \| end` | exit 0: `... number of attributes of a class out of range (126). \| end` |
| `big: 4200 object attributes, slot 4150 probed` (`kbe-zz`, specialiser on; 1 of 4 pairs) | none | exit 139 after three lines | exit 139 after two lines |

The last row is OB63 (the JIT reads the 16-bit offset as signed), not this wave: at the tip itself the
same row died after two lines on `kbt-c4` and after three on `kb5-c4` and `kbt-zz` (`kb-p6opaque.md`
3.2, 10.6, 11).

No row of the leak passes reports a block. The one sanitizer report in the AddressSanitizer rows is
`big: 4200` (OB63, exit 66), as at the tip on `kb5-a4` and `kb5-az`. The two E2 rows show the ruling: a load that throws in a REPR's
function, then a lookup, meets E1's exception (the brief's E2 row); no new row was needed. The exit
statuses 1 of five rows come from the programs, which do not catch the lookups that now throw.

`run-part2.sh`'s notes (its header) say what the `demand`, `load` and `fresh` rows show since E1 and E2,
and what they showed before. The programs and the script's commands are unchanged; KB3's `run.sh` is
unchanged (it records the message, it expects none).

## 8. nqp's suite on kbe-zz [ran]

`pb-maketest-driver.sh` with `nqp:kbe-zz` (the `suites` stage's command; `kb-ewave-raw/suites/`): the probe
maps `kbe-zz`'s `libmoar.so`; `Files=150, Tests=13746`, `Result: PASS`, exit 0, 18 s. The per-file
verdicts (147 ok, 3 skipped) are identical to the base's (`pb-base-raw/suites/nqp-pb0-zz.list`) and to the
tip's (`kb-p6opaque-raw/tip/suites/nqp-kb5-zz.list`). None of the three new texts appears in the output.
Not run: Rakudo's suites, nqp's on the other builds (the evidence job's).

## 9. Notes for the register (not entered)

- **OB72**: fixed by 542683e4d (E1): the three demands throw "No object / STable / code object at index
  ... of serialization context '...': the slot is empty and the context has no reader (a load of it
  failed, or nothing was stored there)"; the four rows of `run-part2.sh` that exited 139 now throw.
- **OB82**: fixed by ab8bcec29 (E4): `compose` refuses an alignment of 0 in its first pass; unit test
  only.
- **OB81** [read; I am not sure, so it is a note, not a state]: its row says "closed if every throw
  removes the reader". After E2 every throw does; but the STable OB81 describes (stubbed with a size, no
  REPR data, left in the context's slot) is still left by a removal, as it was by `fail_deserialize`
  before, and a later unit can still repossess it. As I read it, E2 makes OB81's state reachable after
  any failed load rather than only after a throw that left the reader; it does not close it. The
  refusal in the exchange is the other fix the row names.
- **`kb-repossession-part2.md` N9** (a half-read index off the work list, never read again): moot, as
  its row says; the reader that could read on no longer exists after a throw.
  *Corrected after the review (2026-12-09, `kb-reviews.md` "The E wave", I1): not moot. `stub_object` puts
  the stub in the slot before the body is read; when the REPR's `deserialize` throws, the half-read object
  stays in the slot and, with no reader left, `MVM_sc_get_object` hands it back without an exception. E2
  removes only the "reads on later" part. Register OB78 says so.*
- **OB140 (candidate)**: `MVM_sc_get_object`, `_get_stable`, `_get_code` (`src/6model/sc.c` 224, 295,
  360): the version-skew texts encode the context's description, which is null for a context made by
  `nqp::createsc`; the encode throws "chars requires a concrete string, but got null" in their place.
  Ran on `kbe-c4`: `nqp::scgetobj` of index 5 of such a context with one slot is caught as "chars
  requires a concrete string, but got null". A wrong message, no crash. E1's text names such a context
  by its handle. Shared C.
- **OB141 (candidate)**: `MVM_sc_disclaim` (`src/6model/sc.c` 425) sets `root_codes` to null at its end,
  and a second `nqp::scdisclaim` of the same context calls `MVM_repr_elems` on it: a segmentation fault.
  Ran on `kbe-c4` and `kb5-c4` (the tip): exit 139 after "disclaimed once"; `kbe-a4`: AddressSanitizer
  `SEGV on unknown address 0x000000000010`, `#0 MVM_repr_elems reprconv.c`, `#1 MVM_sc_disclaim sc.c`.
  Not from this wave. Shared C.

## 10. Unsure

- **The handle for a context without a description** (section 2) is my choice; the ruling names the
  description. The texts are word for word otherwise.
- **The exit status 1 of the `demand` rows** comes from the second thread's lookup, which the program does
  not catch; an unhandled exception on a thread ends the process. That is what the program does with
  E1's exception, not a fault of the fix; a reviewer may prefer the program to catch it there. I did not
  change the programs, so the rows stay comparable.
- **A demand on another thread during a load** still finds its reader freed under it when the load
  throws, now for any throw instead of only for `fail_deserialize`'s. As before, a demand on another
  thread during a load is not supported (the unwinder's comment says so); the load's entry holds no
  mutex, and taking one in the unwinder could block the throwing thread.
- **The unwinder runs after `run_handler`**, as in part 2. If `run_handler` ever reached a demand of a
  context whose entry is open (it sets up the handler's frame and does not run it), that demand would
  still see the reader. I found no such path [read only].
- **The live-bytes check** of the unwinder test compares the VM allocator's bytes before the readers are
  made and after the unwinder; anything else the thread allocated in between would break the equality.
  Nothing does in the three runs (default, VMArray, none) and the development runs.
- **The commits on their own**: E1's tree was compiled and its unit tests run in the default selection
  before it was committed (`unit-dev/unit-e1.log`); E2's tree (but for one comment of `threadcontext.h`)
  was built as `kbe-c4` (the `builds.tsv` row of 07:55 names 542683e4d, the commit below it: the working
  tree held E2) and ran the part-2 rows once, by hand, with the outputs of section 7 (not kept); E3's
  commit was not built alone, its test ran with E4's test and C beside it. The other two selections and
  the AddressSanitizer build ran the final tree only.
- **Double free by a changed unwinder** (one that freed without comparing) is not something the unit test
  can show in a build without AddressSanitizer (mimalloc's release build does not check); the test shows
  the removal and the frees, and the AddressSanitizer rows run the part-2 cases on the real path.

## 11. Runs for the evidence job

From MoarVM at the commit that holds this record, with builds of ab8bcec29 (or the commit that moves the
traces pointer; the code is the same): `kbe-c4`, `kbe-zz`, `kbe-a4` exist; the evidence job's own set
(`-c3`, `-az`, a Debug build) as in `kb-repossession-raw/evidence-tip.sh` with the names changed:

- the rows stage of `evidence-tip.sh` on all its builds, compared with `kb-ewave-raw/rows/` where they
  overlap and with `kb-p6opaque-raw/tip/rows/` otherwise; expected: the changes of section 7 only;
  `run-raku.sh` (not run here), expected unchanged;
- Rakudo's `make test` on `-c4` and `-zz` and the Debug build, against the base's verdict lists; nqp's
  suite on `-c4` and the Debug build; nqp and Rakudo built and tested on `-az` (AddressSanitizer);
- the spectest A/B on the latest roast (E2 changes what a program sees after a load that throws: a
  precompiled file that fails to load and a `try` around `require` would now see the unit's lookups throw
  where they read on; Rakudo's `CompUnit::PrecompilationRepository` rethrows, so ordinary programs should
  not notice);
- `diff.sh --programs=all`, `-c4` against `-zz` and each against its `kb5-` twin;
- valgrind in the container on the 13 rows of `run-part2.sh` (the four rows that reported OB72's null read
  in `enter_reader` should report nothing now) and the two `name-count` rows of KB3;
- Rakudo's start, 60 runs, `kb5-zz` against the new `-zz` (the entry record is 32 bytes smaller, 48 instead of 80; the
  unwinder frees instead of storing, on the exception path only).

## 12. Files

- `src/6model/serialization.c`, `src/6model/serialization.h`, `src/core/threadcontext.h`,
  `src/6model/reprs/P6opaque.c`
- `src/zig/6model/test/serialization_demand_test.zig` (new), `serialization_unwind_test.zig`,
  `p6opaque_test.zig`, `src/zig/6model/repr_test.zig`
- traces: `kb-ewave.md` (this), `kb-ewave-raw/` (`rows.sh`, `rows/`, `unit/`, `unit-dev/`, `suites/`),
  `ob-repro/KB2-repossession/run-part2.sh` (notes only)


## 12. After the review (2026-12-09)

Accepted (`kb-reviews.md`, "The E wave, reviewed 2026-12-09"; traces `05c016f`). Follow-ups, not blocking:
m1 (another thread's `sc_working` can read a freed reader, now after any throw: free the reader with
`MVM_free_at_safepoint`, which also closes m2), m3 (a failure in one context inside a demand of another
removes the other's reader too: a consequence of the ruling, noted here), m5 (naming a context without a
description by its handle: put to the owner), m6 (OB142).

## 13. OB143: the removed reader freed at the next safe point (2026-12-09)

The follow-up of the review's m1 and m2 (`kb-reviews.md`, "The E wave, reviewed 2026-12-09"; register OB143).

**Commit** `7a6a9b1a3` "A removed serialization reader is freed at the next safe point (OB143)":
`src/6model/serialization.c`, `src/6model/serialization.h` (a comment of the entry record),
`src/zig/6model/test/serialization_unwind_test.zig`. `free_reader` takes the thread context and

- gives the reader's own block to `MVM_free_at_safepoint`; the blocks the reader owns (`data` when
  `data_needs_free`, `contexts`, `root.dependent_scs`, both work lists' index arrays) are freed at once,
  as before;
- sets `reader` to NULL in every entry of this thread's list (`tc->serialization_reader_entries`, the
  entries further out: the unwinder has already taken the current one off) that has this reader.

**Is the fix right** [read]:

- **What `MVM_free_at_safepoint` guarantees** (`src/core/alloc.h` 79-87, 109-120): the block is pushed on
  the instance's list by a CAS (with one `MVM_malloc` for the list entry: no collectable allocation, no
  safe point, no lock); `MVM_alloc_safepoint` frees the list, called only by the coordinator of a
  collection after the in-trays are settled (`src/gc/orchestrate.c` 192, `src/zig/gc/orchestrate.zig`
  373; every collection, nursery or full) and at instance destruction (`src/moar.c` 861). In a collection
  every thread is either stopped at a safe point inside the collection or marked blocked (outside VM
  code). It does not need the freeing thread to reach a safe point; it needs a collection, i.e. the
  next one any thread starts. Until then the block stays allocated (one reader per failed
  entry: the exception path only).
- **`sc_working`** (`sc.c` 199-202) loads `sc->body->sr`, then `sr->working`, with no safe point between
  (no allocation, no call). A thread that loaded the reader before the removal reads the count from a
  block that cannot have been freed: a collection cannot finish its free list while that thread is
  between the two loads, as it has not joined it. The read is of a removed reader (a stale count),
  which the callers treat as "working" or not: either answer then goes through the lookup's slow path or
  returns the slot's value, as before E2 for a context whose reader was freed.
- **From the unwinder inside `MVM_exception_throw_adhoc_free_va`** (`exceptions.c`, before the
  `longjmp`) and **from `fail_deserialize`** (before the throw): `MVM_free_at_safepoint` only mallocs and
  CASes; both are safe there. The spesh and event-loop threads do not reach either (an exception there
  is an oops, `exceptions.c` 946-957).
- **Which blocks need it.** The unlocked readers of a reader's fields, outside the entries into the
  reader [read: `grep -rn '\bsr\b\|->sr\b' src`]: `sc_working` (the struct's `working` only, any thread
  and the specialiser's); SCRef's `gc_mark`, `describe_refs` (heap snapshot) and `gc_free`
  (`SCRef.c` 89-108, 134-141, 212-225): inside a collection, and they reach a reader only through
  `sc->body->sr`, which is cleared before `free_reader` runs. The reader's arrays are read only by an
  entry into the reader (under the context's mutex for a demand, by the loading thread for a load); a
  demand on another thread during a load stays unsupported (the unwinder's comment), and the arrays are
  freed at once as before. So the struct only.
- **m2 (ABA).** The deferred free alone closes the unwinder's own case (an inner entry removes the
  reader, the outer compares in the same loop, no safe point between). It does not close the case where
  `fail_deserialize` freed the reader: between it and the unwinder `MVM_exception_throw_adhoc_free_va`
  allocates the exception and its message and runs `run_handler`, a safe point can come, the
  collection frees the block, and another thread's `MVM_serialization_deserialize` of the same context
  (OB76's misuse) could get it as its reader. Clearing the reader in the open entries that share it (the
  reviewer's second suggestion) closes that one too, whatever a collection does; both are in the commit.
  `entry->reader` is read only by the unwinder's comparison (`enter_reader` writes it).

**Test** [ran]. `serialization_unwind_test.zig`:

- "entries one inside the other ..." (changed): the queue of the boot is freed first
  (`MVM_alloc_safepoint`); after the unwinder the outer entry of A has no reader, each reader is in the
  instance's safe-point list once (`queuedForSafepoint`), and after `MVM_alloc_safepoint` the VM
  allocator's live bytes are what they were before the readers were made.
- "a removed reader is freed at the next collection, the blocks it owns at once" (new): a load and a
  demand of one reader (no mutex), the unwinder; then the outer entry has no reader, the reader is queued
  once, its work list is not, its `working` (set to 2) still reads 2, the live bytes are above what they
  were before the reader; after `MVM_gc_enter_from_allocator` the reader is no longer queued. Its bytes
  are not compared after the collection: on `-Dzig-reprs=false` the first version of the test found the
  collection's own blocks 10,624 bytes more (`ob143/unit-first/test-none.log`), so the byte comparison
  stays across `MVM_alloc_safepoint` alone, in the first test.

Failing first [ran]: the final test with the C of `3faa38759` (the commit before), default selection:
`repr-test` 160 pass, 2 fail, both tests above (`kb-ewave-raw/ob143/unit-dev/unit-ob143-without.log`;
`-first` is the same with the test's first version). What it shows is the deferral (queued once, outer
entry cleared), not the race itself: a read of a freed block shows only under AddressSanitizer, and the
race needs a second thread between two loads; the test reads `working` after the removal, which in the
old C is a read of freed memory (not reached there: the queue check fails first).

**Unit tests** [ran] (`pb-evidence-raw/task7/unit.sh`, `kb-ewave-raw/ob143/unit/`, at `7a6a9b1a3`):

| selection | exit | tests | `repr-test` | `shim-test` |
|---|---|---|---|---|
| default | 0 | 340 of 352 passed, 12 skipped | 162 of 162 | 13 of 13 |
| `-Dzig-reprs=VMArray` | 0 | 340 of 352 passed, 12 skipped | 162 of 162 | 13 of 13 |
| `-Dzig-reprs=false` | 0 | 340 of 352 passed, 12 skipped | 162 of 162 | 13 of 13 |

`zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0. One test more than section 6 (the new
one). `ob143/unit-first/` is the run of the test's first version (`-Dzig-reprs=false` failed on the
byte comparison after the collection, above).

**Rows** [ran]. Prefixes `kbh-zz` (default) and `kbh-a4` (`-Dzig-reprs=false -Dasan=true`), built by
`pb-base-raw/build.sh` at `7a6a9b1a3` (`.superpowers/pb/builds/builds.tsv`, 09:50 and 09:52; a first
pair at the commit before the test's amendment, same C, was replaced). `kb-ewave-raw/ob143/rows.sh`:
KB2 `run-part2.sh` on `kbh-zz`, and on `kbh-a4` with the runner and ASan options of
`kb-ewave-raw/rows.sh` (plain and leak pass), each compared with `kb-ewave-raw/rows/` by
`compare-rows.py` (`ob143/rows/compare-*.txt`):

| rows | pairs compared | the same | changed |
|---|---|---|---|
| KB2 `run-part2.sh`, `kbh-zz` against `kbe-zz` | 26 | 26 | 0 |
| KB2 `run-part2.sh`, `kbh-a4` against `kbe-a4`, plain and leak | 52 | 52 | 0 |

No sanitizer report in any output (`grep -rl 'LeakSanitizer\|AddressSanitizer'`: none): the reader
queued at the exception is freed by a later collection or by the instance's destruction, or reachable
from the instance's list at exit.

**Register note for OB143** (not entered): fixed by `7a6a9b1a3`: `free_reader` gives the reader's
block to `MVM_free_at_safepoint` (freed by the next collection's coordinator; `sc_working` cannot span
one) and clears the reader in the open entries of the thread that share it (m2, including the
`fail_deserialize` path that the deferral alone leaves open). Unit tests only (the race is not
reproduced); the part-2 rows unchanged on `kbh-zz` and `kbh-a4`.

**Unsure**

- The race itself is not reproduced, before or after; the fix rests on the reading above (no safe point
  between the two loads of `sc_working`; the arrays have no unlocked reader). A stress program with a
  second thread looking up a context whose demands throw, under AddressSanitizer, could show the before;
  not written.
- A stale `working` read from a removed reader (between its removal and the next collection) answers
  "working" or "not" from a reader that no longer exists. Both answers lead to the slot's value or to the
  demand, which takes the mutex and finds no reader (E1). I found no caller for which the stale answer
  is worse than the answer for a removed reader; the specialiser's (`facts.c`, `inline.c`) only decide
  whether to use a filled slot.
- `MVM_alloc_safepoint` runs on the coordinator after the in-trays are settled; I relied on every
  collection reaching it (C and Zig orchestrate both do, read), not on a run that shows the block freed
  by a collection on more than one thread.
- The deferred blocks are held until the next collection: memory, not correctness; on the exception path
  only.
- The commit was amended once (the test's byte comparison after a collection, above) before the
  prefixes were rebuilt and the final unit and rows runs; nothing ran on the amended commit's
  predecessor `0ed251c27` but the first unit run (`ob143/unit-first/`).

Files: `src/6model/serialization.c`, `src/6model/serialization.h`,
`src/zig/6model/test/serialization_unwind_test.zig`; traces `kb-ewave.md` (this section),
`kb-ewave-raw/ob143/` (`rows.sh`, `rows/`, `unit/`, `unit-first/`, `unit-dev/`).


## 14. The owner's ruling on naming a context without a description (E5, 2026-12-09)

Verbatim, 2026-12-09: "E5 = <unknown>; the rest with your recommendations". E1's three texts name a context that has no description `<unknown>`, as
`resolve_dependencies` does, not by its handle. Applied by the Task 4 fix wave (it is the one editing
`src/` now).

Applied in eff2c4952 (MoarVM, the Task 4 fix wave): `throw_empty_slot_without_reader` prints
`<unknown>` for a context without a description; E1's unit test expects it in its three rows
without a description (they failed against the handle before). KB2 `run-part2.sh` `fresh` prints
`... serialization context '<unknown>' ...` where it printed the context's handle
(`kbp2-a-context-that-was-never-read`); the rows are in `kb-nativecall.md`, "After the review".
