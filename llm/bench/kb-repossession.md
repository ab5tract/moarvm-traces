# The other known bugs, Task 2: the repossession of an STable

```
Date:      2026-12-08
Branch:    zig-known-bugs (MoarVM)
Before:    kb-repossession-proposal.md (Step 0: the investigation, the proposal P1 to P5, the questions and
           their answers in its section 6.1)
Register:  cfix-open-bugs.md: OB38, OB40, OB45, OB47, OB49, OB50, OB51, OB52 (fixed in the port by this
           task); OB53, OB54, OB55 (stay open)
Builds:    <MoarVM>/.superpowers/pb/  kb1-c4 kb1-c3 kb1-zz  before the fix (ordinary)
                                      kba-c4 kba-zz         before the fix (-Dasan, kb-asan.md)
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
| CStruct, CPPStruct, CUnion | `struct_size`, `struct_align`, `num_attributes`, `num_child_objs`; per attribute `attribute_locations[i]` (the whole word: the kind bits and the child object's index), `struct_offsets[i]`, `flattened_stables[i]` (identity), `member_types[i]` (identity); the name map: the number of classes and per class the class key and the name map object (both identity) | `initialize_slots` |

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
- **Struct REPRs, the name map object: compared by identity, which is all the row holds.** The row has a
  reference to the hash that maps a class's attribute names to slots; the hash itself is an object of
  whichever unit owns it, and the reader resolves the reference to the object the process has. The fix
  cannot compare the names: when the reference resolves to the hash the STable already holds, the names
  are the process's own by construction. A unit compiled against another build of a struct whose members
  were only renamed (same number, types, offsets) is therefore **not** refused; P6opaque's row holds the
  names themselves and is refused. This limit is the format's and stays.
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
