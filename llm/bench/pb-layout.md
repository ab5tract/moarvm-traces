# Ported-bugs interlude: P6str's `describe_refs` and P6opaque's sub-byte layout (Task 3, areas F, E)

Plan `traces/llm/plans/2026-12-06-ported-bugs-interlude.md` (Task 3, Review Focus 5 and 6), spec
`traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md` (areas E and F). Written 2026-12-07. The raw
files named are in `pb-layout-raw/` (copies of what the runs left in `.superpowers/pb/task3/`, which is not
committed) and in `ob-repro/pb-out-task3/`.

Area F has a C side and a Zig side (P6str is ported). Area E is P6opaque, which is C in every build: the
fix is one C change, and the Zig P6int stores what the C P6int stores, so the two builds of the scratch
pair (`-Dzig-reprs=VMArray`: the box REPRs in C; default: in Zig) go on printing the same lines.

## 1. Commits

MoarVM, branch `zig-ported-bugs`, in order (Task 2 ended at `bd8308995`):

| commit | what | area |
|---|---|---|
| `f26e04482` | traces pointer: Step 0 (traces `f529e98`) and the new cases' whole lines (`14f6012`) | - |
| `46fc2304a` | the unit tests of P6str's `describe_refs`, before the fix (two fail on it: section 5.1) | F |
| `344b517a2` | C: P6str has a `describe_refs`; the pinned table dump taken again from the C table | F |
| `099c3fc96` | Zig: the same, and the comments that said the slot stays null | F |
| `bacb2bd5e` | C: P6opaque's three `bits / 8` become one function that returns `bits / 8` (changes nothing: section 3.1) | E |
| `854627e86` | traces pointer: the lines of the class read back and the census sizes (traces `5c84d89`) | - |
| `019a1e80a` | the unit test of the layout, before the fix (fails on it: section 5.1) | E |
| `3431d45ce` | C: the function rounds up, `(bits + 7) / 8` | E |
| `43eb7e23e` | the differential programs: the new cases of area E and the case of P6opaque's mark | E, D |

The last pointer commit (this record and its raw files) follows. The lists of area E predate the fix:
`pb-expected/E.tsv` is Task 1's, `E-new-lines.tsv` came with `f26e04482` and `854627e86`, both before
`3431d45ce` (Review Focus 6).

## 2. Area F: P6str describes its string to a heap snapshot

### 2.1 What was wrong and what changes in a snapshot

A P6str box holds one reference, its string. The table had a `gc_mark` and `NULL` for `describe_refs`
(p6-differences.md C9). The string was never missing from a snapshot: `process_object`
(`profiler/heapsnapshot.c` 474-479) asks a REPR without `describe_refs` for its `gc_mark` and records what
that finds with reference kind unknown and no description. So, for an object whose REPR is P6str and whose
string is not null:

| | before | after |
|---|---|---|
| the collectables of the snapshot | the box, the string | the same |
| references of the box | `<STable>` (kind string), the string (kind unknown, index 0) | `<STable>` (kind string), the string (kind string, "Boxed string") |
| the snapshot's string heap | - | gains "Boxed string" once |

A box whose string is null has the one reference to its STable, before and after. Nothing changes for a
string that lies in a P6str attribute of a P6opaque object: P6opaque has no `describe_refs`, so that
reference still comes from its `gc_mark` (kind unknown). The function is
`MVM_profile_heap_add_collectable_rel_const_cstr(tc, ss, value, "Boxed string")` in the C and in the Zig
(`describeRefs` in `reprs/p6/str.zig`, which reads the slot with no alignment assumed, as the REPR's other
readers do).

### 2.2 The reproduction, before and after

`ob-repro/PB-F-p6str-describe-refs.nqp` writes a heap snapshot of a process with 40 boxes of an own P6str
type and `PB-F-heap-snapshot-refs.py` reads the boxes' references from it (`ob-repro/pb-out-task3/`, both
spesh settings, the same lines in each):

| build | the 40 boxes' references | verdict |
|---|---|---|
| `pb0-c4`, `pb0-zz` (the start) | `string "<STable>", unknown` | BUG (40 references of kind unknown) |
| `pbt-c3` (P6str in C), `pbt-zz` (P6str in Zig), at `43eb7e23e` | `string "<STable>", string "Boxed string"` | fixed (every reference is described) |

Area F has no differential line (`pb-expected/F.tsv` is empty by design: the programs take no snapshot);
the table dump and the unit tests hold the two sides together (section 5).

### 2.3 What the lookup costs

The function names its reference with `MVM_profile_heap_add_collectable_rel_const_cstr`, which finds the
name in the snapshot's string heap by a linear search (`get_string_index`, heapsnapshot.c 104-126: "Add a
lookup hash here if it gets to be a hotspot"), once per box. A variant with a one-entry cache exists
(`..._const_cstr_cached`, used by MVMStaticFrame with a `static` index per call site, MVMStaticFrame.c
264-269, and by MVMCompUnit with indexes that are locals of its `describe_refs`, MVMCompUnit.c 172-175, so
that they last for one compilation unit's references); it is not used here, to keep the C and the Zig one
call with no state of their own. *Corrected 2026-12-07 (Task 4 Step 0): the first text said both REPRs keep
a `static` index; only MVMStaticFrame's are static.*

Measured (`pb-layout-raw/f-cost/`: `f-cost.nqp` holds N boxes of an own P6str type and times one heap
snapshot; three rounds, load 1.08 before and 1.06 after, milliseconds):

| build | 40 boxes | 200,000 boxes |
|---|---|---|
| `pb0-zz` (the start) | 103, 98, 102 | 750, 763, 740 |
| `pbt-c3` (P6str in C) | 101, 98, 99 | 782, 782, 782 |
| `pbt-zz` (P6str in Zig) | 98, 97, 99 | 775, 772, 794 |

So a snapshot of 200,000 boxes takes about 30 ms longer, some 4 %, or 0.15 microseconds a box; with few
boxes nothing is to be seen. The search runs to the place the name has in the string heap, which is where
the first box put it; in this program that is early. In a process whose string heap is long before the
first P6str box is met the search is longer per box; that was not measured (a Raku `Str` is a P6opaque
object, so it does not come this way: its string is found by P6opaque's `gc_mark`).

## 3. Area E: an attribute of 1, 2 or 4 bits has one byte in a P6opaque object

### 3.1 One function, in a commit that changes nothing (`bacb2bd5e`)

P6opaque turned the bits of a flattened type's storage spec into bytes in three places, each with its own
`bits / 8`: `compose` (the offsets and the size), `deserialize_stable_size` (the size of a class read from a
file, computed when its STable is stubbed) and `deserialize_repr_data` (the offsets then). OB28's entry named
the first only. `attribute_storage_bytes` is the one function the three call; in `bacb2bd5e` it returns
`bits / 8`.

That the commit changes nothing, by runs on a scratch pair built at it (`pb-layout-raw/nochange/`):

- `diff.sh --programs=p6 --base=pbt-c3 --head=pbt-zz`: exit 0, "identical", with the line counts of Task 2's
  tip (p6int 2591, p6num 541, p6str 195, p6-raku 956, p6-serial 163; census 1783, 178, 133, 490).
- The head's four outputs Task 2 kept (`pb-p6-raw/tip-lines/`) and, of both sides, the first spesh output and
  the census of p6int, p6num, p6str and p6-raku are byte-identical to those of Task 2's tip (`cmp`, 20 files).
- `compare.py` against the start with the lists of A and D prints what it printed at Task 2's tip
  (`diff` of the two outputs: empty).
- `zig build test` (default selection) with the layout test of the next commit (`019a1e80a`, which changes
  no C): the 125 other tests of the REPR root pass, and the layout test fails with "expected 48, found 40"
  (section 5.1), which is the old layout.
- `pb-layout-raw/nochange/cmp-with-task2-tip.txt` has the 20 comparisons.

### 3.2 The fix (`3431d45ce`)

`attribute_storage_bytes` returns `(bits + 7) / 8`. Only P6int has storage specs whose width is not a whole
number of bytes (1, 2 and 4 bits; P6num has 32 and 64, P6str and P6bigint a pointer's width, the native-call
types `sizeof * 8`), and P6int stores a value of each of the three as one byte (p6-differences.md D1). So an
attribute of such a type has the byte P6int writes, in `compose`, in `deserialize_stable_size` and in
`deserialize_repr_data` alike, and nothing else changes: for every other width `(bits + 7) / 8` is
`bits / 8`. The comment in `deserialize_stable_size` that asked for a review "if/when we get sub-byte things"
is replaced.

P6int is not changed, in the C or in the Zig: the one-byte store stays, and the spec's `bits` still says 1, 2
or 4.

### 3.3 The sizes (Review Focus 5)

No op gives an object's size. Three things show it:

1. **A heap snapshot** (`ob-repro/PB-E-object-sizes.nqp` with `PB-E-heap-snapshot-sizes.py`, new): ten
   objects of each of twelve classes and of each class read back from a serialized context (its attribute
   types in a context of their own, so that the reader has their widths when it lays the class out); the
   reader prints the size the snapshot records for them. The expected sizes were written from the definition
   before the first run. On the start builds (`pb0-c4`, `pb0-zz`) and on the scratch pair (`pbt-c3`, `pbt-zz`
   at `43eb7e23e`), both spesh settings, the same lines within each pair (`ob-repro/pb-out-task3/`):

   | class (attributes in order; bits) | start, composed | start, read back | tip, composed | tip, read back |
   |---|---|---|---|---|
   | 64, then 1 (`pb_e_i64_i1`) | 40 | 40 | 48 | 48 |
   | 64, then 2 | 40 | 40 | 48 | 48 |
   | 64, then 4 | 40 | 40 | 48 | 48 |
   | 1 alone | 32 | 32 | 40 | 40 |
   | 2 alone | 32 | 32 | 40 | 40 |
   | 4 alone | 32 | 32 | 40 | 40 |
   | nine of 4 | 32 | 32 | 48 | 48 |
   | 4, then 8 | 40 | 40 | 40 | 40 |
   | the class of `opaque.subbyte.*` (object, 8, 4, 8, 2, 16, 1, 32, 8, object) | 64 | 64 | 64 | 64 |
   | 64, then 8 (control) | 48 | 48 | 48 | 48 |
   | 8, 16, 32, 64 (control) | 48 | 48 | 48 | 48 |
   | object, 8, object (control) | 56 | 56 | 56 | 56 |

   Verdicts: "BUG in 14 of 24 checks" on the two start builds, "fixed (24 checks)" on the pair. A class
   grows when its narrow attributes pass the padding it had (the first seven rows), and stays when they fit
   into it (the next two). The three classes without a narrow attribute are as they were.

2. **The spesh census of the differential** (`diff.sh` compares it between the builds from now on): the
   routines `census_<name>_create` of `p6int-diff.nqp` hold `sp_fastcreate` with the size as a literal.
   At the tip: `census_subbyte_create` 64; `census_subbyte_last_<1|2|4>_create` 48 and
   `census_subbyte_last_<1|2|4>_read_create` (the class read back) 48. `new-cases-check.py` holds the seven
   to `pb-expected/E-new-lines.tsv`.

3. **The unit test** (`p6int_test.zig`, section 5): `st->size` and every offset of twelve classes composed
   through the linked library.

The differential's value lines are in section 4. "The neighbours keep their values" is the 13 changed lines
of `opaque.subbyte.*` (E.tsv) and the new `opaque.subbyte.last.*`.

**What "after deserialization alike" does not cover.** When the attribute types are in the same serialized
context as the class and the class is asked for first, the reader has only stubs of the types while it lays
the class out, and a stub P6int answers with the 64-bit default spec: every such attribute gets eight bytes,
whatever its width, before the fix and after it (section 3.6). The fix decides the room when the reader
knows the width; it does not change what the reader knows.

### 3.4 Every other reader of an attribute's room or offset

Read at `43eb7e23e`. "The table" is `repr_data->attribute_offsets`, which only `compose` (P6opaque.c 973)
and `deserialize_repr_data` (1278, 1306) write.

| reader | where | what it does with a narrow attribute | change |
|---|---|---|---|
| the accessors (`get_attribute`, `bind_attribute`, `is_attribute_initialized`, the box and delegate functions) | P6opaque.c 293-491, 551-682, 1454-1593 | hand `data + offset` from the table to the flattened type's own function, which reads or writes one byte | none: the byte is now the attribute's own |
| `attribute_as_atomic` | P6opaque.c 524-526 (`ss->bits / 8 == sizeof(AO_t)`) | a test of the width, not a room: 0 is not 8 for 1, 2 and 4 bits (nor is 1 for 8 bits), so it throws "Can only do an atomic integer operation on an atomicint attribute", as for every integer attribute that is not 64 bits wide | none, and the division stays: rounding up would not change one answer |
| `initialize`, `copy_to`, `gc_mark`, `gc_cleanup`, `deserialize`, `serialize` | P6opaque.c 93, 112, 138, 152, 1356, 1380 | go attribute by attribute by the table and call the flattened type's function at the offset | none |
| `change_type` (mixins) | P6opaque.c 1394-1442, `allocate_replaced_body` 1322-1344 | checks that the two types' classes match by key, and when their sizes differ copies `old_size` bytes of the old body into a new block of `new_size` bytes. *Corrected 2026-12-07 (Task 4 Step 0): the first text said "each laid out by the same function" and "none". The function is the same; what it is told is not.* A class read from a precompiled file is laid out from what its attribute types answer at that moment, and a type of the same file that is still a stub answers 64 bits (section 3.6, the last paragraph); the mixin type is composed in the process from the real widths. The two layouts then differ in every native attribute narrower than 64 bits, and the old body can be the larger: the copy writes past the new block, and attributes are read at other offsets. That is OB44 (`cfix-open-bugs.md`; reproduced on the start builds, from nqp and from Rakudo). It is not the sub-byte fix's: it holds for 8, 16 and 32 bits and for a 32-bit num, before the fix and after it | none here (OB44, open) |
| the alignment | P6opaque.c 970 (`align_to(&cur_alloc_addr, align)`), 1080, 1304 | a narrow type's spec has the alignment of one byte (P6int.c `mk_storage_spec` 20), so it starts at the next byte; the attribute after it is aligned as before | none |
| `deserialize_stable_size` | P6opaque.c 1067-1097 (the room at 1081) | the object's size for a class read from a file: one of the three callers of the function | changed with the fix |
| the specialiser hook, attribute access | P6opaque.c 1663-1941 (`getattr_*`, `bindattr_*`) | rewrites an integer attribute only when the flattened type is 64 or 32 bits wide (`flat_ss->bits == 64 \|\| flat_ss->bits == 32`); a narrower one stays the general instruction, which goes through the accessors. Offsets come from the table | none |
| the specialiser hook, `create` and the box and unbox forms | P6opaque.c 1640-1662, 1942-2260 | `sp_fastcreate` takes `st->size`; the box-target forms take the box slot's offset from the table | none: the size is the new one (the census shows it) |
| the JIT | `jit/graph.c` 1742-1798 and the templates | emits `sp_p6oget_*`, `sp_p6obind_*` and `sp_fastcreate` with the literals the hook put into the instruction; it does not read the table | none |
| `MVM_p6opaque_attr_offset` | P6opaque.c 2344-2349; callers `6model/containers.c` 202, 204 (the value and descriptor of a container: object attributes) | returns the table's offset | none |
| `MVM_p6opaque_attr_offset_and_arg_type` | P6opaque.c 2353-2376; caller `disp/program.c` 1068 (a dispatcher that tracks an attribute) | returns the table's offset and the argument kind. The dispatch program then reads 64 bits there whatever the attribute's width: OB31, open, not changed by this fix (a narrow attribute read that way gave its byte and seven of its neighbours' before, and gives its byte and seven of its neighbours' now) | none |
| `MVM_p6opaque_get_bigint_offset` | P6opaque.c 2379-2387; callers `spesh/optimize.c` 1889, 1931 | the table's offset of the bigint slot | none |
| `MVM_p6opaque_offset_to_attr_idx` | P6opaque.c 2390-2397; caller `spesh/pea.c` 394 | the first attribute whose offset equals the one given. Before the fix a narrow attribute and the one after it had the same offset, so the function could not tell them apart; now an offset names one attribute (the unit test holds it). The caller never asked it about such a class: escape analysis tracks an allocation only when every attribute is an object, a signed 64-bit integer, a 64-bit num or a string (`flattened_type_to_register_kind`, `spesh/pea.c` 114) | none needed; one ambiguity gone |
| deoptimisation's materialisation | `spesh/deopt.c` 172-195 | writes each attribute through the flattened type's `set_int`, `set_num` or `set_str` at the table's offset; reached only for the classes escape analysis tracks (above) | none |
| the debug server | `debug/debugserver.c` 2352 | reads the table's offset to show an attribute | none |

By reading, apart from the three places a run covers: the accessors and the hook's `sp_fastcreate` (the
differential and its census), `deserialize_stable_size` (the sizes of the classes read back), and
`MVM_p6opaque_attr_offset` and `MVM_p6opaque_offset_to_attr_idx` (the unit test).

### 3.5 The serialization format, and files of one build read by the other

The format does not change. The REPR data of a class holds the number of attributes, per attribute whether
a type is flattened and which, the flag for multiple inheritance, the auto-vivification values, the unbox
slots, the name map and the delegate slots: no offset and no size. An object's body is written attribute by
attribute through the flattened type's `serialize`, a reference for the others. The reader computes the
layout. Shown by runs with the start's default build (`pb0-zz`) and the fixed one (`pbt-zz`, built at
`3431d45ce`; the library's code is the tip's, the later commit changes programs only):

**A serialized context with objects** (`p6-serial.nqp` of the tip run on both, `--read=` crossed;
`pb-layout-raw/cross-version/`, `blob-compare.txt`). The cases are those of area E: a class with attributes
of 4, 2 and 1 bits between wider ones (no narrow attribute last, so the start build can run them) and three
objects.

- The blob of the attribute types (`opaque.subbyte.types`) and all string heaps are byte-identical from the
  two writers, and so is `opaque.natives.blob` (a class without narrow attributes, with objects).
- The blobs with objects differ in 16 bytes (`earlier`) and 24 bytes (`same`: the same 16 and the offsets of
  eight rows that follow them), with equal lengths: they are the attribute values of the third object, which
  on the start build were what its overlapping attributes held when it was written (`four` 200, the byte of
  `after4`; `after2` -253, its low byte overwritten by `two`; `one` 239, the low byte of `after1`).
- **Written by the start build, read by the fixed one:** each line is what the start build's own round trip
  printed (three cases, compared whole). The objects come back with the values the file holds, each
  attribute now in its own byte. A value that was damaged in the writer's memory before it was written stays
  damaged: the file never held the other.
- **Written by the fixed build, read by the start build:** the reader lays the class out as it always did.
  With the widths known (`earlier`) the narrow attributes share bytes again: `four` reads 200 (`after4`'s
  byte), `two` 254, `one` 239, and the wider attributes have their values (the deserializer writes the
  attributes in order, so the later one wins). With stubs (`same`) every attribute has its value.

**Precompiled files** (`pb-layout-raw/precomp/`: `PrecompNatives.nqp` declares native types of 4, 2, 1 and 8
bits in NQP source, `PrecompSubbyte.nqp` uses that unit and declares a class with attributes of them between
wider ones and a class whose last attribute is 4 bits wide; each is compiled to a `.moarvm` file, and
`use-precomp.nqp` loads them and binds and reads objects):

- The two files written by the start build and the two written by the fixed build are byte-identical
  (`sha256sum`, `precomp-roundtrip.txt`).
- Read by the start build, either pair: `before=17 four=7 after4=7 two=3 after2=3 one=1 after1=1 ...`: the
  narrow attributes share their bytes with the next ones.
- Read by `pbt-c3` or `pbt-zz`, either pair, both spesh settings: `before=17 four=7 after4=100 two=3
  after2=101 one=1 after1=102 wide=81985529216486895 end=103`, the same for a clone, and the class with the
  narrow last attribute keeps `wide=-2 last=7` in two neighbouring objects through a collection.

So a precompiled file does not go stale with the fix and needs no rebuild: it is the reader that lays the
class out, and a fixed reader gives the bytes whoever wrote the file.

### 3.6 The stop rule: the runner's precompiled files, and who has such a class at all

The stop rule was: the runner's precompiled files become unreadable, or hold a class whose layout the fix
changes. Neither.

- **Unreadable: no.** Every run of this task goes through the runner's `nqp-m` and its precompiled setting
  with the fixed library; the suites read the checkouts' precompiled files, written before the fix
  (section 6).
- **A class whose layout changes: none, by a run.** A scratch build (`pbt-in`, the tip's library plus
  `pb-layout-raw/instrument-subbyte.patch`, not committed, removed) appends a line to a log whenever one of
  the three layout computations meets a width that is not a whole number of bytes. Under it: the nqp build,
  nqp's `make test`, the Rakudo build and Rakudo's `make test` (`pb-survey-raw/run-survey.sh`, copies of the
  checkouts outside every repository; `pb-layout-raw/survey-in/stages.log`: exits 0, 0, 0 and 2, the last
  being the base's one failing file, 600 files and 11182 tests), then the runner's `nqp-m -e` and the
  checkout's `rakudo-m` with NativeCall and Test loaded. **The log was never created: no such attribute was
  laid out anywhere in the four stages.** The control: the same wrapping (`env`, `systemd-run --scope`,
  `make`) around the reproduction `PB-E-subbyte-layout.nqp` writes 14 lines
  (`survey-in/control-subbyte.log`).
- **By reading:** nqp declares native types of 8, 16, 32 and 64 bits only (`src/core/NativeTypes.nqp`
  22-35); a search of nqp's and Rakudo's sources and tests for a `nativesize` or a `bits` of 1, 2 or 4 finds
  nothing; Rakudo refuses a native attribute of 4 bits when it compiles the class (OB28, "Reach").

So the only classes whose layout changes are those a program makes itself with `nqp::composetype`, or an
NQP `native ... is nativesize(1|2|4)`: the differential programs' and the reproductions'.

**An observation the runs made visible (not changed, not decided here).** P6opaque lays a class that is read
from a file out twice: the size when the STable is stubbed, the offsets when its REPR data is read. Each
asks the flattened types for their storage spec at that moment. A type of the same file that has not been
read yet is a stub, and a stub P6int or P6num answers with its default, 64 bits at a pointer's alignment. So
the layout of a class read from a file depends on whether its attribute types were read before it: in the
first version of the precompiled-module test, with the native types and the class in one file, the start
build printed every attribute's own value, because each narrow attribute had eight bytes. This is safe in
the one direction it can go (a type only goes from stub to whole, and no flattened type is wider than the
default, so the size never comes out smaller than the offsets need), it costs room (an `int8` attribute of
a class in the same file as its type takes eight bytes in every object read from that file), and it means
a class can have one size in the process that composed it and another in the process that loaded it. It is
the existing mechanism, the same before and after the fix; whether it is a defect is the owner's call.
*Added 2026-12-07 (Task 4 Step 0, from the review of this task): "safe" holds inside the one class only. A
mixin type made in the loading process is laid out from the real widths, and reblessing an object of the
loaded class to it copies the larger old body into the smaller new one: OB44 (`cfix-open-bugs.md`), a
segfault from nqp and from Rakudo on the start builds. So it is a defect, entered and open.*

## 4. The differential programs

`diff.sh --programs=p6 --base=pbt-c3 --head=pbt-zz`, both built at `43eb7e23e`, 2026-12-07 01:40 to 01:44,
load 1.18 at the start (`pb-layout-raw/diff-tip.log`): **exit 0**, "identical (3 runs a side; lines:
p6int/spesh 2616 p6int/nospesh 2616 p6num/spesh 541 p6num/nospesh 541 p6str/spesh 195 p6str/nospesh 195
p6-raku/spesh 956 p6-raku/nospesh 956 p6-serial/spesh 175 p6-serial/nospesh 175; cross-read identical;
spesh census identical, lines: p6int 1800 p6num 178 p6str 133 p6-raku 490; the two settings print the same
lines)". Against Task 2's tip: p6int +25 lines and +17 census lines, p6-serial +12 lines (four cases of
three lines), the others as they were.

Against the start (`pb-p6-raw/compare.py` with the lists of A, D and now E;
`pb-layout-raw/compare-tip.txt`):

| program | lines at the start, now | changed | on a list | added |
|---|---|---|---|---|
| p6int | 2541, 2616 | 256 | 256 (Task 2's 243 and the 13 of `E.tsv`) | 75 |
| p6num | 528, 541 | 77 | 77 | 13 |
| p6-serial | 106, 175 | 29 | 29 | 69 |
| p6-serial-read | 36, 59 | 15 | 14 | 23 |

No listed line failed to change or changed to another text, and none was removed. **One changed line is on
no list,** the one Task 2 reported: the cross-read's last line, the number of cases the reader read, `done:
35` at the start, 54 at Task 2's tip and 58 now (four cases added). `compare.py` exits 1 for it.

The new cases (`pb-layout-raw/new-cases-check.py`: Task 2's checker with this task's rules added;
`new-cases-tip.txt`): **0 problems.** Task 2's rules as before (12, 6, 30, 8, 7, 19 and 19 lines); 25 lines
of p6int, 4 of p6-serial and 4 of its cross-read equal to the whole lines of `E-new-lines.tsv`; the seven
census sizes; no added line that no rule names (p6int 75 added, 75 checked; p6num 13 and 13; p6-serial 69:
23 checked and 46 blob and string-heap lines).

The cases added (`43eb7e23e`):

- `p6int-diff.nqp`: `opaque.subbyte.last.<1|2|4>.<fresh|bound|rebound|collected|clone|read.bound>` (a class
  of a 64-bit attribute and a narrow last one; three objects; the class read back from a serialized context
  in the same process) and `loop.opaque.subbyte.create`, `loop.opaque.subbyte.last.<bits>.create` and
  `.read.create` (the census holds the sizes: section 3.3).
- `p6-serial.nqp`: `opaque.subbyte.types`, `.earlier` and `.same` (the class with narrow attributes and
  three objects through a blob, the attribute types in a context read before the class and in the class's
  own), and `opaque.slot.type.unused` (section 7, item 5).

`p6-diff.raku` is in the plan's file list and is not changed: Rakudo cannot declare an attribute of such a
width.

## 5. Unit tests

`zig build test` at `43eb7e23e`, one selection at a time (`pb-layout-raw/unit/unit.tsv`):

| selection | exit | summary | the REPR root | seconds | load before |
|---|---|---|---|---|---|
| default | 0 | 107/107 steps; 304/316 tests passed (12 skipped) | 126 pass (126 total) | 62 | 1.44 |
| `-Dzig-reprs=VMArray` | 0 | the same | 126 pass | 61 | 1.08 |
| `-Dzig-reprs=false` | 0 | the same | 126 pass | 65 | 1.74 |

Two tests more than at Task 2's tip (124). `zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0.

### 5.1 Tests first

- `46fc2304a` (area F), default selection: 123 pass, 2 fail: the table test, which now requires the slot,
  and the new behaviour test ("describe_refs: the linked library's table"). After the C change, with P6str
  in C (`-Dzig-reprs=VMArray`): first 3 fail, the third being the test that holds the library's table to the
  pinned dump, which prints the C table's dump (the pinned file was taken from that print); with the dump in
  place the library's side passes and the two tests of the Zig table fail. After the Zig commit: 125 pass.
- `019a1e80a` (area E), default selection: 125 pass, 1 fail, "expected 48, found 40" at the first layout
  (64 bits, then 1). After `3431d45ce`: 126 pass.

The new tests:

- `p6str_test.zig`, "describe_refs gives a heap snapshot the box's string as one named reference, and nothing
  for the null string": on the linked library's table and on the Zig table, with a snapshot state set up as
  `record_snapshot` sets it up. A box with a string adds one reference of kind string whose name is "Boxed
  string" (a constant the collection must not free) to a new collectable, the string, which goes on the work
  list as an object; a box with the null string adds nothing; a second box with the same string adds a
  second reference to the same collectable, and the name is in the string heap once.
- `p6int_test.zig`, "P6opaque gives an integer attribute of 1, 2 or 4 bits a byte of its own, inside the
  object": twelve classes composed through the linked library as `nqp::composetype` composes them, each held
  to a table of offsets and a size; what P6int writes for an attribute ends before the next attribute and
  inside the object; `MVM_p6opaque_attr_offset` and `MVM_p6opaque_offset_to_attr_idx` agree with the table;
  every integer attribute bound through `bind_attribute` reads back its own value. It is in the P6int file
  because the test root names its files and has none for P6opaque (the root is not a file of this task).

### 5.2 A test that changed because it pinned the bug

`p6str_test.zig`, "the table built from the Zig functions dumps as the recorded C table": its last line was
`try expect(str.table.describe_refs == null);`, with the comment that a port could "fix" this. It now
requires the slot. The pinned dump `p6str_vtable_c.tsv` has `describe_refs own` where it had `null`; it was
taken from the C table's own dump (the test "the linked library's P6int, P6num and P6str tables have the C
tables' shape" prints it when it differs, in a build with P6str in C), not edited by hand.

## 6. Suites, builds and exports

### 6.1 The suites, against the base's verdict lists

`pb-maketest-driver.sh` with the scratch default build (`pbt-zz` at `43eb7e23e`), 2026-12-07
(`pb-layout-raw/suites/`); each run's probe shows the process mapped `pbt-zz/lib/libmoar.so`:

| suite | exit | summary | load before | verdict list against the base's (`pb-base-raw/suites/`) |
|---|---|---|---|---|
| nqp `make test` | 0 | Files=150, Tests=13746, PASS (17 s) | 1.92 | `cmp` exit 0 (150 files) |
| Rakudo `make test` | 2 | Files=600, Tests=11182, FAIL (159 s) | 1.63 | `cmp` exit 0 (600 files) |

Rakudo's one failing file is the base's, `t/04-nativecall/02-simple-args.t` (tests 17 and 18), with the same
counts as the base's run (Files=600, Tests=11182, exit 2). No output line of either suite has "already
composed", "Unsupported int size" or "Unsupported num size".

### 6.2 The nqp build and the Rakudo build under the fixed library

`pb-survey-raw/run-survey.sh` in copies of the checkouts outside every repository, with `pbt-zz`'s library
(`pb-layout-raw/builds-under-pbt-zz-stages.log`): the nqp build (checkout `0a9a097f8`) exit 0 in 18 s, load
1.08 before; the Rakudo build (checkout `96e42c25eb`) exit 0 in 3 min 39 s, load 1.20 before; both mapped
`pbt-zz/lib/libmoar.so`, and neither output has one of the three refusal messages. The same two builds and
the two suites ran once more under the instrumented library (section 3.6).

### 6.3 The scratch builds and the exports

Built one at a time by `pb-base-raw/build.sh` (`pb-layout-raw/builds.tsv`); the pair was built three times,
at `bacb2bd5e` (section 3.1), at `3431d45ce` (the first runs of the new cases, sections 3.5 and 7) and at
`43eb7e23e` (everything in sections 2.2, 3.3, 4, 5 and 6):

| prefix | options | finished | seconds | load before | libmoar.so bytes | `.text` bytes | at Task 2's tip |
|---|---|---|---|---|---|---|---|
| `pbt-c3` | `-Dzig-reprs=VMArray` | 01:39:22 | 46 | 1.20 | 11,360,280 | 2,361,269 | 11,360,216 and 2,361,221 |
| `pbt-zz` | (default) | 01:40:00 | 38 | 1.24 | 11,360,600 | 2,361,509 | 11,360,536 and 2,361,461 |

`moar --version` of both: `2026.11-472-g43eb7e23e`, built with JIT support. The library's code grows by 48
bytes in each selection.

Exports (`nm -D --defined-only`, the names sorted): 3037 symbols in each, and each list is byte-identical to
the start's of its selection and to the other's (`pb-layout-raw/exports/exports-cmp.txt`: three `cmp`, exit
0). Both new functions are static.

Two more scratch prefixes were built from the working tree and are not of any commit: `pbt-in` (the
instrumentation of section 3.6) and `pbt-mu` (the mutation of section 7, item 5). All four are removed at
the task's end; `pb0-c4`, `pb0-c3` and `pb0-zz` are untouched.

## 7. Step 0: the minors of Task 2's review

Records only, one traces commit (`f529e98`) before any code.

1. **OB39** was incomplete and partly wrong. Each statement was checked against the code at `bd8308995`.
   CArray was missing: its `compose` fixes the element size from the element type's spec and `at_pos` and
   `bind_pos` address with that size and read and write through the element type's box functions at the
   width the type has now. The entry now has a table of places per REPR and says per REPR and per direction
   what happens: for CStruct, CPPStruct, CUnion and CArray a widened type makes a bind write past the
   member's or element's room (past the block for the last one), a narrowed one gives wrong values; VMArray
   and MultiDimArray never read through the element type's box functions, so the harm there is wrong values
   after a serialization round trip of the array type (`deserialize_repr_data` computes the kind again), and
   no memory damage. VMArray's case is for Task 4; the others are open for the next campaign.
   **A finding of the check:** in the entry's own scenario, a first compose of a type that was never
   composed, only the narrowing direction exists. Such a type is 64 bits wide (P6int.c 34, P6num.c 28), the
   widest, so its first compose can narrow it or change its signedness and nothing else. The memory-damage
   direction needs a type that becomes wider while in use, which only OB40 (below) or a window of OB37 can
   bring. So CArray is not "the memory-damage case" on its own: all four native-call REPRs overflow when the
   type widens, and none of them can be made to by a first compose.
2. **OB38's window is wider.** The REPR data of a repossessed STable is freed (serialization.c 2535-2537)
   before anything else of its row is read, so every throw between there and the store at the end of
   `deserialize_repr_data` leaves the pointer dangling; the entry lists them with their lines.
3. **OB40, new:** a repossession frees the old REPR data and P6int's and P6num's `deserialize_repr_data`
   store whatever width the blob holds, without comparing, though `type_has_been_used` stays set. Only a
   crafted file or one written by a build before the fixes can bring another width. Not fixed here (the
   comparison belongs in `serialization.c`). `pb-p6.md` section 2.4 said repossession was harmless; corrected.
4. **`pb-p6.md` section 4.1 misdated the tests of area D:** the refusal tests and the allocate-slot tests
   were in `75c55e65f` and are four of its 14 failures; only the test of the two bytes came later
   (`1bbb6e31e`). Corrected in place.
5. **P6opaque's mark in `deserialize_repr_data` had no test.** It has one now: the case
   `opaque.slot.type.unused` of `p6-serial.nqp`. A class's blob names its attribute type by a context's
   handle and an index; the reader of the cross-read makes that context itself, with a P6int type nothing
   has composed or used, reads the class, and composes the type to 8 bits. With the mark the compose is
   refused ("Type slot_type is already composed with another width or signedness"; note 2026-12-07, Task 7: since MoarVM `cb2293623` and `0d5e680cc` the text for this type, which was never composed, is "Type slot_type is already in use and cannot be composed with another width or signedness"). In the writer's own round
   trip the class's compose has marked the type already, so only the cross-read isolates the call; `diff.sh`
   runs it both ways. **The mutation:** a scratch build without the mark
   (`pb-layout-raw/mutation-no-mark-in-deserialize.patch`, `pbt-mu`) prints, in the cross-read, `objects=1
   type(P6opaque ...) then the slot type composed to 8 bits: prim=1 bits=8 unsigned=0` for this case and
   every other line as the fixed build does; its own round trip prints the refusal
   (`pb-layout-raw/mutation/`).

## 8. Departures from the plan

- **The sizes are not a line of a differential program.** The plan asks for "the sizes of Review Focus 5
  printed by a differential case". No op gives an object's size, so the differential holds them in its spesh
  census (the `sp_fastcreate` literal of a routine per class, compared between the builds by `diff.sh` and
  with the expectation by `new-cases-check.py`), and "before and after" is the heap-snapshot reproduction run
  on the start builds and on the pair (section 3.3).
- **`p6-serial.nqp` is changed** though the plan's file list for this task names `p6int-diff.nqp` and
  `p6-diff.raku` only: `pb-expected/new-cases.tsv` (Task 1) has a p6-serial row for area E, and the case of
  Step 0's item 5 belongs there. `p6-diff.raku` is not changed (section 4).
- **The layout's unit test is in `p6int_test.zig`** (section 5.1).
- **The C `describe_refs` sits after `spesh`,** not beside `gc_mark`: the Zig port's comments cite P6str.c by
  line, and this way none of those lines moves.
- **`E-new-lines.tsv` came in two commits,** both before the fix: the second added the class read back and
  the census sizes, when it was clear how to hold "after deserialization" in the differential.
- **The programs' commit follows the fix,** as in Task 2: the `last` cases write outside their objects on a
  build without it.
- **OB41 covers more than the plan named:** the division is in `CPPStruct.c` and `CUnion.c` as well as in
  `CStruct.c` and `nativecall.c`. CArray's three divisions are not a defect (it refuses the widths).

## 9. Found outside the areas

Entered in `cfix-open-bugs.md`, not fixed (none lies in lines an area rewrites):

- **OB41:** CStruct, CPPStruct and CUnion give an integer member of 1, 2 or 4 bits no room, and
  `nativecallsizeof` answers 0 for such a type. The plan's "divisions entered as open". Read only.
- **OB42:** MVMSpeshCandidate defines a `describe_refs` and its table has NULL in the slot: the function is
  dead, and a candidate's references are in a snapshot without descriptions. (Putting it in the table as it
  is would lose the type tuple's types, which its `gc_mark` marks and it does not describe.)
- **OB43:** P6opaque's compose prints the positional delegate's slot in "Duplicate associative delegate
  attributes".

Reported, not entered as defects:

- The layout of a class read from a file depends on whether its attribute types were read before it
  (section 3.6, the last paragraph).
- `deserialize_stable_size` calls `align_to` with the spec's alignment unchecked, where
  `deserialize_repr_data` throws for an alignment of 0 ("Storage Spec of P6opaque must not have align set to
  0"). No REPR has an inlined spec with alignment 0, so nothing reaches the division by zero today.
- OB31 (a dispatcher that tracks a native attribute reads 64 bits whatever its width) is as open as it was;
  the fix neither helps nor harms it (section 3.4).

## 10. What rests on a run and what on reading

By runs: everything in sections 2.2, 3.1, 3.3 (the sizes), 3.5, 3.6 (the instrumented stages and the
control), 4, 5 and 6, and the mutation of section 7.

By reading only:

- Section 2.1's statement about a P6str attribute inside a P6opaque object (no snapshot of one was read).
- The table of section 3.4, except the rows a run covers (named under it). In particular the JIT, the debug
  server, `change_type`, deoptimisation and escape analysis were read, not driven with a class that has a
  narrow attribute.
- That only P6int has a width that is not a whole number of bytes (the storage specs of the REPRs were
  read; the instrumented stages agree for everything nqp and Rakudo lay out).
- Step 0's items 1 to 3 (OB38, OB39, OB40): no program was written for them.
- OB41, OB42 and OB43.
- The explanation of the 16 and 24 differing blob bytes of section 3.5 (the values were decoded by eye from
  the two lists; the lines the readers print are the run).

Not run: the spectest (Task 5's), anything under ASAN, any build with `-Dzig-reprs=false` other than the unit
tests.
