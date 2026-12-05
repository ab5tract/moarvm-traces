# P6num and P6str in Zig (P6 family campaign, Task 4)

This file starts with Step 0, which closes four minor findings of the review of Task 3 (the P6int port,
`p6-int.md`) before any P6num or P6str code exists. The record of the two ports follows it.

## Step 0. Four minor findings of the P6int port's review

```
Date:      2026-12-05
Commit:    MoarVM 172aefdd6 "Close three code findings of the P6int port's review" (items 1, 3 and 4);
           item 2 is a correction of two records, in this traces commit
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
below, on a tree that contains Step 0.
