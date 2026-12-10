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
