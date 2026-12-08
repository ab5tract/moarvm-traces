# The repossession of an STable: what happens, what is wrong at the tip, and a proposal

Step 0 of Task 2 of "the other known bugs" (spec `traces/llm/specs/2026-12-07-known-bugs-design.md`).
Written 2026-12-07 at MoarVM `66544e954` (branch `zig-known-bugs`), nqp `0a9a097f8`, Rakudo `96e42c25eb`.
This step fixes nothing: no change under `src/` is committed, and the tree was restored after every scratch
build (`git diff --quiet -- src`, exit 0). The document ends in questions for the owner (section 6); which
row is a bug and what a refusal says is the owner's ruling.

Every statement of fact is marked **[run]** (a program ran here and its output is kept, with the path) or
**[read]** (the source was read, nothing ran). Line numbers of `serialization.c` and `P6opaque.c` are those
of the tip.

The entries: OB38, OB47, OB40, OB45, row 6 of the P6opaque table
(`traces/llm/egm/p6opaque-port/concepts_brief.md`), the window that review finding M4 named after Task 1
(`kb-reviews.md`), and `kb-ob44.md` 7.1.

## 1. In short

- A repossessed STable is read in `deserialize_stable` (2512-2682). Its first act is to free four things
  the STable holds: the REPR data, the type check cache, the boolification spec and the debug name
  (2535-2541). The new ones are stored one at a time while the row is read, the REPR data last (2665-2666).
  Between the two the STable is in use. **[read]**
- Every entry reproduces at the tip on `kb1-c4` and `kb1-zz`, with files that nqp itself wrote, except OB38,
  which needs one byte of a file changed because it is about data that cannot be read. **[run]** Section 3.
- In everything nqp and Rakudo build and test here, 102,581 STable repossessions were logged; all come from
  two units, Rakudo's `CORE.c` and `CORE.e` settings; in none does the layout differ from what the type
  had. **[run]** Section 2.
- The proposal (section 4): read what replaces something aside, into a second STable of the same REPR, and
  exchange when all of it is read; compare the REPR data read with the REPR data held and refuse another
  layout; bound the copy of P6opaque's `allocate_replaced_body`. No REPR function's signature changes, no
  REPR table changes, the serialization format stays. P6int's and P6num's behaviour of Task 1 stays.
- A prototype of exactly that was built as scratch builds and run: every reproduction turns into the
  proposed behaviour, and nqp's and Rakudo's suites give the verdicts of the base. **[run]** Section 5.

## 2. When an STable is repossessed

### 2.1 Read

- An STable is repossessed by the unit being compiled when the STable write barrier `MVM_SC_WB_ST` fires for
  an STable that another serialization context owns. The barrier is called in three places and no other:
  the ops `settypecache` and `settypecheckmode` (`src/core/interp.c` 2494, 2502) and `MVM_gc_finalize_set`
  (`src/gc/finalize.c` 10, the op `settypefinalize`). `composetype`, `setwho`, `setboolspec`, `setdebugtypename`
  and the container and parameterization ops do not call it. **[read]**
- Who calls those ops: nqp's `NQPClassHOW.publish_type_cache` (`src/how/NQPClassHOW.nqp` 659),
  `NQPConcreteRoleHOW` 178, `NQPParametricRoleHOW` 165; Rakudo's `MROBasedTypeChecking.publish_type_cache`
  (74), `ConcreteRoleHOW` 181, `ParametricRoleGroupHOW` 254-255, `CurriedRoleHOW` 97, `CoercionHOW` 288,
  `DefiniteHOW` 151, `SubsetHOW` 59, `Finalization` 42, and `Metamodel::Primitives` of `core.c` (31, 32, 42).
  So: a type's compose (which publishes its type check cache), run again by a later unit on a type of an
  earlier one. In Rakudo that is `augment`, a `.^compose` after `.^add_method`, and a role group that gets a
  candidate from a later unit. **[read]**, and section 2.3 **[run]**.
- What the later unit writes for it is the whole STable row as its own process has it, the REPR data
  included (`serialize_stable`), and a row of the repossession table: kind, the slot in the new context, and
  the original context and index (16 bytes). **[read]**
- At load, `repossess` (3031-3108) finds the original STable, refuses when another context has taken it
  already ("STable conflict detected during deserialization", 3087-3090), moves it to the new context, sets
  `being_repossessed` and queues the row. The row is read later, in the work loop. `repossess` does not look
  at the REPR that the row names (bytes 0-3 of the row in the STables table are read only when an STable is
  new, `stub_stable` 2530), nor at whether the slot is inside the table. **[read]**
- A unit's handle is `sha1(source text)` plus an option and a counter in nqp (`src/NQP/Grammar.nqp` 26-27)
  and `sha1(file name ~ source)` in Rakudo (`src/Raku/Actions.nqp` 1144). A later unit finds the earlier one
  by its handle and nothing else ("Missing or wrong version of dependency" otherwise). So a file whose text
  is the same but whose build produced another type (a configuration read at BEGIN time, a dependency that
  changed underneath) has the same handle, and a later unit built against the other build loads. **[read]**;
  the reproductions of section 3 use exactly this **[run]**.
- What a correct writer can write at the tip: the REPR data of a type that was read from a file cannot be
  changed in the writer's process any more (P6int, P6num and VMArray count as composed and used; P6opaque
  refuses a second compose, "Type %s is already composed", `P6opaque.c` 751). So a row with another layout
  than the type has needs the same handle with other content, a file written by a build before those
  refusals, or a damaged file. **[read]**

### 2.2 The census

An instrumented scratch build (`kbt-zz`, the default configuration; the patch is
`kb-repossession-raw/census-instrumentation.py`, applied, built, removed) logged every STable repossession
(REPR, debug name, whether the REPR data read differs from the REPR data held, what else of the row
changes, and what happens between the free and the store), every object repossession and every call of
P6opaque's `allocate_replaced_body`. `kb-repossession-raw/run-census.sh` ran nqp's build and `make test`
and Rakudo's build and `make test` in copies; `kb-repossession-raw/census-programs.sh` ran eleven Raku
programs. Summaries and reduced logs: `kb-repossession-raw/census/`. **[run]**

| stage | processes | STables repossessed | by REPR | REPR data without a predecessor | layout differs | name map differs | other REPR data differs | objects repossessed (change type) | `allocate_replaced_body` calls (read past the body / write past the block) |
|---|---|---|---|---|---|---|---|---|---|
| nqp build | 23 | 0 | - | - | - | - | - | 0 | 7,619 (0 / 0) |
| nqp `make test` (exit 0, 13,746 tests) | 151 | 0 | - | - | - | - | - | 3 (1), all of `t/serialization/04-repossession.t` | 4,519 (0 / 0) |
| Rakudo build (exit 0) | 41 | 140 | P6opaque 112, NativeRef 24, VMArray 4 | 0 | 0 | 0 | 8 (P6opaque) | 271 (14) | 32,051 (0 / 0) |
| Rakudo `make test` (600 files, 11,182 tests, the base's one failing file `t/04-nativecall/02-simple-args.t` 17-18) | 1,425 | 102,441 | P6opaque 82,491, NativeRef 17,100, VMArray 2,850 | 0 | 0 | 0 | 5,817 (P6opaque) | 208,663 (10,677) | 42,870 (0 / 0) |

- Every one of the 102,581 repossessions is made by one of two units: `gen/moar/CORE.c.setting` (70 per
  process that starts Rakudo: the types of the bootstrap that the setting composes again, among them
  `Mu`, `Any`, `Cool`, `Int`, `Num`, `Str`, `Scalar`, `Array`, `List`, `Hash`, `Map`, `Stash`, the routine
  and signature types, eleven meta-classes, twelve native reference types and the two array types
  `array` and `IterationBuffer`) and `gen/moar/CORE.e.setting` (69, in the 39 processes that load it). No
  test file and no module of the build repossesses an STable. nqp never does, in its build or its tests.
  **[run]** (the list of one start: `census/programs/augment-int.second.repossessions.tsv`)
- "Layout" is, per REPR: P6int and P6num the width and signedness; VMArray and MultiDimArray the element
  kind and size; NativeRef the primitive type and reference kind; CArray, CStruct, CPPStruct, CUnion the
  sizes; P6opaque the number of attributes and, per attribute, its offset and the identity of the STable
  flattened into it. It differs in 0 of 102,581. P6opaque's name map (class keys by identity, attribute
  names, slots) differs in 0. **[run]**
- "Other REPR data differs": the same four types in every process, `Map`, `Hash`, `Stash` and `TypeEnv`:
  the first of P6opaque's auto-vivification values is another object in `CORE.c`'s row than in the
  bootstrap's. Nothing else of P6opaque's REPR data differs anywhere (delegate slots, unbox slots,
  multiple-inheritance flag). **[run]** This is the one difference a comparison must let through.
- The rest of the row: the type check cache changes its length in 84,193 (per Rakudo start: 48 types get
  their first cache, 11 a longer one, 11 one of the same length; none gets a shorter one), the WHO in
  15,697, the mode flags in 1,427. **[run]**
- Between the free and the store, in the 102,581 windows: other STables were stubbed in 12,843 and other
  objects in 15,697 (the reading of the row asks for them); a reference to the STable whose window it is was
  resolved by a REPR in 0; an object of that STable's type was stubbed in 0 and read in 0; a mutex that the
  thread did not hold was taken in 0. **[run]** So nothing that Rakudo builds or tests meets the window with
  one thread. Section 2.3 has windows in which a mutex is taken.
- No object repossession of the census reads past the object's body (row 6): 0 of 87,059 calls. **[run]**

### 2.3 Programs that change types of other units

`kb-repossession-raw/census-programs/`, each run twice (the first run precompiles its modules); outputs and
the lines that are not the setting's in `census/programs/`. **[run]**

| program | what the module does | STables its unit repossesses | REPR data differs | in the window |
|---|---|---|---|---|
| `augment-int` | `augment class Int` (a method) | `Int` (P6opaque) | no | a mutex not held is taken once |
| `augment-many` | augments `Str`, `Array`, `Cool`, `Num`, `IO::Path` | those five (P6opaque) | no | nothing |
| `augment-user-class` | augments a class of another module, which has `int8` and `num32` attributes | that class (P6opaque) | no | a mutex not held is taken once |
| `augment-attribute` | `augment class` with a `has` | that class (P6opaque) | no: Rakudo accepts the declaration and the layout stays; the accessor then fails, "no such attribute '$!added'" | a mutex not held is taken once |
| `augment-cstruct` | augments a `CStruct` class of another module | that class (CStruct) | no | a mutex not held is taken once |
| `meta-add-method` | `Int.^add_method`, `Int.^compose` at BEGIN | `Int` (P6opaque) | no | nothing |
| `augment-int-twice` | two modules, each augments `Int` | the first: `Int`; the second is refused: "STable conflict detected during deserialization" | no | - |
| `augment-enum`, `mixin-constants`, `role-group`, `test-nativecall` | an enum augmented; `42 but Role` as a constant; a second candidate of another module's role; `use Test; use NativeCall` | none (objects only) | - | - |

"A mutex not held is taken": a demand on another serialization context inside the window took that
context's mutex. `MVM_reentrantmutex_lock` marks the thread blocked for the collector while it waits, so
that is a point where a collection started by another thread runs with the STable's REPR data freed (OB47,
form 1). **[run]** for the count, **[read]** for what the lock does.

## 3. Each entry at the tip

Reproductions: `ob-repro/KB2-repossession/` (sources in `width/`, `kind/`, `layout/`, `throw/`, `window/`,
`body/`; runner `run.sh OUT_DIR PREFIX...`, modelled on OB44's `run-repossess.sh`). Outputs: `out/` for
`kb1-c4` and `kb1-zz`; `out-scratch-builds/` for the instrumented `kbt-c4` and `kbt-zz` (notes on stderr,
the collection hook); `out-glibc-allocator/` for `kbt-g4` (`-Dzig-reprs=false -Dmimalloc=false`, with
`MALLOC_PERTURB_=221`, so that freed memory is overwritten and the C library checks its heap). Every exit
status of every build is in `exit-statuses.tsv`. Each case runs with the specialiser on and off; the two
agree everywhere except in the values read from memory that is not the object's. No ASAN build (OB15c);
valgrind is not installed here. **[run]**

How a row with another layout is made without writing a file by hand: the unit that owns the type takes
the layout from its environment at BEGIN time, so its text and handle are the same for every layout. It is
compiled with layout X, the later unit is compiled against it, and it is compiled again with layout Y. That
is a module built again in another configuration under a later module that was not built again.

| entry | case of `run.sh` | at the tip (`kb1-c4`, `kb1-zz`: the same) | verdict |
|---|---|---|---|
| OB40 | `width`: types of 8 and 32 bits in the process, 16/32/64 and 64 in the repossession | the widths change under live objects ("widths after: int 16, num 64"); attributes read as `a=513 b=770 c=1027`; a bind at the new width overwrites the neighbouring attribute; exit 139 | **reproduced**, no crafted file. With 64 bits in the process and 8 in the repossession: wrong values, exit 0 |
| OB45 | `kind`: an array type of one element kind in the process, another in the repossession | `int64` or `obj` or `str` arrays read as `int8` ("other values", exit 0); `int8` or `num` arrays read as `obj`: exit 139 | **reproduced**, no crafted file |
| `kb-ob44.md` 7.1, and OB40 for P6opaque | `layout`: a class with 4 or 1 attributes in the process, 1 or 4 in the repossession | 4 to 1: three attributes of live objects are gone ("no such attribute"); 1 to 4: exit 139 (`st->size` keeps the size for one attribute, the offsets are those of four) | **reproduced**, no crafted file. New entry OB50 |
| OB38 | `throw`: one byte of the later unit's file changed (`throw/damage-row.py`) so that the read of the row throws; the exception is caught and the type used | P6opaque class: reading an attribute fails with an unrelated error or exit 139; a collection: exit 139. P6int type: the width reads 64 where it was 8, reading a box: exit 139 | **reproduced**. A blob is needed: the entry is about a read that throws. Section 3.1 |
| type check cache (new, OB49) | `throw`, damage `who`, then a collection or `nqp::istype` | `istype` of an object against its own class answers 0; a collection: exit 139, also for a P6int type, whose REPR data pointer is cleared and which has nothing to mark | **reproduced**. Section 3.1 |
| OB47, one thread | `window`: three units compiled consistently, nothing changed afterwards | exit 139 on the mimalloc builds; on `kbt-g4` exit 0 and the object read in the window has lost its attributes ("kept: first= second= number=0" for `first=kept one second=kept two number=42`) | **reproduced**, no crafted file, no thread. Section 3.2 |
| OB47, a collection from another thread | `window-gc`, scratch builds only (hook) | exit 139 in every run: 6 of 6 of `run.sh` (`kbt-c4`, `kbt-zz`, `kbt-g4`, two settings each) and 60 of 60 repeated (`window-gc-repeated.txt`) | **reproduced with a hook**; without one it is a race. Section 3.2 |
| the window after Task 1 (M4) | `window`: a class of the later unit with four inline attributes of the repossessed 8-bit type, named in that type's type check cache; then a mixin | no symptom on the mimalloc builds; on `kbt-g4`: "malloc(): invalid size (unsorted)", exit 134. The scratch build's note: the object has 48 bytes of body, the mixin type 32, the copy writes 48 into 32 | **reproduced**, no crafted file. Section 3.2 |
| row 6 | `body`: an object repossessed by one unit as a mixin and again by a second | exit 0, values right. The scratch build's note: "the object was allocated with 24 bytes of body, has_replaced_body=0, the copy reads 56 bytes into a new block of 56" | **reproduced** as a read of 32 bytes past the object; no visible effect. Section 3.3 |

Can nqp write a file for OB40 and OB45 without a crafted blob? Yes, in the way described above, and only
in that way at the tip: a writer whose own process has the type cannot change the type's layout any more
(section 2.1). **[run]** for the first half, **[read]** for the second.

### 3.1 OB38, and the type check cache

- `damage-row.py` finds the first STable that the file repossesses and changes one byte of its row: the
  discriminator of the WHO reference (the read throws "Serialization Error: Unimplemented case of
  read_ref", right after the free), the first integer of P6int's REPR data (a width of 3: "MVMP6int:
  Unsupported int size (3bit)", at the end of the window), or the first integer of P6opaque's (126
  attributes: a later read throws "Invalid dependencies table index encountered"). **[run]**
- After the caught throw the STable has: REPR data freed and the pointer left (P6opaque; every REPR but
  P6int and P6num) or cleared (P6int, P6num since Task 1); the type check cache freed and its pointer
  cleared, **with the old length left in `type_check_cache_length` until line 2554**; the boolification
  spec and the debug name freed and cleared. **[read]**
- What runs show: for the class, reading an attribute gives "Cannot find method 'find_method' on object of
  type NQPNativeHOW" (exit 1) on the mimalloc builds and exit 139 on `kbt-g4`; a collection exit 139. For
  the P6int type the width reads 64 and reading a box is exit 139. **[run]**
- The cache: the collector marks `type_check_cache_length` entries of the cache (`collect.c` 371,
  `collect.zig` 592) and the pointer is null. With the throw at the WHO a collection is exit 139 for the
  P6int type too, which has no REPR data to mark; with the throw in the REPR data (the cache already
  replaced) the same program survives the collection. `nqp::istype` reads the same pair and answers 0 for
  an object and its own class. **[run]** This is a defect of its own: new entry OB49. It needs a throw
  between 2538 and 2554 (the reads of the HOW, WHAT, WHO and the old method cache) or a collection there
  from another thread.

### 3.2 OB47

- One thread, `window/`: `KBWinA` has a class; `KBWinD` keeps an object of it, made at compile time, in the
  stash of a lexical class of its own; `KBWinB` uses both and puts that lexical class into the type check
  cache of `KBWinA`'s class, which repossesses the STable. Loading `KBWinB`: the row of the repossessed
  STable is the first thing that refers to `KBWinD`'s lexical class; reading the reference demands it from
  `KBWinD`'s context, whose reader runs its whole work loop and reads the stash and the kept object, an
  object of the class whose REPR data was freed a moment before. **[read]**; the scratch build prints "an
  object of the type is stubbed" and "an object of the type is read (the REPR's deserialize)" inside the
  window, then exit 139; gdb on `kb1-c4` has `MVM_serialization_demand_object` under
  `MVM_serialization_deserialize` jumping to a heap address. **[run]** The control reads the kept object
  before the load: no crash, same output as the prototype's. **[run]**
- Nothing in the census has that shape (section 2.2). What it takes: something that the row names lives in
  a third context, has not been read, and its reading reaches an object of the repossessed type. **[read]**
- The class stubbed in the window (M4): `KBStubB` has a class with four attributes of `KBStubA`'s 8-bit
  type and repossesses that type with the class in its type check cache. The class is stubbed, and sized by
  P6opaque's `deserialize_stable_size`, while the type has no REPR data: eight bytes per attribute (the
  scratch build logs four references to the STable resolved by a REPR inside its window). Its own REPR data
  is read after the window with the real widths. A mixin type composed from it in the process is smaller
  than the object, and `allocate_replaced_body` copies the object's 48 bytes into 32: OB44's two layouts,
  through the window that Task 1 left. **[run]** (`out-scratch-builds/`, `out-glibc-allocator/`)
- Two threads: `window/use-window-gc.nqp` holds 1,000 objects of the class and has a second thread start
  collections in a loop; the hook of the scratch build marks the loading thread blocked at the place where
  the REPR data has just been freed, as the lock of another context's mutex would, until a collection has
  run. **[run]**: exit 139 in 66 of 66 runs on the three instrumented builds. (A first form of the
  program, whose second thread collected without a pause, crashed in 13 of 26 runs and took up to tens of
  seconds per run; its outputs are not kept. Probably the objects had left the nursery before the window
  opened, so that only some collections traced them; that is a guess and was not looked into. The crash
  needs a collection that traces an object of the type.) A deterministic run without a hook is not possible:
  the point where the collector may run is a mutex acquisition that has to block. The census shows that
  point is reached inside real windows (section 2.3).

### 3.3 Row 6

`repossess` frees the body of a repossessed object (`gc_free`, which frees the replaced body) and clears
the object's own body (3065-3069); when the object's type is the one the row names, nothing else is done.
P6opaque's `deserialize` then sees `root->header.size != st->size` with no replaced body and calls
`allocate_replaced_body(tc, root, st)` (1351-1352), which copies `STABLE(obj)->size - sizeof(MVMObject)`
bytes (1329, 1334). The object's type already is the larger mixin type, so that is the size of the new
block, and the source is the object's own smaller body. **[read]** The case: an object of a class with two
attributes, made a mixin with four more by one unit (repossessed, 24 bytes of body, 56 in the replaced
body), repossessed again by a second unit with the same type. The scratch build's note says the copy reads
56 bytes from the 24-byte body. **[run]** `deserialize` then writes every attribute, so what was read past
the body is overwritten or is padding; the defect is the read (32 bytes of whatever follows the object).
The same arithmetic is wrong in the other direction when the object is larger than the type says (the M4
case above): then the copy writes past the new block. The census has 0 of either in 87,059 calls. Row 6
stands, as an out-of-bounds read: new entry OB52.

## 4. The proposal

Five parts. P1 and P2 are Task 2's entries; P3, P4 and P5 are what this step met on the way and are the
owner's to include or leave (section 6).

### P1. Nothing that a repossession replaces is freed before its replacement is whole (OB38, OB47, M4, OB49)

**Behaviour, as a testable definition.** While the row of a repossessed STable is read, and after a throw
anywhere in that read, the STable's REPR data, type check cache with its length, boolification spec and
debug name are each either the complete old one or the complete new one, and no freed block is reachable
from the STable. The four change together, after the last of them has been read. Tests, each a case of
`run.sh`:

- `throw` (all damages): after the caught exception, the type's attributes read as before, a new object can
  be made, `istype` answers 1, the width is the old one, a collection survives; the lines are those of the
  control up to "loaded without an exception".
- `window`, the object read in the window: the output of the control (the kept object has its values).
- `window`, the class stubbed in the window, then a mixin: exit 0 on a build with the C library's
  allocator, and an instrumented build reports no copy past a block.
- `window-gc`: survives on every build, every run.

**How.** In `deserialize_stable`, for a repossessed STable, the four frees at the top (2535-2541) go. A
second STable of the same REPR is allocated (`MVM_gc_allocate_stable(tc, st->REPR, NULL)`, `size` copied,
held as a temporary root together with `st`). The type check cache, the boolification spec, the debug name
and the REPR data are read into it by the code that reads them now, which names the second STable where it
names `st` (the REPR's `deserialize_repr_data` is called with the second STable). When the last is read and
P2's comparison has passed, the four pointers and the length are exchanged between the two STables, the
"type has been used" byte is carried over, and the write barrier is hit for `st`. The old four now belong
to the second STable, which nothing refers to; the collector frees them when it frees that STable, through
`MVM_6model_stable_gc_free`, that is through the REPR's own `gc_free_repr_data`. **[run]** as a prototype,
section 5.

Why this needs no REPR change: of the 47 REPRs with a `deserialize_repr_data`, ten do anything in it
(CArray, CPPStruct, CStruct, CUnion, MultiDimArray, NativeRef, P6int, P6num, P6opaque, VMArray), and what
they use of the STable they are given is `REPR_data`, `header` (the write barrier's owner), `REPR` and, in
an assert of P6opaque, `size`; three note the type as used. The same ten are the REPRs with a
`gc_free_repr_data`. A second STable of the same REPR gives them all of that. STables without REPR data
exist already (every stub), so each REPR's marking tolerates one. **[read]**

**Alternatives, and why not.**

1. *Clear the pointer after the free* (OB38's own sketch). Leaves the type without REPR data in the window:
   the class stubbed there is still laid out from the 64-bit default (M4, **[run]** at the tip, where P6int
   does exactly this), and P6opaque's `deserialize` and `gc_mark` read `repr_data` unchecked. Closes the
   double free only.
2. *Keep the old block and let `deserialize_repr_data` store over it, then free the old block.* No second
   STable. But P6int and P6num fill the block an STable has in place (Task 1), so there would be nothing
   left to compare with or go back to; VMArray and MultiDimArray store their new block before they force
   the element type's STable, so the type would be an object array for a moment whatever it is; and the
   order of every REPR's function becomes part of the contract. Each of these is a change to a REPR
   function and its Zig twin.
3. *A new REPR function* that reads REPR data into a given place, or returns it. A change to the REPR
   table and to every REPR, the Zig tables included. The controller asked to avoid that, and P1 shows it is
   not needed.
4. *A scratch STable on the C stack.* The REPR functions hit the write barrier with it and a collection
   during the read must find what it holds; only a collectable can do that.
5. *Read the whole row aside* (the HOW, WHAT, WHO, mode flags, container spec, HLL fields and
   parameterization too) and exchange everything. Then a throw would leave the row as it was. More of
   `deserialize_stable` changes, the container spec's three functions would run on the second STable, and
   the lookup table of a parametric type must not be replaced. It does not make a failed load undoable
   either: `repossess` has by then moved every repossessed STable of the unit to the new context and
   cleared every repossessed object's body. Question Q1.
6. *Free the old four at once after the exchange* instead of leaving them to the collector. Same code
   size (the second STable's pointers would have to be cleared by hand for the REPRs whose
   `gc_free_repr_data` leaves them). It frees while another thread may be reading through the old
   pointer; leaving it to the collector frees only when every thread has reached a safepoint. Question Q4.

**What changes for a caller.** Nothing in the census: no repossession of the 102,581 behaves differently
(the same rows are stored; **[run]**, the suites of section 5). A program that catches a failed load finds
the type usable. One STable is allocated per repossessed STable and lives until the next full collection:
70 per Rakudo start. Cost not measured beyond section 5.4.

**New failure text.** None.

**Where.** `src/6model/serialization.c`, `deserialize_stable` only. No REPR function, no REPR table, no
Zig file's code. Comments change in `P6int.c`, `P6num.c`, `p6/int.zig`, `p6/num.zig` and
`vmarray/serial.zig`, which say that `serialization.c` has freed the old data before the call.

**Format.** Unchanged.

**The window, for all REPRs.** Closed by construction: the STable never holds a freed or missing or
half-built block, whatever the REPR does inside its function, VMArray's early store included (it stores
into the second STable). The one REPR-dependent point is the row "the type had REPR data and the function
stored none" (MultiDimArray with a dimension count of 0): P2 refuses it.

**P6int and P6num after Task 1.** Stays as it is, code unchanged: `gc_free_repr_data` frees and clears
(now only when the collector frees an STable); `deserialize_repr_data` fills the block of a stub and
allocates for an STable without one, which is what the second STable is. `deserialize_stable_size` is not
called for a repossessed STable, as now.

**What remains open.**

- Threads (the kind of limit OB37 records). The exchange is five stores, not one: a thread that reads
  `type_check_cache_length` and then `type_check_cache` between two of them can pair a length with the
  other array (the op `settypecache` has the same race today and frees the old array at once, `interp.c`
  2490-2493). A thread stopped at a safepoint inside a REPR function with the old REPR data pointer in a C
  local can be resumed after a full collection has freed the second STable. With P2 the old and the new
  REPR data describe the same layout, so every other mixed use is harmless.
- The rest of the row is still written in place, field by field, as now: after a throw the STable can have
  the new HOW, WHO or mode flags with the old four. All of it is valid memory.
- The container data of a container type (`Scalar` is repossessed at every Rakudo start) is freed and
  replaced by a zeroed block in `set_container_spec` (`containers.c` 405-411) and filled later; between the
  two a fetch through it reads offset 0. Nothing in the reader fetches, so this needs a second thread.
  **[read]** New entry OB54; Q1.
- A throw that does not pass through `fail_deserialize` (a REPR's own, "MVMP6int: Unsupported int size")
  leaves the reader's `working` count raised and the thread allocating in the old generation. **[read]**
  New entry OB53.

### P2. A repossession does not change the layout of a type that has one (OB40, OB45, `kb-ob44.md` 7.1, OB50)

**Behaviour, as a testable definition.** When the REPR data read for a repossessed STable describes
another layout than the REPR data the STable holds, the load throws and the STable keeps its REPR data,
type check cache, boolification spec and debug name (P1). "Another layout" per REPR:

| REPR | compared | not compared |
|---|---|---|
| P6int | width, signedness | - |
| P6num | width | - |
| VMArray | element kind, element size | the element type's identity |
| MultiDimArray | number of dimensions, element kind, element size | the element type's identity |
| P6opaque | number of attributes; per attribute the offset and the flattened STable (identity); the name map (class keys by identity, names, slots) | auto-vivification values (they differ in the census), delegate and unbox slots, the multiple-inheritance flag |
| NativeRef, CArray, CStruct, CPPStruct, CUnion | Q2 | |

An STable that holds no REPR data takes what is read. An STable that holds REPR data and for which the
REPR's function stores none is refused. Tests: `width`, `kind` and `layout` of `run.sh`: every row with
another layout ends in the new message, exit 1, before the "after" line; the three controls are unchanged.

**Where the comparison lives.** In `serialization.c`, between the read and the exchange of P1, as static
functions that read the REPR data structs of the REPR headers. The REPR's own answers are not enough:
`get_storage_spec` carries the layout for P6int and P6num, but VMArray's `get_elem_storage_spec` answers
the same for an 8-bit and a 64-bit integer array (`VMArray.c`, the switch on the kind sets no width). The
prototype's first form compared it and let `int64` to `int8` through. **[run]** So the array kinds are read
from `MVMArrayREPRData`, and P6opaque's from `MVMP6opaqueREPRData`. No REPR function and no REPR table
changes; the structs are those the C and the Zig REPRs already share through the headers.

**Alternatives, and why not.**

1. *Install the new layout* (now): the defect.
2. *Keep the old layout and say nothing.* The later unit's own objects of the type were written with its
   layout and would be read with the other.
3. *Refuse in `repossess`, before anything is moved.* The REPR data cannot be read there: reading it
   demands STables and objects that the repossession passes have not placed yet.
4. *A REPR function "same layout?"* in the table: the REPR table changes.
5. *Compare only what the REPR answers through its table* (`get_storage_spec`): covers P6int and P6num and
   nothing else. Q2.

**What changes for a caller.** In the census: none of 102,581; the four types whose auto-vivification
values differ are not refused. **[run]** (section 5.2). Outside it: a later unit loaded over an earlier
unit that has the same handle and another layout now fails to load where it corrupted memory; and a file
written by a build before the refusals of the interlude, with a second compose of another unit's type in
it.

**New failure text** (proposed; the wording is the owner's, Q3):

    STable layout conflict detected during deserialization of type %s (%s).
    (Probable attempt to load a module that was compiled against another build of a module it depends on).

with the type's debug name and the REPR's name. Thrown with `fail_deserialize`, as its model at 3089.

**Format.** Unchanged.

**What remains open.** After the refusal the process is where any failed load leaves it: the unit's
repossessed STables belong to the new context and its repossessed objects have cleared bodies. The REPRs
of Q2 that are left out.

### P3. `repossess` checks the row before it moves the STable (OB51)

**Behaviour.** A repossession whose slot is outside the unit's STables table, or whose row there names
another REPR than the STable has, is refused before the STable is touched. Text: the existing "STable
conflict detected during deserialization" (the prototype), or one of its own (Q3). **Where:** `repossess`,
`serialization.c`. **Caller:** none in the census (a consistent writer writes the STable's own REPR;
**[read]**, and the suites of section 5 pass with the check in). **Why:** without it the row's REPR data
is read by the functions of another REPR, and P2 would compare two blocks of different types.

### P4. `allocate_replaced_body` copies what the source holds and the target can take (row 6, OB52)

**Behaviour.** The copy reads no more than the block it copies from holds (the object's own body as it was
allocated, `header.size`, when there is no replaced body; the type's size when there is one) and writes no
more than the new block holds. Test: `body` and the M4 case on an instrumented build report no read past
the body and no write past the block. **Where:** `src/6model/reprs/P6opaque.c`, the static function's
body (two lines); no table change; P6opaque has no Zig twin yet. **Caller:** none in the census (0 of
87,059). **Alternative:** leave it to P1, which removes the M4 route to a wrong size; the read past the
body of row 6 does not depend on the window and stays. **Whether it belongs to this task or to Task 3:** Q5.

### P5. What P1 makes moot

OB49 (the cache's length), the MultiDimArray row without dimensions that leaves the old pointer, and the
double free at the STable's collection are all consequences of the frees at the top and go with them.

## 5. The prototype

`kb-repossession-raw/prototype-read-aside.py` applies P1 to P4 to the tree for a scratch build and removes
them again; it is not the fix, it is not reviewed, and nothing of it is committed under `src/`. Builds:
`kbt-p4` (`-Dzig-reprs=false`), `kbt-pz` (default), `kbt-pg` (`-Dzig-reprs=false -Dmimalloc=false`), and
the same three with the collection hook (`apply-with-hook`: `kbt-ph`, `kbt-pi`, `kbt-pj`).

It differs from section 4 in one point: for a type that has REPR data and a row for which the REPR's
function stores none (MultiDimArray with no dimensions), the prototype takes the row and the type ends
without REPR data, where P2 refuses. No run has such a row.

### 5.1 The reproductions

`ob-repro/KB2-repossession/out-prototype/`, three builds, two settings each, identical on all six. **[run]**

| case | tip | prototype |
|---|---|---|
| `width`, `kind`, `layout`: the controls | exit 0 | exit 0, same output |
| `width`, `kind`, `layout`: every row with another layout (11 rows) | wrong values or exit 139 | "STable layout conflict detected during deserialization of type kb_num (P6num)" (or `KBArr (VMArray)`, `KBLayout (P6opaque)`), exit 1, nothing changed before it |
| `window`: an object of the class read in the window | exit 139, or the object emptied | the control's output: "kept: first=kept one second=kept two number=42" |
| `window`: a class stubbed in the window, then a mixin | heap corruption (exit 134 with the C library's allocator) | exit 0 on all three, `kbt-pg` included |
| `throw`: every damage, every use afterwards (10 rows) | wrong answers, exit 1 or 139 | the exception is caught, then: attributes as before, `istype: 1`, width 8, box 7, "survived gc", exit 0 |
| `body` | exit 0 | exit 0 |
| `window-gc` (hook builds `kbt-ph`, `kbt-pi`, `kbt-pj`: the prototype with the same hook, at the place of the old free and again when everything is read aside) | exit 139 in 6 of 6 and in 60 of 60 repeated runs | exit 0 in 6 of 6 (`out-prototype-hook/`) and in 60 of 60 repeated runs (`window-gc-repeated.txt`), two collections inside each row read |

### 5.2 The suites

`run-census.sh` and `census-programs.sh` against `kbt-pz`; verdicts in `kb-repossession-raw/prototype/`.
**[run]**

| suite | tip (the census run, `kbt-zz`) | prototype (`kbt-pz`) |
|---|---|---|
| nqp build | exit 0 | exit 0 |
| nqp `make test` | 150 files, 13,746 tests, all pass | the same |
| Rakudo build | exit 0 | exit 0 |
| Rakudo `make test` | 600 files, 11,182 tests; one file fails, the base's `t/04-nativecall/02-simple-args.t` 17-18 (OB15a) | the same; the per-file verdict lists are identical (`prototype/rakudo-test.files.txt`, `census/rakudo-test.files.txt`) |
| the eleven programs of section 2.3, two runs each | section 2.3 | the same 22 outputs (but for the names of the precompilation directories): the augmented methods work, the second `augment` of `Int` is refused with "STable conflict detected during deserialization" |

So no repossession of the census is refused or behaves differently under the prototype, P3's check
included.

### 5.3 What the prototype taught

- The second STable works for every REPR that is repossessed here (P6opaque, NativeRef, VMArray, CStruct,
  P6int, P6num) without a change to any of them. **[run]**
- The element storage spec does not carry an array's element width (P2). **[run]**
- A comparison that included P6opaque's auto-vivification values would refuse `Map`, `Hash`, `Stash` and
  `TypeEnv` at every Rakudo start (section 2.2). **[run]** for the difference; the prototype leaves them
  out and Rakudo starts.

### 5.4 Cost

`kb-repossession-raw/start-cost.py`: `rakudo-m -e ''` (a start: `CORE.c` with its 70 repossessions), 60
runs per library, the two libraries in turn, twice with the order exchanged; `prototype/start-cost.txt`.
**[run]**

| library | wall, median (min to max), ms | peak RSS, median, KiB |
|---|---|---|
| tip (`kb1-zz`) | 88.9 (84.7 to 96.4); 89.4 (84.4 to 98.9) | 122,330; 122,518 |
| prototype (`kbt-pz`) | 88.0 (83.8 to 97.6); 88.1 (83.8 to 98.3) | 122,572; 122,600 |

No difference outside the spread of either. This is one program on a machine with a load near 2, not the
campaign's benchmark.

## 6. Questions for the owner

**Q1. How much of the row is read aside (P1)?**
(a) the four that are freed at the top: REPR data, type check cache, boolification spec, debug name (the
prototype); (b) those and the container data; (c) the whole row.
*Recommendation: (a) now*, with the container data's window registered (OB54): (a) is what OB38 and OB47
describe, it is the part that one thread can reach, and it is prototyped and run. (b) is some ten lines
more and closes a window only a second thread can reach; it is not prototyped. (c) buys "a throw leaves the
row as it was" in a load that is not undoable anyway.

**Q2. Which REPRs does the comparison cover (P2)?**
(a) P6int, P6num, VMArray (the entries OB40 and OB45); (b) those, MultiDimArray and P6opaque (the
prototype); (c) all ten REPRs that read REPR data (NativeRef, CArray, CStruct, CPPStruct, CUnion too).
*Recommendation: (b)*, and (c) if the owner accepts five more small comparisons in `serialization.c`:
P6opaque is 82,491 of the 102,441 repossessions of Rakudo's tests and its mismatch is a memory error
**[run]**; NativeRef is the next most frequent (17,100) and a CStruct class was repossessed by an `augment`
in section 2.3. Whatever is left out is recorded in OB50.
And: does P6opaque's comparison include the name map? *Recommendation: yes.* Two rows with the same
offsets and types and other names would exchange attributes without a memory error; the census has no
difference in it.

**Q3. The texts.** The layout conflict's (P2), and whether P3 uses the existing "STable conflict detected
during deserialization" or says which REPRs disagree. *Recommendation:* the text of P2 as given; for P3 the
existing text, since it is the same situation (a unit that does not fit what is loaded).

**Q4. When are the old four freed (P1)?** (a) by the collector, with the second STable (the prototype);
(b) at once after the exchange. *Recommendation: (a).*

**Q5. Do P3 and P4 belong to Task 2?** P3 is in `repossess`, the function Task 2 already reads; P4 is in
`P6opaque.c` and is row 6, which the task was asked to reproduce or strike. *Recommendation:* P3 with Task
2; P4 with Task 2 as well, because the M4 case writes past a block through the same function and P1 alone
removes only the route, not the arithmetic. If P4 goes to Task 3, P1's tests for the M4 case still pass.

**Q6. Is a row that would give a type its first REPR data taken as it is?** (An STable without REPR data
is repossessed with REPR data in the row: 0 in the census.) *Recommendation: yes*, as now; nothing can
exist yet that was laid out from it wrongly, except a class stubbed from the default width, which is OB39's
question and not this task's.

### 6.1 The answers (2026-12-08)

The owner, asked Q2 and Q3 with the controller's recommendation of all ten REPRs and the text of P2 as
given: "1. Cover all 10; 2. Text approved".

- **Q2: (c).** The comparison covers all ten REPRs that read REPR data: P6int, P6num, VMArray,
  MultiDimArray, P6opaque, NativeRef, CArray, CStruct, CPPStruct, CUnion. P6opaque's includes the name map
  (the controller's ruling, on this section's recommendation). What "another layout" means for the five
  REPRs that section 4 leaves open is defined in the fix's first step and reviewed with it.
- **Q3:** the layout conflict's text is P2's as given. P3 uses the existing "STable conflict detected
  during deserialization" text unchanged.

The controller (ledger, K3), for the questions with one defensible answer:

- **Q1: (a).** The four freed things are read aside; the container data's window stays registered as OB54.
- **Q4: (a).** The collector frees the old four with the second STable.
- **Q5:** P3 and P4 are done in Task 2.
- **Q6:** a row that gives a type its first REPR data is taken as it is.

## 7. New register entries

OB49 to OB55 in `cfix-open-bugs.md`; nothing is fixed.

| entry | what | evidence |
|---|---|---|
| OB49 | `deserialize_stable` frees and clears the type check cache of a repossessed STable and leaves its length until the new cache is read | **[run]**: exit 139 in a collection, `istype` 0 |
| OB50 | a repossession stores another layout in a P6opaque type in use and keeps `st->size` (OB40 for P6opaque); read only: the same for MultiDimArray, NativeRef, CArray, CStruct, CPPStruct, CUnion | **[run]** for P6opaque, **[read]** for the rest |
| OB51 | `repossess` checks neither the slot of an STable repossession nor the REPR its row names | **[read]** |
| OB52 | P6opaque's `allocate_replaced_body` copies the type's size out of the object's own, smaller body (row 6) | **[run]** (the scratch build's note) |
| OB53 | a throw inside the reader that does not pass through `fail_deserialize` leaves `working` raised and the thread allocating in the old generation | **[read]** |
| OB54 | the container data of a repossessed container type is freed and zeroed before the new one is read; `code_pair`'s is not freed at all | **[read]** |
| OB55 | smaller things in the REPRs' `deserialize_repr_data`: CArray stores its element type without the write barrier; MultiDimArray stores nothing for a count of 0; P6opaque leaves its blocks unreferenced when a read throws and sizes them from an unchecked count | **[read]**; the P6opaque throw **[run]** as the `attributes` damage |

## 8. Not run, and unsure

- No ASAN, no valgrind: the out-of-bounds read of row 6 and the write of the M4 case are shown by the
  instrumented build's arithmetic and, for the write, by the C library's heap check, not by a tool that
  watches the access.
- The spectest was not run (the step's rule). The prototype was run on nqp's and Rakudo's `make test` only.
- The two-thread form of OB47 was run with a hook that stands in for a blocking mutex acquisition; no run
  shows the race without it.
- OB51, OB53, OB54 and most of OB55 are readings.
- No benchmark of the prototype beyond section 5.4; "not slower, not more memory" is for the fix to show.
- Unsure: whether leaving the second STable to the collector is acceptable to the owner as garbage per
  load (70 STables per Rakudo start); whether any REPR outside this tree (an extension's) relies on being
  called with the type's own STable in `deserialize_repr_data`; whether the P6opaque comparison should also
  look at the delegate and unbox slots (they never differ in the census, and a difference changes
  behaviour, not memory).
- Not looked at: what `settypecache` and `settypecheckmode` do to a type between threads beyond the note
  in P1; whether nqp's or Rakudo's precompilation stores can hand MoarVM a stale later unit in practice
  (Rakudo's precompilation repository is known to check its dependencies' checksums before it loads a
  precompiled file; that was not read or run in this step).

## 9. Files

All under `traces/llm/bench/`.

- `kb-repossession-proposal.md`: this document.
- `kb-repossession-raw/census-instrumentation.py` (the instrumented scratch build), `run-census.sh`,
  `census-programs.sh`, `census-programs/` (the Raku programs and modules), `summarise-census.py`,
  `census/` (stage log, summaries, verdicts, the repossession lines of nqp's tests and of the Rakudo build,
  the per-program lines that are not the setting's).
- `kb-repossession-raw/prototype-read-aside.py`, `start-cost.py`, `prototype/` (stage log, verdicts, the
  programs' outputs, the start cost).
- `ob-repro/KB2-repossession/`: `run.sh`, `window-gc-repeated.sh`, the sources (`width/`, `kind/`,
  `layout/`, `throw/` with `damage-row.py`, `window/`, `body/`), and the outputs `out/` (`kb1-c4`,
  `kb1-zz`), `out-scratch-builds/` (`kbt-c4`, `kbt-zz`), `out-glibc-allocator/` (`kbt-g4`),
  `out-prototype/` (`kbt-p4`, `kbt-pz`, `kbt-pg`), `out-prototype-hook/` (`kbt-ph`, `kbt-pi`, `kbt-pj`),
  `exit-statuses.tsv`, `window-gc-repeated.txt`.
- `cfix-open-bugs.md`: notes of this date in OB38, OB40, OB45, OB47; new entries OB49 to OB55.

The scratch prefixes (`kbt-*` under `.superpowers/pb/`) and the work copies were removed at the end of the
step; the task's builds (`pb2-*`, `kb1-*`) were not touched.
