# Ported-bugs interlude: VMArray's first compose of a type in use (Task 4, area G: OB11; the array's row of OB39)

Plan `traces/llm/plans/2026-12-06-ported-bugs-interlude.md` (Task 4), spec
`traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md` (area G, decision 1, "Amendments after task 1").
Written 2026-12-07. The raw files named are in `pb-vmarray-raw/` (copies of what the runs left in
`.superpowers/pb/task4/`, which is not committed) and in `ob-repro/pb-out-task4/`.

VMArray is C under `-Dzig-reprs=false` and Zig in the default build. Every change of this task is made
twice, C first, and the scratch pair of the verification is `pbt-c4` (`-Dzig-reprs=false`) against `pbt-zz`
(default), both at `129f3fae1`.

## 1. Commits

MoarVM, branch `zig-ported-bugs`, in order (Task 3 ended at `43eb7e23e`):

| commit | what | root cause |
|---|---|---|
| `33d67f380` | traces pointer: Step 0 (traces `301eb33`) | - |
| `566f1a2ca` | Step 0: the unit test and the differential cases of a sub-byte attribute a class inherits (section 8) | - |
| `af3df2a67` | traces pointer: the whole lines of area G's new cases, before the fix (traces `bb7b999`) | - |
| `d9f824102` | the unit tests, before the fix (three fail on it: section 6.1) | - |
| `74d00ce0b` | C: an array type records that it has been used (`allocate`, the `create` arm of `spesh`, `deserialize_repr_data`; one line in `src/spesh/args.c`) | the type cannot know it has arrays |
| `012df1b62` | Zig: the same three places | the same |
| `d437a4618` | C: `compose` refuses a first compose of a type in use to a kind other than object | OB11 |
| `ad11f6d74` | Zig: the same | OB11 |
| `de0fa8faa` | C: an array type marks the element type it takes its kind from (compose, `deserialize_repr_data`) | OB39, the array's row |
| `784eddebf` | Zig: the same | OB39, the array's row |
| `b04774f94` | the differential programs: the cases of the late compose and of the element type's mark | - |
| `129f3fae1` | Zig: the C line numbers in the comments of `serial.zig` and `spesh.zig` brought up to date (comments only) | - |

| `0bc5e4655` | Zig: one overlong line of a doc comment in `serial.zig` wrapped (comments only; section 7.4) | - |

The pointer commit of this record and the commit of `docs/zig-build.md` follow. The list of the new cases'
lines (`pb-expected/G-new-lines.tsv`, `generate-new-G.py`) is in `af3df2a67`, before the tests and before
every commit that changes `src/`.

## 2. Area G: what was wrong and what the code does now

A VMArray type that was never composed with an element type makes object arrays. #2081's rule refuses a
*second* compose to another kind, by `elem_type` being set. A *first* compose was allowed any kind although
arrays of the type existed: their slots, laid out and filled as object pointers, were from then on read as
integers, nums or strings (`cfix-open-bugs.md` OB11). The type could not know that it had arrays.

### 2.1 The byte, and the four places that set it

`type_has_been_used` is the byte of `MVMSTable` that Task 2 added for P6int and P6num (decision 1, amendment
1); `MVM_6model_note_type_used(st)` tests it before it stores. For an array type it is now set:

| where | C | Zig | what it covers | held by |
|---|---|---|---|---|
| the REPR's `allocate` (a function of its own; the slot was `MVM_gc_allocate_object` itself) | `VMArray.c` `allocate` 48-51 | `vmarray/serial.zig` `allocate`, named by `VMArray.zig` | `nqp::create`, `nqp::clone`, `nqp::list` and every `REPR(...)->allocate`; an array allocated while its STable is still a stub read from a file (the byte is in the STable, so the stub's missing REPR data does not matter) | unit: the slot on a type and on a stub STable; `vmarray_serial_test.zig` (the Zig table's slot); `repr_ops_test.zig` (the library's slot is not the collector's function); the cases `*.late.refused*` |
| the `create` arm of the REPR's `spesh` (it rewrites `create` to `sp_fastcreate`, which allocates without the slot) | `VMArray.c` `spesh` | `vmarray/spesh.zig` | a fast allocation that exists in specialised code, "even if no instance is alive" | `i8.late.emitted` (differential, the two settings differ by design); `PB-G-fast-emission` check 1 |
| `src/spesh/args.c`, where the slurpy positional array's `sp_fastcreate` is emitted | one line after the spesh slot is added (and a comment line) | (shared C) | the slurpy array of a language (`hllconfig`'s `slurpy_array`) | `PB-G-fast-emission` checks 2 and 3; the mutation of section 4.2 |
| `deserialize_repr_data` | `VMArray.c` 1574-1595 | `vmarray/serial.zig` `deserializeReprData` | a type read from a file: the file may hold arrays of it that the process has not asked for (amendment 2) | unit: the rows "a read"; the cases `late.type`, `late.array` of the serialization program, in the writer and in the cross-read |

The emission sites were looked for by `grep -rn sp_fastcreate src`: the array's own `spesh`, `args.c` for the
slurpy array, `optimize.c` (an exception object of `BOOTException` only) and the other REPRs' own functions.
`deopt.c` 174 allocates with the collector's function, for a P6opaque only (it reads the P6opaque REPR data
of the STable). Nothing in C or Zig compares a table's `allocate` slot with `MVM_gc_allocate_object`;
`args.c` goes by `REPR(array_type)->ID == MVM_REPR_ID_VMArray && !REPR(array_type)->initialize`, and the
array's `initialize` slot is still NULL.

### 2.2 The deserializer's direct allocations

`serialization.c` allocates arrays with `MVM_gc_allocate_object` directly, without the slot, in three
places: `read_array_var` (`BOOTArray`), `read_array_int` (`BOOTIntArray`) and `read_array_str`
(`BOOTStrArray`), 1806, 1860 and 1879. No other file does it for an array (`grep -rn
'MVM_gc_allocate_object(' src`). The byte is not set there, and that stays right: `BOOTArray`, which has
no element type, has arrays from the VM's start, made through the slot by `bootstrap.c`, so its byte is set
before any file is read; `BOOTIntArray` and `BOOTStrArray` have an element type from the VM's start, so
#2081's rule refuses them another kind whatever the byte says. The unit test holds the three facts (section
6.1). `serialization.c` is unchanged.

### 2.3 The refusal

`compose`, given an `array` entry with a `type`, works the new kind out (an object type means object slots)
and then, in this order:

1. an element type narrower than 8 bits is refused by `spec_to_repr_data`, as before (`MVMArray: Cannot
   compose an array of N-bit integers, element types need at least 8 bits`);
2. a type that has an element type and would get another slot type or element size is refused, as before
   (`MVMArray: Type <name> is already composed with another element kind`);
3. **new:** a type that has no element type, has been used, and would get a kind other than object is
   refused: `MVMArray: Type <name> already has instances and cannot be composed with another element kind`,
   `<name>` being the type's debug name or `<anon>` when it has none.

All three throw before anything is stored: the type keeps its slot type, its element size and its (absent)
element type, the element type the compose named is not marked (section 3), and the arrays that exist and
new ones are object arrays. Accepted as before: a first compose of a type in use to an object array (an
object element type, an `array` entry without a `type`, a compose without the `array` key), and any first
compose of a type nothing has used. After a refused first compose a compose to an object array is
accepted, and from then on rule 2 holds with its own text (the case `i8.late.refused.then`).

The message says "already has instances" also where no array was ever allocated (a fast allocation
emitted, a type read from a file): the text was settled on 2026-12-06 with decision 1's meaning of the
byte, "this type has been used".

Note 2026-12-07 (Task 7, after the hand-back): by the owner's word the text of rule 3 is now `MVMArray: Type <name> is already in use and cannot be composed with another element kind` (C `ef863ae07`, Zig `c0110e231`; list `pb-expected/G2.tsv`), and the element type's refusal of section 3 is P6int's and P6num's new text for a type that was never composed, `... is already in use and cannot be composed with another width ...` (list `pb-expected/D2.tsv`); rule 2's text and everything else in this record stand (`pb-evidence.md` section 16).

## 3. OB39, the array's row: the element type's mark

An array type takes its slot kind and element size from its element type's storage spec, at compose and
again when the array type is read from a file (`spec_to_repr_data`), and never asks the element type again.
A P6int or P6num type that nothing had composed or used could be the element type of an array type and then
be composed for the first time to another width: nothing wrong inside the process, but a serialized array
type is read back with the kind of the element type's *new* width, and its arrays' elements, written one
integer or num at a time, are stored at that width (`cfix-open-bugs.md` OB39).

Now `compose` and `deserialize_repr_data` call `MVM_6model_note_type_used` on the element type's STable,
**when the kind was taken from it**: when the resulting slot type is not the object kind. Area D's rule then
refuses the element type another width (`MVMP6int: Type <name> is already composed with another width or
signedness`, `MVMP6num: Type <name> is already composed with another width`); the compose that says what the
type already is stays accepted.

**The condition is a decision of this task** (section 9). The assignment says "it marks the element type's
STable as used"; the register's fix sketch says "where each of these lays storage out from a type, as
P6opaque does", and P6opaque marks an attribute's type only when the attribute is laid out inline. An
object element type gives object slots: nothing is laid out from it. Marking it would be harmful where the
element type is itself an array type: an array type that has no array would be "in use" and its own first
compose to a native kind would be refused with "already has instances". The case `elemtype.array.unmarked`
and a row of the unit test hold that an object element type is not marked.

Consequences:

- A compose that is refused (any of the three rules) marks nothing (`elemtype.refused.unmarked`).
- A second compose with another element type of the same kind, which rule 2 accepts, marks the new element
  type (`elemtype.int.second`).
- `BOOTInt`, `BOOTNum` and `BOOTStr` are marked at the VM's start: `bootstrap.c` composes `BOOTIntArray`,
  `BOOTNumArray` and `BOOTStrArray` with them. Nothing composes those three types afterwards (the nqp
  build, the Rakudo build and the two suites meet no refusal: section 7).
- A string element type is marked too (its kind is taken from the type's spec). P6str has no compose rule
  that reads the byte; the mark is for uniformity with the integer and num kinds and costs one byte store.

## 4. The reproductions

`ob-repro/PB-run.sh pb-out-task4 pb0-c4 pb0-zz pbt-c4 pbt-zz` (load 1.39 to 1.83 before the four prefixes;
`pb-out-task4/load.log`, `verdicts.tsv`):

| program | start builds `pb0-c4`, `pb0-zz` (`ba905bb5a`) | tip pair `pbt-c4`, `pbt-zz` (`129f3fae1`) |
|---|---|---|
| `PB-G-vmarray-compose.nqp`, both settings | BUG in 5 of 9 checks | fixed (9 checks) |
| `PB-G-fast-emission.nqp`, with the specialiser | BUG in 3 of 3 checks | fixed (3 checks) |
| `PB-G-fast-emission.nqp`, without | BUG in 1 of 3 checks | fixed (3 checks) |
| `PB-H-vmarray-copy.nqp`, both settings | fixed (11 checks) | fixed (11 checks) |

The verdicts of every other program are those of Task 3's run, on the start builds and at the tip
(`diff` of the two `verdicts.tsv` without the PB-G and PB-H rows), and `pbt-c4`'s are `pbt-zz`'s.

### 4.1 PB-G: OB11 before and after

`PB-G-vmarray-compose.nqp` is Task 1's program, unchanged but for a dated note in its header. Its five
checks of OB11, on the start builds and at the tip (both builds of each pair and both settings print the
same):

| check | start | tip |
|---|---|---|
| 1a an array of a never-composed type, the type then composed with an 8-bit integer type | composed; the array's first element read as an object: `DIED MVMArray: atpos I8 expected int register` | refused; `elems=3`, first element `a` |
| 1b a clone of such an array, then a 64-bit num type | composed; `DIED MVMArray: atpos expected num register` | refused; `elems=1`, `a` |
| 1c an array holding an object, then `str` | composed; `DIED MVMArray: atpos expected string register` | refused; `elems=1`, an object |
| 1d an empty array, then an 8-bit integer type; a push of an object | composed; `DIED MVMArray: push expected int register` | refused; pushed, `elems=1` |
| 1e arrays made in a hot loop, then a 32-bit unsigned integer type | composed; `DIED MVMArray: atpos U32 expected int register` | refused; `elems=1`, `a` |

At the tip each refusal prints `MVMArray: Type <the type's name> already has instances and cannot be composed
with another element kind` (since Task 7, 2026-12-07: `... is already in use and cannot be composed with
another element kind`; the note in section 2). Checks 2a and 2b (a compose to an object array of a type in use; a first
compose of an unused type to int8) are "as fixed" before and after, and so are 3a and 3b, which are row
31b's (section 5).

### 4.2 PB-G-fast-emission: the two emission sites, and a mutation

`PB-G-fast-emission.nqp` is new and **was written after the fix** (after `784eddebf`; the plan's "tests
first" is met for these paths by the differential case `i8.late.emitted` for the REPR's own emission, listed
in `af3df2a67`; for the slurpy array's emission there was no test before the fix: section 9). It is told its
setting, like `PB-D-fast-emission.nqp`, and runs with `MVM_SPESH_BLOCKING=1` under the specialiser.

1. A `create` of a never-composed array type in a branch that is never taken, in a routine that runs hot;
   the type is then composed with an 8-bit integer type. No array of the type is ever allocated. With the
   specialiser: accepted at the start, refused at the tip. Without: accepted before and after (a control:
   nothing has used the type).
2. The slurpy array's emission alone. A routine with a slurpy parameter is compiled for a language of its
   own, whose `slurpy_array` type the program sets. A thread of its own calls it 300 times while the
   language's type is a first type, sets the language's type to a second type, and runs other code until
   its spesh log is sent; the routine is specialised then, and `args.c` emits the allocation for the type
   the language has at that moment, the second, of which no array was ever made. The thread sets the first
   type again and composes the second with an 8-bit integer type. With the specialiser: accepted at the
   start, refused at the tip. Without: accepted before and after.
3. The same kind of routine simply run hot, its language's slurpy type a never-composed type: its arrays
   are made through the slot first and by specialised code afterwards. Accepted at the start, refused at
   the tip, in both settings (the slot's mark is enough for it).

**The mutation** for the one line outside the REPR (`pb-vmarray-raw/mutation/`): a scratch default build
`pbt-mu` of the tip's source without `MVM_6model_note_type_used(STABLE(array_type));` in `args.c`
(`mutation-no-mark-in-args.patch`) prints, with the specialiser, check 2 as `composed; a new array takes an
integer` ("BUG in 1 of 3 checks") and checks 1 and 3 as the fixed build does; without the specialiser all
three as the fixed build. So check 2 fails without the line and for no other reason. The file was restored
from a copy; `git diff --stat -- src` was empty afterwards.

**Check 2 depends on when the specialiser runs** (added 2026-12-07, Task 5 Step 0, from Task 4's review).
It shows the mark of `args.c` only if the routine is specialised in one window: after the thread has set
the language's slurpy type to the second type and before it sets the first type back. That holds when (a)
the thread's 300 calls do not fill its spesh log, so that nothing is specialised while the language still
has the first type (the log holds `MVM_SPESH_LOG_DEFAULT_ENTRIES`, 16,384 entries; the count of 300 is
chosen against that and against the specialiser's thresholds, and neither is pinned by the program); (b)
the filler loop that follows fills the log and sends it before the first type is set back; and (c) the
thread waits for the specialiser when it sends the log (`MVM_SPESH_BLOCKING=1`, which `PB-run.sh` sets for
this program). If the routine were specialised earlier, the instruction would be emitted for the first
type, of which arrays exist, the second type would stay unused, and the check would print `composed; a new
array takes an integer`: "BUG" on a build that has the line. If it were not specialised in the window at
all, the same. So a "fixed" of check 2 shows the mark; a "BUG" of check 2 on a build that has the line
would show first that the window was missed (a change of the log's size, of the thresholds or of the
specialiser's scheduling), and is not by itself a regression of the fix. The mutation above is what ties
the check to the line today, on this tree. Checks 1 and 3 do not depend on that timing beyond
`MVM_SPESH_BLOCKING=1`: check 1 only needs the routine specialised at some time before the compose, and
check 3 passes by the slot's mark alone.

## 5. Rows 22c and 31b: fixed before this branch, kept as checks

Both rows of `va-kind-differences.md` describe states the cfix campaign fixed; the owner dropped area H and
reduced area G to OB11 for that reason (amendments 3 and 4). `va-kind-differences.md` has a dated note for
both, with the commits: row 22c by `2041fa1b6` (C, upstream #2079) and `f8615ed40` (Zig); row 31b by
`6745ffde3` (C, upstream #2081) and `8a141e963` (Zig). All four are ancestors of the branch's start
`ba905bb5a`.

- **31b**: checks 3a and 3b of `PB-G-vmarray-compose.nqp` (a native array type recomposed with an object
  type is refused and stays native, with and without an array), "as fixed" on all four builds.
- **22c**: `PB-H-vmarray-copy.nqp`, 11 checks. Three of its expectations (1a, 1b, 2a) were those of the
  draft's area H, which is why the program said "BUG in 3 of 11 checks" on every build so far; `pb-base.md`
  section 3 left bringing them in line to this task. They now expect the ruled behaviour (a source that is
  not a VMArray refused with `MVMArray: Can only splice from a VMArray, got a <REPR name>` and the target as
  it was; a string array spliced into an object array), nothing else in the program changed, and it says
  "fixed (11 checks)" on the start builds and on the tip pair, in both settings.

No code changed for either row.

## 6. Tests

### 6.1 Unit tests, first

`d9f824102`, before any change of `src/` outside the tests. Each case runs against the Zig functions
directly and against the linked library (C under `-Dzig-reprs=false`, Zig in the default build).

- `vmarray_elements_test.zig`, "a first compose of an array type in use to another element kind is
  refused": 16 rows on both sides, each a forked child that makes the type, uses it, composes it and prints
  the state it is left in (slot type, element size, element type, the type's byte, the element type's
  byte). The rows: an unused type composed to int8, to a never-composed integer type, num32, a string type
  and an object type (accepted; the element type marked, the object type not); a type with an array
  composed to int8, num32 (a named type), a string type and a never-composed integer type (refused with the
  new text, `<anon>` or the name; the type an object array still, the element type not marked); a 4-bit
  element type on a type in use (the width's refusal first); an object type and no type on a type in use
  (accepted); a type whose REPR data was read, composed to int8 (refused) and to an object type
  (accepted); a type that has an element type and an array, composed with another type of the same kind
  (accepted, the new element type marked) and of another kind (the older text).
- The same file, "an array type's used byte is set where an array is allocated and where the type is read;
  an element type's where an array type takes its kind from it": the slot on a type and on a stub STable
  without REPR data; REPR data read without an element type; REPR data read with an element type that is
  alive in the reader's process and that nothing has used (object 0 of a serialization context the test
  makes), which is marked; the mark at compose; an object element type not marked; and the three boot
  array facts of section 2.2.
- `repr_ops_test.zig`, "the linked library's array table has the C table's shape": see 6.3.
- `vmarray_serial_test.zig` (with `012df1b62`): the Zig table's `allocate` slot marks the type before it
  allocates.

The emission paths (the `create` arm of `spesh`, `args.c`) are not reached by a unit test: they need a
spesh graph of a hot routine. They are held by the differential case `i8.late.emitted` and by
`PB-G-fast-emission` with its mutation.

How the tests fail and pass along the commits (`zig build test`, the default selection unless said;
`pb-vmarray-raw/unit-steps/`):

| source | repr-test | which fail |
|---|---|---|
| `d9f824102` (tests only), default and `-Dzig-reprs=false` | 126 pass, 3 fail of 129 | the two new tests of `vmarray_elements_test.zig` and the table's shape |
| + the byte (`74d00ce0b`, `012df1b62`) | 128 pass, 2 fail of 130 | the two new tests (a type in use still composes; no element type is marked) |
| + the refusal (`d437a4618`, `ad11f6d74`) | 128 pass, 2 fail of 130 | the two new tests, on the rows of the element type's mark only |
| + the mark (`de0fa8faa`, `784eddebf`) | 130 pass of 130 | none |

**Correction 2026-12-07 (Task 5 Step 0, from Task 4's review).** The table says less than "the refusal's
rows failed before the fix", and the logs do not show that either. In every log kept of a source without
the mark (`unit-steps/unit-g-before-default.log`, `unit-g-before-none.log`, `unit-g-flag-default.log`,
`unit-g-refusal-default.log`: the three states before `de0fa8faa`) the test "a first compose of an array
type in use to another element kind is refused" fails at **row 0** (`row 0, zig`). Row 0 is an unused type
composed to int8, which is accepted in every state; what its child's output lacks is the element type's
mark (`element_used=0` where the row expects `element_used=1`). The test stops at its first failing row, so
its refusal rows (a type with an array composed to int8, to num32, to a string type, to a never-composed
integer type; a type whose REPR data was read) never ran against a build without the refusal: **no unit-test
log shows the refusal rows failing.** What stands for "fails before the fix" for the refusal itself is the
differential's before list (`before/new-cases-before.tsv`, the default build at `33d67f380`:
`i8.late.refused`, `i8.late.refused.collected`, `i8.late.emitted`, `late.type` and the others of section
6.4's table print `composed` there) and `PB-G-vmarray-compose.nqp`'s five checks of OB11 on the start
builds (section 4.1). The unit test's refusal rows are shown passing only (130 of 130 at the tip).

### 6.2 Unit tests at the tip

`zig build test --summary all` at `129f3fae1`, one selection at a time (`pb-vmarray-raw/unit/`):

| selection | exit | seconds | load before | result |
|---|---|---|---|---|
| default | 0 | 63 | 1.99 | 107/107 steps, 308/320 tests passed (12 skipped); repr-test 130 of 130, shim-test 13 of 13 |
| `-Dzig-reprs=VMArray` | 0 | 64 | 0.79 | the same counts |
| `-Dzig-reprs=false` | 0 | 62 | 1.87 | the same counts |

`zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0.

### 6.3 A test that changed because it pinned the old slot

`repr_ops_test.zig`, "the linked library's array table has the C table's shape", had no statement about the
`allocate` slot; it now requires that the library's slot is **not** `MVM_gc_allocate_object` (the REPR's own
function, in C and in Zig) and that `initialize` is NULL (what `args.c` goes by), with the reason
`serialization.c`'s direct allocations stay right. It fails on the tests-only commit in both selections
and passes once the byte's two commits are in (the default selection in `unit-steps/`; the C selection at
the tip). `vmarray_serial_test.zig`'s test table named
`&c.MVM_gc_allocate_object` for its `allocate`; it names `serial.allocate` now, as `VMArray.zig` does.

### 6.4 The differential programs

`b04774f94` adds 22 cases to `tools/bench/repr/vmarray-diff.nqp` (`late_composed()`) and 3 to
`vmarray-serial.nqp` (`late.type`, `late.array`, `late.elemtype`, each read back in the writer and in the
cross-read by the other build). Their whole lines were written from the spec before the fix
(`pb-expected/G-new-lines.tsv`, 29 rows: 22 for `diff-nqp`, 1 for `diff-nqp` without the specialiser, 3 for
`serial`, 3 for `serial-read`). What the default build printed for them before the fix, at `33d67f380`
(`pb-vmarray-raw/before/new-cases-before.tsv`): 22 of the 29 lines differ from the list and 7 are the
list's (the accepted cases, which the fix must not change, and the one line for the setting without the
specialiser). Examples of the 22:

(Since Task 7, 2026-12-07, the refused lines of the table below read "is already in use and cannot be
composed with another element kind" where they have "already has instances and ...": `pb-expected/G2.tsv`.)

| case | before the fix | the list, and the tip |
|---|---|---|
| `i8.late.refused` | `composed / live: elems=3 DIED MVMArray: atpos I8 expected int register / new: DIED MVMArray: push expected int register` | `DIED MVMArray: Type late_i8 already has instances and cannot be composed with another element kind / live: elems=3 [a] / new: [x]` |
| `i8.late.refused.collected` (the array dead, a collection run) | `composed / new: DIED MVMArray: push expected int register` | the refusal `/ new: [x]` |
| `i8.late.emitted`, with the specialiser | `composed / new: DIED MVMArray: push expected int register` | the refusal `/ new: [x]` |
| `elemtype.int.late` | `composed / bits=8 / new: [300]` | `DIED MVMP6int: Type late_elem_int is already composed with another width or signedness / bits=64 / new: [300]` |
| `elemtype.num.late` | `composed / bits=32 / new: [0.1]` | `DIED MVMP6num: Type late_elem_num is already composed with another width / bits=64 / new: [0.1]` |
| `late.type` (serialization, writer and cross-read) | `objects=1 composed / new: DIED MVMArray: push expected int register` | `objects=1` the refusal `/ new: [x]` |
| `late.elemtype` (cross-read: the reader's element type is one nothing has used) | `... / composed / bits=8` | `... / DIED MVMP6int: Type serial_late_elem is already composed with another width or signedness / bits=64` |

`i8.late.emitted` prints another line without the specialiser, by design (nothing has used the type: the
compose is accepted and the type makes int8 arrays); the array programs are not held to equal lines across
the settings, and the list has a row for each.

`tools/bench/repr/diff.sh --programs=all --base=pbt-c4 --head=pbt-zz` at `129f3fae1`
(`pb-vmarray-raw/diff-tip.log`; load 1.08 to 1.65 before its 116 runs, `diff-load/`): **exit 0**,
"identical (3 runs a side ...)", the list of lines undefined in C (`undefined-lines.txt`) empty. Lines per
program, the same in both settings: diff-nqp 11,128; diff-raku 2,497;
serial 205; devirt 10; p6int 2,640; p6num 541; p6str 195; p6-raku 956; p6-serial 175. The cross-reads are
identical in both directions.

Against the start (`pb-vmarray-raw/compare.py`: Task 2's `compare.py` extended to all eleven outputs and
both settings; the start's lines are `pb-expected/base-lines/` where it has the program and the files of
the start's own comparison otherwise, whose sha256 it prints; `compare-tip.txt`): **0 findings**.

| program | lines at the start | now | changed | added | on a list |
|---|---|---|---|---|---|
| diff-nqp | 11,106 | 11,128 | 0 | 22 | 0 (`G.tsv` has no row) |
| diff-raku | 2,497 | 2,497 | 0 | 0 | 0 |
| serial | 196 | 205 | 0 | 9 | 0 |
| serial-read | 66 | 69 | 0 (and the count of cases read, 65 to 68) | 3 | 0 |
| devirt | 10 | 10 | 0 | 0 | 0 |
| p6int | 2,541 | 2,640 | 256 | 99 | 256 |
| p6num | 528 | 541 | 77 | 13 | 77 |
| p6str | 195 | 195 | 0 | 0 | 0 |
| p6-raku | 956 | 956 | 0 | 0 | 0 |
| p6-serial | 106 | 175 | 29 | 69 | 29 |
| p6-serial-read | 36 | 59 | 14 (and the count, 35 to 58) | 23 | 14 |

The same numbers in both settings. No older line of an array program changed: the 705 `<kind>.late.*`
lines of the sub-byte kinds still print the width's refusal, which runs first. The changed lines of the P6
programs are Tasks 2 and 3's, each on its list (A, D, E).

The new cases (`pb-vmarray-raw/new-cases-check.py`, `new-cases-array-tip.txt`): every one of the 28 listed
lines per setting is as the list says (22 + 3 + 3; the setting without the specialiser takes its own row
for `i8.late.emitted`), and every line the array programs add is named by a row, the 6 blob and string-heap
lines of the three serialization cases apart: 0 problems. `tip/new-cases-tip.tsv` has the 29 lines as each
build of the pair printed them. The P6 programs' new cases
(`pb-layout-raw/new-cases-check.py`, `new-cases-p6-tip.txt`): 0 problems.

## 7. Suites, builds and exports

### 7.1 The suites, against the base's verdict lists

`pb-maketest-driver.sh` with each build of the tip pair (`129f3fae1`), 2026-12-07 (`pb-vmarray-raw/suites/`);
each run's probe shows the process mapped the library of its prefix:

| suite | build | exit | summary | load before | verdict list against the base's (`pb-base-raw/suites/`, `pb0-zz`) |
|---|---|---|---|---|---|
| nqp `make test` | `pbt-zz` | 0 | Files=150, Tests=13746, PASS (17 s) | 1.89 | `cmp` exit 0 (150 files) |
| Rakudo `make test` | `pbt-zz` | 2 | Files=600, Tests=11182, FAIL (160 s) | 1.61 | `cmp` exit 0 (600 files) |
| nqp `make test` | `pbt-c4` | 0 | Files=150, Tests=13746, PASS (17 s) | 1.16 | `cmp` exit 0 (150 files) |
| Rakudo `make test` | `pbt-c4` | 2 | Files=600, Tests=11182, FAIL (160 s) | 1.16 | `cmp` exit 0 (600 files) |

Rakudo's one failing file is the base's, `t/04-nativecall/02-simple-args.t` (tests 17 and 18), on both
builds, with the base's counts (Files=600, Tests=11182, exit 2). The base has a list for the default build
only; the C selection is held to the same list.

### 7.2 The nqp build and the Rakudo build under the tip's library, and the stop rule

`pb-survey-raw/run-survey.sh` in copies of the checkouts outside every repository, once with each build's
library (`pb-vmarray-raw/builds-under-pbt-zz-stages.log`, `builds-under-pbt-c4-stages.log`; nqp checkout
`0a9a097f8`, Rakudo checkout `96e42c25eb`):

| library | nqp build | Rakudo build |
|---|---|---|
| `pbt-zz` | exit 0 in 18 s, load 1.23 before | exit 0 in 3 min 45 s, load 1.32 before |
| `pbt-c4` | exit 0 in 18 s, load 1.25 before | exit 0 in 3 min 33 s, load 1.42 before |

Each stage's runner mapped the library of its prefix.

**No refusal was met.** No output line of the four suite runs or of the four builds has "already has
instances", "already composed with another" (the array's older text and P6int's and P6num's), "Unsupported
int size" or "Unsupported num size" (`grep -l` over the eight outputs: no file). So no caller in the nqp
build, the Rakudo build, nqp's suite or Rakudo's `make test` composes an array type for the first time
after using it, or composes a native type after an array type was laid out from it; `BOOTInt`, `BOOTNum`
and `BOOTStr`, marked at the VM's start, are never composed again there. The spectest was not run (it is
Task 5's).

Note of 2026-12-07 (final review): a search for the texts cannot see a refusal a caller caught, so the
sentence about native types rests on more than the search. Task 1's instrumented run set its flag 8 ("spec
asked") whenever an array type was laid out from a type, and saw two composes after flag 8, both to what
the type already was (`pb-survey.md` section 2; `pb-evidence.md` section 15).

### 7.3 The scratch builds and the exports

Built one at a time by `pb-base-raw/build.sh` (`pb-vmarray-raw/builds.tsv`):

| prefix | options | source | finished | seconds | load before | libmoar.so bytes | `.text` bytes |
|---|---|---|---|---|---|---|---|
| `pbt-zz` | (default) | `33d67f380` (before the fix: the "before" of section 6.4) | 02:26:56 | 35 | 1.44 | not kept | not kept |
| `pbt-c4` | `-Dzig-reprs=false` | `784eddebf` (the first runs of the new cases) | 02:55:59 | 45 | 1.76 | not kept | not kept |
| `pbt-zz` | (default) | `784eddebf` | 02:56:37 | 38 | 1.65 | not kept | not kept |
| `pbt-mu` | (default) | `b04774f94` with the mutation of section 4.2, of no commit | 03:00:00 | 45 | 0.24 | not kept | not kept |
| `pbt-c4` | `-Dzig-reprs=false` | `129f3fae1` (everything in sections 4, 6.2, 6.4 and 7) | 03:03:50 | 46 | 0.43 | 11,368,856 | 2,369,573 |
| `pbt-zz` | (default) | `129f3fae1` | 03:04:27 | 37 | 0.84 | 11,360,856 | 2,361,669 |
| `pbt-zz` | (default) | `0bc5e4655` (section 7.4) | 03:36:58 | 46 | 1.29 | 11,360,856 | 2,361,669 |

`moar --version` of the pair: `2026.11-485-g129f3fae1`, built with JIT support. The start's: `pb0-c4`
11,367,768 bytes and `.text` 2,368,917; `pb0-zz` 11,359,768 and 2,360,853. The default build's code is 160
bytes more than at Task 3's tip (2,361,509); the C selection has no build at Task 3's tip to compare with
(Task 3's pair was `-Dzig-reprs=VMArray` and default).

Exports (`nm -D --defined-only`, the names sorted): 3037 symbols in each of the four libraries; `pbt-zz`'s
list is byte-identical to `pb0-zz`'s, `pbt-c4`'s to `pb0-c4`'s, and the two tip lists to each other
(`pb-vmarray-raw/exports/exports-cmp.txt`: three `cmp`, exit 0). The array's `allocate` is static in C and
not exported from the Zig object.

All `pbt-*` prefixes are removed at the task's end; `pb0-c4`, `pb0-c3` and `pb0-zz` are untouched.

### 7.4 The commit after the verified pair

`0bc5e4655` wraps one line of a doc comment in `vmarray/serial.zig` (every changed line begins with `///`)
and came after the verification above, which is of `129f3fae1`. What was run again with the default build
rebuilt at `0bc5e4655` (`pb-vmarray-raw/after-wrap.log`): `diff.sh --programs=vmarray` against `pbt-c4`,
exit 0, identical, load 0.60 before, and the head's eight array outputs byte-identical to the verified
build's; `zig build test` in the default selection, exit 0, 308/320 passed (12 skipped), repr-test 130 of
130, load 1.01 before; `zig fmt --check`, exit 0. `pbt-c4` was not rebuilt: the file is not part of the C
selection's library.

The two libraries' `.text` sections have the same size (2,361,669 bytes) and differ in 30 bytes. That is
not the comment, by this reading: 23 of them are single bytes that grew by 23, and one site of two bytes
grew by 23 with a carry, the first twenty in C functions (after `MVM_args_get_*`, `MVMP6opaque_initialize`,
the string decoders, by the nearest exported symbol); a site of three bytes is the address of the
22-character version string in `MVM_backend_config` (disassembled: a `lea` followed by `mov $0x16, %ecx`),
and a site of two bytes 600 bytes after it was not disassembled. The version string names the commit, so
it differs between any two commits; if the linker's merged string section orders by content, the strings
between its old and its new place move by its 23 bytes, which is what the 24 sites show. An inference from
the bytes and one disassembled site, not a proof; the runs above are what "no behaviour changed" rests on.

## 8. Step 0: the minors of Task 3's review

Recorded in traces `301eb33` and MoarVM `566f1a2ca`, before any work on area G.

1. **The crash the review ran (OB44).** The reviewer's two programs (`MixOne.nqp`, `usemix.nqp`) were run
   again and programs were added that show the sizes, the values and the other widths
   (`ob-repro/OB44-mixin-stub-layout/`, `run.sh` and `run-rakudo.sh`). A class read from a precompiled file
   while its native attribute types are still stubs of the same file is laid out with eight bytes per such
   attribute; a mixin type made from it in the process has the real widths; P6opaque's `change_type` checks
   the classes only, and `allocate_replaced_body` copies the larger old body (72 bytes) into the smaller new
   block (56 bytes). On the start builds `pb0-c4` and `pb0-zz`, in both settings: a segfault for P6int of 8,
   16 and 32 bits and P6num of 32 bits, no failure at 64 bits, none when the classes are made in the process.
   **The Rakudo reach:** a user module that declares a native type and a class with attributes of it in
   one file segfaults on `does` in a process that loaded the precompiled module; the setting's own class
   with int8 attributes (`Hyper`) does not, since its attribute types are not stubs when it is read.
   Entered as OB44; **not fixed** (P6opaque's layout is outside Task 4's files, and it is not a port's bug:
   shared C). **On the tip pair** `pbt-c4` and `pbt-zz` (`129f3fae1`), `out-tip/`, load 1.13 to 1.57 before
   the runs: every row of `summary.tsv` (72 cases: 20 exit 139, 52 exit 0) and of `rakudo-summary.tsv` (20
   cases: 8 exit 139, 12 exit 0) is the start builds' row, the prefix's name apart. The crash is as it was:
   nothing in Tasks 2 to 4 touches it. (A first tip run inside the verification started its Rakudo half at
   a load of 2.08; its output was discarded and both halves were run again.)
2. `pb-layout.md` 3.4 (the row for `change_type`), 3.6 ("safe" qualified) and 2.3 (the static name caches
   are `MVMStaticFrame`'s, not `MVMCompUnit`'s) corrected.
3. OB37's window 3 names the race of two first composes on the `composed` byte, with the lines; OB39's
   "widening needs OB40 or OB37" points at it.
4. The test gap: no test had a sub-byte attribute that a class inherits. `566f1a2ca` adds a unit test (a
   parent and a child for ten layouts: offsets, both sizes, lookups by name and by offset, binds and reads
   in both orders) and the cases `opaque.subbyte.inherited.<1|2|4>.*` of `p6int-diff.nqp`, whose lines were
   listed before any build ran them. With `attribute_storage_bytes` put back to `bits / 8` in the working
   tree the unit test fails; that mutation run was started at a 1-minute load of 2.24, above the rule's 2.0
   (a slip; it is a pass-or-fail run, not a measurement).

## 9. Departures from the plan, and decisions

- **The element type's mark is conditional** (section 3): only when the array takes its kind from the
  element type. The assignment's sentence has no condition.
- **`PB-G-fast-emission.nqp` was written after the fix**, and the slurpy array's emission had no test
  before the fix. What stands in for "fails before the fix": the program says BUG on the start builds, and
  the mutation of section 4.2 shows check 2 turning on the one line of `args.c`.
- **`args.c` has two new lines**, the call and a comment line above it; the assignment says one line.
- **`VMArray.h` is unchanged**: the byte is `MVMSTable`'s, the REPR data needs no field.
- **`PB-H-vmarray-copy.nqp`'s three draft expectations were changed** to the ruled behaviour (section 5),
  as `pb-base.md` left to this task. Its verdict on every build is "fixed (11 checks)" from now on;
  earlier records (`pb-out/`, `pb-out-task2/`, `pb-out-task3/`) show "BUG in 3 of 11" for the same
  behaviour.
- **`compare.py` was extended** in a copy (`pb-vmarray-raw/compare.py`) to the array programs and both
  settings; it does not count the grown "cases read" line of a cross-read as a finding (Task 2's copy did,
  and exited 1 for it at Task 3's tip).
- **The verification ran on both builds of the pair** for the suites and the two builds, not on the default
  alone: the change is in C and in Zig, and each is live in one of them.
- **A comments-only Zig commit** (`129f3fae1`) brings the C line numbers of the two touched Zig files up to
  date, as Task 2's `43911f13e` did for the P6 files. A second one (`0bc5e4655`) came after the verified
  pair (section 7.4).

Slips against the rules of the runs:

- The mutation run of Step 0's unit test started at a load of 2.24 (section 8, item 4).
- OB44's first tip run started its Rakudo half at a load of 2.08; discarded and run again (section 8,
  item 1).
- While the differential of section 6.4 was running, one `nqp-m` process was started by hand (`PB-H` on
  `pb0-zz`, under a second, to try the changed expectations): two jobs at a time for that moment. The
  differential compares lines, not times, and exited 0.
- A second `build.sh pbt-zz` at 03:37:38 (0 s, everything cached) was an attempt to see whether two builds
  of one commit have the same bytes; it shows nothing and is in `builds.tsv`.

## 10. Found outside the area

1. **OB45, new** (`cfix-open-bugs.md`): a repossession frees an array type's REPR data and
   `deserialize_repr_data` stores the kind of whatever element type the blob names, without comparing it
   with the kind the type had, though arrays of the old kind may exist. It is OB40 for the array; found by
   reading `deserialize_repr_data` for the lines area G adds to it; not run. Reach as OB40's (a crafted
   file, or one written by a build before #2081's rule and OB11's refusal). Not fixed: the comparison has
   to happen in `serialization.c`, which frees the old REPR data before the REPR's function runs.
2. **OB37's windows apply to the array's byte** (a dated note in the entry): a compose can read the byte
   clear while another thread allocates the type's first array or while the specialiser emits a fast
   allocation. A known limit by amendment 5; not closed.
3. **OB44** is unchanged at the tip (section 8).
4. **Comments outside Task 4's files that do not name the array's uses of the byte:** `src/6model/6model.h`
   (the comment on `type_has_been_used` lists "an attribute slot was laid out from it" and not "an array
   type took its element kind from it") and `src/zig/6model/reprs/p6/shared.zig` (`noteTypeUsed`'s doc).
   Not edited: neither file is in the task's list. For the same reason `vmarray/serial.zig` has a
   `noteTypeUsed` of its own (one line, the C inline function through translate-c) instead of importing
   `p6/shared.zig`'s; a shared home for it is a follow-up for a task that may touch both.
5. **MultiDimArray** takes its element kind from the element type's spec as VMArray does and marks
   nothing (OB39's last open array row); its `compose` has neither #2081's rule nor OB11's. Shared C,
   outside the task; already in OB39 for the mark. Whether MultiDimArray's compose can change the kind of
   a type with arrays was not examined here.

## 11. What rests on a run and what on reading

On a run: everything in sections 4, 6 and 7; the Step 0 crash and its tip run; the mutation.

On reading:

- that the four places of section 2.1 are all the places an array can be allocated or a fast allocation of
  one emitted (`grep` for `sp_fastcreate` and `MVM_gc_allocate_object(` over `src`, and the reading of the
  hits), and that `deopt.c` materializes P6opaque objects only;
- that `serialization.c`'s three direct allocations take the boot array types only; the three facts that
  make them right are held by a unit test, the claim that no other array type is allocated that way is by
  reading;
- that nothing compares the array's `allocate` slot with the collector's function;
- that `BOOTInt`, `BOOTNum` and `BOOTStr` are never composed after the VM's start (no refusal in the builds
  and the suites supports it; it is not a proof);
- the rows 22c and 31b notes' attribution to commits (read from the commits' messages and diffs; the
  behaviour itself is run, by PB-G's checks 3a and 3b and PB-H);
- the two threads' windows of OB37 apply to the array's byte as to P6int's (a compose can read the byte
  clear while another thread allocates the type's first array, or while the specialiser emits a fast
  allocation): not closed here, by amendment 5.
