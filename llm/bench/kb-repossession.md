# The other known bugs, Task 2: the repossession of an STable

```
Date:      2026-12-08
Branch:    zig-known-bugs (MoarVM)
Before:    kb-repossession-proposal.md (Step 0: the investigation, the proposal P1 to P5, the questions and
           their answers in its section 6.1)
Register:  cfix-open-bugs.md: OB38, OB40, OB45, OB47, OB49, OB50, OB51, OB52 (fixed in the port by this
           task); OB53, OB54, OB55 (stay open; one item of OB55 no longer happens); OB58, OB59 (new, open)
Builds:    <MoarVM>/.superpowers/pb/  kb1-c4 kb1-c3 kb1-zz  before the fix (ordinary)
                                      kba-c4 kba-zz         before the fix (-Dasan, kb-asan.md)
                                      kb2-c4 kb2-c3 kb2-zz  the fix (fabde2b55)
                                      kb2-a4 kb2-az         the fix, -Dasan (-Dzig-reprs=false, default)
                                      kbt-f4 kbt-fz         scratch: the fix with fix-instrumentation.py
                                                            (-Dzig-reprs=false, default); left on disk, see 8.3
           c4: -Dzig-reprs=false (every REPR in C), c3: -Dzig-reprs=VMArray, zz: the default
Raw files: kb-repossession-raw/ (scripts and outputs), ob-repro/KB2-repossession/ (the reproductions)
```

Marks: **[ran]** was run in this task, with the file that holds the output; **[read]** is from reading the
code and was not run. The home directory is written `<home>` in the raw files.

## 1. "Another layout", per REPR

Written before the code. P2 of the proposal: when `deserialize_stable` reads the row of a repossessed STable
that already holds REPR data, the REPR data read from the row is compared with the data held, and a row with
another layout is refused. The owner ruled that the comparison covers all ten REPRs that read REPR data.
Step 0 defined it for P6int, P6num, VMArray, MultiDimArray and P6opaque; this section repeats those and
defines the five that were open.

The rule for every REPR. **Compared:** what decides the size of an instance's body, or how the bytes of a
body that exists are read. **Not compared:** what real loads show differing without a change of layout, and
what is derived from a compared field and decides neither. A reference in REPR data to an STable or an
object (a flattened STable, a member type, an element type) is compared by identity: the row holds only the
reference, which the reader resolves to the object the process has, and two types are the same layout only
if they are the same type.

Three cases come before the fields:

- The STable holds no REPR data (the type was not composed in this process, or the row gives it its first
  REPR data): the row is taken as it is (the controller's answer to Q6).
- The STable holds REPR data and the REPR's function stored none (MultiDimArray and VMArray store nothing
  for a row that says "no REPR data", OB55): refused. The prototype took such a row; the fix does not.
- Both are there: the fields below.

| REPR | compared | not compared |
|---|---|---|
| P6int | `bits`, `is_unsigned` | `storage_spec` (derived from the two) |
| P6num | `bits` | `storage_spec` (derived) |
| VMArray | `slot_type`, `elem_size` | `elem_type` (see below) |
| MultiDimArray | `num_dimensions`, `slot_type`, `elem_size` | `elem_type` (as VMArray) |
| P6opaque | `num_attributes`; per attribute `attribute_offsets[i]` and `flattened_stables[i]` (identity); the name map: per class the class key (identity), the number of names, and per name the name (string equality) and the slot | `auto_viv_values` (the controller's ruling: the census shows them differing in real loads); the unbox slots, the delegate slots, `gc_obj_mark_offsets`, the `mi` flag and the initialize and cleanup lists (derived from the attributes' types and positions) |
| NativeRef | `primitive_type`, `ref_kind`, `is_unsigned` | nothing |
| CArray | `elem_kind`, `elem_size`, `elem_type` (identity) | nothing |
| CStruct, CPPStruct, CUnion | `struct_size`, `struct_align`, `num_attributes`, `num_child_objs`; per attribute `attribute_locations[i]` (the whole word: the kind bits and the child object's index), `struct_offsets[i]`, `flattened_stables[i]` (identity), `member_types[i]` (identity); the name map: the number of classes and per class the class key (identity) and the name map (see below) | `initialize_slots` |

The fields that were unclear, what was chosen, and why:

- **VMArray and MultiDimArray, `elem_type`: not compared.** `slot_type` and `elem_size` say everything
  about how a slot's bytes are read; the element type is consulted only when a type is composed. (Step 0's
  definition, kept.)
- **NativeRef, `is_unsigned`: compared.** It is the signedness of the primitive, the same thing as
  P6int's, set from the type's storage spec at compose; the container code chooses the signed or the
  unsigned accessor by it. The census of Step 0 had it in the layout it compared and none of 17,124
  NativeRef repossessions differed. With P6int as it is, an unsigned type also has another
  `primitive_type`, so the field cannot differ alone today; it is compared so that it need not stay so.
- **CArray, `elem_type`: compared, by identity.** Unlike VMArray's slot type, CArray's `elem_kind`
  NUMERIC with `elem_size` 8 does not tell a signed integer from an unsigned one from a num: the bytes are
  read and written through the element type's own box functions (`atpos` and `bindpos` call the type's
  REPR). The element type has the part a flattened STable has in P6opaque. No real load of the census
  repossesses a CArray STable (0 of 102,581), so the choice refuses nothing that was seen.
- **Struct REPRs, `struct_align`: compared.** It follows from the members, and an enclosing struct that is
  composed later takes the inlined struct's alignment from it; it decides the layout of that struct.
- **Struct REPRs, the name map of a class: compared by identity, or by its names and slots when it is a
  VM hash.** The map (attribute name to slot) is an object of the language's own hash type
  (`slurpy_hash_type` of the HLL), with slots boxed in the language's own integer type. *Corrected after
  the first run of the rows on the fixed code:* the first definition here said identity only, on the
  belief that a row always refers to the map. That holds for a language whose hash type is an object of a
  serialization context (Raku's `Hash`). nqp's is the VM's `BOOTHash`, which has no serialization context:
  the writer puts the whole hash into every row that refers to it, the reader makes a new hash each time,
  and by identity every repossession of a struct class written by nqp code was refused, the control rows
  of section 2 included. So: one object is the same map; two VM hashes are compared by content (the same
  number of names, every name of the one in the other, and the slot of each name equal). A slot is compared
  as an integer when both are VM integers (`BOOTInt`, which is in the row as well), otherwise by identity:
  a slot object of another type may be an object that has not been read yet when the STable's row is read,
  and is not opened. Anything else (one map missing, one not a hash) differs.
  What this leaves: for a language whose map is an object of a serialization context, the row holds only
  the reference; when it resolves to the map the STable already holds, the names are the process's own by
  construction, and a unit compiled against another build of a struct whose members were only renamed is
  **not** refused. P6opaque's row holds the names themselves. This limit is the format's and stays.
- **Struct REPRs, `initialize_slots`: not compared.** It lists the members whose REPR has an `initialize`
  function, a property of the flattened STables, which are compared; it decides neither a size nor how
  bytes are read.
- **Struct REPRs, `num_child_objs`: compared.** It sizes the block of child objects of every instance,
  and the collector walks that many.

No comparison may refuse a repossession that real loads make: section 7 repeats the census of Step 0 on the
fixed code.

## 2. Tests first

The reproductions of Step 0 (`ob-repro/KB2-repossession/run.sh`, 35 rows) were extended before any line of
the fix, and run on the builds before the fix: `out-fix-before/` (kb1-c4, kb1-c3, kb1-zz) and
`out-fix-before-asan/` (kba-c4, kba-zz), 72 rows, each with the specialiser on and off **[ran]**. The table
of section 6 has each row before and after.

What a row must show after the fix: a row with another layout, another REPR or a slot outside the table is
**refused** with the ruled text and the value made before the load is read back unchanged; a control row
(the same layout) loads as before.

The technique is Step 0's: the owning unit takes its layout from the environment of its compilation, so
the same text with the same SC handle is compiled once with layout X, the repossessing unit is compiled
against it, and the owning unit is compiled again with layout Y.

| part | rows added | what the row had before the fix (kb1-zz, specialiser on) |
|---|---|---|
| P2, P6int | `width`: only the integer width differs (8 against 16); only the signedness differs (`use-sign.nqp`) | the attributes read 513, 770, 1027; the type answers unsigned |
| P2, P6num | `width`: only the num width differs (32 against 64) | the attributes are not 1.5 and 2.5; exit 139 |
| P2, P6opaque | `layout`: the names differ (`KB2_SLOT_STEM`); the flattened type differs at the same offsets (`use-flat.nqp`) | every attribute reads "no such attribute"; the read as integers is refused by P6num |
| P2, VMArray | none new: `kind` of Step 0 | (Step 0) |
| P2, MultiDimArray | `multidim`: 1 against 2 dimensions both ways; int8 against int64 cells both ways; no REPR data in the row | the array answers the other number of dimensions; the element reads 5421326636000, or 0; the type answers 0 dimensions |
| P2, NativeRef | `nativeref`: int against num, lexical against attribute, int against an unsigned type | the VM accepts the type as `num_lex_ref`, `int_attr_ref`, `uint_lex_ref` |
| P2, CArray | `carray`: int8 against int64 both ways; int64 against num64 (the same size and kind, another type) | the elements read as other values, glibc aborts on the heap (exit 134); the read is refused by P6num |
| P2, CStruct, CPPStruct, CUnion | `struct`: per REPR two members of 32 bits against three of 64 both ways; for CStruct also int64 members against num64 (the same offsets, another type) | a member reads -4294967297, the others 0; member c appears or disappears |
| P3 | `repr`: P6opaque against P6int, P6int against P6opaque, P6int against P6num and back; a slot outside the table (`damage-row.py slot`: the slot becomes the number of STables plus 3) | exit 139 in three of five; the others load and the type answers a width of 2 or 32 |
| P1 | none new: `window`, `throw` of Step 0 (`window-gc` needs a build with the collection hook) | (Step 0) |
| P4 | none new: `body` of Step 0 | exit 0 and right values: the read past the body shows only in a scratch build's note (below) |

Every one of the ten REPRs has a row with a mismatch that a program produces; no damaged file was needed
for P2. The slot outside the table needs one (no compiler writes such a slot).

**P4 and what shows it.** The read past the object's body is inside the collector's heap, where neither the
C library's allocator nor AddressSanitizer looks (kb-asan.md: 0 reports for `body`). Step 0 showed it with a
note printed by an instrumented scratch build, on the code before the fix: "the object was allocated with 24
bytes of body, has_replaced_body=0, the copy reads 56 bytes into a new block of 56" (proposal 3, row 6
**[ran in Step 0]**). The same note on a scratch build of the fixed code is the after state (section 6). The
write half (review finding M4: a larger old body copied into a smaller new block) is the `window: ... then
a mixin` row, which AddressSanitizer reports before the fix.

**What the unit tests and the differential programs cannot reach.** `deserialize_stable` and `repossess`
are static functions of serialization.c that work on a whole serialized unit; `src/zig/6model/test/` calls a
REPR's functions on hand-made STables and has no harness that loads a unit. The differential programs of
`tools/bench/repr/` run in one process, where a repossession cannot be made: an STable's serialization
context cannot be set back, so a second unit cannot be given a row for an STable the process changed.
Repossession needs two compilations and a third process, which is what `run.sh` does. The unit tests of
the P6int and P6num twins that call `deserialize_repr_data` on an STable without REPR data stay as they
are: that is now the second STable.

**Two rows were added after the first run of the fixed code** (the two CStruct rows whose members differ
only in their names): that run showed the first definition of the struct name map wrong (section 1), and
the rows hold the corrected one. `out-fix-before/` and `out-fix-before-asan/` were run again with them, on
the same builds; the first outputs are in the traces commit `4ada7da`.

## 3. The commits

MoarVM, branch `zig-known-bugs`, on `14ad9984a`:

| commit | what |
|---|---|
| `44e05a5fb` | P1. Read a repossessed STable's row aside, and exchange when it is whole (`serialization.c`; the comments of `P6int.c` and `P6num.c` that described the free) |
| `1bb6296c7` | P2. Refuse the repossession of an STable with another layout (`serialization.c`) |
| `bfdd27f90` | P3. Check the row that repossesses an STable: its slot and its REPR (`serialization.c`) |
| `3bd9ddd23` | P4. P6opaque: a replaced body copies what the old body holds (`P6opaque.c`) |
| `fabde2b55` | Zig P6int, P6num: the comments follow the read aside (comments of `p6/shared.zig`, `p6/int.zig`, `p6/num.zig` and of the two test files; no code) |

The tests are in traces (`4ada7da`, before the first of these, and this record's commit): they are
programs run against built prefixes, not files of the MoarVM tree (section 2 says why no unit test reaches
the code).

**The history was written twice.** The first P2 (`80fe467d0`, no longer on the branch) compared the struct
name maps by identity; the first run of the rows refused the three struct control rows. P2 was corrected,
the four commits after P1 were made again on top of it (`git reset --soft` to P1 and four new commits; no
commit of anyone else was touched, nothing was pushed), and the five `kb2-*` prefixes were built again.
Every result in this record is of `fabde2b55`.

**No Zig code changed**, as the proposal said: the Zig twins' `deserialize_repr_data` is handed an STable
without REPR data, as it was after the old free, and allocates; their `gc_free_repr_data` is called by the
collector for the second STable, whose REPR is the STable's own, so the block is freed by the allocator
that made it. The suites and the rows on the default build (every Zig REPR) are the check **[ran]**.

## 4. What each commit does

### 4.1 P1: the read aside (closes OB38, OB47, OB49; the route of review finding M4)

`deserialize_stable`, for an STable with `being_repossessed` set:

1. allocates a second STable of the same REPR (`MVM_gc_allocate_stable(tc, st->REPR, NULL)`), in the second
   generation (the allocation is bracketed with `MVM_gc_allocate_gen2_default_set` / `_clear`, so that it
   does not depend on the caller having raised it), copies `size` into it (P6opaque's
   `deserialize_repr_data` reads it in an assertion), and makes it a temporary root;
2. reads the type check cache with its length, the boolification spec and the debug name into the second
   STable, and hands the second STable to the REPR's `deserialize_repr_data`;
3. (P2: compares, and refuses a row with another layout;)
4. exchanges the four between the two STables (`exchange_with_read_aside_stable`), carries
   `type_has_been_used` over if the REPR noted the second STable as used, hits the write barrier on both
   STables if they are in the second generation, and pops the root. Then `post_deserialize` runs, as before.

Until step 4 the repossessed STable holds what it held, whole. After a throw it still does: the throw pops
every temporary root, the second STable is unreachable, and the collector frees it with what was read into
it (`MVM_6model_stable_gc_free`: the REPR's `gc_free_repr_data`, the cache, the spec, the name). After the
exchange the second STable holds what the repossessed one held, and the collector frees that the same way,
at a collection, when no thread is in the middle of reading it. That is the controller's answer Q4 (a): no
`free` at a point of the code's own choosing.

What is **not** read aside (the controller's answer Q1 (a)): HOW, WHAT, WHO, the mode flags, the container
spec with its data (OB54), the HLL owner and role, the parameterization, `is_mixin_type`. They are written
into the STable in place as before, and a throw leaves them as far as the read came.

**Thread limits of P1, as they are [read].**

- The exchange is ten stores with no allocation between them: no collection of the reading thread, and no
  collection of another thread that needs this thread at a safe point, sees half of it.
- Another thread that reads `type_check_cache` and `type_check_cache_length` without a lock (a type check)
  can read one from before the exchange and the other from after it: a length that belongs to the other
  array. The prototype ordered the stores (length 0, array, length); that narrows the window and does not
  close it, and the fix does not do it (after the review the exchange gives a cache that gets shorter an
  array of the old length, so that a pair torn across the exchange stays inside an array: section 12.2).
  The same pair is written the same way by `settypecache`. Before
  the fix the same reader met a freed array for the whole length of the read, so the window is far
  narrower; it is not closed. It belongs to OB37's family (unlocked readers of an STable).
- A reader that picked up the old REPR data, cache or spec just before the exchange goes on reading a block
  that stays allocated until a collection, which cannot run while that reader is between safe points.
  Before the fix the block was freed under it.

**Cost.** One `MVMSTable` (the collector's block) a repossessed STable, until the next full collection.
A Rakudo start repossesses 70. Section 8.6 has the start's time and peak memory.

### 4.2 P2: the comparison (closes OB40, OB45, OB50)

`repossessed_layout_differs` in `serialization.c` reads the REPR data of the two STables through the REPRs'
own struct definitions (all ten are in `moar.h`'s reach) and returns whether they differ, by section 1's
table. No REPR function and no entry of the REPR table is added. A row that differs is refused through
`fail_deserialize` with the ruled text; the type's name is the debug name the STable holds, "<anon>" when it
has none (the convention of the port's other refusals; the ruling says "the type's debug name" and does not
say what a type without one prints: section 10).

The three struct REPRs have REPR data of the same fields under three type names; a macro makes one function
for each, so that no REPR data is read through another REPR's type. The struct name map is compared by
`struct_name_map_differs`, which does not allocate (it walks the VM hash's table directly).

### 4.3 P3: the entry's slot and REPR (closes OB51)

`repossess`, STable branch, before this row's STable is touched (STables that earlier rows of the same
file repossessed have been moved to the unit's context by then, as before the fix; re-review, m4): the slot must be below the number of rows of the
unit's STables table, and the REPR the row names (`MVM_repr_get_by_name` of the row's first field, as
`stub_stable` reads it) must be the STable's. Either failing is refused with the conflict text the function
already has. A row that names a REPR the VM does not know throws `MVM_repr_get_by_name`'s own exception,
as `stub_stable` does for such a row. (So `bfdd27f90`. Changed after the review: the names are compared,
nothing is looked up, and such a row is refused with the conflict text; section 12.1.)

### 4.4 P4: the replaced body (closes OB52; the arithmetic of M4)

`allocate_replaced_body` takes the size of the source from where the source is: the object's own body has
the size the object was allocated with (`header.size`), a replaced body the size of the object's type. The
copy takes the smaller of that and the new block's size. Before, it took the type's size for both cases and
copied all of it.

## 5. What a load that is refused leaves behind [read]

A refusal by P2 comes when the STable's whole row has been read. By then `repossess` has made the STable an
STable of the refused unit's context (`MVM_sc_set_stable`, `MVM_sc_set_stable_sc`), and the fields that are
not read aside (WHAT, WHO, the mode flags and the rest, section 4.1) hold what the row said. The four that
are read aside, the REPR data among them, are the STable's own. The same is true of every other throw
during the read, before and after this task; what this task changes is that the type goes on working: the
rows read the value back and run a collection after each refusal (section 6). A refusal by P3 comes before
the STable is touched. What else a throw inside the reader leaves raised is OB53, open.

## 6. The rows, before and after [ran]

`ob-repro/KB2-repossession/run.sh`, 74 rows, each with the specialiser on and off: `out-fix-before/`
(kb1-c4, kb1-c3, kb1-zz), `out-fix-before-asan/` (kba-c4, kba-zz), `out-fix-after/` (kb2-c4, kb2-c3,
kb2-zz), `out-fix-after-asan/` (kb2-a4, kb2-az); `exit-statuses-fix.tsv` has every exit status. The ordinary
builds ran under the runner of `/tmp/claude-1000/tune-zig-prefix`, the AddressSanitizer builds under
`kba-zz/bin/nqp-m` with `ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66`.

The table has one figure where the exit status is the same for every named build and both settings. 139 is
a segmentation fault, 134 an abort by glibc, 66 a report of AddressSanitizer, 1 an exception that the
program does not catch (the `width`, `kind` and three `layout` programs of Step 0 do not try the load; the
exception is the refusal).

| row | kb1-c4, kb1-c3, kb1-zz | kba-c4 | kba-zz | kb2-c4, kb2-c3, kb2-zz, kb2-a4, kb2-az | after the fix |
|---|---|---|---|---|---|
| width: process int 8 num 32, repossession int 8 num 32 | 0 | 0 | 0 | 0 | loads |
| width: process int 8 num 32, repossession int 16 num 64 | 139 | 66 | 66 | 1 | refused, layout conflict |
| width: process int 8 num 32, repossession int 32 num 64 | 139 | 66 | 66 | 1 | refused, layout conflict |
| width: process int 8 num 32, repossession int 64 num 64 | 139 | 66 | 66 | 1 | refused, layout conflict |
| width: process int 64 num 64, repossession int 8 num 32 | 0 | 0 | 0 | 1 | refused, layout conflict |
| width: process int 8 num 32, repossession int 16 num 32 | 0 | 0 | 0 | 1 | refused, layout conflict |
| width: process int 8 num 32, repossession int 8 num 64 | 139 | 66 | 66 | 1 | refused, layout conflict |
| width: process int 8 signed, repossession int 8 unsigned 0 | 0 | 0 | 0 | 0 | loads |
| width: process int 8 signed, repossession int 8 unsigned 1 | 0 | 0 | 0 | 0 | refused, layout conflict |
| kind: process int8, repossession int8 | 0 | 0 | 0 | 0 | loads |
| kind: process int64, repossession int8 | 0 | 0 | 0 | 1 | refused, layout conflict |
| kind: process obj, repossession int8 | 0 | 0 | 0 | 1 | refused, layout conflict |
| kind: process str, repossession int8 | 0 | 0 | 0 | 1 | refused, layout conflict |
| kind: process int8, repossession int64 | 0 | 0 | 0 | 1 | refused, layout conflict |
| kind: process int8, repossession obj | 139 | 66 | 66 | 1 | refused, layout conflict |
| kind: process num, repossession obj | 139 | 66 | 66 | 1 | refused, layout conflict |
| layout: process 2 attributes, repossession 2 | 0 | 0 | 0 | 0 | loads |
| layout: process 4 attributes, repossession 1 | 0 | 0 | 0 | 1 | refused, layout conflict |
| layout: process 1 attributes, repossession 4 | 139 | 66 | 66 | 1 | refused, layout conflict |
| layout: process attributes slot0 slot1, repossession other0 other1 | 0 | 0 | 0 | 1 | refused, layout conflict |
| layout: process two int64 attributes, repossession two int64 | 0 | 0 | 0 | 0 | loads |
| layout: process two int64 attributes, repossession two num64 | 0 | 0 | 0 | 0 | refused, layout conflict |
| struct: CStruct, process a:int32,b:int32, repossession a:int32,b:int32 | 0 | 0 | 0 | 0 | loads |
| struct: CStruct, process a:int32,b:int32, repossession a:int64,b:int64,c:int64 | 0 | 66 | 0 | 0 | refused, layout conflict |
| struct: CStruct, process a:int64,b:int64,c:int64, repossession a:int32,b:int32 | 0 | 0 | 0 | 0 | refused, layout conflict |
| struct: CPPStruct, process a:int32,b:int32, repossession a:int32,b:int32 | 0 | 0 | 0 | 0 | loads |
| struct: CPPStruct, process a:int32,b:int32, repossession a:int64,b:int64,c:int64 | 0 | 66 | 0 | 0 | refused, layout conflict |
| struct: CPPStruct, process a:int64,b:int64,c:int64, repossession a:int32,b:int32 | 0 | 0 | 0 | 0 | refused, layout conflict |
| struct: CUnion, process a:int32,b:int32, repossession a:int32,b:int32 | 0 | 0 | 0 | 0 | loads |
| struct: CUnion, process a:int32,b:int32, repossession a:int64,b:int64,c:int64 | 0 | 66 | 0 | 0 | refused, layout conflict |
| struct: CUnion, process a:int64,b:int64,c:int64, repossession a:int32,b:int32 | 0 | 0 | 0 | 0 | refused, layout conflict |
| struct: CStruct, process a:int64,b:int64, repossession a:num64,b:num64 | 0 | 0 | 0 | 0 | refused, layout conflict |
| struct: CStruct, process a:int32,b:int32, repossession c:int32,d:int32 | 0 | 0 | 0 | 0 | refused, layout conflict |
| struct: CStruct, process a:int32,b:int32, repossession b:int32,a:int32 | 0 | 0 | 0 | 0 | refused, layout conflict |
| carray: process int8, repossession int8 | 0 | 0 | 0 | 0 | loads |
| carray: process int8, repossession int64 | 134 | 66 | 0 | 0 | refused, layout conflict |
| carray: process int64, repossession int8 | 0 | 0 | 0 | 0 | refused, layout conflict |
| carray: process int64, repossession num64 | 0 | 0 | 0 | 0 | refused, layout conflict |
| multidim: process 2 dimensions of int8, repossession 2 of int8 | 0 | 0 | 0 | 0 | loads |
| multidim: process 1 dimensions of int8, repossession 2 of int8 | 0 | 66 | 66 | 0 | refused, layout conflict |
| multidim: process 2 dimensions of int8, repossession 1 of int8 | 0 | 0 | 0 | 0 | refused, layout conflict |
| multidim: process 2 dimensions of int8, repossession 2 of int64 | 0 | 66 | 66 | 0 | refused, layout conflict |
| multidim: process 2 dimensions of int64, repossession 2 of int8 | 0 | 0 | 0 | 0 | refused, layout conflict |
| multidim: process 2 dimensions of int8, repossession none of int8 | 0 | 66 | 66 | 0 | refused, layout conflict |
| nativeref: process int lexical, repossession int lexical | 0 | 0 | 0 | 0 | loads |
| nativeref: process int lexical, repossession num lexical | 0 | 0 | 0 | 0 | refused, layout conflict |
| nativeref: process int lexical, repossession int attribute | 0 | 0 | 0 | 0 | refused, layout conflict |
| nativeref: process int lexical, repossession uint lexical | 0 | 0 | 0 | 0 | refused, layout conflict |
| repr: process P6int, repossession P6int | 0 | 0 | 0 | 0 | loads |
| repr: process P6opaque, repossession P6int | 139 | 66 | 66 | 0 | refused, STable conflict |
| repr: process P6int, repossession P6opaque | 0 | 0 | 0 | 0 | refused, STable conflict |
| repr: process P6int, repossession P6num | 0 | 0 | 0 | 0 | refused, STable conflict |
| repr: process P6num, repossession P6int | 139 | 66 | 66 | 0 | refused, STable conflict |
| repr: process P6int, a slot outside the table | 139 | 66 | 66 | 0 | refused, STable conflict |
| window: an object of the class is read in the window | 139 | 66 | 66 | 0 | loads |
| window: control, the object is read before | 0 | 0 | 0 | 0 | loads |
| window: a class stubbed in the window of a narrow type, then a mixin | 0 | 66 | 66 | 0 | loads |
| window: a class stubbed in the window of a narrow type, no mixin | 0 | 0 | 0 | 0 | loads |
| throw: control, the file undamaged, then attributes | 0 | 0 | 0 | 0 | loads |
| throw: control, the file undamaged, then typecheck | 0 | 0 | 0 | 0 | loads |
| throw: control, the file undamaged, then collect | 0 | 0 | 0 | 0 | loads |
| throw: class, damage who, then attributes | 1 | 66 | 66 | 0 | the throw is caught, the type is whole |
| throw: class, damage who, then typecheck | 0 | 0 | 0 | 0 | the throw is caught, the type is whole |
| throw: class, damage who, then collect | 139 | 66 | 66 | 0 | the throw is caught, the type is whole |
| throw: class, damage attributes, then attributes | 1 | 66 | 66 | 0 | the throw is caught, the type is whole |
| throw: class, damage attributes, then typecheck | 0 | 0 | 0 | 0 | the throw is caught, the type is whole |
| throw: class, damage attributes, then collect | 139 | 66 | 66 | 0 | the throw is caught, the type is whole |
| throw: control, the file undamaged, P6int, then width | 0 | 0 | 0 | 0 | loads |
| throw: control, the file undamaged, P6int, then collect | 0 | 0 | 0 | 0 | loads |
| throw: P6int, damage who, then width | 139 | 66 | 66 | 0 | the throw is caught, the type is whole |
| throw: P6int, damage who, then collect | 139 | 66 | 66 | 0 | the throw is caught, the type is whole |
| throw: P6int, damage repr-data, then width | 139 | 66 | 66 | 0 | the throw is caught, the type is whole |
| throw: P6int, damage repr-data, then collect | 0 | 0 | 0 | 0 | the throw is caught, the type is whole |
| body: an object repossessed again as a mixin | 0 | 0 | 0 | 0 | loads |

**After the fix:** on the five builds and both settings, 740 runs, every row has the same output text
(checked: one distinct output a row over the ten runs), no run crashes, and AddressSanitizer reports
nothing (0 of 296 runs on kb2-a4 and kb2-az; before the fix 26 of the 74 rows are reported on kba-c4 and 22
on kba-zz, both settings alike). Every row with another layout is refused with the layout conflict text
naming the type and the REPR, every row with another REPR or a slot outside the table with the STable
conflict text, and where the program tries the load, the values made before it are read back unchanged, a
new object works, and a collection runs. Every control row loads as it did. The `throw` rows: the damaged
row's exception is caught and the class or the type is whole afterwards (attributes read, `istype` 1, the
width 8, a collection survives); before the fix the same rows ended in 139, 1 or `istype` 0.

### 6.1 A collection inside the read (`window-gc`) [ran]

The row needs a build with a hook that makes a collection run at a chosen point
(`MVM_KB2_WINDOW_GC`). Before the fix: Step 0's instrumented builds of the unfixed code, exit 139 on each
(`exit-statuses.tsv`, the row `window-gc`: kbt-c4, kbt-zz, kbt-g4 **[ran in Step 0]**). After: the scratch
builds `kbt-f4` and `kbt-fz` (the fixed code with `kb-repossession-raw/fix-instrumentation.py`), where the
hook waits for a collection from a second thread twice, before the row is read (where the old code had just
freed) and when the whole row has been read into the second STable, before the exchange. Both collections
run ("KB2 hook: a collection has run, before the read of the row of KBWinBase", "... before the exchange,
the row read of KBWinBase"), the object reads `first=one second=two number=999` before and after, and the
program ends with "survived gc": exit 0 on both builds and both settings (`out-fix-hook/`), and 20 of 20
further runs on each build (`out-fix-hook/window-gc-repeated.txt`).

### 6.2 The scratch builds are the fixed code [ran]

`fix-instrumentation.py apply` adds logging and the hook to `serialization.c` and `P6opaque.c`; `remove`
restores the text, and `git status --short` was the same before and after
(`.superpowers/pb/kb2/scratch.log`: the comparison of the two listings found no difference). The other 74
rows on the two scratch builds have the exit statuses of the `kb2-*` builds (`exit-statuses-fix.tsv`, the
columns kbt-f4 and kbt-fz).

### 6.3 P4: the note [ran]

The `body` row on the scratch builds with `MVM_KB2_WINDOW_NOTE=1` (`out-fix-hook/`), the third call of
`allocate_replaced_body` of the program, the one Step 0's note is about:

```
before (Step 0, the unfixed code):
  the object was allocated with 24 bytes of body, has_replaced_body=0, the copy reads 56 bytes into a new block of 56
after (kbt-f4, kbt-fz, both settings):
  KBBodyBase+{KBBodyExtra} -> KBBodyBase+{KBBodyExtra}, the object was allocated with 24 bytes of body, has_replaced_body=0, the copy reads 24 bytes into a new block of 56
```

The census of section 7 logs every call of the function in nqp's and Rakudo's builds and tests: 87,059
calls, 0 that read past the source, 0 that write past the new block (the note computes "what the source
holds" from the object's header for an own body and from the type's size for a replaced one, the same
premise the fix rests on; it is a check of the arithmetic, not an independent measurement of the block).

The write half (M4) is the row "window: a class stubbed in the window of a narrow type, then a mixin":
AddressSanitizer reports it on kba-c4 and kba-zz and reports nothing on kb2-a4 and kb2-az. Two things
remove it and the row does not tell them apart: P1 (the class is no longer stubbed from a type without
REPR data, so the two bodies have one size) and P4 (the copy is bounded). P4 alone was not built and run.

## 7. The census again: no real load is refused [ran]

Step 0 counted the STable repossessions of nqp's build and tests and of Rakudo's build and `make test`
(102,581, none with another layout). The same four stages were run against the scratch build of the fixed
code, `kbt-fz`, whose instrumentation logs every entry `repossess` reads (taken, or refused by P3) and
every repossessed STable whose row was read (first REPR data, the same layout, or refused by P2):
`kb-repossession-raw/run-census.sh`, logs and summary in `kb-repossession-raw/census-fix/`.

| stage | entries naming an STable | taken | rows read | same layout | first REPR data | **refused** |
|---|---|---|---|---|---|---|
| nqp build | 0 | 0 | 0 | 0 | 0 | 0 |
| nqp `make test` | 0 | 0 | 0 | 0 | 0 | 0 |
| Rakudo build | 140 | 140 | 140 | 140 | 0 | 0 |
| Rakudo `make test` | 102,441 | 102,441 | 102,441 | 102,441 | 0 | 0 |
| all | **102,581** | 102,581 | 102,581 | 102,581 | 0 | **0** |

By REPR: P6opaque 82,603, NativeRef 17,124, VMArray 2,854, the figures of Step 0. The stages' own
results on that build: nqp's tests pass (150 files, 13,746 tests); Rakudo's `make test` has 600 files,
11,182 tests and the one known failing file, `t/04-nativecall/02-simple-args.t` (OB15a).

The eleven Raku programs of the proposal's section 2.3 (`census-programs.sh`, each run twice, the second
from the precompiled files), under the same build: 2,542 STable repossessions, all taken and all the same
layout, 0 refused; among them the two of a CStruct class (`augment-cstruct`, one a run), which is the only
repossession of a struct REPR's STable that any run of this task or of Step 0 met in Raku code, and it is
"same": Raku's name map is an object of a serialization context and the two are one object (section 1).
The 22 outputs are those of Step 0 (`census/programs/`): 18 identical, 4 (the two programs that Rakudo
itself refuses, `augment-attribute` and `augment-int-twice`, both runs) the same but for paths in the
message and the backtrace (`census-fix/programs/`).

What the census does not hold: a repossession of a CArray, MultiDimArray, P6int, P6num, CPPStruct or CUnion
STable. No stage and no program makes one. For those REPRs "refuses nothing real" rests on the control rows
of section 6 (same layout: loads) and on the definition, not on a real load.

## 8. The builds, and the runs that are not in this record yet

On 2026-12-08, while the evidence was being run, the owner moved the long runs from the implementer to
another agent. Sections 6 and 7 were run before that and are complete. This section says what else was
run, and what remains with the command for each.

### 8.1 The builds [ran]

`pb-base-raw/build.sh`, all of `fabde2b55` (`.superpowers/pb/builds/builds.tsv`, the last rows):

| prefix | options | seconds |
|---|---|---|
| kb2-c4 | `-Dzig-reprs=false` | 46 |
| kb2-c3 | `-Dzig-reprs=VMArray` | 39 |
| kb2-zz | (default) | 38 |
| kb2-a4 | `-Dasan=true -Dzig-reprs=false` | 111 |
| kb2-az | `-Dasan=true` | 77 |
| kbt-f4 | `-Dzig-reprs=false`, with `fix-instrumentation.py` applied | 36 |
| kbt-fz | (default), with `fix-instrumentation.py` applied | 36 |

No build printed a warning or an error (the five `kb2-*` logs: 0 lines with either word).

### 8.2 The start of Rakudo [ran]

`kb-repossession-raw/start-cost.py`, `rakudo-m -e ''` of the census's Rakudo work copy, 60 runs a library
taken in turn, the 1-minute load under 2 when it began and 1.87 when it ended
(`census-fix/start-cost.txt`):

| library | wall, median (min to max) | peak resident set, median (min to max) |
|---|---|---|
| kb1-zz (before) | 88.4 ms (84.2 to 93.0) | 120,620 KiB (118,932 to 123,052) |
| kb2-zz (the fix) | 87.8 ms (83.9 to 93.4) | 122,396 KiB (119,604 to 123,360) |

The wall times are not told apart. The peak's median is 1.5 % higher with the fix and the two ranges
overlap almost wholly; 70 second STables are about 14 KiB, which does not account for 1,776 KiB, and the
script is "a rough figure, not a benchmark" by its own header. It is reported as measured, not explained.

### 8.3 What remains to be run

The driver is `kb-repossession-raw/evidence.sh WORK_DIR STAGE...` (WORK_DIR: an absolute directory outside
every git repository; the copies of the nqp and Rakudo checkouts go there, on a memory-backed file system).
It writes to `<MoarVM>/.superpowers/pb/kb2/` and logs each stage's start, end and exit status in
`kb2/evidence.log`. The stages `rows-before`, `rows-after`, `scratch`, `hook` and `census` were run with it
and are sections 6, 7 and 8.2. The stages below were **not** run to their end by the implementer; the
stages `ob44` and `asan-suites` of the script have never been run at all, so their text is unproven.

| stage | command | what to expect |
|---|---|---|
| `diff-c4-zz` | `sh tools/bench/repr/diff.sh --programs=all --base=<pb>/kb2-c4 --head=<pb>/kb2-zz --out=<pb>/kb2/diff-c4-zz` | exit 0. **Ran, to its end:** it was running when the driver was stopped and was left to finish. Its log ends "diff.sh: identical (3 runs a side; ...)" (`kb2/diff-c4-zz.log`, the last line; 266 files in `kb2/diff-c4-zz/`). The driver was gone by then, so the exit status itself was not captured; run it again if the status is wanted. |
| `diff-base-c4` | the same with `--base=<pb>/kb1-c4 --head=<pb>/kb2-c4 --out=<pb>/kb2/diff-base-c4` | No differential program makes a repossession (section 2), and no line of the fix is on another path than repossession except P4's bound, which changes no value: the expectation is exit 0, no line differing. If lines differ, they are to be listed and explained, not waved through. |
| `diff-base-zz` | the same with `--base=<pb>/kb1-zz --head=<pb>/kb2-zz --out=<pb>/kb2/diff-base-zz` | as above |
| `suites` | `sh pb-maketest-driver.sh <pb>/kb2/suites nqp:kb2-c4 rakudo:kb2-c4 nqp:kb2-zz rakudo:kb2-zz`, then `cmp` of each `<project>-<prefix>.list` with `pb-base-raw/suites/<project>-pb0-zz.list` | the four lists identical to the base's: nqp 150 files, 13,746 tests, all ok; Rakudo 600 files, 11,182 tests, one file not ok, `t/04-nativecall/02-simple-args.t` (OB15a). The census run of section 7 already has these results for the instrumented default build. |
| `ob44` | `ob-repro/OB44-mixin-stub-layout/run.sh OUT kb2-c4 kb2-c3 kb2-zz`, `run-rakudo.sh OUT kb2-c4 kb2-c3 kb2-zz`, `run-repossess.sh OUT2 kb2-c4 kb2-c3 kb2-zz` | every row exit 0, as `out-fixed/` and `out-repossess/` of Task 1 (kb-ob44.md section 5) |
| `asan-suites` | `KBA_TEST_MEMORY=<what is free, with headroom; at most 24G> sh evidence.sh WORK_DIR asan-suites`: `kb-asan-raw/run-suites.sh kb2-az WORK_DIR/asan nqp-build nqp-test nqp-install rakudo-build rakudo-test` with `TEST_JOBS=4`, and `kb-asan-raw/memory-guard.sh` beside it | nqp: all ok, 0 reports. Rakudo: `t/04-nativecall/02-simple-args.t` not ok (OB15a); `t/02-rakudo/26-channel-closed-promise-race.t` fails most runs (OB56, to be reported apart); no other file not ok and no report that is not OB56's. The stage installs nqp into kb2-az (Rakudo's configure needs it). About 40 minutes on kba-zz. |
| unit tests | `sh pb-evidence-raw/task7/unit.sh <pb>/kb2/unit` | see 8.4 |

Run again, if wanted (each was run once by the implementer): `rows-before`, `rows-after` (about 7 minutes
each), `scratch` (applies the patch, builds `kbt-f4` and `kbt-fz`, removes the patch, compares `git status`
before and after), `hook`, `census` (about 11 minutes).

**The patch for the census and the hook.** From the MoarVM checkout, on `fabde2b55`:
`python3 traces/llm/bench/kb-repossession-raw/fix-instrumentation.py apply`, build a prefix named `kbt-*`,
then `python3 traces/llm/bench/kb-repossession-raw/fix-instrumentation.py remove`, which restores the two
files' text exactly (each piece is asserted to occur once; `git status --short` must show no `src/` line
afterwards). `MVM_KB2_CENSUS=<file>` appends the census lines, `MVM_KB2_WINDOW_GC=<debug name>` makes the
two waits for a collection, `MVM_KB2_WINDOW_NOTE=1` prints the sizes of each replaced body. `kbt-f4` and
`kbt-fz` were left on disk for whoever runs the rest; they are scratch and are to be removed after.

### 8.4 The unit tests

`pb-evidence-raw/task7/unit.sh` (`zig build test --summary all` in the three selections, then `zig fmt
--check`), on `fabde2b55` with no change under `src/` (the `traces` pointer was modified) **[ran]** (`kb-repossession-raw/fix-unit/`):

| selection | result |
|---|---|
| default | 311 of 323 passed, 12 skipped, 0 failed |
| `-Dzig-reprs=VMArray` | the same |
| `-Dzig-reprs=false` | the same |

The counts of the tip before the task. `zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0. The
Zig commit changed comments only, in two of the test files among others; no test was added (section 2).

## 9. Not run

- The three differential comparisons to their verdicts, the suites on the ordinary `kb2-*` builds, the
  suites on `kb2-az`, Task 1's reproductions on `kb2-*`: section 8.3. (The census of section 7 ran nqp's
  tests and Rakudo's `make test` once on the instrumented default build, with the known results.)
- Each commit built on its own. The five prefixes are of the last commit. The four C commits were each
  checked for syntax and warnings at their own state of `serialization.c` with `zig cc -fsyntax-only -Wall
  -Wextra` (no warning in a changed line), not built and not run one by one.
- P4 without P1, and P1 without P2: no such build.
- A repossession of a CPPStruct or CUnion STable from Raku code, and any repossession of a CArray,
  MultiDimArray, P6int or P6num STable from real code: none exists in what was run (section 7).
- Two threads: nothing in this task runs a second thread that reads a type while its row is read, other
  than the collection of `window-gc`. The limits of section 4.1 are read, not run.
- The rows under valgrind. The specialiser's and the JIT's own handling of a type whose repossession was
  refused, beyond the rows' two settings.
- A struct class whose name map is an object of a serialization context and whose members were renamed
  (the limit of section 1): it needs Raku units; not written.
- No spectest.

## 10. Unsure, for the owner or the controller to rule on

1. **The name of a type without a debug name in the refusal.** The ruling says "the type's debug name".
   The fix prints `<anon>` for a type that has none, as the port's other refusals do. No row has such a
   type.
2. **The fields chosen in section 1 where the brief left room:** NativeRef's `is_unsigned` compared;
   CArray's `elem_type` compared by identity; the structs' `struct_align` and `num_child_objs` compared and
   `initialize_slots` not. Each refuses nothing the census or a control row holds, and for CArray, CPPStruct
   and CUnion there is no real load to hold it against.
3. **The struct name map** was defined, found wrong by the first run, and defined again after the code
   (sections 1, 3). The second definition compares a VM hash by content and anything else by identity, and
   compares a slot as an integer only when it is a VM integer. For a language whose slots are objects of
   its own integer type inside a VM hash (none known: nqp has both VM types, Raku neither), two builds
   would be told apart only by the slot objects' identity.
4. **Refusing an STable that holds REPR data when the REPR's function stored none** is the controller's
   instruction; it is reached by MultiDimArray (the row `multidim ... none`) and by nothing else that was
   run. VMArray always stores.
5. **P4's premise for a replaced body:** that it has the size of the object's type. That is what the
   function assumed before for every case; the fix keeps it for a body that was replaced and stops
   assuming it for the object's own body. A replaced body whose type was repossessed with another size
   would break it; P2 refuses such a repossession for a type that has REPR data.
6. **The second STable in the collector's remembered set.** The exchange hits the write barrier on both
   STables. The second one is dead by then; it stays in the list of second-generation roots until the next
   full collection and keeps what the old REPR data and cache refer to alive that long. It could be left
   out for the second STable only if nothing can read the old block through it, which is the case; the
   barrier was kept because a second-generation STable with unbarriered references to the nursery is a
   state the collector is not written for, dead or not.
7. **What a refused load leaves** (section 5): the STable belongs to the refused unit's context and its
   fields outside the four are the row's. Whether a refusal should put those back is not ruled; the fix
   does not.
8. **P3 and a row that names an unknown REPR** (closed after the review, section 12.1): as P3 was written
   (`bfdd27f90`), `MVM_repr_get_by_name` threw its own exception there ("Lookup by name of unknown REPR"),
   not `fail_deserialize`'s. This item called that an OB53 path and left it; the review rated it Important
   (I1): the ruling is that a row of another REPR is refused with the conflict text through
   `fail_deserialize`, and a name the VM does not know is such a row. `8a5bb530d` compares the names and no
   longer makes the call. `stub_stable` has the same call for a new STable; that one is OB53 and stays.
9. **The peak resident set of a start** (section 8.2): the median is 1.5 % higher with ranges that
   overlap; not explained.

## 11. What stays open, and the register

Fixed in the port by this task (`cfix-open-bugs.md`, each entry's status line and the state table):

| entry | commit |
|---|---|
| OB38 (a throw leaves the STable without its REPR data) | P1 `44e05a5fb` |
| OB47 (the STable is in use while its row is read) | P1 `44e05a5fb` |
| OB49 (the type check cache freed with its length left) | P1 `44e05a5fb` |
| OB40 (another width in a P6int or P6num type) | P2 `1bb6296c7` |
| OB45 (another element kind in a VMArray type) | P2 `1bb6296c7` |
| OB50 (another layout in a P6opaque type; MultiDimArray, NativeRef, CArray, CStruct, CPPStruct, CUnion) | P2 `1bb6296c7` |
| OB51 (the slot and the REPR of an STable repossession) | P3 `bfdd27f90` |
| OB52 (`allocate_replaced_body` reads past the body; row 6) | P4 `3bd9ddd23` |
| review finding M4 (the write past the new block) | the route by P1, the arithmetic by P4 |

Open, and not touched by a rewritten line:

- **OB53** (a throw in the reader that is not `fail_deserialize`'s leaves its bookkeeping raised). P2's
  and P3's refusals go through `fail_deserialize`. P3 added one call that can throw otherwise (section 10,
  item 8); it is gone since `8a5bb530d` (section 12.1).
- **OB54** (the container data of a repossessed container type is freed and zeroed before the new is
  read). The controller's answer Q1 (a) left it out; the container spec is still written in place.
- **OB55**, of its three items: the MultiDimArray one (a row without dimensions leaves the freed pointer)
  **no longer happens**, without a line of MultiDimArray rewritten: nothing is freed in place (P1), and the
  row is refused (P2; the row `multidim ... none`). The CArray one (the element type stored without the
  barrier) is covered for a repossessed STable by the exchange's barrier and stays for a stubbed one. The
  P6opaque one (arrays sized from an unchecked count, left behind by a throw) stays.
- **The thread limits of P1** (section 4.1): the unlocked reader of the type check cache.
- **The struct name map's limit** (section 1): members only renamed, in a language whose map is an object
  of a serialization context, are not refused. A note in OB50.

New in the register, found while writing this fix, not fixed:

- **OB58.** CArray, MultiDimArray, NativeRef, CStruct, CPPStruct and CUnion accept a second compose with
  another layout while objects of the type exist, and store the new REPR data over the old without freeing
  it: the same change of layout under existing objects that P2 refuses at a repossession, reachable with
  `nqp::composetype` twice. Run for the first four (`ob-repro/OB58-recompose/`): a CArray of three 64-bit
  elements reads 1,0,0 after the second compose. The port refuses it for P6int, P6num and VMArray since the
  ported-bugs interlude.
- **OB59.** CStruct's, CPPStruct's and CUnion's `deserialize_repr_data` store the member types and the name
  map's class keys and maps with plain assignments, without the write barrier (CStruct.c 906, 912-913;
  CPPStruct.c 858, 864-865; CUnion.c 796, 802-803). Read only. Covered for a repossessed STable by the
  exchange's barrier, as OB55's CArray item.

## 12. After the review

The review of this fix (`kb-reviews.md`) was answered by three commits on top of the branch (`7bf8fef11`),
and by a fourth after the controller's decision on M4 (section 12.2); the reviewed commits are not
rewritten. No Zig code changed.

| commit | finding | completes |
|---|---|---|
| `8a5bb530d` Refuse a repossessed row with an unknown REPR name as a conflict | I1 | P3 `bfdd27f90` |
| `8141d6314` Store a repossessed STable's type check cache in an order by length | M4, first answer | P1 `44e05a5fb` |
| `b8b74a539` Repossession of an STable: two comments say what the code does | M1, M6 | P2 `1bb6296c7`, P1 `44e05a5fb` |
| `0e8defeaf` Keep every torn pair of a repossessed STable's type check cache inside an array | M4, as decided | P1 `44e05a5fb`; replaces the logic of `8141d6314` |

All four touch `src/6model/serialization.c` only. The findings M2, M3, M5 and M7 are not answered here.

### 12.1 I1: the row's REPR name is compared, not looked up

P3 looked the row's REPR name up (`MVM_repr_get_by_name`) and compared the REPR found with the STable's.
The lookup throws its own exception for a name that is no REPR's and for no name at all: not the ruled
text, and not through `fail_deserialize`, so the reader stayed attached to its context
(`sc->body->sr`). `repossess` now reads the name and compares it with the name the STable's REPR is
registered under, `tc->instance->repr_names[orig_st->REPR->ID]` (set once when the REPR is registered,
`reprs.c` `register_repr`; the writer takes a row's name from the same array; `interp.c` reads it without
the registry's mutex as well). `MVM_string_equal` throws only for a null or a type object, and the null is
tested first. The registry maps a name to one REPR, so "the names are equal" is "the lookup finds the
STable's REPR" for every name the lookup does not throw on.

Three rows were added to `run.sh` before the change (`damage-row.py` `repr-name`, `repr-name-none`,
`repr-name-outside`; traces `dff9c3b`): the row's first field, 68 ('P6int'), becomes 3 ('KBReprB.nqp', the
heap's first string that has a character no REPR name has), 0, or 155 (the heap has 151 strings). The
program is `repr/use-repr.nqp` with a P6int type. **[ran]** `out-review-before/` (kb2-c4, `fabde2b55`, the
`repr` rows only) and `out-review-after/` (kbt-w4, `b8b74a539`, every row); both settings alike:

| the name in the row | `fabde2b55` | `b8b74a539` |
|---|---|---|
| another REPR's name (the four rows of section 6) | STable conflict, through `fail_deserialize` | the same |
| a string that is no REPR's name (`repr-name`) | `refused: Lookup by name of unknown REPR: KBReprB.nqp` (thrown by `MVM_repr_name_to_id`, not through `fail_deserialize`) | `refused: STable conflict detected during deserialization.` and its second line |
| no string, index 0 (`repr-name-none`) | `refused: Hash keys must be concrete strings (got )` (thrown by `MVM_str_hash_key_throw_invalid`, not through `fail_deserialize`) | the STable conflict text |
| an index outside the heap (`repr-name-outside`) | `refused: Attempt to read past end of compilation unit string heap (index 154)` (`read_string_from_heap`, through `fail_deserialize`) | the same |

In every row the value made before the load reads back (width 8, box=7) and a collection runs, before and
after; the difference the rows show is the message. That the reader is detached from its context is
**[read]** (`fail_deserialize`), not shown by a row.

Left as it is, for the controller to rule on if it should be otherwise: the index outside the heap keeps
the string heap's own message. It is refused through `fail_deserialize`, by the read every string index of
the reader goes through; the row names nothing, so it is not "a row of another REPR". Making it the
conflict text would need a bounds test in `repossess` that repeats `read_string_from_heap`'s.

**[read]**, not run: a serialization whose string heap is an array (not a compilation unit's) refuses an
index past its end the same way and gives a null for an empty element, which is refused as a conflict.
A compilation unit decodes a string when it is first read (`MVM_cu_obtain_string`); a string heap that is
cut short or is not UTF-8 throws from there, for every string the reader reads, not through
`fail_deserialize`: OB53, not changed.

### 12.2 M4: the type check cache across the exchange

`exchange_with_read_aside_stable` stored the array and then the length. The reader without a lock
(`MVM_6model_try_cache_type_check`, `6model.c` 31-32) loads the length and then the array.

**First answer, `8141d6314`: the order of the two stores.** The length first when the new cache is not
longer than the old, the array first when it is longer. A reader with none or one of the two stores
between its two loads then has a consistent pair or the shorter length with the longer array.

**The review's sentence that this "leaves only short length, longer array" is not right**, and neither
commit's comment or message says it. A reader that loaded the length before both stores and loads the
array after both has the old length with the new array whatever the order of the stores; when the new
cache is the shorter one (and not empty: the reader skips a null array) it reads past the array. The order
took every reader but this one out of that case, and section 4.1 had already said of the prototype's
order that it narrows and does not close.

**As decided by the controller, `0e8defeaf`: the array of a cache that gets shorter is as long as the old
one.** In the exchange, before its first store: when the row's cache has an array and fewer entries than
the cache the STable holds, the row's array is reallocated to the held number of elements
(`MVM_realloc`) and the elements after the row's entries are set to null. The length stays the row's.
Then the array is stored, then the length, always. A cache that does not get shorter is stored as it was
read and nothing is allocated; a row without a cache leaves the STable without an array.

What a reader can now pair across one exchange:

| the reader has | when | what it reads |
|---|---|---|
| the old length, the new array | the cache got shorter | the row's entries, then nulls, inside the reallocated array |
| the old length, the new array | the cache got longer, or kept its length | some or all of the row's entries, inside the row's array |
| the old length, no array | the row has no cache | nothing: the reader tests the array for null first |
| the new length, the old array | never, as the stores are written: the array is stored first | |

**The block.** `MVM_realloc` returns the block or panics; it does not throw and is not an allocation of the
collector's heap, so no collection comes between it and the stores. The second STable's pointer is set to
the reallocated block at once and its length is still the row's, so it owns a valid cache until the
stores; after them the repossessed STable owns that block and the second STable the old array, each freed
once by `MVM_6model_stable_gc_free`. Nothing leaks and nothing is freed twice **[read]**.

**Who reads the cache, and what a null entry or the longer block is to each [read]** (every use of
`type_check_cache` in the tree, `git grep`):

| where | what it does | the nulls, the size |
|---|---|---|
| `6model.c` 31-39, `MVM_6model_try_cache_type_check` | loads the length, then the array; `cache[i] == type`, a pointer comparison, nothing dereferenced | a null equals only a `type` that is a C null; the function does not test `type` for one, and with a consistent pair such a call goes on to `STABLE(type)` unless the object's type asks for the method after the cache |
| `interp.c` 1765 (`istype`), 5891 (`sp_istype`); `jit/x64/emit.dasc` 3609-3615; `spesh/optimize.c` 176 | call that function; none reads the two fields itself (no hit in `src/jit`, `src/spesh`, the expression templates) | as above |
| `gc/collect.c` 371, `zig/gc/collect.zig` 592 | mark `type_check_cache_length` entries | never reach the nulls |
| `profiler/heapsnapshot.c` 517 | the same, by the length | never reaches them |
| `serialization.c` 1062-1064, the writer | writes the length and that many entries | the nulls are not written; a file is the same as without them |
| `serialization.c` `deserialize_stable` | allocates by the row's length | makes the array that is reallocated |
| `interp.c` 2480-2493, `settypecache` | makes a new array of its own length, frees the old one, stores array then length | frees the longer block like any other; relies on no size |
| `6model.c` 56, `MVM_6model_stable_gc_free` | `MVM_free` | frees the block whatever its size |
| `disp/syscall.c` 1153, `has-type-check-cache` | array not null | unchanged: a row without a cache gets no array |
| `bootstrap.c` 167-169 | the first cache of a boot type | not concerned |

Nothing reallocates the array by its length, copies it by anything but its length, or compares its size
with the length; the parametric type code does not touch the cache. The longer block is visible to
nothing but the allocator.

**What remains**, and the code's comment says it:

- the stores and the reader's loads are plain ones, which the C memory model lets a compiler reorder,
  and which a CPU with weak ordering (AArch64) reorders by itself (added by the re-review, m2); only
  atomics on both sides close that (stored the other way round, the new length with the old array would be
  outside the old array when the cache got longer);
- a wrong answer once, while a load is in flight: a reader with the old length and a longer new array
  misses a type that the row put behind the old length. When that reader is the specialiser it is not
  once: `optimize_istype` (`spesh/optimize.c` 176) folds the cache's answer into a constant, and a wrong
  answer read in the window stays in that specialised candidate for its life (added by the re-review,
  m1; `settypecache` has the same race with the specialiser today); a `type` that is a C null equals a null of the
  tail (with a consistent pair that call goes on to dereference the null, see the table);
- the array is sized from the length the STable holds at this exchange. A reader whose length is older
  than that, because a `settypecache` or another exchange of the same STable came between its two loads,
  is not covered;
- the old array lives until the second STable is collected (section 4.1). `settypecache` still frees its
  old array at once (`interp.c` 2490-2491, "technically this free isn't thread safe"); not changed.

**How often a real load makes a cache shorter.** The fixed code's census (section 7) did not record the
lengths. Step 0's census of the unfixed code did, per row (`kb-repossession-raw/census/`), and of the rows
that are on file none gets shorter **[counted from the raw files]**: Rakudo's build, 140 repossessed
STables, 118 longer, 22 of the same length; the program `augment-int`, 71, 59 longer and 12 the same. For
Rakudo's tests (102,441 repossessed STables) only the summary is on file: 84,075 changed their length,
which is 1,425 processes times the 59 rows that get longer in a process of the build; the direction is not
in the summary. So: none seen, and not known for the tests. The reallocation is for a file whose row has
fewer entries than the type has in the process; no real file with one is known.

**What covers it.** No test can show the two-thread case: it needs a second thread between two adjacent
loads, and nothing was run with two threads. What a row can show is that a cache that got shorter answers
and is collected. The units of `width/` already made such a cache (KBWidthA gives each native type two
entries, the type and NQPMu; KBWidthB repossesses each with one), in every row that loads KBWidthB with
the widths the process has: the two `width` controls and the two P6int `throw` controls; none of them
asked `istype`. One row was added before the change (`width/use-typecheck.nqp`, traces `475a4e1`):
`istype` of a box of the type against the type, NQPMu and the num type, before the load, after it and
after a collection. **[ran]** `out-review2-before/` (kb2-c4, `fabde2b55`, the `width` rows) and
`out-review2-after/` (kbt-w4, `0e8defeaf`), both settings, the same four lines:

```
before: istype kb_int 1, NQPMu 1, kb_num 0; box=7
after : istype kb_int 1, NQPMu 0, kb_num 0; box=7
after a collection: istype kb_int 1, NQPMu 0, kb_num 0; box=7
end
```

The row answers the same before and after the commit, as it must: it guards the answers of a cache that
got shorter (NQPMu, behind the new length, is 0), not the race. That the reallocation runs in these rows
is **[read]** (the held length is 2 and the row's is 1); no instrumented build counted it. No
AddressSanitizer build of this commit was made; that the longer block is freed without a report at a
collection and at a full cleanup comes with the final evidence run.

### 12.3 M1, M6: two comments

- M1: the refusal's comment in `deserialize_stable` said "the STable keeps what it held". It keeps its
  REPR data, type check cache, boolification spec and debug name; the rest of the row is written in place
  by then (section 5). The comment says the four now, and the comment at the head of the read aside
  ("holds what it held, whole") says "the four it held" and that the rest of the row is read in place.
- M6: the description of `repossessed_layout_differs` stood above `struct_name_map_differs`'s comment; it
  is at its function now.

### 12.4 The runs after the three commits [ran]

- A scratch build `kbt-w4` of `b8b74a539` (`pb-base-raw/build.sh "kbt-w4 -Dzig-reprs=false"`, 47 s, exit
  0, `2026.11-524-gb8b74a539`), removed afterwards.
- `run.sh` on it, every row, both settings (`out-review-after/`): 154 runs, 77 rows. The 148 runs of the
  74 rows of section 6 have the exit status and the output of `out-fix-after/` kb2-c4, line for line (the
  report files differ in the six new runs and in the paths `damage-row.py` prints). The six new runs: the
  table of 12.1.
- `zig build test --summary all`, the default selection, on `b8b74a539` with a clean tree
  (`kb-repossession-raw/review-unit/`): 311 of 323 passed, 12 skipped, 0 failed; 107 of 107 steps. Sixteen
  of the twenty test runs were taken from the build's cache (their inputs did not change); shim-test,
  hash-str-test, gc-test and repr-test ran.
- Each of the three states of `serialization.c` was not built on its own; the last was checked with `gcc
  -fsyntax-only -Wall` before the commits (no warning) and built once.

Not run after the three commits: the rows on any other build (kb2-c3's and kb2-zz's selections, the
AddressSanitizer builds), the unit tests' other two selections, `zig fmt --check` (no Zig file changed),
the suites, the census, the differential comparisons, valgrind. They are the controller's runs.

### 12.5 The runs after the fourth commit [ran]

- A scratch build `kbt-w4` of `0e8defeaf` (the same command, 46 s, exit 0, `2026.11-526-g0e8defeaf`),
  removed afterwards.
- `run.sh` on it, every row, both settings (`out-review2-after/`): 156 runs, 78 rows. The 154 runs of
  `out-review-after/` have the same exit status and output, line for line; the two new runs are the row of
  12.2.
- `zig build test --summary all`, the default selection, on `0e8defeaf` with a clean tree
  (`kb-repossession-raw/review2-unit/`): 311 of 323 passed, 12 skipped, 0 failed; 107 of 107 steps; the
  same sixteen test runs from the cache. The load was 2.05 when it started, from the rows that had just
  run. `zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0.
- The state of `serialization.c` was built once, as the scratch build.

Not run after the fourth commit: what 12.4 lists, but for `zig fmt --check`; and nothing with two threads.

## 13. The evidence on the final code [ran]

Run by the controller on 2026-12-08 as a background job without an agent (the owner, 2026-12-08: shell
monitoring is not implementer work), with `kb-repossession-raw/evidence-final.sh` (evidence.sh with the
names changed and a build stage) at MoarVM `d38ddd6d8`: the fix, the wave of section 12, and one commit
that touches the build's options and the docs only. Every stage ended with exit 0
(`kb-repossession-raw/final/evidence.log`). After these runs two commits were added that change no code:
`46ad1c1eb` (docs) and `3758f6557` (the comment of the exchange, re-review m1 and m2). The raw outputs are
in `kb-repossession-raw/final/`; the rows are in `ob-repro/KB2-repossession/out-final/`,
`out-final-asan/` and `out-final-hook/`.

Builds, all from `d38ddd6d8`: `kb3-c4` (`-Dzig-reprs=false`), `kb3-c3` (`=VMArray`), `kb3-zz` (default),
`kb3-a4` (`-Dasan=true -Dzig-reprs=false`), `kb3-az` (`-Dasan=true`); scratch `kbt-g4`, `kbt-gz` with
`final-instrumentation.py` (fix-instrumentation.py with the ROW line's anchor moved to the reworked check
of `repossess`), removed afterwards, as were section 8.3's `kbt-f4` and `kbt-fz`. In the container, for
valgrind: `kbw-zz` and `kbw-c4` (`.superpowers/kbv/`, `kb-valgrind.md` for the recipe).

| what | result |
|---|---|
| the 78 rows, five builds, specialiser on and off (780 runs) | one exit status and one output per row across the ten runs, and it is the output of `out-review2-after/`; exit 0 for 630 runs and 1 for 150 (a refusal the row does not catch); no crash. By what a row ends in: 37 rows the layout conflict, 7 the STable conflict, 1 the string heap's message, 33 no refusal |
| AddressSanitizer on those rows (`kb3-a4`, `kb3-az`, 312 runs) | 0 reports (before the fix: 26 and 22 of 74 rows a setting, section 6.2) |
| valgrind on those rows (`kbw-zz`, `kbw-c4`, 312 runs; and the 156 specialiser-on runs again with `MVM_SPESH_BLOCKING=1`) | 0 errors in 312 and in 156 (`final/valgrind/`); at the unfixed tip valgrind reported every row AddressSanitizer reported and four more (`kb-valgrind.md`) |
| `diff.sh --programs=all`, `kb3-c4` against `kb3-zz` | exit 0, identical |
| the same, `kb1-c4` against `kb3-c4` and `kb1-zz` against `kb3-zz` | exit 0, identical, both: no differential program makes a repossession |
| `zig build test` in three selections, `zig fmt --check` | exit 0 each; 311 of 323 passed with `-Dzig-reprs=VMArray` and `=false`, 366 of 378 in the default selection (12 skipped in each; the default run's total counts roots the other two took from the cache, `final/unit/unit.tsv`); `zig fmt` exit 0 |
| Task 1's reproductions (`ob-repro/OB44-mixin-stub-layout`) on `kb3-c4`, `kb3-c3`, `kb3-zz` | 162 of 162 nqp rows, 36 of 36 Rakudo rows and 6 of 6 rows of the repossession form exit 0 |
| nqp's suite and Rakudo's `make test` on `kb3-c4` and `kb3-zz` | the four verdict lists equal the base's (`pb0-zz`): nqp 150 files pass; Rakudo 600 files, one failing, `t/04-nativecall/02-simple-args.t` 17-18 (OB15a) |
| the collection hook on `kbt-g4`, `kbt-gz` (`window-gc`: a collection before the row is read and again before the exchange) | exit 0 in both settings and in 20 of 20 repeated runs on each |
| the copy of `allocate_replaced_body` by the instrumented note | the `body` row reads 24 bytes of a 24-byte body into a block of 56 (Step 0: 56 bytes out of 24); the M4 row copies 24 into a block of 32 |
| the census on the final code (`kbt-gz`: nqp's build and tests, Rakudo's build and `make test`) | 102,581 entries that name an STable, all taken; 102,581 rows read, all "same" (P6opaque 82,603, NativeRef 17,124, VMArray 2,854); 0 refused; 87,059 body copies, none past either end. The suites on that build: nqp passes, Rakudo fails OB15a's file only |
| the eleven Raku programs, each twice | 2,542 repossessions (P6opaque 2,036, NativeRef 432, VMArray 72, CStruct 2), 0 refused |
| Rakudo's start, 60 runs a library | `kb1-zz` 85.6 ms median (81.6 to 89.4), `kb3-zz` 84.7 ms (81.1 to 89.0); peak RSS median 122,576 against 122,420 KiB. The load rose to 3 by the end of the run |
| nqp's build and suite under AddressSanitizer (`kb3-az`, 4 jobs, a 14 GiB limit) | exit 0, 150 files pass, 0 reports |
| Rakudo's build and `make test` under AddressSanitizer (`kb3-az`) | build exit 0, 0 reports; `make test` 600 files, three failing: OB15a's file; `t/02-rakudo/26-channel-closed-promise-race.t` with OB56's report in `run_handler`; and `t/12-rakuast/sub.rakutest`, see 13.1 |

### 13.1 `t/12-rakuast/sub.rakutest` under AddressSanitizer: not the fix's, a new entry (OB61)

In the suite on `kb3-az` that file ended with exit 66 after 17 of its 18 tests: a segmentation fault in
the Zig collector, `processWorklist` (`src/zig/gc/collect.zig` 406, the read of the slot a worklist entry
names), in a nursery collection entered from `MVM_frame_move_to_heap`; the entry's address was
`0x7b7e00000000`. The file had passed in the two suites under the instrument before the fix (`kba-zz`,
`kba-c4`, `kb-asan.md` section 7), each run once.

To tell whether the fix causes it, the file was run 25 times on each library, in turn, one run at a time,
with `kba-zz`'s installed `rakudo-m` and the libmoar of `kba-zz` (before the fix, `69e71d642`) or of
`kb3-az` (after it) through `LD_LIBRARY_PATH` (`ob-repro/OB61-collector-worklist/rate.sh`, `rate.tsv`,
`reports/`):

| library | pass | exit 66, the same report | exit 1 |
|---|---|---|---|
| `kba-zz`, before the fix | 20 | 4 | 1: "MoarVM panic: Heap corruption detected: pointer 0x7b7dd0ac5c78 to past fromspace" |
| `kb3-az`, after the fix | 24 | 1 | 0 |

So the fault is in the code before the fix, at a rate there of 5 in 25, and the fix did not bring it; with
these counts the two rates cannot be told apart, and nothing is claimed about the fix lowering it. All six
reports (the suite's and the five here) have the same five top frames; in four of them the address read
has its low 32 bits zero, in one they are 5, in one it is an ordinary-looking heap address. It is entered
in the register as OB61 and is not fixed here. Not known: whether an ordinary build has it (the ordinary
suites pass that file in every run on record), whether a build with the C collector has it, and what puts
the entry on the worklist.

### 13.2 Not run

The spectest and the full-cleanup stress runs (the campaign's final gate, spec Task 8); Rakudo's whole
`make test` under valgrind; anything with two threads other than the hook's collection; a Debug build
(review finding M2); the suites after the two commits that change no code.

