# P6num and P6str in Zig (P6 family campaign, Task 4)

```
Date:      2026-12-05
Campaign:  P6 family in Zig, Task 4 (plan traces/llm/plans/2026-12-04-zig-p6-family-reprs.md; spec
           traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md, section 5)
Commits:   MoarVM 172aefdd6 (Step 0: three code findings of the P6int port's review; traces af55e70 has its
           record and the correction of OB35's wording), MoarVM 9f4ea3b2c (the two ports: code, tests, build
           wiring). Every run of sections 5 to 8 is of 9f4ea3b2c.
Head:      .superpowers/p6/p6-n-base (default options, built at 9f4ea3b2c): VMArray, P6int, P6num and P6str
           are the Zig files
Control:   .superpowers/p6/p6-c-base (-Dzig-reprs=VMArray), REBUILT at 9f4ea3b2c for this task: the three P6
           REPRs are the C files. Until this task it was the build at 5d2d09091; section 6 compares the
           rebuilt control with the same options built at 91c0858e4.
Scratch:   p6-u-base (-Dzig-reprs=VMArray,P6num), p6-v-base (-Dzig-reprs=VMArray,P6str), p6-w-base (default
           with -Doptimize=safe -Dstrip=false), p6-m-base (the mutants of section 8); all built at 9f4ea3b2c
           and removed at the end (section 11)
Runner:    .superpowers/p6/runner (nqp-m; /tmp/claude-1000/tune-zig-prefix links to it), the checkout's
           rakudo-m
Raw:       traces/llm/bench/p6-num-str-raw/ (the drivers step0.sh, step4.sh, unit-configs.sh, planted.sh,
           plant.py, collect-diff.sh, mutation/mutate.sh, and what they wrote)
```

The result in one paragraph. With all four REPRs in Zig the VM boots and passes everything Step 4 asks for:
the unit tests in eight configurations (119 tests in the REPR root each, no panic in the three safe ones),
the same 3,037 exports, nqp's suite (150 files, 13,746 tests, the control's verdict for every file), and
`diff.sh --programs=all` against the control with exit 0: every program prints the control's lines with and
without the specialiser, the specialiser is given the control's instructions (the census: 1,519 lines for
the P6int program, 178 for P6num, 133 for P6str, 490 for the Raku one), and the serializations read each
other. Each new REPR alone beside the array, and an installed safe build of all four, do the same on the P6
set. Taking the write barrier out of the Zig `copy_to` or the Zig `deserialize` makes the differential exit 1
at the lines written for those barriers. `repr.zig`, the headers and the library's C files did not change.
No safe-mode panic was met.

## 1. What was run, what was read, what was not done

Run at 172aefdd6 by `step0.sh` (section 2; `step0/steps.tsv`, all exit 0): the unit tests in two
configurations, the rebuild and boot of `p6-i-base`, `diff.sh --programs=all` against the control of that
time.

Run at 9f4ea3b2c by `step4.sh` (one row per step in `steps.tsv`, all exit 0):

- the builds of the control, the head and the three scratch prefixes (`build.txt`, `builds-rows.tsv`), the
  boot of each (`boot.txt`), the five export lists (`exports-cmp.txt`);
- `zig build unit-test --summary all` in eight configurations (`unit-configs.tsv`, `unit-<name>.log`);
- nqp's suite on the control and on the head (`nqp-suite.tsv`, `nqp-<prefix>.out`, `.list`, `.probe`);
- `diff.sh --programs=all` with the head, `--programs=p6` with each single-REPR head and with the safe head,
  all against the control, and `--programs=p6` of the rebuilt control against Task 3's build of its options
  (`diff-<name>.log`, and per run the loads, the libmoar each side mapped, the checksum of every output and
  the count of non-empty stderr files, written by `collect-diff.sh`);
- `zig fmt --check src/zig build.zig build/zig tools/zig` (`fmt.txt`).

Run at 9f4ea3b2c by `mutation/mutate.sh` (section 8): two mutants of the Zig P6str, each built and run
through `diff.sh --programs=p6`.

Run on the working tree before the commit, kept as development evidence: the unit tests without the two
implementation files (`step1/`), and the planted runs of the collector tests (`planted/`). A build of the head
from the working tree and one `diff.sh --programs=p6` (identical) were run as a smoke test before the commit
and are not evidence; the runs above repeat them at the commit.

Read, not run: the C against the Zig, function by function; the two C box rewrites side by side (section 4);
the callers of P6str's `gc_mark` and how P6opaque aligns a flattened attribute (section 9; the list of
callers was two then and is four since the correction of 2026-12-05); the symbol
table of the unstripped safe head (`zig-symbols-in-safe-head.txt`: the functions of `p6/num.zig` and
`p6/str.zig` are in it and no `P6*_this_repr` of the C files is).

Not done:

- The specializer hooks have no unit test: they need a spesh graph. They are held by the differential's
  census, instruction for instruction, in four builds (the head, each REPR alone, the safe head).
- Paths that throw have no unit test (a throw longjmps out of the test): `compose` with a refused width, the
  deserializer with a refused width. The differential's `compose.*` and `serial.*` cases hold the two
  messages.
- Only the two mutations the task names were built (`copy_to`, `deserialize`). The Zig `set_str` barrier and
  the Zig `gc_mark` are held by the planted unit-test runs, not by a mutant through the differential.
- No small-nursery build, no benchmark, no spectest, no crc-getter run, no oracle run: Task 5.
- Rakudo's own test suite was not run; the Raku differential program (956 lines) and the nqp suite are what
  ran on top of the two REPRs.
- No 32-bit build exists here; what section 2 says of 32-bit x86 is read from the ABI, not run.
## 2. Step 0: four minor findings of the P6int port's review

```
Date:      2026-12-05
Commit:    MoarVM 172aefdd6 "Close three code findings of the P6int port's review" (items 1, 3 and 4);
           item 2 is a correction of two records, in traces af55e70
Run:       p6-num-str-raw/step0.sh at 172aefdd6 (clean tree but for the traces pointer); its files are in
           p6-num-str-raw/step0/
Head:      .superpowers/p6/p6-i-base (-Dzig-reprs=VMArray,P6int), rebuilt at 172aefdd6
Control:   .superpowers/p6/p6-c-base (-Dzig-reprs=VMArray, built at 5d2d09091), as in Task 3
```

### Item 1. The test declared the REPR a second time

`p6int_test.zig` copied the declaration of `P6int.zig` over the testing allocator, and the copy could drift.
Now there is one: `int.Repr(Source)` in `src/zig/6model/reprs/p6/int.zig`, a generic over the allocator source
that holds the hooks that allocate (`Hooks`), the declaration (`declaration`) and
`table = repr.Ops(declaration)`. `P6int.zig` keeps the allocator, the source that hands it out,
`&int.Repr(Source).table` and the exports; the test uses `int.Repr(TestSource)` with `std.testing.allocator`.

The arrangement the reviewer proposed compiled as written: the declaration's `type_object_for` slot refers to
`&table`, the address of a constant of the enclosing generic struct, as it referred to the file's constant
before. One thing had to be added. Inside the declaration a slot has its vtable name, and four of the file's
functions have that name too (`serialize`, `deserialize`, `compose`, `spesh`), so the declaration names them
through `const functions = @This();`.

New tests through the one declaration (`test_table`, the table of `int.Repr(TestSource)`):

- "the table's three deserialize slots hold the functions of their names": `deserialize_stable_size` (sets the
  size and nothing else, reads nothing), `deserialize_repr_data` (makes the REPR data and nothing else, reads
  two integers) and `deserialize` (reads the third integer into a box, narrowed to the type's 16 bits), on one
  blob.
- That it can fail: with `deserialize_repr_data` and `deserialize_stable_size` swapped in the declaration (the
  two have one function type, so it compiles), two tests fail (`step0/unit-planted-swap.log`: `run test
  repr-test 90 pass, 2 fail (92 total); 1 leaks`; this test with `expected 32, found 0`, and item 3's). Run on
  the working tree before the commit, load 1.23; the plant was taken out and the file compared with its copy.

### Item 2. OB35's wording

`p6-int.md` section 9 and OB35 in `cfix-open-bugs.md` said that defining `HAVE_ALIGNOF` would give "the same
values". On x86-64 it would; on 32-bit x86 it would not: `__alignof__(int64_t)` and `__alignof__(double)` are 8
there (the preferred alignment), while the padding the macro measures today, `offsetof`, `_Alignof` and Zig's
`@alignOf` give 4. Both texts are corrected, and the fix sketch of OB35 now names `_Alignof` or `offsetof`. The
count is corrected too: `git grep -n "ALIGNOF(" origin/main -- src` finds 39 lines in 14 files, of which three
are the macro's definitions; 36 are uses (35 in 13 REPR files, one in moar.h's `MVM_ALIGN_SECTION_MASK`).
`p6-int.md` section 7 said "the other 38 uses". The controller's ruling stands and is written into both texts:
the port does not define `HAVE_ALIGNOF`. Read and counted, nothing run (no 32-bit build exists here).

### Item 3. The deserializer's narrowing (D14) had no unit test

New test "deserialize_repr_data narrows the width and the signedness to 16 bits before it checks the width":
five hand-made blobs (`MVM_serialization_write_int` of the two numbers), each given to the Zig function
through the table's slot and to the linked library's `deserialize_repr_data`; the library's data is freed
through its own `gc_free_repr_data`.

| `bits` as written | `unsigned` as written | `bits` in the REPR data | `is_unsigned` in the REPR data |
|---|---|---|---|
| 65536 + 16 | 65537 | 16 | 1 |
| 3 * 65536 + 64 | 65536 | 64 | 0 |
| -65536 + 8 | 65536 + 256 | 8 | 256 |
| 0x1_0000_0001 | -1 | 1 | -1 |
| 32 | 32768 | 32 | -32768 |

Both functions agree on every row, in the default configuration (the library's P6int is the Zig one) and with
`-Dzig-reprs=VMArray` (it is the C one).

### Item 4. One home for the mirror of `MVMOpInfo`'s head

`OpInfoHead { opcode, name }`, `opcodeOf` and `opNameOf` are in `src/zig/moar.zig`, beside `nullDeref`; the
copies in `p6/shared.zig` and `vmarray/spesh.zig` are gone and both hooks call `moar.opcodeOf`
(`shared.lowerToDirectRead` calls `moar.opNameOf`). Why `moar.zig` and not a file under `src/zig/6model/`:
`moar.zig` is the root of the `shim-test` unit-test binary, which already links `layout_probe.c` and already
compares translate-c's layouts with the C compiler's ("translated struct layouts match the C compiler"), so
the struct and its layout test sit in one file and no REPR's test has to reach into another REPR's. There is
now one layout test, "OpInfoHead mirrors the opcode and name fields of MVMOpInfo" in `moar.zig`: both offsets
and sizes, and the opcode and name of `elems` (an op the array's hook switches on) and of `decont_u` (one the
P6 family's hooks do) read through the mirror. The two tests of that name in `vmarray_serial_test.zig` and
`p6int_test.zig` were removed rather than pointed at the one struct: they would have been three copies of one
check. A departure from the task's wording ("the layout tests of both point at the one struct").

### What was run after Step 0 (`step0/steps.tsv`, all exit 0)

| Step | Result | Load before |
|---|---|---|
| `zig build unit-test --summary all` | `93/93 steps succeeded; 270/282 tests passed (12 skipped)`; `repr-test 92 pass (92 total)`; `shim-test 13 pass (13 total)`; 69 s | 0.85 |
| the same with `-Dzig-reprs=VMArray` | the same three counts; 61 s | 1.67 |
| build of `p6-i-base` (`-Dzig-reprs=VMArray,P6int`) | `2026.11-431-g172aefdd6`, 35 s | 1.97 |
| boot: `nqp-m -e 'say(42)'` on it | `42` | 1.54 |
| `diff.sh --programs=all --base=p6-c-base --head=p6-i-base` | exit 0, `identical`, 426 s; the line counts below | 1.04 to 1.86 (116 entries) |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean (on a `git archive` of 172aefdd6, `step0/fmt.txt`; the driver's own check ran on a tree that already held Task 4's first new files and was clean too) | |

The counts. Before Step 0 the REPR root had 92 tests and all roots 269 passing. The REPR root lost the two
copies of the `OpInfoHead` test and gained the two tests of items 1 and 3: 92. The shim root gained the one
`OpInfoHead` test: 12 to 13, and all roots 269 to 270.

`diff.sh`'s last line (`step0/diff-all.log`): `identical (3 runs a side; lines: diff-nqp/spesh 11106
diff-nqp/nospesh 11106 diff-raku/spesh 2497 diff-raku/nospesh 2497 serial/spesh 196 serial/nospesh 196
devirt/spesh 10 devirt/nospesh 10 p6int/spesh 2541 p6int/nospesh 2541 p6num/spesh 528 p6num/nospesh 528
p6str/spesh 195 p6str/nospesh 195 p6-raku/spesh 956 p6-raku/nospesh 956 p6-serial/spesh 106 p6-serial/nospesh
106; cross-read identical; spesh census identical, lines: p6int 1519 p6num 178 p6str 133 p6-raku 490; the two
settings print the same lines)`. The same line counts as Task 3's two runs. 116 stderr files, none with a
byte in it; 148 outputs, censuses and expectations with 16 distinct checksums (`step0/diff-all-stderr.txt`,
`-sha256.txt`); each side mapped the libmoar of its own prefix (`step0/diff-all-libmoar.log`). The array's
hook was touched by item 4; the four VMArray programs are part of this run.

Not run for Step 0: the other unit-test configurations, nqp's suite, a safe build. They are run for Task 4
(section 6), on a tree that contains Step 0.
## 3. Step 1: the tests, and that they failed first

Two new test files in the REPR root (`repr_test.zig` imports them), 27 tests, and the probes they need in
`src/zig/test/layout_probe.c` (test-only C: the sizes of P6num's three structs and P6str's two, the offset of
each `body.value`, of the REPR data's two fields, and the alignments the storage specs carry, measured with
`offsetof`, not with the `ALIGNOF` macro: OB35). The helpers the three P6 test files share (`TestSource`,
`OneBuffer`, `GrowBuffer`, `expectSameSpec`, the marker and the window offsets) moved from `p6int_test.zig` to
`test/p6_support.zig`, unchanged; a second and third copy would have been the defect the plan names.

`p6num_test.zig`, 14 tests. The types come from the linked library; the Zig functions are called on them
directly and through `test_table`, the table of `num.Repr(TestSource)` (the declaration `P6num.zig` ships, over
`std.testing.allocator`), and every result is held to a model written out in the test and to the linked
library's function on a twin.

| Test | What it holds |
|---|---|
| the table dumps as the recorded C table | `repr.dumpOps` of `test_table` equals `p6num_vtable_c.tsv`; the allocate slot is `MVM_gc_allocate_object` |
| translate-c's P6num structs have the C compiler's layout | seven probes against `@sizeOf`, `@offsetOf`, `@alignOf` |
| set and get of both widths, on a box and inside another object's body | Review Focus 2 and 1: 31 edge values (the zeros, the infinities, six NaNs with payloads and signaling ones, the largest num32 and three neighbours, 0.1, pi, 1/3, 2**24 + 1, 1e300, the largest num64, the denormals of both widths and the ties around the smallest), each with the bits a num32 stores and the bits that read back, written by hand; on a box (the body's eight bytes compared) and at offsets 8, 7, 9 and 3 of a 24-byte marker buffer (only the width's bytes change; a read takes only them) |
| a width the REPR data holds after a failed compose or a deserialization is stored as 64 bits | the same, with `bits` set by hand to 16, 8, 4, 2, 1, 0, 3, 128, -1, -3, -32768, 31, 33, 63, 65 (D1, C4) |
| copy_to copies the width's bytes and no other | bits 32, 64 and 16; between boxes (bytes that are a signaling NaN in either width: a copy through a conversion would change them) and between windows at the 16 pairs of offsets |
| get_storage_spec | a composed type's own spec (both widths), the default for `bits` 0 (C6) and for an STable without REPR data |
| compose leaves the REPR data the library's compose leaves | seven sequences on twins: both widths there and back; the float and double C type codes; values legal only after the narrowing to 16 bits (65536 + 32, 65535 as the code -1, 0x1_0000_0040); `float` without `bits` leaves 32 alone (C2); no `float` key, a null under it, a null hash, an `integer` key in its place; a type never composed |
| compose after a failed compose makes the spec from the width that was left | `bits` 16, 128, 3, -9, 0 put there by hand, then a compose with and without the `float` key: the spec's `bits` is the left width as 16 unsigned bits with a num64's alignment, and for 0 the old spec stays (D13) |
| REPR data is allocated and freed through the REPR's allocator | create and destroy, `gc_free_repr_data`, and a stub STable (free of NULL), under the testing allocator's leak check |
| type_object_for makes a 64-bit type that the VM boxes, composes and reads through the table | the STable's fields; `MVM_repr_box_num`, `get_num`, `compose` to 32 bits, `clone` through the Zig table |
| a box is serialized as the library serializes it and read back into the width | both widths, the 31 values, bytes against the library's and against `write_num` of the model; read back into a box and into a window |
| REPR data is serialized ... and deserialized into the same data | `bits` 32, 64 and the integer widths 16, 8, 4, 2, 1 that only the deserializer accepts (C4), against the library's functions; the spec is made from the width (D7) |
| deserialize_repr_data narrows the width to 16 bits before it checks it | D14: five hand-made blobs (65536 + 32, 3 * 65536 + 64, 65536 + 16, -65536 + 8, 0x1_0000_0001) against the library, whose data is freed through its own `gc_free_repr_data` |
| the table's three deserialize slots hold the functions of their names | as Step 0's test for P6int: each slot called through the table on one blob |

`p6str_test.zig`, 13 tests. `str.table` is the table `P6str.zig` exports (P6str allocates nothing, so there is
no second table over a testing allocator). A type made by its `type_object_for` has the Zig functions whatever
`-Dzig-reprs` selected, so the collector's mark of its boxes runs the Zig `gcMark` in every configuration.

| Test | What it holds |
|---|---|
| the table dumps as the recorded C table | against `p6str_vtable_c.tsv`; `gc_mark` set, `describe_refs` null (C9) |
| translate-c's P6str structs have the C compiler's layout | four probes |
| set_str and get_str with a string and with the null string, on a box and inside another object's body | the values in sequence, so the null string replaces a string and a string the null string; a new box holds the null string; at offsets 8, 7, 9 and 3 of a marker buffer with another object as the root, only the slot's eight bytes change; against the library |
| the write barriers of set_str and copy_to are on the root, whose body the slot lies in | the slot is outside the root (as a P6opaque attribute is somewhere in its object): an old root given a young string is put on the collector's list (`MVM_CF_IN_GEN2_ROOT_LIST`, `tc->num_gen2roots` up by one, once); an old string, the null string or a young root: not |
| **an old box given a young string still reads it after collections (set_str's write barrier)** | Review Focus 4, first half; see below |
| **a collection moves the string of a live box and the box reads it at its new place (gc_mark)** | Review Focus 4, second half |
| copy_to copies the slot between two boxes and between two bodies | a string and the null string, over a destination that held another string; the 16 pairs of offsets |
| **an old box that copy_to gives a young string still reads it after collections** | the barrier of `copy_to` |
| get_storage_spec returns the one static spec, and compose changes nothing | the spec's six fields; the same address for every STable; equal to the library's and to BOOTStr's; the STable's bytes are the same after four composes |
| type_object_for makes a type without REPR data that the VM boxes, reads and clones through the table | with and without a meta-object; `MVM_repr_box_str`, `get_str`, `clone`, the null string boxed |
| serialize writes what the library writes, and deserialize reads it back into the slot | heap indexes 1, 0 (the null string), 2, 1; read back into boxes that held another string and into a window |
| **an old box that deserialize gives a young string still reads it after collections** | the barrier of `deserialize` (D10) |
| the table's deserialize_stable_size slot sets the size of an MVMP6str | and the three REPR-data slots are null |

### That they failed first, and the true order of the work

The implementation files were drafted before the tests were written, while Step 0's differential was running,
and were not compiled until the tests existed. So "failing first" is shown the only way it then could be: with
`p6/num.zig` and `p6/str.zig` moved aside and everything else in place, `zig build unit-test` fails to compile
the REPR root with `unable to load "num.zig": FileNotFound` and the same for `str.zig`
(`step1/unit-without-the-implementation.txt`, load before 0.13). This is a departure from the plan's order
(section 10).

The first compile with the files back found two type errors in the tests, and the first run one more mistake
in them; none was in the two REPRs. The mistake: a writer without what `MVM_serialization_write_str` needs
for a string it has not seen (it boxes the heap index with the running compilation unit's HLL, and a unit
test runs none; the test's writer now starts with the strings in its heap). After that all 119 tests of the
root passed with the linked library's P6num and P6str still the C files (the two were not yet in
`build/sources.list`): the Zig functions against the C ones, case by case
(`step1/unit-first-pass-against-c.log`). The collector tests were changed after that run (below).

### The planted runs of the Review Focus 4 tests

Each of the four collector tests allocates its type in the old generation, makes sure the box is not yet on
the collector's list (`!isRemembered`), gives it a string from the nursery through the function under test,
collects, and then asserts first that the slot no longer holds the address the string was collected from, and
after that the characters, twice more with the nursery written over in between. `planted.sh` takes one barrier
or the mark out of `p6/str.zig` (`plant.py`; the plants as diffs are `planted/<plant>.diff`), runs the unit
tests with `-Dzig-reprs=VMArray,P6int,P6num`, so that the linked library's P6str is the C file and the only
planted code is the test binary's own copy, and puts the file back (compared with the copy it took).

| Plant | `zig build unit-test` | Tests that fail, and how | Load before |
|---|---|---|---|
| `set_str` stores without the barrier | exit 1; `repr-test 117 pass, 2 fail (119 total)` | the set_str collector test: `the slot still holds 0x..., the place the string was collected from: the collector was not told of the slot`; and the test of the barriers' root (the root is not remembered) | 0.96 |
| `copy_to` stores without the barrier | exit 1; `117 pass, 2 fail` | the copy_to collector test, with the same message; and the test of the barriers' root | 0.97 |
| `deserialize` stores without the barrier | exit 1; `118 pass, 1 fail` | the deserialize collector test, with the same message | 1.71 |
| `gc_mark` does not add the slot | exit 1; `115 pass, 4 fail` | the gc_mark test and the three barrier tests (the barrier's list is of no use to a collector that is not given the slot), all four with the same message | 1.97 |

(`planted/planted.tsv`, `planted/failed.txt`, `planted/<plant>.log`.) Run on the working tree before the
commit; `src/zig/6model/reprs/p6/str.zig` and the test files are the committed ones byte for byte (nothing
under `src/` changed between this run and the commit). No plant was committed.

Two earlier rounds of these runs are worth a line, because both showed tests that failed for a weaker reason
than they should. In the first, each collector test asserted `isRemembered(box)` straight after the store, so
a planted run stopped there and never reached the collection. With that assertion gone, the planted `set_str`
run still failed, but silently and at `isOld(string)`: the slot *had* been updated. The cause was the test's
type: its STable was allocated in the nursery, so the allocator's own write barrier (`MVM_gc_allocate_object`
assigns `obj->st`) had put the old box on the collector's list at birth, and the collection looked into the
box whatever `set_str` did. The type is now allocated in the old generation and each test asserts that the box
is not on the list before the store. Those rounds ran with the load at 2.04, 2.00 and 2.08 before three of the
builds (the script did not wait then); the runs in the table are from the script that waits.
## 4. Step 2: what was built

| File | Lines | What it is |
|---|---|---|
| `src/zig/6model/reprs/P6num.zig` | 64 | new: P6num's allocator (`moar.mvm_allocator`), the source that hands it out, `&num.Repr(Source).table`, `MVMP6num_initialize` and its export |
| `src/zig/6model/reprs/p6/num.zig` | 435 | new: P6num's widths, functions, hooks that allocate, spesh hook, and `Repr(Source)` (declaration and table) |
| `src/zig/6model/reprs/P6str.zig` | 40 | new: `MVMP6str_initialize` and the three exports of P6str.h; no allocator |
| `src/zig/6model/reprs/p6/str.zig` | 227 | new: P6str's functions, spesh hook, declaration and table |
| `src/zig/6model/reprs/p6/shared.zig` | 326 to 448 | four pieces added (below) |
| `src/zig/6model/reprs/p6/int.zig` | 621 to 600 | calls `shared.valueAt`, `shared.reprDataOf`, `shared.typeObjectFor` where it had its own; nothing else |
| `src/zig/6model/reprs/P6int.zig` | 78 to 69 | its export loop is `shared.exportSymbols` |
| `src/zig/6model/test/p6num_test.zig` | 819 | new: 14 tests |
| `src/zig/6model/test/p6str_test.zig` | 730 | new: 13 tests |
| `src/zig/6model/test/p6_support.zig` | 83 | new: the helpers the three test files share, moved out of `p6int_test.zig` |
| `src/zig/6model/test/p6int_test.zig` | 982 to 919 | imports the helpers; its 16 tests are unchanged |
| `src/zig/6model/repr_test.zig` | 13 to 15 | two imports |
| `src/zig/test/layout_probe.c` | 65 to 88 | eleven probes (test-only C) |
| `build/sources.list`, `src/zig/root.zig` | +2 each | the `[zig-reprs]` lines and the imports, in the form the task gives |

The C files: `P6num.c` 248 lines, `P6str.c` 164. The Zig that takes their place is 499 lines for P6num and
267 for P6str, comments included, beside the shared file. `repr.zig`, every header and every C file of the
library are unchanged (`git diff --stat 172aefdd6 9f4ea3b2c` lists the 15 files above and the traces
pointer).

**P6num** (`p6/num.zig`). The two stored widths are stated once (`stored_widths`: 64 bits in `value.n64`, 32
in `value.n32`; a comptime block holds the table to the header, and fails the build if the union gains a
member), and `storage` says which `bits` chooses which: 32 its own, every other value the 64-bit one, the C's
`default:` arm. `set_num`, `get_num`, `copy_to` and the alignment in `mk_storage_spec` are each one body
generic over the width (`storeArm`, `loadArm`, `copyArm`, `alignArm`) reached through `shared.byWidth`, the
generated switch P6int uses. The store is `@floatCast`, which is the C's `(MVMnum32)value`: round to nearest,
ties to even, overflow to an infinity, a signaling NaN made quiet with its payload's top bits kept (the 31
rows of the test's model were written by hand for exactly this).

**P6str** (`p6/str.zig`). One string pointer, a reference to a collected object: `setStr`, `copyTo` and
`deserialize` store through `moar.assignRef` (the C's `MVM_ASSIGN_REF`; `deserialize` reads the string first,
as the macro evaluates it), `gcMark` gives the slot to `moar.worklistAdd`, the storage spec is one constant,
`compose` is empty, and nothing is allocated, so the declaration and the table are plain constants of the
file, not a generic over an allocator.

### The shared file: what the two took and what was added

Lines are of `p6/shared.zig` at 9f4ea3b2c, each piece with its doc comment.

| Piece | Lines | From | P6num | P6str |
|---|---|---|---|---|
| the eight pointer aliases (`Tc` ... `Ins`) | 8 | Task 3 | yes | yes |
| `valueOffset` | 8 | Task 3 | yes | yes |
| `typeObjectFor` | 51 | Task 3 | its table, `c.MVMP6num`, its `newReprData` | its table, `c.MVMP6str`, `null` |
| `deserializeStableSize` | 12 | Task 3 | `c.MVMP6num` | `c.MVMP6str` |
| `ReprDataStore` | 32 | Task 3 | `c.MVMP6numREPRData` | no REPR data |
| `storageSpecGetter` | 22 | Task 3 | its REPR data, its default spec | one spec for every type |
| `byWidth` | 35 | Task 3 | its two-row table, four arms | no width |
| `bitsOfCTypeCode` | 23 | Task 3 | the three num C type codes | |
| `integer_widths`, `isOneOf` | 15 | Task 3 | the deserializer's check (C4); `compose` with its own list | |
| `boxDeserializer`, `boxSerializer` | 31 | Task 3 | the num reader and writer, `setNum`, `getNum` | stores through the barrier itself |
| `lowerToDirectRead` | 29 | Task 3 | `c.MVMP6num`, `sp_get_n` | `c.MVMP6str`, `sp_get_s` |
| `valueAt` | 10 | **Task 4**, from `int.zig` | its union | its string pointer |
| `reprDataOf` | 7 | **Task 4**, from `int.zig` | its REPR data | |
| `boxIntoNewObject` | 55 | **Task 4**, new | `c.MVMP6num`, `sp_bind_n` | `c.MVMP6str`, `sp_bind_s_nowb` |
| `exportSymbols` | 36 | **Task 4**, from `P6int.zig` | one symbol | three symbols |

P6num takes 266 lines that Task 3 wrote and 108 that this task added; P6str takes 108 and 101. The shared file
grew by 122 lines (326 to 448): the four pieces (108), two section headings with their blank lines, four rows
in the header's table, and the `std` import. What P6num and P6str did not have to write is the difference:
`num.zig` has no switch, no allocation, no type-object code, no rewrite body; `str.zig` has none of the last
three.

The four additions, and why each is the same text up to a type or a constant:

1. **`boxIntoNewObject`**, the one the plan names. The two C texts were read side by side and then compared
   mechanically: `diff` of P6num.c 156-201 and P6str.c 74-117 shows, inside the box rewrite, three differing
   lines and nothing else: the condition (`repr_data->bits == 64 && !(st->mode_flags & MVM_FINALIZE_TYPE)`
   against `!(st->mode_flags & MVM_FINALIZE_TYPE)`), the bind instruction (`MVM_OP_sp_bind_n` against
   `MVM_OP_sp_bind_s_nowb`) and the struct of the `offsetof` (`MVMP6num` against `MVMP6str`). Every other
   line of the 23 is identical, the comment's format string and the order of the calls included. So the body
   is shared with the bind instruction and the object struct as parameters, and the condition stays with each
   REPR's hook, where the differences table (D8) wants a reader to find it. The calls are in the C's order
   (the spesh slot is added before the instruction is inserted, the comment after the facts are set), so the
   census matches line for line (section 6). P6int does not use it: its box rewrite is one `sp_fastbox_*`
   instruction with six operands, another text.
2. **`valueAt`** and 3. **`reprDataOf`** were private to `int.zig` as `valueAt(data)` and `reprDataOf(st)`,
   each a single cast. P6num needs both and P6str the first, with their own types, so they moved to the
   shared file with the type as a parameter (`shared.valueAt(Value, data)`, `shared.reprDataOf(ReprData,
   st)`) rather than be written three times. `int.zig` passes its own two types: the generated code is the
   cast it was.
4. **`exportSymbols`** was the loop at the end of `P6int.zig`: for each `.{ name, function }` pair, check the
   function's type against translate-c's declaration of that name in the header and `@export` it, protected
   under `-Dlto`. P6num.zig and P6str.zig need the same loop over their own lists. It takes the file's name
   for the error message and the build's `lto` option. This one is not in the plan's list of what the shared
   file may gain (the box rewrite and "what Task 3 could not know"); it is here because the alternative was
   the same twelve lines in three files. **For a ruling** (section 10).

One thing went the other way: `TypeHooks.typeObjectFor` of `int.zig`, a wrapper that only forwarded to
`shared.typeObjectFor`, is gone; `int.Repr`'s declaration calls the shared function with `Hooks.newReprData`,
as `num.Repr`'s does.

**What P6int does is unchanged.** The three changes to its files replace a private helper by the shared one
with P6int's own type or list as the argument. Checked three ways: its 16 unit tests pass in all eight
configurations; the export list is the control's; and the differential's P6int program prints the control's
2,541 lines with both settings and gives the specialiser the control's 1,519 census lines, with all four
REPRs in Zig (section 6).
## 5. Step 3: the boot

Five prefixes were built at 9f4ea3b2c, one after the other (`builds-rows.tsv`; load before each 1.72, 1.23,
1.12, 1.24, 1.25; 45, 37, 37, 37 and 66 s), and each booted through the runner
(`LD_LIBRARY_PATH=<prefix>/lib nqp-m -e 'say(42)'`, load before 1.23; `boot.txt`):

| Prefix | Options | P6int | P6num | P6str | Prints |
|---|---|---|---|---|---|
| `p6-c-base` | `-Dzig-reprs=VMArray` | C | C | C | 42 |
| `p6-n-base` | default | Zig | Zig | Zig | 42 |
| `p6-u-base` | `-Dzig-reprs=VMArray,P6num` | C | Zig | C | 42 |
| `p6-v-base` | `-Dzig-reprs=VMArray,P6str` | C | C | Zig | 42 |
| `p6-w-base` | default, `-Doptimize=safe -Dstrip=false` | Zig | Zig | Zig | 42 |

Each REPR works without the other two. No Debug trace was needed: the first build that held the two (the
working tree, before the commit) booted.

## 6. Step 4: the results

### Unit tests

`zig build unit-test --summary all`, each configuration after `rm -f src/gen/config.*`, under
`MemoryMax=10G` (`unit-configs.tsv`):

| Configuration | Options | Exit | All roots | REPR root | Shim root | Time | Load before |
|---|---|---|---|---|---|---|---|
| default (all four in Zig) | | 0 | 297/309 passed (12 skipped) | 119 pass (119 total) | 13 pass | 61 s | 1.23 |
| P6num alone | `-Dzig-reprs=VMArray,P6num` | 0 | 297/309 | 119 pass | 13 pass | 60 s | 1.68 |
| P6str alone | `-Dzig-reprs=VMArray,P6str` | 0 | 297/309 | 119 pass | 13 pass | 59 s | 1.82 |
| the array alone | `-Dzig-reprs=VMArray` | 0 | 297/309 | 119 pass | 13 pass | 60 s | 1.93 |
| no REPR in Zig | `-Dzig-reprs=false` | 0 | 297/309 | 119 pass | 13 pass | 63 s | 0.77 |
| safe, default | `-Doptimize=safe -Dstrip=false` | 0 | 297/309 | 119 pass | 13 pass | 74 s | 1.69 |
| safe, P6num alone | the same with `-Dzig-reprs=VMArray,P6num` | 0 | 297/309 | 119 pass | 13 pass | 81 s | 0.75 |
| safe, P6str alone | the same with `-Dzig-reprs=VMArray,P6str` | 0 | 297/309 | 119 pass | 13 pass | 82 s | 1.78 |

The REPR root had 92 tests after Step 0 and has 119: the 14 of `p6num_test.zig` and the 13 of
`p6str_test.zig`. All roots: 270 to 297. The 12 skipped tests are the ones skipped before this task. In the
three safe configurations the test binary itself is a safe build (`compile test repr-test safe` in the logs),
so the Zig P6num and P6str the tests link run with their checks on; no log has `panic` or `reached
unreachable` in it. What the comparison with "the linked library" means differs by configuration: in the
fourth and fifth rows the library's P6num and P6str are the C files, so there every such assertion is the Zig
against the C.

### Exports

`nm -D --defined-only <prefix>/lib/libmoar.so | awk '{print $3}' | sort`: 3,037 names in each of the five
prefixes, and the five lists are the same file (`cmp` exit 0 for the head and for each scratch prefix against
the control; one checksum, `exports-cmp.txt`). `MVMP6num_initialize`, `MVMP6str_initialize`,
`MVMP6str_set_str` and `MVMP6str_get_str` are in it from the Zig files, each checked at compile time against
its declaration in the header (`shared.exportSymbols`).

### nqp's suite

CI's command (`prove -j0 -r -e ./nqp-m t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization
t/nativecall t/concurrency`) in the nqp checkout, by `p6-int-raw/nqp-suite.sh`; the probe shows each run
mapped the libmoar of its prefix (`nqp-<prefix>.probe`).

| Prefix | Exit | Files | Tests | Result | Time | Load before |
|---|---|---|---|---|---|---|
| `p6-c-base` (the control, rebuilt) | 0 | 150 | 13,746 | PASS | 17 s | 1.74 |
| `p6-n-base` (all four in Zig) | 0 | 150 | 13,746 | PASS | 17 s | 1.63 |

The per-file verdict lists are the same file (`cmp` exit 0; 150 lines, three of them `skipped` on both).

### The differentials

`tools/bench/repr/diff.sh`, three runs a side, base `p6-c-base` unless the row says otherwise. No
differential program was changed.

| Run | Head | Exit | Verdict | Time | Loads | stderr |
|---|---|---|---|---|---|---|
| `--programs=all` (`diff-all`) | `p6-n-base` | **0** | `identical` | 426 s | 1.03 to 1.42 (116 entries) | 116 files, none with a byte |
| `--programs=p6` (`diff-p6-num-alone`) | `p6-u-base` | **0** | `identical` | 232 s | 1.01 to 1.19 (64) | 64, none |
| `--programs=p6` (`diff-p6-str-alone`) | `p6-v-base` | **0** | `identical` | 233 s | 1.05 to 1.27 (64) | 64, none |
| `--programs=p6` (`diff-p6-safe`) | `p6-w-base` | **0** | `identical` | 238 s | 1.03 to 1.84 (64) | 64, none |
| `--programs=p6` (`diff-control-continuity`), base `p6-k-base` | `p6-c-base` | **0** | `identical` | 233 s | 1.02 to 1.37 (64) | 64, none |

The line counts, from `diff.sh`'s last line. `--programs=all`: `diff-nqp` 11,106, `diff-raku` 2,497, `serial`
196, `devirt` 10, `p6int` 2,541, `p6num` 528, `p6str` 195, `p6-raku` 956, `p6-serial` 106, each with the
specialiser and without it, the two settings printing the same lines; `cross-read identical`; `spesh census
identical, lines: p6int 1519 p6num 178 p6str 133 p6-raku 490`. The four `--programs=p6` runs: the five P6
programs with the same counts, the cross-read and the census identical. These are the counts of Task 3's
runs and of Step 0's.

The census is what holds the two spesh hooks: every instruction the specialiser was given for the programs'
frames, in order, with its operands and comments. It is identical with P6num alone, with P6str alone, with
all four and in the safe build, so `boxIntoNewObject` and the two calls of `lowerToDirectRead` add the spesh
slot, insert the instruction and write the comment where the C does.

`diff-control-continuity` is beyond the task: the control was rebuilt in place, so the build the earlier
records name (5d2d09091, `control-before.txt`) is gone. Task 3 showed that build equal on the P6 set to the
same options built at 91c0858e4 (`p6-k-base`); this run shows `p6-k-base` equal to the control rebuilt at
9f4ea3b2c. The rebuilt library has the size of the old one, 11,359,256 bytes (`libmoar-sizes.txt`).

### Hygiene

`zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0 at 9f4ea3b2c (`fmt.txt`). `sh -n` passes on
the six shell scripts of `p6-num-str-raw/`. `git status --short` at the driver's start showed only the
traces submodule's untracked files, `.superpowers/` and `tools/lib/MAST/Ops.rakumod` (`start.txt`). No
`MVM_malloc`, `MVM_calloc`, `MVM_realloc` or `MVM_free` call is in `src/zig/6model/reprs/P6num.zig`,
`P6str.zig` or `p6/`.

## 7. The safe installed head

`p6-w-base` is the default selection built with `-Doptimize=safe -Dstrip=false` and installed (66 s; 38 MB
of libmoar against 11 MB). It boots (`42`), and `diff.sh --programs=p6` against the control exits 0 with the
verdict and the counts above and 64 empty stderr files: the Zig P6int, P6num and P6str with their safety
checks on, the three spesh hooks included, print the control's lines and give the specialiser the control's
instructions. **No panic**, there or in the three safe unit-test configurations; nothing to sort.

Its symbol table also says what the head is made of (`zig-symbols-in-safe-head.txt`): `6model.reprs.p6.num.*`
and `6model.reprs.p6.str.*` functions and tables are in it, and none of `P6int_this_repr`, `P6num_this_repr`,
`P6str_this_repr`, `VMArray_this_repr`, the C files' tables.

What a safe build would trap on, by reading: `gcMark`'s aligned cast on an unaligned `data` (section 9: no
caller passes one), and nothing else in the two files. The value casts are unaligned (`shared.valueAt`);
`@floatCast` to a num32 does not trap on overflow or on a NaN; `@truncate` and `@bitCast` do the narrowing.

## 8. The mutation check of the Zig P6str through the differential

Whether the differential sees a Zig P6str without one of its barriers was checked as Task 2 checked the C:
`mutation/mutate.sh <plant> p6-m-base <out>` refuses to start unless `src/`, `build/` and `build.zig` are
clean, applies one plant of `plant.py` to `src/zig/6model/reprs/p6/str.zig` (the plants as diffs:
`mutation/copy_to.diff`, `mutation/deserialize.diff`), builds a head with the default options (all four in
Zig) through `p6-prefixes-raw/build.sh`, restores the file with `git checkout` whether the build worked or
not, stops if `git status --short` or `git diff --stat` still shows it, and runs `diff.sh --programs=p6`
with the control as base and the mutant as head. After each build `git status --short -- src/ build/
build.zig` and `git diff --stat` printed nothing (`mutation/restored.txt`). No mutation was committed and no
two were in the file together.

| Mutation of the Zig | Build | Boot | `diff.sh` exit | Caught by | In how many runs | Load before |
|---|---|---|---|---|---|---|
| `copyTo` stores with a plain assignment | 0, 38 s | 42 | **1** | `p6str`: `gc.barrier.copy_to.overwritten.round.1` is the first differing line (line 180), with both settings; rounds 2 and 3 and `gc.barrier.copy_to.other.type.kept` differ too | 6 of 6 head runs of `p6str`; the 24 head runs of the other four programs are equal to the control's (`mutation/copy_to-per-run.txt`) | 1.21 |
| `deserialize` stores with a plain assignment | 0, 37 s | 42 | **1** | the cross-read of `p6-serial`: the mutant reading the control's serialization prints `str.own.read`, `nqp.types.read` and `opaque.natives.read` differently (the strings read as empty; first difference at line 20), with both settings | 2 of 2 head reads; the control reads the mutant's serialization as its own, and the mutant's 30 own runs are equal to the control's (`mutation/deserialize-per-run.txt`) | 1.49 |

(`mutation/mutation.tsv`, `mutation/diff-<plant>.log`.) Both are caught, and by the same lines that caught
the same two defects in the C (`p6-differential.md` section 9, mutations (b) and (c)). The stderr files of
both runs are empty: the mutants print wrong lines, they do not die. The rows of the two builds in
`builds-rows.tsv` say `g9f4ea3b2c` because the version string is the commit's; the tree they were built from
carried the plant.
## 9. What the port keeps

Every entry of `p6-differences.md` that concerns P6num or P6str is kept, and each place in `p6/num.zig` and
`p6/str.zig` names its entry. The ones a reader would be most tempted to "fix":

P6num:

- `compose` narrows `bits` to 16 bits and stores it, replaces a C type code by its width and stores that, and
  only then checks, so a refused width stays in the REPR data beside the old spec (C1); the message is
  `"MVMP6num: Unsupported num size (%dbit)"` with the narrowed value and its sign (D11);
- `float` without `bits` leaves the width as it is, where P6int resets its own to 64 (C2);
- the long double code is `8 * sizeof(long double)`, 128 on this platform, which the check refuses (C5);
- a compose that reads no width makes the spec from whatever `bits` holds unless it is 0, so `mk_storage_spec`'s
  `default:` arm publishes a width no compose accepts, with a num64's alignment (D13);
- `deserialize_repr_data` allocates before it reads (OB36), narrows before it checks (D14), accepts the
  integer widths 1, 2, 4, 8, 16, 32 and 64 and says `"MVMP6num: Unsupported int size (%dbit)"` (C4); the C's
  `if (repr_data->bits)` before the spec is made cannot be false there (no accepted width is 0), and the Zig
  makes the spec without the test, with a comment that says so;
- every width that is not 32 is stored as 64 bits, a refused one included (D1);
- `get_storage_spec` gives the default spec for `bits` 0 and for an STable without REPR data (C6);
- the box rewrite is for exactly 64 bits and no finalizer; the unbox rewrite is for 64 bits **or 0**, with or
  without a finalizer (C8).

P6str:

- no REPR data; one storage spec; `compose` does nothing with whatever it is given;
- `gc_mark` adds the one slot, and `describe_refs` stays null though the body holds a reference (C9);
- the three stores go through the write barrier on the root they are given; the specialiser's bind is
  `sp_bind_s_nowb`, without one, because the object is new;
- the box rewrite is for every type without a finalizer and the unbox rewrite for every type (D8);
- the null string is stored, read, copied, serialized (heap index 0) and skipped by the mark like the C's NULL.

Two things are the C's in effect and not in form, as in P6int: `compose` takes the address of the string
constants where the C copies the struct, and `mk_storage_spec` gets the REPR data's signed 16-bit `bits` and
reinterprets it, where the C's parameter is `MVMuint16`.

One place is stricter than the C's types, and is recorded for a ruling (section 10): `gcMark` casts `data` to
an aligned body pointer, because the collector's worklist holds aligned slot addresses. The C has the same
requirement in effect (the collector reads and writes the slot through an `MVMCollectable **`). Its four
callers pass aligned addresses. Three pass an object's body: the Zig collector, `src/zig/gc/collect.zig`
632-633, which is the caller in the default build; the C collector, `src/gc/collect.c` 411-412, the caller
with `-Dzig-gc=false`; and the heap snapshot, `src/profiler/heapsnapshot.c` 476-477, which goes by `gc_mark`
because P6str has no `describe_refs`. The fourth, `src/6model/reprs/P6opaque.c` 126, passes a flattened
attribute at an offset its compose and its deserializer align to the spec's alignment, 8. Every other
function of P6str reads and writes the slot unaligned. (Corrected 2026-12-05, P6 family Task 5 Step 0, a
finding of this task's review: the list named `collect.c` 412 and `P6opaque.c` 126 only, and so left out
the caller the default build has. The four are every call through a `gc_mark` slot that can reach a P6str:
`grep -rnE '(->|\.)gc_mark\b' src` finds besides them the two that only test the slot in `P6opaque.c` (873,
1275), the `ops->gc_mark` of `MVMAsyncTask.c` and `MVMOSHandle.c`, which is another table, and one line in
each of two unit-test files that reads or sets the slot.)
## 10. Departures from the plan, and what wants a ruling

Departures:

1. **The order of Step 1 and Step 2.** The implementation files were drafted before the tests were written and
   compiled only after them (section 3). The tests were shown failing with the two files moved aside, which
   shows that they need the implementation, not that they were written first.
2. Two MoarVM commits for Step 0 (172aefdd6 the code, e7b45fd24 the pointer) and two for the task (9f4ea3b2c
   the code, then the pointer), so that every prefix is built at the commit it is compared at, as in Task 3.
3. Step 0, item 4: one layout test of `OpInfoHead`, in `moar.zig` beside the struct, where the task says the
   layout tests of both hooks point at the one struct (section 2).
4. The shared file gained three pieces beyond the box rewrite: `valueAt` and `reprDataOf` (from `int.zig`)
   and `exportSymbols` (from `P6int.zig`), and P6int's two files were changed to call them; the wrapper
   `TypeHooks.typeObjectFor` of `int.zig` was removed (section 4).
5. `src/zig/6model/test/p6_support.zig` is a file the plan does not list, and `p6int_test.zig` was changed
   to import its helpers from it.
6. Both single-REPR selections were run as safe unit-test builds, where the plan asks for one.
7. The control was compared across its rebuild (section 6), a run the task does not ask for, with Task 3's
   `p6-k-base` as the other side before that prefix was removed.
8. The safe installed head is a scratch prefix, `p6-w-base`, as the task says, not the `p6-s-base` of the
   plan's table; it is removed, and Task 5 builds its own.
9. The first two rounds of the planted runs are not the ones reported (section 3): their tests failed for a
   weaker reason than they should, and three of their builds started with the load at or just over 2.0.
10. `p6str_test.zig`'s serialization test gives its writers a heap that already holds the strings; the
    serializer's path for a string it has not seen is not reached by a unit test (the differential's
    serialization programs reach it).

For a ruling:

- **`exportSymbols`, `valueAt`, `reprDataOf` in the shared file** (departure 4). They change the text of
  P6int's files and nothing P6int does; the alternative was three copies of each. If the controller wants
  P6int's files as Task 3 left them, the three pieces go back and P6num.zig and P6str.zig carry their own
  export loops.
- **`gcMark`'s aligned cast** (section 9). The collector cannot take an unaligned slot, in C or in Zig, and
  no caller passes one. Whether to keep the cast in the REPR or to give `moar.worklistAdd` a form that takes
  the address as it comes is a question about the collector's interface, not about P6str. (Corrected
  2026-12-05, Task 5 Step 0: a sentence here called the cast "the one place where the Zig asserts an
  alignment in a safe build". It is not: `moar.worklistAdd` (`src/zig/moar.zig` 176-177) casts the slot's
  address with `@alignCast` itself, so the assertion is made there whatever `gcMark` does, and
  `shared.reprDataOf` (`p6/shared.zig` 69-70), `gcFreeReprData` (182) and `storageSpecGetter` (202) assert
  the alignment of `st->REPR_data`. The cast in `gcMark` is the one place where a P6 function asserts the
  alignment of its `data` pointer.)
- **The dead test in P6num's deserializer** (section 9): the Zig makes the storage spec without the C's `if
  (repr_data->bits)`, which no accepted width can fail. Said in a comment; if the controller wants the C's
  form kept as written, it is one line.
- **The control of the earlier records no longer exists on disk**: `p6-c-base` was rebuilt in place at
  9f4ea3b2c, as the task says. The records of Tasks 2 and 3 name the build at 5d2d09091.
- OB35's ruling stands and is written into both records (section 2). No open-bug entry was added by this
  task.
## 11. The prefixes at the end

Under `.superpowers/p6/`:

| Prefix | Options | Built at |
|---|---|---|
| `b-zz-base`, `b-zz-orcl`, `b-cc-base`, `b-cc-orcl` | Task 1's four | 41a4d2b3d |
| `p6-c-base` | `-Dzig-reprs=VMArray` (the control) | **9f4ea3b2c** (rebuilt by this task) |
| `p6-i-base` | `-Dzig-reprs=VMArray,P6int` | 172aefdd6 (rebuilt by Step 0) |
| `p6-n-base` | default (the family's head) | 9f4ea3b2c |
| `runner` | the runner | unchanged |

Removed (`prefixes-removed.txt` has each one's size, options and commit): this task's scratch prefixes
`p6-u-base`, `p6-v-base`, `p6-w-base` and `p6-m-base`, and Task 3's two, after looking at what they were:
`p6-k-base` (the control's options built at 91c0858e4, 16 MB, used once more by this task for the continuity
run) and `p6-j-base` (the safe build with the Zig P6int at 91c0858e4, 42 MB).
