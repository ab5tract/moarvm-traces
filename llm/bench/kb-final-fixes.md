# The other known bugs: the fixes of the final review's code findings

One record, 2026-12-10, of the fixes of the code findings of `kb-final-review.md`: I1, m1, m5 and m10. Branch
`zig-known-bugs`, from `d054664f4` (code at `518e404b5`). OB78 (the review's I2) is not touched: it awaits the
owner's ruling. The records of I3, I4, m2-m4 and m6-m9 are not this record's.

Outputs are in `kb-final-fixes-raw/` (the home directory is written `<home>`). Every run was made beside the
valgrind job (PID 319330), which was left alone.

Marks: **RUN** for a run of this record; **READ** for reading code.

## 1. Per item

| item | commit | test | fails before the fix | rows changed |
|---|---|---|---|---|
| I1 | `fec62c5fc` An ad hoc exception's origin goes through the write barrier | the reviewer's probe, `ob-repro/KB-final-review/run.sh`, run as a row (no unit test, see 1.1) | yes: 8 of 8 exit 139 on `kbt-zz`, `kbt-c4` | none of KB2 or KB3 |
| m1 | `abb82e56f` P6opaque's reader marks the flattened types after its refusals | unit test "a refused row leaves its flattened types unmarked" (`p6opaque_test.zig`) | yes (`logs/m1-before.log`) | none |
| m5 | `c5e0b9c4e` zig: a kept test of the writer properties Q1g (i-b) rests on | unit test "the writer ends each STable row where the next begins, the last before the padding (Q1g (i-b))" (`nativecall_rows_test.zig`) | no fix: the test holds a property; a mutation of the writer makes it fail (`logs/m5-mutation.log`) | none |
| m10 | `1392e2c11` zig: C line references outside K23's follow the C | comments only | n/a | none |

### 1.1 I1

**Fix.** `exceptions.c` `MVM_exception_throw_adhoc_free_va` now writes the origin with
`MVM_ASSIGN_REF(tc, &(ex->common.header), ex->body.origin, tc->cur_frame)`, with a comment that says why (the
exception can be old while the reader's gen2 count is raised, and the frame, forced to the heap just before,
young). The store of `NULL` when there is no current frame needs no barrier.

**The other stores into an exception body on the throw paths (READ).**

| function | field | store | barrier |
|---|---|---|---|
| `MVM_exception_throw_adhoc_free_va` | `message` | `MVM_ASSIGN_REF` | yes |
| | `origin` | was a plain store | **now `MVM_ASSIGN_REF`** |
| | `throw_address`, `category` | a bytecode address, an integer | not an object |
| `run_handler` (for `throwcat`, `throwpayload`, which make the exception there) | `payload` | `MVM_ASSIGN_REF` | yes |
| | `category` | integer | not an object |
| `MVM_exception_die` | `message` | `MVM_ASSIGN_REF` | yes |
| `MVM_exception_throwobj` | `origin` | compare-and-swap, then `MVM_gc_write_barrier` after a won swap (K21) | yes |
| | `category`, `resume_addr`, `jit_resume_label`, `throw_address` | not objects | |
| `MVM_bind_exception_message`, `MVM_bind_exception_payload` | `message`, `payload` | `MVM_ASSIGN_REF` | yes |

`MVM_exception_throwcat` and `MVM_exception_throwpayload` store nothing themselves. No other file stores into
`body.origin`, `body.payload` or `body.message`. There is no Zig twin: nothing in `src/zig` makes or throws an
exception.

**No unit test.** A unit test would need a thrown ad hoc exception that a handler catches. Without an interpreter
frame and a handler, the throw panics ("Unhandled exception"), so the state after the catch cannot be reached in
the test roots' booted VM. The reviewer's probe is the test.

**The row (RUN).** `KB-final-review/run.sh` (not changed), `FR_ENV=FR_ROUNDS=400000`, both modes, both settings.
The raw files are in `kb-final-fixes-raw/i1/`.

| prefixes | mode | spesh | nospesh |
|---|---|---|---|
| before: `kbt-zz`, `kbt-c4` | `repr-data` | exit 139, both | exit 139, both |
| before: `kbt-zz`, `kbt-c4` | `row-start` | exit 139, both | exit 139, both |
| after: `kbr-zz`, `kbr-c4`, `kbr-d4` | `repr-data` | exit 0, 10 frames | exit 0, 10 frames |
| after: `kbr-a4` under ASan (`kba-zz`'s nqp) | `repr-data` | exit 0, 10 frames | exit 0, 10 frames |
| after: `kbr-zz`, `kbr-c4`, `kbr-d4` | `row-start` | **exit 139** | exit 0, 10 frames |
| after: `kbr-a4` under ASan | `row-start` | **exit 66**: ASan SEGV in `decont_facts` (`facts.c:96`), thread T1 | exit 0, 10 frames |

The `row-start` spesh crash that remains is I2 (OB78), not I1:

- ASan names the specialiser's `decont_facts`, as the review's gdb run did on `kbt-d4`.
- Without the backtrace (`FR_NO_BACKTRACE=1`, `i1/i1-before-nobt`, `i1/i1-after-nobt`), `row-start` spesh exits
  139 on `kbt-zz`, `kbt-c4`, `kbr-zz` and `kbr-c4` alike, and nospesh exits 0 on all four.

So the fix is shown by `repr-data` in both settings and by `row-start` nospesh. The spesh setting of `row-start`
cannot show it until OB78 is ruled.

### 1.2 m1

**Fix.** P6opaque's `deserialize_repr_data` no longer marks a flattened type as it reads the type's reference in
the second pass. It marks every flattened type in one loop after `mk_storage_spec`, just before the size and the
REPR data are installed. That is after the last refusal, as the struct readers do (`nativecall.c`, "the marks of
P1"). The function's comment says so. P6opaque is C in every selection: there is no Zig twin.

**Test.** "a refused row leaves its flattened types unmarked" reads a row of a reference and an `int64` (slot 1)
in a forked child, with four rows:
- the three refusals that need the tables (an int box slot that is not flattened, a positional delegate slot that
  is, an unbox pair for a slot without that REPR);
- a sound row.

It prints the flattened type's `type_has_been_used` before and after.
- Before the fix (RUN, `logs/m1-before.log`): it fails at the first refusal, "flattened type used: 1" after
  "Unhandled exception: Serialization error: P6opaque's int box slot 0 is not a flattened attribute.".
- After the fix: the three refusals leave 0, and the sound row leaves 1.

### 1.3 m5

**Where the test is.** `src/zig/6model/test/nativecall_rows_test.zig`, the last test, "the writer ends each
STable row where the next begins, the last before the padding (Q1g (i-b))". It runs in every selection (the
struct REPRs are C in each).

**What it does.**
1. It makes a context of six STables, in this order:
   - 0: a CStruct (an inlined `int8` array declared 3, room 4, then an `int32`);
   - 1, 2, 3: `int8`, `int32` and `CArray[int8]`;
   - 4: a CPPStruct (an `int32`, then an array declared 5, room 8);
   - 5: a CStruct (two arrays declared 2 and 6, room 8 each).

   Each has the VM's KnowHOW as HOW. The struct types get their REPR data from hand-written rows, read by their
   own reader. The test gives the thread a compilation unit with a language, since no interpreter runs: the
   writer boxes heap indices in that language's int type, and the reader clears the unit's serialized data.
2. It writes the context with the real writer (`MVM_serialization_serialize`). The writer adds no STable.
3. It reads the result into a new context with the real reader (`MVM_serialization_deserialize`, then
   `MVM_sc_get_stable` of each index). The reader uses copies of the instance's REPR tables whose
   `deserialize_repr_data` calls the library's and then notes three things: where the read of the STable row
   ended, `stables_row_end`, and whether the bytes between them are zero.
4. It checks:
   - each of the six rows was read;
   - each row but the last ends exactly at `stables_row_end`;
   - the last ends at most 7 bytes before it, with zero bytes between;
   - the three structs are read back with the dimensions of their tails: 3 and -1, -1 and 5, 2 and 6.

**Shown to fail (RUN, `logs/m5-mutation.log`).** One `MVM_serialization_write_int(tc, writer, 0)` after
`serialize_repr_data` in `serialize_stable` (not committed, reverted) makes it fail at the first row read: "row 3
(REPR 29): read to 77, row ends at 78, rest zero false".

**What it does not cover.** It does not cover what `kb-nativecall.md` 2's probe also saw: rows read through
`MVM_serialization_force_stable`, and repossessed rows. A repossessed row is read through `deserialize_stable`
with the same row end, but this test has none.

### 1.4 m10

**Method.**
1. Every reference of the forms `file.c:N`, `file.c N`, `file.h:N`, `lines N-M` and their continuations
   (`, N-M`, `:N`) in `src/zig`, outside K23's `p6/` and `vmarray/` (425 references), was mapped. The mapping
   went from the commit that last wrote its comment line (`git blame`) to `HEAD`, through the hunks of
   `git diff -U0` of the referenced file.
2. A reference whose mapped lines differ was checked by content (the first and last referenced lines then and
   now).

**Results.**
- 366 map to the same lines.
- 9 name `debug.c` or `debug.h` without a directory. `src/gc/debug.c` and `src/gc/debug.h` have not changed
  since those comments were written.
- 49 moved, and 1 had its lines changed (the growth rule of `set_size_internal_with`, which gained the wrap
  refusal).

The commit changes 47 references in 16 files. The two continuations of the `table.zig:43` line and of
`atomic.zig:95` count separately in the 49 and 47.

| file | references | C file |
|---|---|---|
| `gc/atomic.zig` | 1, 55, 62, 70, 79, 85, 90, 95 (two), 110 | `moar.h` +11 |
| `gc/test/atomic_test.zig` | 11 | `moar.h` |
| `gc/collect.zig` | 55 | `moar.h:136` to 147 |
| `gc/debug.zig`, `gc/test/small_test.zig` | 3, 351 | `moar.c:175-185` to 202-212 |
| `gc/test/orchestrate_test.zig` | 351 | `moar.c:730-746` to 757-773 |
| `gc/roots.zig` | 1 | `roots.c` "lines 1-477" to 1-479 |
| `moar.zig` | 326 | `alloc.h:80-88` to 105-113 |
| `6model/test/repr_ops_test.zig` | 470 | `P6int.c:367-409` to 405-447 |
| `6model/test/vmarray_elements_test.zig` | 1477, 1481, 1485, 1494 (two) | `VMArray.c` |
| `6model/test/vmarray_serial_test.zig` | 65, 377 | `VMArray.c` |
| `6model/test/vmarray_storage_test.zig` | 215 | `VMArray.c:441-448` to 493-507 |
| `core/hash/str.zig`, `table.zig`, `tiers/robinhood.zig`, `uni.zig` | 3, 3, 14, 4 | `str_hash_table.c`, `str_hash_table_funcs.h`, `uni_hash_table.c`, `uni_hash_table_funcs.h`: moved before this branch (upstream), not by it |

Seven references were already off when they were written. They now name what the comment describes, not the
mapped lines:
- `spec_to_repr_data`: 1411-1514;
- `MVM_VMArray_find_fast_impl_for_jit`: 1856-1896;
- `MVM_uni_hash_code`: 63-73;
- its `strcmp` line: 124;
- `MVM_str_hash_insert_nocheck`: 514-527;
- `MVM_cas`: 356-364, in `atomic.zig` and `atomic_test.zig`;
- `MVM_casptr`: 367.

The second reference of `vmarray_elements_test.zig:1494` keeps the lines it named, the reads in the
`elems1 > 0` branch of `asplice` (now 1226-1229). It does not name the early return at 1271-1276.

## 2. Builds, units, rows, suites (RUN)

**Builds.** All at `1392e2c11`, with `PB_BUILD_MAX_LOAD=12 sh pb-base-raw/build.sh` (`logs/build.log`):

| prefix | options |
|---|---|
| `kbr-c4` | `-Dzig-reprs=false` |
| `kbr-zz` | (default) |
| `kbr-a4` | `-Dzig-reprs=false -Dasan=true` |
| `kbr-d4` | `-Doptimize=debug -Dzig-reprs=false` |

All four exit 0, and their version is `2026.11-647-g1392e2c11`.

**Units.** `kb-final-fixes-raw/unit.sh unit`, a copy of `kb-task7-raw/unit.sh` that writes here. The three
selections all exit 0 (`unit/unit.tsv`):

| root | result | at `kb-evidence` |
|---|---|---|
| repr-test | 185 pass | 183 |
| gc-test | 62 pass, 5 skip | 62 pass, 5 skip |
| shim-test | 13 pass | 13 pass |
| hash-str-test | 103 pass, 7 skip | 103 pass, 7 skip |

repr-test has the two new tests.

**Rows.** `kb-final-fixes-raw/rows.sh` ran three scripts, as `kb-evidence-raw/master.sh` runs them:
`KB2-repossession/run.sh`, `run-part2.sh` and `KB3-p6opaque/run.sh`. They ran on `kbr-zz`, and on `kbr-a4` under
ASan with `kba-zz`'s nqp and the evidence's options.

Each output was compared with the evidence's tip row, `kb-evidence-raw/rows/<dir>/kbt-zz.*` or `kbt-a4.*`, with
the paths and the ASan PIDs normalised (`rows/compare.txt`). All 12 outputs have 0 differing lines. No row changed,
and none was meant to. The rows do not reach I1, which needs a caught failed load followed by a nursery collection
and a backtrace. They do not reach m1's case, a refused row whose flattened type is composed later.

**Suites on `kbr-zz`.** Both ran through `pb-maketest-driver.sh` (`suites/`):
- nqp: PASS, Files=150, Tests=13746. The verdict list is byte-identical to the base's `nqp-pb0-zz.list`.
- Rakudo `make test`: exit 2, Files=600, Tests=11182. The one notok is `t/04-nativecall/02-simple-args.t`, as at
  the base and at the tip. The verdict list is byte-identical to `rakudo-pb0-zz.list` and to the evidence's
  `rakudo-kbt-zz.list`.

## 3. Prefixes and files left

- Prefixes: `kbr-c4`, `kbr-zz`, `kbr-a4`, `kbr-d4` under `<MoarVM>/.superpowers/pb/`, at `1392e2c11`.
- The work directory `.superpowers/pb/kbr-work/` holds the probe's and the rows' work directories and the
  unshortened outputs. It is not committed.

## 4. What I am unsure about

- **m1 and repossession.** The review's m1 also names "a repossessed row refused by the layout comparison". That
  comparison (`repossessed_layout_differs`, `serialization.c`) runs after `deserialize_repr_data` has returned. The
  marks of both readers, P6opaque's and the struct readers', are made inside it, so a refused repossession still
  leaves the flattened types it named marked. The fix makes P6opaque match the struct readers. It does not move
  either reader's marks past the comparison; that would be a change of design. It is not done.
- **I1's evidence in the spesh setting of `row-start`.** It rests on OB78's crash coming first (section 1.1). If
  OB78 is fixed, that cell of the probe should be run again.
- **m10's "same" references.** 366 were taken as right because their lines did not move since the comment was
  written. Seven of the moved ones were already off when written, so some of the 366 may be too. References whose
  file name and number are on different lines, or in a form the pattern does not match, were not seen. K23's
  directories were not looked at again.
- **m5 hooks the instance's REPR table pointers** (`repr_vtables`) for the length of the read. The STables the
  reader made keep the copies, which are globals of the test and stay valid until the instance is destroyed.

## 5. OB78 and OB92

The owner's ruling of 2026-12-10: "yes on OB78; yes on OB92". Two C commits on `zig-known-bugs`, after `e54dca63a`.
Outputs are in `kb-final-fixes-raw/ob78-ob92/` (the home directory is written `<home>`).

| item | commit | test | fails before the fix | rows changed |
|---|---|---|---|---|
| OB78 | `34e89bd6e` A refused load empties the slots its unfinished run stubbed | unit tests "a refused demand leaves no stub in its slot (OB78)" (`serialization_demand_test.zig`) and "a removed reader empties the slots its run stubbed, and only those" (`serialization_unwind_test.zig`); the final review's probe, `row-start` | yes: the first test (`logs/ob78-unit-before.log`); both with the emptying taken out (`logs/ob78-unit-without-emptying.log`); the probe (5.1) | none |
| OB92 | `f5c28466b` CStruct's spesh hook specialises member offsets up to 65,535 | `big-offset.raku` (KB4) with the specialiser's log (`ob92/`) | yes: no rewrite at 40008 and 65528 before (5.2) | none |

### 5.1 OB78

**Fix (READ, then RUN).** The reader records the slots that the current *run* of its work lists stubbed. A run
starts when an entry raises the working count from 0. It ends when the work loop of that entry returns.

- The record is two new work lists on the reader, `run_stubbed_objects` and `run_stubbed_stables`
  (`serialization.h`).
- `stub_object` and `stub_stable` add a slot to the record when they allocate the stub. They do not add it when the
  slot already holds something (a repossession).
- The demands (object, STable, code) and `MVM_serialization_deserialize` empty the record when their work loop
  returns (`end_run`). At that point every slot of the run has been read.
- `free_reader` sets the recorded slots back to NULL before it frees the reader (`empty_run_stubbed_slots`).
  `fail_deserialize` and the unwinder both call `free_reader`, so a refusal of either kind empties them.

A later lookup of such a slot finds an empty slot of a context that has no reader. It is refused with E1's text
("No object at index 3 of serialization context 'FRLazyB.nqp': the slot is empty and the context has no reader
...").

**Which slots (decided by me).** All the slots that the failed run stubbed are emptied, not only the ones it had
not finished reading:

- A type object is "finished" by `deserialize_object` at once. Its STable may still be half read, as in this
  probe. A rule of "unfinished only" would leave exactly OB78's stub behind.
- An object that the run finished can point to one that it did not. The run's demand had not returned, so the
  program was handed none of them.

The slots of runs that returned earlier are kept. Each of those runs read every slot it stubbed.

**Repossessed slots (decided by me): left as they are, not restored and not cleared.** A repossession fills the
slot with the original object or STable of another context (`install_object_repos`, `repossess`). That object is
in use elsewhere, and its owner is now the new context.

- An object's body has already been freed and zeroed (`gc_free` plus `memset`) before the run reads it. Putting
  the old slot state back would not bring the old body back.
- Clearing the new context's slot would leave the object owned by a context that no longer lists it.
- A repossessed STable is read aside (Task 2's design, OB54). After a throw it keeps what it held whole, so its slot
  holds a whole STable.

What a repossession leaves after a refused load stays registered (OB170). The code objects and contexts that a
failed run read (`codes_list`, `contexts`) are not slots of `root_objects` or `root_stables`, and they are not
touched.

**The comment (READ).** The unwinder's comment (`serialization.c`, at `MVM_serialization_unwind_reader_entries`) no
longer says "a load that throws is refused whole". It now says:
- every exception that leaves the reader removes it;
- the slots that the failed run stubbed are emptied with it;
- what stays is a repossession's slot, the code objects and contexts the run read, and the objects and STables of
  the runs that returned before it.

**Zig twin (READ).** None. The reader, the demands, the unwinder and `sc.c` are C only. No Zig code stubs a slot or
calls a demand (`grep -rn "root_objects\|root_stables\|demand_" src/zig`: tests only). The unit tests are in Zig.

**Unit tests (RUN).**
- "a refused demand leaves no stub in its slot (OB78)": a context from `MVM_sc_create`, with a reader the test
  allocates. Each row has one table row of its kind:
  - an object of `BOOTInt`'s STable whose body lies past the end of the objects data;
  - a P6int STable whose REPR data lies past the end of the STables data.

  Slot 0 is looked up (`MVM_sc_get_object` or `_get_stable`), and the demand stubs it. `fail_deserialize` refuses
  it ("Read past end of serialization data buffer"). The test runs in a forked child, which reports the slots at its
  exit.

  Before the fix it printed "object slot 0: holds the stub" (`logs/ob78-unit-before.log`). After the fix both slots
  are empty, and slot 1 (the program's) is kept. The child reports "locks held 1": with no handler, the exception
  ends the child before the unwinder runs, and the unwinder is what releases the demand's mutex.
- "a removed reader empties the slots its run stubbed, and only those": the unwinder with one entry. The record
  holds objects 1 and 3, an index past the end (9), and STable 1. After the unwinder:
  - objects 1 and 3 and STable 1 are NULL;
  - object 0 and STable 0 (an earlier run) and object 2 (a repossession) are unchanged.

  This test uses the new fields, so it cannot be built before the fix. With `empty_run_stubbed_slots` taken out of
  `free_reader`, both tests fail (`logs/ob78-unit-without-emptying.log`: `repr-test` 185 pass, 2 fail).

**The probe (RUN).** `ob78-probe.sh` runs the final review's `KB-final-review/run.sh` (not changed) in `row-start`
mode, in both settings, in two forms:
- `second`: `FR_ROUNDS=0 FR_SECOND=1 FR_NO_BACKTRACE=1`, the review's `out4` run;
- `i1`: `FR_ROUNDS=400000`, the run of I1, with the backtrace.

The plain prefixes run with the probe's nqp. The ASan prefix runs with `kba-zz`'s nqp and
`detect_leaks=0:allocator_may_return_null=1:exitcode=66`. "Before" is `kbr-*`, built at `1392e2c11`, whose `src/`
is that of `e54dca63a`. "After" is `kbq-*`.

| run | before: `kbr-c4`, `kbr-zz`, `kbr-d4`, `kbr-a4` | after: `kbq-c4`, `kbq-zz`, `kbq-d4`, `kbq-a4` |
|---|---|---|
| `second`, spesh and nospesh | exit 0, 8 of 8, each "second box: 9" (the refused type is used) | exit 0, 8 of 8, each "second: caught: No object at index 3 of serialization context 'FRLazyB.nqp': the slot ..." |
| `i1`, spesh | **exit 139** on c4, zz, d4; **exit 66** on a4 (ASan SEGV at `facts.c:96`, `decont_facts`) | exit 0 on all four, "backtrace frames: 10" |
| `i1`, nospesh | exit 0 on all four, 10 frames | exit 0 on all four, 10 frames |

The brief's "before: exit 139 spesh" holds for the `i1` form. In the `second` form, at this tip, the spesh setting
exits 0 with "second box: 9", as the review's `out4` shows for `kbt-zz` and `kbt-c4`. The crash needs the specialiser
to look at `box` after the refusal, which the 400,000 rounds of `i1` give it time for.

**I1 in the spesh setting of `row-start`.** 1.1 could not show this before. It is now shown on all four builds:
exit 0 and 10 backtrace frames after 400,000 rounds of allocation (`ob78-after/report-i1*.txt`).

**Two more runs (RUN).**
- `ob78-gc.sh` with `use-fr-gc.nqp`: the review's units, damaged as `row-start`. Two full collections
  (`nqp::force_gc`) run after the caught failure and before the second use, so the stubs that were taken out of
  their slots are collected first.
  - Before (`kbr-zz`, `kbr-a4`): "second box: 9", 4 of 4.
  - After (`kbq-c4`, `kbq-zz`, `kbq-d4`, `kbq-a4`): exit 0, 8 of 8, the second use refused with E1's text, no ASan
    report (`ob78-gc-before.txt`, `ob78-gc-after.txt`).
- The `repr-data` mode with `FR_SECOND=1 FR_ROUNDS=400000` on `kbq-zz` and `kbq-c4`: exit 0 in both settings, the
  second use refused, 10 frames (`ob78-after/report-repr-data-second.txt`). This is the unwinder's path in a program:
  P6int's own throw in `stub_stable`. There the object was never stubbed, but STable 3's stub slot is now emptied
  too.

### 5.2 OB92

**Fix (READ).** In `CStruct.c`, `offset_fits_operand` now accepts offsets from 0 to 65,535 (it was 32,767). The
offset is written with `lit_ui16`, and the comment says why: since OB63 all three readers of the operand read it
unsigned. CPPStruct and CUnion have no spesh hook (`NULL, /* spesh */`, `CPPStruct.c` 982, `CUnion.c` 884). There
is no Zig twin: CStruct is C only.

**The readers of the operand (READ):**
- The interpreter reads `GET_UI16` for every `sp_get_*` and `sp_bind_*` (`interp.c` 6069-6159).
- The lego JIT (`emit.dasc`) reads `lit_ui16` into an `MVMuint16` for `sp_get_i64/u64/n/s/o`, `sp_get_i32/u32`
  and `sp_bind_i64/u64/i32/u32/n/s/o`.
- The expression JIT has no template for `sp_get_i*`, which are commented out in `core_templates.expr` 3061-3064.
  Its `sp_bind_o` reads `$1` through the oplist's `uint16`, which zero-extends (OB63's change).
- `sp_get_i16/i8` and `sp_bind_i16/i8` are not in the JIT's op list (`jit/graph.c`), so a frame with them is
  interpreted.
- `pea.c` reads `lit_ui16` for `sp_bind_i64`.

**Test (RUN).** `ob92/ob92-run.sh` runs `KB4-nativecall/raku/big-offset.raku` (not changed). It runs at the pads of
`ob92/cases.txt` with `MVM_SPESH_BLOCKING=1` and `MVM_SPESH_LOG`, and with and without `MVM_JIT_DISABLE=1` where a
case names it. It counts the log's lines of `sp_get_i64` and `sp_bind_i64` at the far member's offset. Each program
writes 300,000 values to the far member and checks them through the member and through the struct's own bytes.

| pad (offset) | before: `kbr-zz`, `kbr-c4` | after: `kbq-zz`, `kbq-c4` |
|---|---|---|
| 30000 (30008) | 3 + 3 lines; 0 wrong | 3 + 3 lines; 0 wrong |
| 40000 (40008), JIT and `MVM_JIT_DISABLE=1` | **0 lines** (not specialised); 0 wrong | **3 + 3 lines**; 0 wrong |
| 65520 (65528), JIT and `MVM_JIT_DISABLE=1` | **0 lines**; 0 wrong | **3 + 3 lines**; 0 wrong |
| 65528 (65536), JIT and `MVM_JIT_DISABLE=1` | 0 lines; 0 wrong | 0 lines (stays unspecialised); 0 wrong |
| 70000 (70008) | 0 lines; 0 wrong | 0 lines; 0 wrong |

Every case exits 0, and "first = 11" each time. No line in any log has a signed (`liti16`) operand for these ops.
`ob92/jit-check.txt` (`kbq-zz`, pad 40000) shows that each of the six specialisations with the rewrite at 40008 was
compiled by the JIT ("JIT was successful"): `read-far`, `write-far`, and the main line's four.

### 5.3 Builds, units, rows, suites (RUN)

**Builds.** All four are at `f5c28466b`, built with `PB_BUILD_MAX_LOAD=12 sh pb-base-raw/build.sh`
(`ob78-ob92/logs/build.log`). Each exits 0, and the version of each is `2026.11-651-gf5c28466b`.

| prefix | options |
|---|---|
| `kbq-c4` | `-Dzig-reprs=false` |
| `kbq-zz` | (default) |
| `kbq-a4` | `-Dzig-reprs=false -Dasan=true` |
| `kbq-d4` | `-Doptimize=debug -Dzig-reprs=false` |

**Units.** `kb-final-fixes-raw/unit.sh ob78-ob92/unit` ran the three selections. All exit 0 (`unit/unit.tsv`):

| root | each of default, VMArray, false | at 1.x (`unit/`) |
|---|---|---|
| repr-test | 187 pass | 185 |
| gc-test | 62 pass, 5 skip | the same |
| shim-test | 13 pass | the same |
| hash-str-test | 103 pass, 7 skip | the same |

`repr-test` has the two new tests. The default selection's Build Summary is 365/377 here, against 480/494 in
`unit/unit.tsv`. The difference is three runs without a root name (55, 55 and 9 tests), which ran there and were
cached here. The four roots are as listed.

**Rows.** `ob78-ob92/rows.sh` ran:
- on `kbq-zz`: KB2 `run.sh` and `run-part2.sh`, KB3 `run.sh`, and KB4 `run.sh` (nqp) and `fix/run-fix.sh` (Raku);
- on `kbq-a4`: the same under ASan, with `kba-zz`'s nqp and rakudo and the evidence's options
  (`kb-evidence-raw/master.sh`).

`ob78-ob92/compare.py` compares each output with the evidence's tip row (`kb-evidence-raw/rows/<dir>/kbt-*`). Where
one exists, it also compares with the final fixes' row (`kb-final-fixes-raw/rows/<dir>/kbr-*`). Before comparing it
normalises paths, prefix names, ASan PIDs and hexadecimal addresses (`rows/compare.txt`).

- 30 of the 31 comparisons have 0 differing lines. That covers KB2, KB3 and KB4 nqp in both builds and settings,
  and KB4 Raku on `kbq-zz`.
- One differs: KB4 Raku under ASan, spesh, has 8 lines, all in `variadic-throw.raku` with `detect_leaks=1`
  (OB90's leak, `nativecall_dyncall.c:912`). The tip row has a direct leak of 33,408 bytes in 4 objects and one of
  8,352 bytes in 1 object. This run has a direct leak of 16,704 bytes in 2 objects and indirect leaks of 16,704
  bytes in 2 objects and 8,352 bytes in 1 object. That is the same 41,760 bytes in 5 blocks, split differently
  between direct and indirect. The earlier records have both splits (`kb-nativecall-raw/fix-wave/raku-asan`,
  `fix/rows-after/raku-asan`: "Indirect leak of 8352"). It is not a change of this commit.

No row changed, and none was meant to. The rows do not reach a failed demand that is followed by a second lookup of
the same slot. The changes intended are the probe's rows in 5.1 and the OB92 rows in 5.2.

**Suites.**
- nqp, through `pb-maketest-driver.sh` on `kbq-zz`: PASS, Files=150, Tests=13746. The verdict list is
  byte-identical to `suites/nqp-kbr-zz.list`.
- Rakudo `make test` on `kbq-zz`: exit 2, Files=600, Tests=11182. The one notok is
  `t/04-nativecall/02-simple-args.t`. The verdict list is byte-identical to `suites/rakudo-kbr-zz.list`.
- Rakudo `t/04-nativecall` on `kbq-a4` (`kb-nativecall-raw/fix-wave/suite.sh`, `kba-zz`'s rakudo,
  `detect_leaks=0`): Files=31, Tests=518, `02-simple-args.t` failing 17-18 as at the tip, no ASan report. With
  timings and addresses taken out, it is the same as `kb-evidence-raw/rows/kb4-suites/suite-a4-noleak.txt`.

All are in `ob78-ob92/suites/`.

### 5.4 Prefixes and files left

- Prefixes `kbq-c4`, `kbq-zz`, `kbq-a4` and `kbq-d4` are under `<MoarVM>/.superpowers/pb/`, at `f5c28466b`.
- The work directory `.superpowers/pb/kbq-work/` holds the probes' and the rows' work directories and the
  unshortened outputs. It is not committed. The spesh logs of OB92 (about 100 MB each) were deleted after they were
  counted.

### 5.5 What I am unsure about

- **OB81.** In the `repr-data` mode the STable stub that `stub_stable` stored before P6int threw is now emptied with
  the run. OB81's state (an STable stubbed with a size and no REPR data, left in its slot, later repossessed) is
  therefore no longer left by a refused run, as I read it. I did not run OB81's own reproduction, and I do not
  claim it is closed.
- **Code objects and contexts.** A failed run in `MVM_serialization_demand_code` can leave a closure, whose outer
  context may be half read, in the context's code list (`deserialize_closure` binds it before it reads on). The
  brief's scope is `root_objects` and `root_stables`. That list is not emptied, and the comment says it stays.
- **A stub that is held already.** An object that the failed run read can point to a stub that is now out of its
  slot. Nothing in the program received such an object, since the run's demand never returned. The reader runs no
  code (E2's notes), and the specialiser's lookups (`MVM_sc_try_get_object`) answer NULL while the context is
  working. I found no path that hands one out, but I did not test for one.
- **Freed stubs.** The emptied stubs can now be collected while the program runs (before, the context held them
  until it died). The full collections of `ob78-gc.sh` freed this probe's type object and P6int STable under ASan
  without a report. Other REPRs' half-read REPR data is freed through their `gc_free_repr_data` as it would be when a
  context died, and I did not check each REPR for that.

## 6. After the review of OB78

The review "OB78 and OB92, reviewed 2026-12-10" (`kb-reviews.md`), finding I1: the two lists OB78 added to the
reader (`run_stubbed_objects`, `run_stubbed_stables`) leaked whenever a context was collected with its reader still
on it. One C commit on `zig-known-bugs`, after `9abd85444`. Outputs are in `kb-final-fixes-raw/ob78-leak/` (the
home directory is written `<home>`).

| item | commit | test | fails before the fix | rows changed |
|---|---|---|---|---|
| I1 | `5dc5fabc3` A collected context frees its reader's lists of stubbed slots (OB78) | LeakSanitizer (`detect_leaks=1`, `--full-cleanup`) on `nqp-m -e`, five nqp test files and `rakudo-m -e` (`ob78-leak/leak.sh`); no unit test (6.1) | yes: 7 of 7 exit 66 on `kbq-a4` | none |

### 6.1 The fix (READ, RUN)

- Two paths free a reader. `free_reader` (serialization.c), for `fail_deserialize` and the unwinder, freed all
  seven blocks. `gc_free` of SCRef (SCRef.c), for a context collected with a reader still on it, freed five: not the
  two lists. `end_run` only resets their counts. **READ**: no other `MVM_free` of a reader or its blocks in `src/`,
  and no Zig port of SCRef (`src/zig/` has none; SCRef.c is the only `gc_free`).
- The blocks a reader owns are now freed by one function, `MVM_serialization_free_reader_blocks`
  (serialization.c, declared in serialization.h), which both paths call. The reader itself is still freed as before:
  at a safe point in `free_reader`, at once in `gc_free`. `gc_free` freed `data` on `data_needs_free` alone; the
  helper keeps `free_reader`'s form (`data_needs_free && data`), which frees the same blocks.
- No unit test: the fixtures could build a context with a reader and call SCRef's `gc_free`, but a unit cannot see
  a block that is not freed, and the unit runs have no LeakSanitizer. The test is the leak run.

### 6.2 The leak run (RUN)

`ob78-leak/leak.sh PREFIX...` runs, with `--full-cleanup`,
`ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66` and `kba-zz`'s runners against the prefix's
library: `nqp-m -e 'say("hello")'`; `t/serialization/01-basic.t`, `03-closures.t`, `04-repossession.t`,
`t/nqp/001-literals.t` and `002-if.t` of the nqp checkout; `rakudo-m -e 'say "hello"'`. `summary.tsv` counts the
leak stacks that run through `worklist_add_index` from `stub_object` or `stub_stable`.

| program | `kbr-a4` (before OB78, `1392e2c11`) | `kbq-a4` (OB78, `f5c28466b`) | `kbp-a4` (this fix) |
|---|---|---|---|
| nqp `-e` | exit 0, no report | exit 66, 27,648 bytes in 22 allocations | exit 0, no report |
| `serialization/01-basic.t` | exit 0, no report | exit 66, 66,048 bytes in 97 allocations | exit 0, no report |
| `serialization/03-closures.t` | exit 0, no report | exit 66, 29,696 bytes in 26 allocations | exit 0, no report |
| `serialization/04-repossession.t` | exit 0, no report | exit 66, 29,696 bytes in 26 allocations | exit 0, no report |
| `nqp/001-literals.t` | exit 0, no report | exit 66, 27,648 bytes in 22 allocations | exit 0, no report |
| `nqp/002-if.t` | exit 0, no report | exit 66, 27,648 bytes in 22 allocations | exit 0, no report |
| rakudo `-e` | exit 0, no report | exit 66, 251,904 bytes in 42 allocations | exit 0, no report |

Every leak stack of `kbq-a4` (7, 9, 9, 8, 7, 7 and 21 stacks) is a stub stack; no other leak is reported. The test
files print the same `ok` lines on the three prefixes, and none prints `not ok`. Every leak that `kbq-a4` has and
`kbr-a4` has not is gone; `kbp-a4` reports none.

### 6.3 Builds, units, probe, suite (RUN)

**Builds.** `PB_BUILD_MAX_LOAD=12 sh pb-base-raw/build.sh`, from the working tree at `9abd85444` with the fix (its
`src/` is the commit's), each exit 0, version `2026.11-652-g9abd85444` (`ob78-leak/build.tsv`): `kbp-c4`
(`-Dzig-reprs=false`), `kbp-zz` (default), `kbp-a4` (`-Dzig-reprs=false -Dasan=true`).

**Units.** `kb-final-fixes-raw/unit.sh ob78-leak/unit`: the three selections exit 0, each Build Summary 93/93 steps,
365/377 tests passed (12 skipped): repr-test 187 pass, gc-test 62 pass and 5 skip, shim-test 13 pass, hash-str-test
103 pass and 7 skip. The same as `ob78-ob92/unit/unit.tsv`.

**Probe.** `ob78-leak/probe.sh`: the final review's probe (`ob-repro/KB-final-review/run.sh`, `row-start`, both
settings), the runs `second` and `i1` of `ob78-ob92/ob78-probe.sh`, on `kbp-c4` and `kbp-zz`, and under ASan on
`kbp-a4` with `detect_leaks=0` as there and once more (`second`) with `detect_leaks=1`. All 14 runs exit 0
(`probe/exits.txt`). With the prefix names and the work directory's name made equal, each report is the same as its
row in `ob78-ob92/ob78-after/` (which also has `kbq-d4`; no `d4` prefix was built here). The `detect_leaks=1` run
has no LeakSanitizer report.

**Suite.** nqp through `pb-maketest-driver.sh` on `kbp-zz`: PASS, Files=150, Tests=13746, the probe maps
`kbp-zz/lib/libmoar.so`; the verdict list is byte-identical to `ob78-ob92/suites/nqp-kbq-zz.list`
(`ob78-leak/suites/`).

### 6.4 Prefixes and files left

- Prefixes `kbp-c4`, `kbp-zz`, `kbp-a4` under `<MoarVM>/.superpowers/pb/`. Work directories in
  `.superpowers/pb/kbp-work/` (`leak/`, `probe/`), not committed.

### 6.5 What I am unsure about

- `gc_free` frees the reader at once, not at a safe point, as before the fix. Whether an entry of
  `tc->serialization_reader_entries` can still name a reader whose context is collected was not examined; the fix
  does not change it.
- Rakudo's `make test` was not run on `kbp-zz` (not asked; the change is in a free path only).
- The review's I2 (P6opaque stub with NULL `REPR_data`), M1-M3 are not touched by this fix.

## 7. OB193 and OB194

The owner's ruling of 2026-12-10: "yes on OB193; yes on OB194". These are the review's I2 (OB193) and M2 (OB194), and
M1 bears on the probes ("OB78 and OB92, reviewed 2026-12-10", `kb-reviews.md`). Two C commits on `zig-known-bugs`,
after `fa076f1f3`. Outputs are in `kb-final-fixes-raw/ob193-ob194/` (the home directory is written `<home>`).

| item | commit | test | fails before the fix | rows changed |
|---|---|---|---|---|
| OB193 | `091b13ef5` An object of an STable stub without REPR data is marked and freed (OB193) | three unit tests (7.1); the review's `ROBOpaque.nqp` with `full-gc.nqp` (`probe/`) | yes: the three children die of SIGSEGV (`logs/ob193-unit-before-default.log`); the probe exits 139, or 66 under ASan (7.3) | none |
| OB194 | `1db91c0b0` A refused load empties the code slots of the closures its run stored (OB194) | a new row of the OB78 demand test and an extended unwind test (7.2); the probe `probe/clos-sc.nqp` | yes: both tests, with the new list declared and not used (`logs/ob194-unit-before-default.log`); the probe returns the closure (7.3) | none |

### 7.1 OB193 (READ, RUN)

**The defect (READ).** `stub_stable` allocates the STable stub and calls the REPR's `deserialize_stable_size`, which
sets the size. `stub_object` then allocates objects of it with that size (P6opaque's `allocate` only checks
`st->size`). The REPR sets `st->REPR_data` at the end of the row's read (P6opaque.c, `deserialize_repr_data`). A row
that is refused before then leaves the STable, and every object stubbed of it, without REPR data. Before OB78 such an
object stayed in its slot, and a full collection marked it: P6opaque `gc_mark` read `repr_data->...` (P6opaque.c 144
at `fa076f1f3`). After OB78 the object is out of its slot and is freed: `gc_free` read `repr_data->gc_cleanup_slots`
(164).

**The fix (READ).** The per-object hooks that the collector and the heap snapshot call now return first when the
STable has no REPR data. Such an object is zeroed (gen2 allocation) and holds nothing. This is the same check that
`gc_free_repr_data` and `gc_mark_repr_data` already make.
- P6opaque: `gc_mark` returns; `gc_free` skips the loop over nested REPRs, and still frees a replaced body.
- VMArray: `unmanaged_size` returns 0 and `describe_refs` returns, in C (VMArray.c) and in Zig (`elements.zig`
  `unmanagedSize`, `mark.zig` `describeRefs`). `gc_mark` already returned for an empty array before its read. The
  Zig follows the C, as the rule says (a bug found in the C is fixed in both).
- NativeRef, CStruct, CPPStruct and CUnion: `gc_mark` returns. CStruct and CArray: `unmanaged_size` returns 0.
- The `VMArray.c` line references in the Zig comments (`elements.zig`, `spesh.zig`, `vmarray_serial_test.zig`) follow
  the moved lines (4 more past `unmanaged_size`, 9 more past `describe_refs`). No other file refers to lines of the changed C files.

**The REPRs checked (READ).** The hooks the collector calls on an object are `gc_mark`, `gc_free` (and through it a
nested `gc_cleanup`) and `unmanaged_size` (collect.c, at promotion). The heap snapshot calls `describe_refs`, or
`gc_mark` without it, and `unmanaged_size` (heapsnapshot.c 474-481). A table of each C REPR's hooks that name
`REPR_data` was made from the REPR tables, and then each was read:

| REPR | hook | before | now |
|---|---|---|---|
| P6opaque | `gc_mark`, `gc_free` | read at once | fixed |
| VMArray (C and Zig) | `unmanaged_size`, `describe_refs` | read at once | fixed |
| VMArray (C and Zig) | `gc_mark`, `gc_free` | `gc_mark` returns for `elems == 0` first; `gc_free` does not read it | unchanged |
| NativeRef | `gc_mark` | read at once (`ref_kind`) | fixed |
| CStruct, CPPStruct, CUnion | `gc_mark` | read at once (`num_child_objs`) | fixed |
| CStruct, CArray | `unmanaged_size` | read at once | fixed |
| CArray | `gc_cleanup` (from `gc_free`) | reads only when `body->managed`, which is 0 in a stub | unchanged |
| MultiDimArray | `gc_mark` | reads only when `body->slots.any`, NULL in a stub; `allocate` refuses without REPR data, so the reader cannot stub an object | unchanged |
| P6int, P6num, P6str (C and Zig), P6bigint, the other C REPRs | all | do not read REPR data in these hooks | unchanged |

Whether a program can reach the native-call rows is not shown. A unit written by NQP or Rakudo has no instances of
them (the review: "Missing serialize REPR function" for CStruct and CArray). A damaged unit can name any STable in a
concrete object row, and `stub_object` calls the REPR's `allocate` for it, so they are fixed with the rest.

**Unit tests (RUN).** Each runs the hook in a forked child (`childRun`):
- "an object whose STable has no REPR data is marked and freed by full collections (OB193)" (`p6opaque_test.zig`):
  a P6opaque type made by `type_object_for`, its size set as the reader sets it, no REPR data, and an object of it
  in the second generation. The object is rooted, and one full collection is made (the promoted-bytes count is
  raised past the threshold of `is_full_collection`); then it is not rooted, and a second full collection frees it.
  Before the fix the child died of SIGSEGV after "REPR data: none", at the first collection
  (`logs/ob193-unit-before-default.log`, and `logs/ob193-unit-p6opaque-unfixed.log` with only P6opaque.c taken back
  to `fa076f1f3`, after the test was corrected: its first version compared an STable pointer that the first
  collection moves).
- "on a stubbed STable without REPR data the heap snapshot's hooks read nothing (OB193)"
  (`vmarray_elements_test.zig`): `unmanaged_size` and `describe_refs` on an empty array whose type's REPR data is
  taken away, the Zig functions and the linked library's (C or Zig as `-Dzig-reprs` selects). Before: SIGSEGV.
- "the collector's hooks of an object whose STable has no REPR data read none (OB193)" (`nativecall_rows_test.zig`):
  `gc_mark` of NativeRef, CStruct, CPPStruct and CUnion, and `unmanaged_size` of CStruct and CArray, on an object
  of a fresh STable sized by the REPR's `deserialize_stable_size`. Before: SIGSEGV at row 0 (NativeRef `gc_mark`).
  A later row did not run before the fix, because the test stops at the first failed row.

### 7.2 OB194 (READ, RUN)

**The defect (READ).** `deserialize_closure` clones the static code and binds the clone into `codes_list`, which is
the context's `root_codes`. It then reads the closure's code object (`MVM_sc_get_object`, which stubs it if needed),
its name and its outer context (`deserialize_context`). A refusal after the bind removes the reader. Since OB78 it
also empties the code object's slot, but the clone stays in `root_codes`. The clone holds the stub of its code
object, and no outer context if the refusal came first. `MVM_sc_get_code` returns a non-null entry of a context
that is not working, without a demand. `MVM_serialization_demand_code` without a reader returns it too. So another
context's reader that refers to the closure is handed it.

**The fix (READ).**
- The reader has a third list, `run_stored_closures` (`serialization.h`). `deserialize_closure` adds the code slot
  to it after the bind. It is the only place that stores into the code list during a run.
- `end_run` clears it with the other two.
- `empty_run_stubbed_slots` (called by `free_reader`, for `fail_deserialize` and the unwinder) binds NULL into each
  recorded slot of `codes_list` that is within its elements. NULL is what an unread slot holds.
  `MVM_serialization_free_reader_blocks` frees the list, so both the free path and SCRef's `gc_free` free it.
- A later lookup finds an empty slot of a context without a reader. `MVM_sc_get_code` sends it to the demand, and
  the demand refuses it with E1's text for codes: "No code object at index 2 of serialization context 'ROB194_A': the
  slot is empty and the context has no reader (a load of it failed, or nothing was stored there)". E1 has a code
  text (`throw_empty_slot_without_reader`, slot kind "code object"), so no other refusal was needed.
- The unwinder's comment no longer says the code objects the run read stay. It now says: the closures the run stored
  are emptied too; what stays is a repossession's slot, the static code objects, the contexts the run read (they are
  reached only through the closures, and the reader's array of them goes with the reader), and what earlier runs
  returned. `empty_run_stubbed_slots` and `end_run` say the same.
- Not touched: the contexts the run read, the clone's tags (its context is still the clone's SC), and
  `MVM_sc_disclaim`, which demands each empty code slot and so now throws for an emptied closure, as for any other
  empty slot.

**Unit tests (RUN).**
- The OB78 demand test is now "a refused demand leaves no stub in its slot, nor its closure in the code list (OB78,
  OB194)" (`serialization_demand_test.zig`). It has a new row, `.code`: code slot 0 holds a static code object (a
  `BOOTCode` instance), and slot 1 is closure 0, whose row names string 5 of a heap of one string. The lookup of slot
  1 clones slot 0 into slot 1 and is refused when it reads the name ("Attempt to read past end of string heap
  (index 5)"). At exit the child reports the code slots. Before: "code slot 1: holds the closure". After: "code slot
  1: empty; code slot 0: kept".
- The OB78 unwind test is now "a removed reader empties the slots its run stubbed and the code slots of its
  closures, and only those" (`serialization_unwind_test.zig`). The code list has four entries, and the run's record
  holds 3 and 7 (past the end). After the unwinder, slot 3 is empty, slots 0 to 2 are kept, and there are still four
  elements.
- Both failed before the fix (`logs/ob194-unit-before-default.log`), with the field declared in `serialization.h`
  and not used, so that the second could be built.

### 7.3 The probes (RUN)

`probe/probe.sh` runs each probe in both settings. It uses the probe's nqp on the plain prefixes, and `kba-zz`'s nqp
under ASan on `*-a4`. `probe/before.sh TAG ...` runs the set:
- OB193: the review's `ROBOpaque.nqp` (STable 3, `row-start`) with `use-rob.nqp` and `full-gc.nqp`, not changed,
  in two modes: `alloc` (the review's run: about 60 MiB promoted between collections) and `heap`. In `heap` mode the
  copy of `use-rob.nqp` is given the heap profiler's `path`, which it needs (`profile.c`); without it the mode exits
  1 at `nqp::mvmstartprofile`. Also `ROBArray.nqp` (VMArray, STable 3, `row-start`) in `heap` mode, and the
  undamaged `ROBOpaque` as the control.
- OB194: `probe/clos-sc.nqp`, two contexts made with `nqp::serialize` in a first run (`ROB_STEP=write`), as nqp's
  `t/serialization/03-closures.t` makes them. A precompiled NQP unit cannot hold a closure taken at compile time: a
  `my constant` closure fails to compile ("Missing serialize REPR function for REPR MVMCode", or "missing static
  code ref for closure"). Context A holds a type (object 0), a hash (object 1) whose `do` is a closure of static code
  1 with an outer context (`$x = 7`), and that closure's code object (object 3, an instance of the type). Context
  B's object 0 is a hash with the same closure, which B refers to by its index in A's code list (2).
  `probe/damage-closure.py` damages, in `a.ser`, the closure's context row:
  - `context-sc`: the static code's context becomes 99 (`fail_deserialize`, "Invalid dependencies table index");
  - `context-code`: its index becomes 999999 (the unwinder: "Probable version skew ... no code ref").

  The second run (`ROB_STEP=read`) asks for A's object 1, which is the first demand and reads the closure. It then
  reads B and asks for its object 0: B's reader looks the closure up in A, which is the second demand. If B returned
  the closure, the run calls it, looks at its code object, runs two nursery collections, and calls it again. On the
  ASan prefix this runs with `detect_leaks=1`, and `context-sc` runs once more with `--full-cleanup`.

"Before" is `kbp-*`, whose `src/` is that of `fa076f1f3` (`exits-before.txt`, `report-before-*.txt`). "After" is
`kbn2-*` at `1db91c0b0` (`exits-after.txt`, `report-after-*.txt`). Each cell is both settings.

| probe | before: `kbp-c4`, `kbp-zz` | before: `kbp-a4` | after: `kbn2-c4`, `kbn2-zz` | after: `kbn2-a4` |
|---|---|---|---|---|
| ROBOpaque, no damage | exit 0, "first: 7 ... second: 7" | exit 0 | the same | the same |
| ROBOpaque `row-start`, `alloc` | **exit 139** after "first: caught: Invalid dependencies table index encountered (index 24)" | **exit 66**: SEGV in `gc_free` P6opaque.c:164, from `freeGen2Unmarked` | exit 0, "second: caught: No object at index 7 of serialization context 'ROBOpaque.nqp': the slot is empty ..." | exit 0, the same, no ASan report |
| ROBOpaque `row-start`, `heap` | exit 0, second refused as after | exit 0 | exit 0 | exit 0 |
| ROBArray `row-start`, `heap` | exit 0, "second: caught: No object at index 5 ..." | exit 0 | the same | the same |
| clos-sc, no damage | exit 0, "B second: the closure returned", "call: 7" twice | exit 0, no LeakSanitizer report | the same | the same |
| clos-sc `context-sc` | exit 0, **"B second: the closure returned"**, "call: " (empty, not 7), "code object: concrete" | the same, exit 0 | exit 0, "B second: caught: No code object at index 2 of serialization context 'ROB194_A': the slot is empty and the context has no reader ..." | the same, exit 0, no report |
| clos-sc `context-code` | the same as `context-sc` | the same, exit 0 | the same as `context-sc` | the same, exit 0, no report |
| clos-sc `context-sc`, `--full-cleanup` | (not run) | **exit 66**: SEGV in `gc_free` P6opaque.c:164, from `freeGen2Unmarked` in `MVM_gc_global_destruction` | (not run) | exit 0, no report |

- The last row is OB193 reached through OB194. The demand of A's object 1 stubs the code object (object 3) and,
  through `read_object_table_entry`, the STable of its type (a nested demand, which only stubs). The context row is
  refused before the work loop reads that STable. So the code object has an STable without REPR data, and global
  destruction frees it.
- The `heap` rows do not reach the stub. The heap profiler makes a collection full only past the same 20 MiB minimum
  (`is_full_collection` checks the minimum first). So `force_gc` alone, which is all that `rob_full_gc` does in
  that mode, freed nothing. After OB78 the snapshot also does not reach a stub that is out of its slot. The review's
  note on `full-gc.nqp` ("every collection is then full") does not hold. No probe of this record calls VMArray's
  `describe_refs` or `unmanaged_size` on a stub. That fix rests on the unit test.
- Before the fix, in the `clos-sc` runs, the closure is called with no outer context. Its `$x` reads as null, and
  the call prints an empty string.

**OB78's probe and leak run (RUN).**
- `ob78-probe.sh` is `ob78-leak/probe.sh` on the `kbn2-*` prefixes (outputs `ob78-probe/`). It runs the final
  review's `run.sh` in `row-start` mode, both settings, in two forms: `second` and `i1`. They run on `kbn2-c4` and
  `kbn2-zz`, and on `kbn2-a4` with `detect_leaks=0`, plus `second` once more with `detect_leaks=1`. All 14 runs exit
  0. With the prefix names, the work directories and the ASan PIDs made equal, each report has 0 differing lines
  from its row in `ob78-leak/probe/`.
- `leak.sh` is `ob78-leak/leak.sh`, writing to `leak/` and working in `kbn2-work/leak`. On `kbn2-a4` all 7
  programs exit 0 with no LeakSanitizer report, and no test file prints `not ok` (`leak/summary.tsv`).

### 7.4 Builds, units, rows, suites (RUN)

**Builds.** All three are at `1db91c0b0`, built with `PB_BUILD_MAX_LOAD=12 sh pb-base-raw/build.sh`. Each exits 0,
and the version of each is `2026.11-656-g1db91c0b0` (`logs/build.tsv`).

| prefix | options |
|---|---|
| `kbn2-c4` | `-Dzig-reprs=false` |
| `kbn2-zz` | (default) |
| `kbn2-a4` | `-Dzig-reprs=false -Dasan=true` |

**Units.** `kb-final-fixes-raw/unit.sh ob193-ob194/unit` ran at `1db91c0b0`. The three selections all exit 0, each
with Build Summary 93/93 steps and 368/380 tests passed (12 skipped) (`unit/unit.tsv`):

| root | each of default, VMArray, false | at 6.3 |
|---|---|---|
| repr-test | 190 pass | 187 |
| gc-test | 62 pass, 5 skip | the same |
| shim-test | 13 pass | the same |
| hash-str-test | 103 pass, 7 skip | the same |

`repr-test` has the three new tests of OB193. OB194 changed two existing tests: it added a row to one and checks
to the other.

**Rows.** `ob193-ob194/rows.sh` (`ob78-ob92/rows.sh` without KB4) ran KB2 `run.sh` and `run-part2.sh` and KB3
`run.sh` on `kbn2-zz`, and the same on `kbn2-a4` under ASan, with `kba-zz`'s nqp and the evidence's options
(`kb-evidence-raw/master.sh`). `ob193-ob194/compare.py` (`ob78-ob92/compare.py` for these prefixes) compares each
output with the evidence's tip row (`kb-evidence-raw/rows/<dir>/kbt-*`) and with OB78's row
(`ob78-ob92/rows/<dir>/kbq-*`). It first normalises paths, prefix names, ASan PIDs and addresses
(`rows/compare.txt`).

All 24 comparisons have 0 differing lines: three scripts, two builds, two settings, and two rows to compare with. No
row changed, and none was meant to. The rows do not reach a full collection that meets an object of a refused
STable row, or a closure whose read is refused. The changes intended are the probes' rows in 7.3.

**Suites on `kbn2-zz`.** Both ran through `pb-maketest-driver.sh` (`suites/`). The probes map
`kbn2-zz/lib/libmoar.so`.
- nqp: PASS, Files=150, Tests=13746. The verdict list is byte-identical to `ob78-leak/suites/nqp-kbp-zz.list`.
- Rakudo `make test`: exit 2, Files=600, Tests=11182. The one notok is `t/04-nativecall/02-simple-args.t`, as before.
  The verdict list is byte-identical to `ob78-ob92/suites/rakudo-kbq-zz.list` and to `suites/rakudo-kbr-zz.list`.

### 7.5 Prefixes and files left

- Prefixes `kbn2-c4`, `kbn2-zz` and `kbn2-a4` are under `<MoarVM>/.superpowers/pb/`, at `1db91c0b0`.
- The work directory `.superpowers/pb/kbn2-work/` holds the probes' (`probe/`), the leak run's, OB78's probe's and
  the rows' work directories, the unit logs as written, and the drafts. It is not committed.

### 7.6 What I am unsure about

- **A full collection after a closure is read through `nqp::deserialize` panics, with no damage.** The first form of
  `clos-sc.nqp` ran `rob_full_gc` (`full-gc.nqp`) after the undamaged demand of A's object 1. It panicked with
  "MoarVM panic: Internal error: invalid thread ID ... in GC work pass" (or "zeroed target thread ID") on `kbp-c4`,
  `kbp-zz`, `kbt-zz` and `kbq-d4`. On `kbp-a4` it panicked the same way, with no ASan report.
  - Narrowed: reading A without a demand, or a demand of object 0, 2 or 3 (0 is the type, 3 the code object), then
    full collections: no panic. A demand of object 1 (the hash, which reads the closure and its context): panic. Nursery
    collections alone: no panic.
  - The `kbq-d4` backtrace ends in `pushWorkToThreadInTray` from `passLeftoverWork`: a collectable whose owner field
    is garbage was on the worklist.
  - It is not caused by either fix (it happens on `kbt-zz`, the evidence's tip), and it was not investigated
    further. The probe was changed to nursery collections. It may be a defect in reading closures or contexts (an
    unmarked reference from a deserialized frame, perhaps), or a misuse in the probe: the closure's static code
    refs come from a second compilation of the same file. A register row is for the owner.
- **The native-call REPRs and NativeRef.** Their fixes rest on the unit test alone. No program was found that
  stubs an instance of them.
- **`gc_free` of P6opaque alone.** The unit test's first collection crashed in `gc_mark` before the fix. That the
  second collection, which now prints "freed", ran `gc_free` on the object is read from the code (an unrooted gen2
  object at a full collection), not observed. ASan's `gc_free` SEGV in the `alloc` probe before and its absence after
  is the evidence for `gc_free`.
- **OB194's emptied clone.** An object the failed run read can still hold the clone (for example A's hash, which is
  now out of its slot), as an object holds an emptied stub under OB78. Nothing in the program was handed either.

## 8. OB197 and OB198

The owner's ruling of 2026-12-10: "yes on OB197; yes on OB198". These are the review's I1 (OB197) and M2 (OB194's
disclaim, which joined OB198) ("OB193 and OB194, reviewed 2026-12-10", `kb-reviews.md`). Two C commits on
`zig-known-bugs`, after `63bc3c8c5`. Outputs are in `kb-final-fixes-raw/ob197-ob198/` (the home directory is written
`<home>`); the work directories are under `.superpowers/pb/kbm2-work/`, not committed.

| item | commit | test | fails before the fix | rows changed |
|---|---|---|---|---|
| OB197 | `e55f0b85f` MVMHash's reader stores each key through the write barrier (OB197) | a new unit test (8.1); the review's `ob197.nqp` with full collections (`probe/`) | yes: the unit test (`logs/ob197-unit-before-default.log`); the probe panics, exit 17 on `kbn2-c4` and `kbn2-zz`, exit 1 on `kbt-cs` (8.3) | none |
| OB198 | `a8fae9b6d` MVM_sc_disclaim skips empty slots and demands nothing (OB198) | a new unit test, a row per slot kind (8.2); the probe `probe/disclaim.nqp` | yes: SIGSEGV (objects, STables), the E1 refusal (codes) (`logs/ob198-unit-before-*.log`); every disclaim probe exits 139, or 66 under ASan (8.3) | none |

### 8.1 OB197 (READ, RUN)

**The defect (READ).** As the review's I1. `deserialize` (MVMHash.c) inserts each key with
`MVM_str_hash_insert_nocheck`, and only the value goes through `MVM_ASSIGN_REF`. The hash and its value are old, so
that barrier never fires, and a young key leaves the old hash off the remembered set.

**The fix (READ).** After the insert, `MVM_gc_write_barrier(tc, &(root->header), &(key->common.header))`, as
`bind_key` and `copy_to` store their keys. MVMHash is C in every selection, and there is no Zig twin.

**The readers checked (READ).** Each REPR `deserialize` and `deserialize_repr_data`, and the serialization reader's
own stores, for an object or string read and stored into an old object (or an STable) without a barrier:

| reader | what it stores | how |
|---|---|---|
| MVMHash `deserialize` | key, value | value `MVM_ASSIGN_REF`; key: **plain insert, fixed** |
| P6opaque `deserialize` | attributes (`set_obj_at_offset`), flattened bodies through their REPR | `MVM_ASSIGN_REF` |
| P6opaque `deserialize_repr_data` | flattened STables, auto-viv values, class keys, attribute names | `MVM_ASSIGN_REF` on the STable |
| VMArray (C and Zig `serial.zig`) `deserialize`, `deserialize_repr_data` | object and string slots, `elem_type` | `MVM_ASSIGN_REF` / `moar.assignRef` |
| MultiDimArray `deserialize`, `deserialize_repr_data` | object and string slots, `elem_type` | `MVM_ASSIGN_REF` |
| P6str (C and Zig `p6/str.zig`) | the string | `MVM_ASSIGN_REF` / `moar.assignRef` |
| P6int, P6num (C and Zig), P6bigint, CPointer, ReentrantMutex | natives, C memory | nothing collectable |
| KnowHOWREPR, KnowHOWAttributeREPR | name, attributes, methods, type | `MVM_ASSIGN_REF` |
| NFA | fates, string edges | `MVM_ASSIGN_REF` (OB122) |
| NativeCall | arg info, resolver and its argument | `MVM_ASSIGN_REF` |
| CStr | the string | `MVM_ASSIGN_REF` |
| CStruct, CPPStruct, CUnion (`MVM_nativecall_deserialize_struct_repr_data`), CArray, NativeRef `deserialize_repr_data` | member types, flattened STables, class keys and name maps, `elem_type` | `MVM_ASSIGN_REF` on the STable |
| ConcBlockingQueue, Semaphore, ConditionVariable, Decoder, HashAttrStore, Uninstantiable, the other REPRs | (no `deserialize`) | - |
| serialization.c: STable rows (HOW's context, WHAT, WHO, type check cache, boolification method, parameterizer, parametric type and parameters), the container specs' `deserialize` (code pair, value-desc), closures (code object, name, outer), contexts (lexicals, outer), `read_hash_str_var`, the VM arrays, `owned_objects`, the SC's root lists, the lazy HOW (6model.c) | | `MVM_ASSIGN_REF`, or `bind_key` / `bind_pos` / `push` (barriered) |

No other reader stores without the barrier. The only other inserts into a hash body are HashAttrStore's (barriered,
and it has no `deserialize`) and VM-internal tables (`sc_weakhash`, the native callback cache, debug locals), which
are not GC objects' bodies.

**Unit test (RUN).** "a hash read with a young key is put on the remembered set (OB197)"
(`mvmhash_deserialize_test.zig`, in `repr-test`), after the NFA test of OB122. A nursery string is entry 1 of a
writer's heap (entered by hand, as `p6str_test.zig` enters its strings: a new entry's index would be boxed with the
current HLL's type, and the test runs no frame). The row is one entry, the key and a null value, so that only the
key's barrier can remember the hash. An MVMHash allocated in the second generation reads it through the linked
library's `deserialize`, with the writer's heap. The test checks one element, the key found, the key still young, and
the hash on the remembered set. Before the fix it failed (`logs/ob197-unit-before-default.log`, "failed without
output"). The test prints nothing, so which check failed is not shown; the fix changes only the barrier, and after it
the test passes, so it was the last check.

### 8.2 OB198 (READ, RUN)

**The defect (READ).** `MVM_sc_disclaim` resets the context tag of each object and STable in the context's slots and
of each code object in its code list. It read `obj->header` and `stable->header` without a check, so an empty slot
crashed it: one never filled (`scsetobj` at index 2 of a new context), one not read yet (a lazy context whose objects
were not all demanded), or one a refused load emptied (OB78). For an empty code slot it called
`MVM_serialization_demand_code`, which for a context without a reader throws E1. So after a refused load (OB194's
emptied closure slot, or a closure slot never read) it threw with the objects and STables reset and the codes not.

**The fix (READ).** An empty object or STable slot (NULL), or an empty code slot (`MVM_is_null`), is skipped, and
nothing is demanded, with or without a reader: an empty slot holds nothing that names the context, and a closure not
read yet has no code object to reset. The rest is unchanged (`num_objects` and `num_stables` set to 0, `root_codes`
to NULL).

**The callers (READ).** The only caller is the `scdisclaim` op (interp.c). nqp maps `nqp::scdisclaim` to it; no nqp or
Rakudo source uses it (grep of both checkouts). Its commit (`5220f5243`, 2015) gives the purpose: deserialize a
context, throw it away, and serialize the objects into another. Nothing depends on the demand: it made closures that
nothing refers to, only to reset their tag.

**Unit test (RUN).** "a context without a reader is disclaimed past its empty slots (OB198)"
(`serialization_demand_test.zig`). Each row runs in a forked child: a new context without a reader holds, in slot 2
of one kind (object, STable, code), a value tagged with it, and slots 0 and 1 are empty. After the disclaim the child
prints the tag (cleared), `num_objects` 0, `num_stables` 0, and the code list dropped, and returns. Before the fix:
row 0 (objects) died of SIGSEGV (`logs/ob198-unit-before-default.log`). With only the STable check taken out, row 1
died of SIGSEGV (`logs/ob198-unit-before-stable-row.log`); with only the code change taken out, row 2 threw "No code
object at index 0 of serialization context 'a context of the test': the slot is empty and the context has no
reader ..." (`logs/ob198-unit-before-code-row.log`). The after logs are `logs/ob197-unit-after-default.log` and
`logs/ob198-unit-after-default.log`.

### 8.3 The probes (RUN)

`probe/probe.sh TAG PREFIX...` runs six probes on each prefix, with the default settings (spesh on), and writes
`report-TAG.txt` and `exits-TAG.txt`. The plain prefixes run the probe's nqp; `*-a4` runs `kba-zz`'s nqp under ASan
(`detect_leaks=0`).
- `ob197-str`, `ob197-code`: the review's `ob197.nqp` with `full-gc.nqp` spliced in, not changed, `ROB_HOLD=str`
  (the hash holds a string) or `code` (it holds the closure), `ROB_WHAT=demand`: object 1 is demanded, then full
  collections.
- `ob198-*`: `probe/disclaim.nqp`, `clos-sc.nqp`'s context A (a type, a hash whose `do` is a closure with an outer
  context and a code object). `refused-sc` and `refused-code`: `a.ser` damaged by `ob193-ob194/probe/damage-closure.py`
  (`context-sc`, `context-code`); object 0 is asked for, then object 1 (refused), then A is disclaimed. `lazy`:
  undamaged, object 0 only, then the disclaim, with the reader still there. `never`: a new context with object slot 2
  and code slot 1 filled and the others never filled, disclaimed.

"Before" is `kbn2-c4`, `kbn2-zz`, `kbn2-a4` (at `1db91c0b0`), `kbq-d4` (debug, at `f5c28466b`), `kbt-cs` and `kbt-gs`
(`-Dgc-debug=1`, stress nursery; `kbt-gs` the C collector; at `584e20e69`). "After" is the `kbm2-*` builds at
`a8fae9b6d`: `kbm2-c4`, `kbm2-zz`, `kbm2-a4`, `kbm2-d4`, and `kbm2-cs`, `kbm2-gs` (built as `kbt-cs`, `kbt-gs`).

| probe | before: c4, zz | before: a4 | before: d4 | before: cs, gs | after: all six |
|---|---|---|---|---|---|
| `ob197-str` | **exit 17**, "invalid thread ID ... in GC work pass" (c4), "zeroed target thread ID in work pass" (zz) | exit 0 | exit 0 | **exit 1**, "Adding pointer ... to past fromspace to GC worklist" (cs); exit 0 (gs) | exit 0, "after: object 1 is VMHash" |
| `ob197-code` | **exit 17**, "invalid thread ID" | **exit 17** | **exit 17** | **exit 1**, "past fromspace" (both) | exit 0 |
| `ob198-refused-sc`, `-refused-code` | **exit 139** | **exit 66**: SEGV in `MVM_sc_disclaim` sc.c:409 (the object loop) | **exit 139** | **exit 139** | exit 0: object 1 refused ("Invalid dependencies table index encountered (index 99)", or "Probable version skew ... no code ref at index 999999"), "disclaim: done", object 0 in no context |
| `ob198-lazy` | **exit 139** | **exit 66**, the same SEGV | **exit 139** | **exit 139** | exit 0, "disclaim: done", object 0 in no context |
| `ob198-never` | **exit 139** | **exit 66**, the same SEGV | **exit 139** | **exit 139** | exit 0, "disclaim: done", object 2 and code 1 in no context |

- On the plain prefixes the lines a crashed probe printed last are lost with its buffered output (the 139 rows end at
  "A read: 4 objects"); the ASan rows show them (`refused-sc`: "A object 1: caught: Invalid dependencies table index
  ...", then the SEGV).
- `ob197-str` does not panic on every build before the fix: the stale key can land on a live object. The review's
  gc-debug rows were the other way round (`kbt-cs` "Invalid owner", `kbt-gs` "past fromspace"; `out-gcdebug.txt`).
  The `code` form panicked on all six. No after run panics, and `kbm2-a4` has no ASan report.
- The refused probes do not reach the code-slot throw: the disclaim meets an empty object slot first (the stubs the
  refused run emptied, and the objects not read). The throw is shown by the unit test's code row.

**OB78's probe, the leak run, OB193's and OB194's probes (RUN)** on the `kbm2-*` builds (`runs.sh`, `logs/runs.log`):
- `ob78-probe.sh` (`ob78-probe/`): all 14 runs exit 0. With the prefix names, the ASan PIDs and addresses made equal,
  each report has 0 differing lines from its row in `ob193-ob194/ob78-probe/`.
- `leak.sh kbm2-a4` (`leak/`): all 7 programs exit 0, no LeakSanitizer report, no `not ok`.
- `ob193-probe/before.sh after kbm2-c4 kbm2-zz -- kbm2-a4` (a copy of `ob193-ob194/probe/` that reads `clos-sc.nqp`
  and `damage-closure.py` from there; `ob193-probe/`): all 44 runs exit 0, and each of the 11 reports has 0 differing
  lines from `ob193-ob194/probe/report-after-*.txt`, normalised the same way.

### 8.4 Builds, units, rows, suites (RUN)

**Builds.** All at `a8fae9b6d`, with `PB_BUILD_MAX_LOAD=12 sh pb-base-raw/build.sh`. Each exits 0, and the version
of each is `2026.11-659-ga8fae9b6d` (`logs/build.tsv`).

| prefix | options |
|---|---|
| `kbm2-c4` | `-Dzig-reprs=false` |
| `kbm2-zz` | (default) |
| `kbm2-a4` | `-Dzig-reprs=false -Dasan=true` |
| `kbm2-d4` | `-Doptimize=debug -Dzig-reprs=false` |
| `kbm2-cs` | `-Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288` |
| `kbm2-gs` | `-Dzig-gc=false -Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288` |

**Units.** `kb-final-fixes-raw/unit.sh ob197-ob198/unit` ran at `a8fae9b6d`. The three selections all exit 0, each
with Build Summary 93/93 steps and 370/382 tests passed (12 skipped) (`unit/unit.tsv`):

| root | each of default, VMArray, false | at 7.4 |
|---|---|---|
| repr-test | 192 pass | 190 |
| gc-test | 62 pass, 5 skip | the same |
| shim-test | 13 pass | the same |
| hash-str-test | 103 pass, 7 skip | the same |

`repr-test` has the two new tests.

**Rows.** `rows.sh rows` (`ob193-ob194/rows.sh` for `kbm2-zz` and `kbm2-a4`) ran KB2 `run.sh` and `run-part2.sh` and
KB3 `run.sh`. `compare.py` compares each output with the evidence's tip row (`kb-evidence-raw/rows/<dir>/kbt-*`) and
with OB193's row (`ob193-ob194/rows/<dir>/kbn2-*`), after normalising paths (this run's rows directory included),
prefix names, ASan PIDs and addresses (`rows/compare.txt`). All 24 comparisons have 0 differing lines. No row
changed, and none was meant to: no row hands `nqp::deserialize` a heap of new strings or disclaims a context.

**Suites on `kbm2-zz`** (`pb-maketest-driver.sh`, `suites/`; the probes map `kbm2-zz/lib/libmoar.so`):
- nqp: PASS, Files=150, Tests=13746. The verdict list is byte-identical to `ob193-ob194/suites/nqp-kbn2-zz.list`.
- Rakudo `make test`: exit 2, Files=600, Tests=11182. The one notok is `t/04-nativecall/02-simple-args.t`, as before.
  The verdict list is byte-identical to `ob193-ob194/suites/rakudo-kbn2-zz.list`.

### 8.5 Prefixes and files left

- Prefixes `kbm2-c4`, `kbm2-zz`, `kbm2-a4`, `kbm2-d4`, `kbm2-cs` and `kbm2-gs` are under `<MoarVM>/.superpowers/pb/`, at
  `a8fae9b6d`.
- The work directory `.superpowers/pb/kbm2-work/` holds the probes', OB78's probe's, the leak run's and OB193's
  probes' work directories. It is not committed.

### 8.6 What I am unsure about

- **Disclaim with a reader still there.** The fix skips an unread slot of a lazy context rather than demanding it, and
  then, as before, sets `num_objects` and `num_stables` to 0 and `root_codes` to NULL while the reader stays. A later
  lookup of that context then throws for an object or STable ("no object at index"), and `MVM_sc_get_code` would read
  a NULL code list (`MVM_repr_elems` on NULL). That is pre-existing for every disclaimed context and not probed; no
  program uses the op.
- **OB197's unit test** shows only that the hash is on the remembered set, as OB122's NFA test does. It runs no
  collection. The probe shows the collection.
- **`ob197-str` before** did not panic on `kbn2-a4`, `kbq-d4` and `kbt-gs`. That a stale key there pointed at a live
  object is inferred from the panics elsewhere and from the review's gdb run, not observed.

## 9. OB141, after the review of OB198

The review of OB198 ("OB197 and OB198, reviewed 2026-12-10", `kb-reviews.md`, m1) found that since `a8fae9b6d` the
E-wave probe `review-ewave/disclaim-hole.nqp` ends on OB141's crash: the first disclaim finishes and sets `root_codes`
to NULL, and the second, on another thread, segfaults in `MVM_repr_elems` (reprconv.c:715) from `MVM_sc_disclaim`
(sc.c:432). One C commit on `zig-known-bugs`, after `0a8aa976f`. Outputs are in `kb-final-fixes-raw/ob141/` (the home
directory is written `<home>`); the work directories are under `.superpowers/pb/kbl-work/`, not committed.

| item | commit | test | fails before the fix | rows changed |
|---|---|---|---|---|
| OB141 (and OB199's code half) | `4be770a1f` A disclaimed context is disclaimed again without effect (OB141) | two new rows in OB198's unit test; `disclaim-hole.nqp` | yes: both rows SIGSEGV (`logs/ob141-unit-before-*.log`); the probe exits 139, 66 under ASan | none |

**The fix (READ).** In `MVM_sc_disclaim` a NULL code list counts as no codes (`count = root_codes ?
MVM_repr_elems(tc, root_codes) : 0`), so the code loop does nothing. The object and STable loops already do nothing
on a disclaimed context: their counts are 0 (`num_objects`, `num_stables`), and `root_objects` and `root_stables` are
not read. So a second disclaim leaves the context as the first left it: counts 0, `root_codes` NULL. `MVM_sc_get_code`
reads the same list; it now counts no codes for a NULL list too, so a code lookup after a disclaim takes the existing
past-the-end branch and throws "Probable version skew in pre-compiled '<description>' (cause: no code ref at index
N)". That text was chosen over E1's ("No code object at index N ...: the slot is empty and the context has no
reader"), because a context disclaimed mid-load (OB199) may still have its reader, and because an object lookup after
a disclaim already throws the matching "no object at index N" (its count is 0). The lookup no longer reaches the
demand.

**Unit test (RUN).** "a context without a reader is disclaimed past its empty slots (OB198)"
(`serialization_demand_test.zig`) gets an `AfterDisclaim` per row and two rows, both with a code in slot 2: row 3
disclaims again and expects "disclaimed again: objects 0, STables 0, code list dropped" and a return; row 4 looks up
code 2 and expects the throw above. Before the fix (sources at `0a8aa976f`), row 3 died of SIGSEGV
(`logs/ob141-unit-before-default.log`). With only the `MVM_sc_disclaim` change, row 4 died of SIGSEGV
(`logs/ob141-unit-before-code-row.log`). `kb-final-fixes-raw/unit.sh ob141/unit` ran with the fix in the working
tree (`unit/commit.txt`: `0a8aa976f` and the diff that became `4be770a1f`): the three selections exit 0, each with
Build Summary 93/93 steps and 370/382 tests passed (12 skipped); repr-test 192 pass, gc-test 62 pass and 5 skip,
shim-test 13 pass, hash-str-test 103 pass and 7 skip, as at 8.4 (`unit/unit.tsv`).

**Builds.** `kbl-c4` (`-Dzig-reprs=false`), `kbl-zz` (default), `kbl-a4` (`-Dzig-reprs=false -Dasan=true`), with
`PB_BUILD_MAX_LOAD=12 sh pb-base-raw/build.sh`, at `4be770a1f`: each exits 0, version `2026.11-661-g4be770a1f`
(`logs/build.tsv`).

**Runs (RUN).** `runs.sh`, one after the other (`logs/runs.log`):
- `probe/probe.sh TAG PREFIX...` runs `disclaim-hole.nqp`, `disclaim-object-hole.nqp` (both `review-ewave/`, not
  changed) and `ob197-ob198/probe/disclaim.nqp` in its four modes, as `ob197-ob198/probe/probe.sh` runs them; plain
  prefixes with the probe's nqp, `*-a4` with `kba-zz`'s nqp under ASan (`detect_leaks=0`). Before is `a8fae9b6d`'s
  `kbm2-c4`, `kbm2-zz`, `kbm2-a4` (run only); after is `kbl-*` (`exits-*.txt`, `report-*.txt`):

| probe | before: kbm2-c4, kbm2-zz | before: kbm2-a4 | after: kbl-c4, kbl-zz, kbl-a4 |
|---|---|---|---|
| `disclaim-hole` | **exit 139** | **exit 66**: SEGV in `MVM_repr_elems` reprconv.c:715 from `MVM_sc_disclaim` sc.c:432 | exit 0: "disclaim: done", "thread: disclaim done", "end" |
| `disclaim-object-hole` | exit 0, "end" | exit 0 | exit 0 |
| `ob198-refused-sc`, `-refused-code`, `-lazy`, `-never` | exit 0 | exit 0 | exit 0 |

- `ob78-probe.sh` (`ob78-probe/`): all 14 runs exit 0. With the prefix names, ASan PIDs and addresses made equal, each
  of the 5 reports has 0 differing lines from its row in `ob197-ob198/ob78-probe/`.
- `leak.sh kbl-a4` (`leak/`): all 7 programs exit 0, no LeakSanitizer report.
- nqp `make test` on `kbl-zz` (`pb-maketest-driver.sh`, `suites/`; the probe maps `kbl-zz/lib/libmoar.so`): PASS,
  Files=150, Tests=13746. The verdict list is byte-identical to `ob197-ob198/suites/nqp-kbm2-zz.list`.

No KB row, Rakudo suite or roast was rerun: no row disclaims a context.

**Prefixes and files left.** `kbl-c4`, `kbl-zz`, `kbl-a4` under `<MoarVM>/.superpowers/pb/`, at `4be770a1f`; the work
directory `.superpowers/pb/kbl-work/`.

**What I am unsure about.**
- Other readers of `root_codes` still assume a list: `MVM_sc_set_code` (sc.h, `scsetcode`), `MVM_sc_find_code_idx`
  (sc.c; its cached index no longer matches once the tag is cleared, so it walks the list) and the serializer's
  `writer->codes_list` (serialization.c). Each would meet NULL on a disclaimed context; none was probed or changed
  (the brief named only the disclaim and `MVM_sc_get_code`). Only the code lookup of OB199 is covered here.
- A disclaim racing a demand or a second disclaim on another thread (no SC mutex) is unchanged; `disclaim-hole.nqp`
  finishes the first disclaim before it starts the second thread.
