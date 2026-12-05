# P6int in Zig (P6 family campaign, Task 3)

```
Date:      2026-12-05
Campaign:  P6 family in Zig, Task 3 (plan traces/llm/plans/2026-12-04-zig-p6-family-reprs.md; spec
           traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md, section 5)
Commits:   MoarVM 867f791a2 (Step 0: five review findings in the test tooling; its record is
           p6-differential.md section 11), MoarVM 91c0858e4 (the port: code, tests, build wiring). Every run
           below is of 91c0858e4 unless it says otherwise.
Head:      .superpowers/p6/p6-i-base (-Dzig-reprs=VMArray,P6int, built at 91c0858e4): VMArray and P6int are
           the Zig files, P6num and P6str the C files
Control:   .superpowers/p6/p6-c-base (-Dzig-reprs=VMArray, built at 5d2d09091): P6int is the C file. Section
           8 compares it with the same options built at 91c0858e4 (p6-k-base).
Runner:    .superpowers/p6/runner (nqp-m; /tmp/claude-1000/tune-zig-prefix links to it), the checkout's
           rakudo-m
Raw:       traces/llm/bench/p6-int-raw/ (the drivers step4.sh, unit-configs.sh, nqp-suite.sh, extra.sh and
           what they wrote)
```

The result in one paragraph. The Zig P6int passes everything Step 4 asks for: the unit tests in the eight
configurations (92 tests in the REPR root each, no panic in the four safe ones), the same 3,037 exports, nqp's
suite (150 files, 13,746 tests, the control's verdict for every file), and both differentials with exit 0: the
P6 set prints the control's lines with and without the specialiser and gives the specialiser the control's
instructions (the census, 1,519 lines for the P6int program, is identical), and the serializations read each
other. `repr.zig`, the headers and the library's C files did not change. One trap was met in a safe test
build, in test-only C, and sorted as undefined behaviour of a C macro (section 7, OB35).

## 1. What was run, what was read, what was not done

Run, at 91c0858e4, by `p6-int-raw/step4.sh` (one row per step in `steps.tsv`, all exit 0):

- the build of `p6-i-base` and of `p6-k-base` (`build.txt`), the boot check (`boot.txt`), the export lists
  (`exports-cmp.txt`);
- `zig build unit-test --summary all` in eight configurations (`unit-configs.tsv`, `unit-<name>.log`);
- nqp's suite on the control and on the head (`nqp-suite.tsv`, `nqp-<prefix>.out`, `.list`, `.probe`);
- `diff.sh --programs=p6` and `--programs=vmarray`, base `p6-c-base`, head `p6-i-base` (`diff-p6.log`,
  `diff-vmarray.log`, and per run the loads, the libmoar each side mapped and the checksum of every output).

Run by `p6-int-raw/extra.sh`, beyond the plan (section 8): the P6 differential of the control against the
control's options built at this commit, and of the control against an installed safe build with the Zig P6int.

Run on the working tree before the commit, kept as development evidence: the unit tests failing to compile
before the implementation existed (`unit-step1-failing.log`), their first pass with the C P6int linked
(`unit-first-pass-against-c.log`), a planted wrong width table (`unit-planted-width.log`), and the trap of
section 7 (`unit-safe-probe-trap.log`).

Read, not run: the C against the Zig, function by function, while porting; the disassembly of the four
exported functions in both builds (`exports-disassembly.txt`).

Not done:

- The specializer hook has no unit test: it needs a spesh graph. It is held by the differential's census,
  instruction for instruction (64-bit types with cache slot 0, cache slot 1 and outside the cache, both
  signednesses; 32, 16 and 8 bits; 4, 2 and 1 bits; a type a failed compose left; a type with a finalizer),
  and section 8 has the same census from a safe build.
- Paths that throw have no unit test (a throw longjmps out of the test); the differential's `compose.*` and
  `serial.*` cases hold the two messages.
- No benchmark, no spectest, no crc-getter run, no oracle run: Task 5.
- OB36 (below) was found by reading and not reproduced.
- Rakudo's own test suite was not run; the Raku differential program (`p6-diff.raku`, 956 lines) and the
  VMArray set's Raku program ran on the head.

## 2. Step 1: the tests, and that they failed first

`src/zig/6model/test/p6int_test.zig` grew from Step 0's one test (108 lines) to 15 tests (910 lines). Run
before `src/zig/6model/reprs/p6/` existed, `zig build unit-test --summary all` failed to compile for that
reason and no other (`unit-step1-failing.log`, load 0.12):

```
src/zig/6model/reprs/p6/int.zig:1:1: error: unable to load "int.zig": FileNotFound
src/zig/6model/reprs/p6/shared.zig:1:1: error: unable to load "shared.zig": FileNotFound
Build Summary: 90/93 steps succeeded (1 failed); 177/189 tests passed (12 skipped)
```

How the tests are built. Types are made and composed by the linked library, whose P6int is the C file or the
Zig one depending on `-Dzig-reprs`. The Zig functions are called directly on those types, and each result is
held to a model written out in the test (`storedBytes`: 8, 4, 2 bytes for 64, 32, 16 bits and one byte for
every other width; the truncation; the two extensions) and to the linked library's function on a twin. In the
configurations whose P6int is C (`-Dzig-reprs=VMArray`, `=false`) that is the C against the Zig, case by case.

| Test | What it holds |
|---|---|
| the table built from the Zig functions dumps as the recorded C table | `repr.Ops` over the declaration (as `P6int.zig` writes it, with the testing allocator) against `p6int_vtable_c.tsv`; the allocate slot is `MVM_gc_allocate_object` |
| translate-c's P6int structs have the C compiler's layout | sizes of body, object and REPR data, the offset of `body.value` and of the REPR data's three fields, the alignment of each stored width, against `layout_probe.c` |
| OpInfoHead mirrors the opcode and name fields of MVMOpInfo | the mirror's two offsets and sizes; `decont_u`'s opcode and name read through it |
| set and get of every width and signedness, on a box and inside another object's body | `bits` 1, 2, 4, 8, 16, 32, 64, signed and unsigned types, 26 values (each width's signed and unsigned minimum and maximum, one past each, -1, 2**63, 2**64 - 2, two patterns), `set_int` and `set_uint`, then the four reads: on a box, and on a window at offsets 8, 7, 9 and 3 of a 24-byte buffer filled with a marker, where only the width's bytes may change and a read may take only them |
| a width the REPR data holds after a failed compose is stored as one byte | `bits` 3, 128, 0, -9, -32768, 63, 65, 31, 33, 15, 17 put in the REPR data by hand (D1, D4) |
| copy_to copies the width's bytes and no other | box to box, and window to window at the 16 pairs of offsets |
| get_storage_spec: a composed type's own spec, and the default for bits 0 and for no REPR data | the pointer into the REPR data and its values per width and signedness; the default for `bits` 0 and for an STable with NULL REPR data (C6) |
| compose leaves the REPR data the library's compose leaves | ten sequences of composes on a type and its twin: every legal width, the eight C type codes, values legal only after the narrowing (65536 + 16; 65535, the char code), `integer` without `bits`, no `integer` key, a null under it, a null for the hash, the sticky and narrowed `unsigned` |
| compose after a failed compose makes the spec from the width that was left | D13, with 3, 128, -9 and 0 left in the REPR data |
| MVMP6int_is_unsigned answers with the 16 bits the REPR data holds | Step 0's test, now also on the Zig function called directly |
| REPR data is allocated and freed through the REPR's allocator | create and destroy, `gc_free_repr_data` with and without data, under `std.testing.allocator` |
| type_object_for makes a 64-bit signed type that the VM boxes, composes and reads through the table | a type whose REPR is the test's table: STable fields, REPR data, then `MVM_repr_box_int`, `get_int`, `get_uint`, `MVM_repr_compose`, `box_uint`, `clone` through it; with and without a meta-object; its REPR data comes from the testing allocator |
| deserializeStableSize sets the size of an MVMP6int | `st->size` |
| a box is serialized as the library serializes it and read back into the width | the bytes written (against the library's and against `MVM_serialization_write_int` of the model), then read into a box and into a window |
| REPR data is serialized as the library serializes it and deserialized into the same data | the bytes, then `deserialize_repr_data` into an STable without data, under the testing allocator; `unsigned` absent, 1, 256, -1 |

That the tests can fail: with `storage`'s 16-bit row taken out of the exact rows (16 bits stored as 8), six of
them fail, the first with `bits => 16, unsigned => false, value 0x0` (`unit-planted-width.log`:
`run test repr-test 86 pass, 6 fail (92 total)`; `-Dzig-reprs=VMArray`, load 0.22; the plant was taken out and
the file compared with its copy).

`repr_ops_test.zig` (plan: "P6int's half compares against `p6int_vtable_c.tsv`"): the paper declaration of
P6int is compared with the recorded dump, and its allocate slot with `MVM_gc_allocate_object` itself. One
more change there, not in the plan: the test "a C REPR that uses the default macros dumps every such slot as
default" took its C table from `MVMP6int_initialize`; with a Zig P6int that table is built by `repr.Ops` from
the very list the test is there to check, so the test now takes P6bigint's table, a REPR that stays C (its
`box_funcs` have five own functions, the list in the test says so).

`layout_probe.c` (test-only): seven P6int probes, the alignment probe, and the offset and size of
`MVMOpInfo.name`.

## 3. Step 2: what was built

| File | Lines | What it is |
|---|---|---|
| `src/zig/6model/reprs/P6int.zig` | 113 | the allocator (`moar.mvm_allocator`), the declaration `repr.Ops` reads, the table, the four exports checked against translate-c's externs |
| `src/zig/6model/reprs/p6/int.zig` | 540 | P6int's functions |
| `src/zig/6model/reprs/p6/shared.zig` | 354 | what the three REPRs share |
| `src/zig/6model/test/p6int_test.zig` | 910 | the tests (108 of them Step 0's) |
| `src/zig/test/layout_probe.c` | +27 | probes |
| `src/zig/6model/test/repr_ops_test.zig` | +18 -11 | as above |
| `build/sources.list`, `src/zig/root.zig` | +1 each | the `[zig-reprs]` line and the import |

1,007 lines of Zig for 396 of C (`P6int.c` 355, `P6int.h` 41, which stays); about half of the Zig is doc
comment. `src/6model/reprs/P6int.c` stays in the tree for `-Dzig-reprs=VMArray` and `=false`.

The shape, in `p6/int.zig`:

- `stored_widths`: four rows, `{ bits, signed member, unsigned member }` for 64, 32, 16 and 8 bits. A comptime
  block checks each member's width and signedness against the header's union and that the union has no other
  member. `storage = { exact: the first three rows, otherwise: the 8-bit row }`.
- `shared.byWidth(Result, storage, bits, arm, args)`: the one generated switch. `storeArm`, `loadArm`,
  `copyArm` and `alignArm` are the bodies. `setter(.signed)`/`setter(.unsigned)` and `getter(...)` generate
  the four box functions; `copyTo`; `makeStorageSpec`.
- `compose`: the C's order, with `shared.bitsOfCTypeCode` over a table of the eight C type codes and
  `shared.isOneOf(&shared.integer_widths, ...)` for the check. Narrowing before the check, the store before
  the check, the reset to 64, the sticky `unsigned`, the spec made from whatever is left unless it is 0.
- `spesh`: an opcode switch with four arms into `boxRewrite(signedness)` (one body, `box_i` and `box_u`) and
  `unboxRewrite(signedness)` (one body, the four unbox ops), which calls `shared.lowerToDirectRead`. The
  `sp_get_*` instruction and the union member of a row have the same suffix, so the row names both.
- `TypeHooks(Source)`: `typeObjectFor`, `deserializeReprData`, `gcFreeReprData` over the allocator.

The exported functions compile to the C's instructions: `exports-disassembly.txt` has `MVMP6int_set_int`,
`_get_int`, `_is_unsigned` and `_initialize` from both libraries; they differ in one operand, the address
of the table that `_initialize` returns. Text of `libmoar.so`: 10,210,580 bytes in the control, 10,211,196 in
the head (`size`).

### The shared pieces, and what P6num and P6str will pass

| Piece in `p6/shared.zig` | P6int passes | P6num will pass | P6str will pass |
|---|---|---|---|
| `typeObjectFor(table, Instance, new_repr_data)` | its table, `c.MVMP6int`, its `newReprData` | its table, `c.MVMP6num`, its `newReprData` | its table, `c.MVMP6str`, `null` (no REPR data) |
| `deserializeStableSize(Instance)` | `c.MVMP6int` | `c.MVMP6num` | `c.MVMP6str` |
| `ReprDataStore(Source, Data)`: `create`, `destroy`, `gcFreeReprData` | its allocator, `c.MVMP6intREPRData` | its allocator, `c.MVMP6numREPRData` | not used |
| `storageSpecGetter(Data, default_spec)` | `c.MVMP6intREPRData`, its default | `c.MVMP6numREPRData`, its default | not used (one static spec) |
| `byWidth(Result, stored, bits, arm, args)` | 64, 32, 16 exact, otherwise 8 bits | 32 exact, otherwise 64 bits | not used |
| `bitsOfCTypeCode(codes, bits)` | the eight integer codes | the three num codes | not used |
| `isOneOf(list, bits)`, `integer_widths` | `compose`, `deserialize_repr_data` | `deserialize_repr_data` (C4); `compose` with its own list (32, 64) | not used |
| `boxDeserializer(read, set)`, `boxSerializer(write, get)` | the int reader and writer, the signed setter and getter | the num reader and writer, `set_num`, `get_num` | not used (it assigns through the write barrier itself) |
| `lowerToDirectRead(Instance, ..., op)` | `c.MVMP6int`, the width's `sp_get_*` | `c.MVMP6num`, `sp_get_n` | `c.MVMP6str`, `sp_get_s` |
| `valueOffset(Instance)`, `opcodeOf`, `opNameOf`, `OpInfoHead` | in its spesh hook | the same | the same |

Beyond the list of spec 5.4 (the type-object constructor, the unbox rewrite, `deserialize_stable_size`, the
REPR data's allocate and free): `storageSpecGetter`, `byWidth`, `bitsOfCTypeCode`, `isOneOf` and the two box
serializer builders are shared because P6num's C has the same text up to a type or a constant, and Task 4
would otherwise copy them. Not shared, because the C differs: `compose`, `mk_storage_spec`,
`deserialize_repr_data`, the box rewrite. Task 4 adds the box rewrite of P6num and P6str.

Pointers. `data` is cast to an unaligned union pointer and only the member of the width is read or written.
The REPR data is read without a NULL test, as the C reads it, except in `get_storage_spec`, whose C tests it;
`root` and the meta-object are never dereferenced. The op info is unwrapped with `moar.nullDeref`, as the
array's hook does.

`repr.zig` needed nothing.

## 4. Step 3: the boot

`p6-i-base` built at 91c0858e4 in 47 s (load before 0.58; `build.txt`: `This is MoarVM version
2026.11-429-g91c0858e4 built with JIT support`). The first thing run on it:
`LD_LIBRARY_PATH=<p6-i-base>/lib <runner>/bin/nqp-m -e 'say(42)'` printed `42`, exit 0 (`boot.txt`, load
before 1.16). No crash was met at any point, so no Debug build was made.

## 5. Step 4: the results

### Unit tests

`zig build unit-test --summary all` with the options of each row (`unit-configs.sh`; before each, the load
under 2.0 and `src/gen/config.*` removed; `unit-configs.tsv`):

| Configuration | Options | Exit | REPR root (`repr-test`) | All roots | Seconds | Load before |
|---|---|---|---|---|---|---|
| default | (none) | 0 | 92 pass (92 total) | 269/281 passed, 12 skipped | 59 | 1.16 |
| VMArray and P6int | `-Dzig-reprs=VMArray,P6int` | 0 | cached | cached | 0 | 0.73 |
| VMArray | `-Dzig-reprs=VMArray` | 0 | 92 pass (92 total) | 269/281 passed, 12 skipped | 60 | 0.73 |
| no Zig REPR | `-Dzig-reprs=false` | 0 | 92 pass (92 total) | 269/281 passed, 12 skipped | 61 | 1.60 |
| safe, default | `-Doptimize=safe -Dstrip=false` | 0 | 92 pass (92 total) | 269/281 passed, 12 skipped | 90 | 1.97 |
| safe, VMArray and P6int | `-Doptimize=safe -Dstrip=false -Dzig-reprs=VMArray,P6int` | 0 | cached | cached | 0 | 1.11 |
| safe, VMArray | `-Doptimize=safe -Dstrip=false -Dzig-reprs=VMArray` | 0 | 92 pass (92 total) | 269/281 passed, 12 skipped | 81 | 1.11 |
| safe, no Zig REPR | `-Doptimize=safe -Dstrip=false -Dzig-reprs=false` | 0 | 92 pass (92 total) | 269/281 passed, 12 skipped | 81 | 1.63 |

"cached": the default selection is every `[zig-reprs]` line, which at this commit is VMArray and P6int, so the
second and sixth rows build the first and fifth rows' binaries and zig reports their steps as cached without
running them again (`unit-vmarray-p6int.log`: `Build Summary: 93/93 steps succeeded`, `run test repr-test
cached`). They have no count of their own. The 12 skipped tests are in the hash and collector roots and were
skipped before. Before this task the REPR root had 78 tests (Step 0), before Step 0 77.

No test panicked in the four safe configurations at this commit. One trap was met on the way: section 7.

### Exports

`nm -D --defined-only <P>/lib/libmoar.so | awk '{print $3}' | sort`: 3,037 names in `p6-c-base`, 3,037 in
`p6-i-base`, `cmp` of the two lists exit 0 (`exports-cmp.txt`).

### nqp's suite

CI's command (nqp's `azure-pipelines.yml`), in the nqp checkout through `./nqp-m`, the side chosen by
`LD_LIBRARY_PATH` and checked by a probe of `/proc/self/maps` (`nqp-suite.sh`):
`prove -j0 -r -e ./nqp-m t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization t/nativecall
t/concurrency`.

| Prefix | Exit | Result | Seconds | Load before |
|---|---|---|---|---|
| `p6-c-base` | 0 | `Files=150, Tests=13746`, `Result: PASS` | 17 | 1.89 |
| `p6-i-base` | 0 | `Files=150, Tests=13746`, `Result: PASS` | 17 | 1.63 |

The per-file verdict lists of the two are identical (`cmp nqp-p6-c-base.list nqp-p6-i-base.list`): 147 ok, 3
skipped (`t/hll/02-modules.t`, `03-exports.t`, `04-import.t`, skipped by their own text).

### The differentials

| Command | Exit | Its last line | Time | Loads |
|---|---|---|---|---|
| `diff.sh --programs=p6 --base=p6-c-base --head=p6-i-base --out=.superpowers/p6/t3/diff-p6` | 0 | `identical (3 runs a side; lines: p6int/spesh 2541 p6int/nospesh 2541 p6num/spesh 528 p6num/nospesh 528 p6str/spesh 195 p6str/nospesh 195 p6-raku/spesh 956 p6-raku/nospesh 956 p6-serial/spesh 106 p6-serial/nospesh 106; cross-read identical; spesh census identical, lines: p6int 1519 p6num 178 p6str 133 p6-raku 490; the two settings print the same lines)` | 233 s | 0.98 to 1.41 (64 entries) |
| `diff.sh --programs=vmarray --base=p6-c-base --head=p6-i-base --out=.superpowers/p6/t3/diff-vmarray` | 0 | `identical (3 runs a side; lines: diff-nqp/spesh 11106 diff-nqp/nospesh 11106 diff-raku/spesh 2497 diff-raku/nospesh 2497 serial/spesh 196 serial/nospesh 196 devirt/spesh 10 devirt/nospesh 10; cross-read identical)` | 192 s | 0.99 to 1.09 (52 entries) |

The first try of each was this run; no differential program was changed after Step 0 and no line differed at
any point. Each side mapped the libmoar under its own prefix (`diff-p6-libmoar.log`,
`diff-vmarray-libmoar.log`). `diff.sh` did not refuse the pair, which it does for two builds that are one
library (Step 0, N5): the two differ. The 92 outputs, censuses and cross-read expectations of the P6 run have
ten checksums (`diff-p6-sha256.txt`), and they are the ten of the control's own run
(`p6-differential-raw/diff-p6-sha256.txt`): the head's files are the control's recorded files byte for byte.
`--out` holds no specialiser log after the run.

### Hygiene

`zig fmt --check src/zig build.zig build/zig tools/zig`: clean. `sh -n` on the four drivers in
`p6-int-raw/`: clean.

## 6. What the port keeps

Every entry of `p6-differences.md` that concerns P6int is kept and each place in `p6/int.zig` names its
entry. The ones a reader would be most tempted to "fix":

- a width that is not 64, 32 or 16 is stored as one byte, 1, 2 and 4 bits included, and so is a width a
  failed compose left (D1, D4); the unbox rewrite, unlike the box functions, goes by the exact width, so 8
  bits is rewritten and 4, 2 and 1 are not (D8);
- `compose` narrows `bits` to 16 bits and stores it, replaces a C type code and stores that, and only then
  checks (C1); `integer` without `bits` resets the width to 64 (C2); `unsigned` is sticky (D3), 16 bits in
  the REPR data and 8 in the spec (C3); a compose without the key after a failed one makes the spec from the
  refused width (D13);
- `deserialize_repr_data` narrows before it checks and accepts no C type code (D14, D7);
- the signed functions sign-extend an unsigned type's value, and `serialize` writes that (D2);
- the sixth operand of the box rewrite is written for `sp_fastbox_i` too, as the C writes it (-1).

Two things are the C's in effect and not in form: `compose` takes the address of the string constants where
the C copies the struct, and `mk_storage_spec`'s two 16-bit parameters are passed as the REPR data's signed
fields and converted inside (`bits` reinterpreted, `is_unsigned` truncated to 8 bits, the boxed primitive by
the 16 bits being non-zero), which is what the C's conversions do.

## 7. The safe-mode trap, sorted

Met once, on the working tree before the commit (`unit-safe-probe-trap.log`; all four safe configurations, so
also with the C P6int linked):

```
error: 'test.p6int_test.test.translate-c's P6int structs have the C compiler's layout' terminated with signal ABRT
       src/zig/test/layout_probe.c:54: ... Undefined Behavior Sanitizer: Alignment, null, or object-size error
       size_t moar_probe_alignof_int(int bits) {
```

Sorting (spec 7 item 7): not the port, and not a Zig type stricter than the C. It is the third kind,
undefined behaviour in the C, and the C is a macro of `moar.h` that the new test-only probe used.
`ALIGNOF(t)` is `__alignof__(t)` only `#if HAVE_ALIGNOF`, which nothing defines, in this build or upstream; on
GCC and Clang it is therefore `((char *)(&((struct { char c; t _h; } *)0)->_h) - (char *)0)`, arithmetic on a
null pointer. A safe test build compiles the test module's C with the sanitizer and trapped there. The
library's C is compiled without it, so none of the macro's 36 uses there (`mk_storage_spec` among them) traps
in any build.
Recorded as OB35 in `cfix-open-bugs.md`. The probe now measures the same padding with `offsetof`; the Zig
uses `@alignOf`, and the test compares the two. Nothing in the library changed for it.

No panic was met in Zig code.

## 8. Two checks beyond the plan

`p6-int-raw/extra.sh`, at 91c0858e4 (`extra-steps.tsv`):

| Step | Exit | Result | Time | Loads |
|---|---|---|---|---|
| `diff.sh --programs=p6 --base=p6-c-base --head=p6-k-base` (the control's options, built at this commit) | 0 | `identical`, the line counts of section 5 | 234 s | 0.72 to 1.17 (64 entries) |
| build of `p6-j-base`: `-Dzig-reprs=VMArray,P6int -Doptimize=safe -Dstrip=false` | 0 | `2026.11-429-g91c0858e4`, 49 s | | 1.06 before |
| boot of `p6-j-base`: `nqp-m -e 'say(42)'` | 0 | `42` | | 1.02 before |
| `diff.sh --programs=p6 --base=p6-c-base --head=p6-j-base` (the safe build as head) | 0 | `identical`, the line counts of section 5 | 237 s | 1.00 to 1.23 (64 entries) |

Both runs have the control's ten checksums and no others (`diff-control-at-commit-sha256.txt`,
`diff-safe-head-sha256.txt`). The safe library is a different build: text 10,628,822 bytes against the
head's 10,211,196, 38 symbols with "panic" in the name (it is not stripped; the head is, so it has no symbol
table to count in), the same 3,037 exports, and none of its 64 runs wrote to stderr (`safe-prefix.txt`). So the Zig P6int with its checks on ran the five programs,
the Raku one included, with and without the specialiser, without a panic: the box functions on boxes and on
attributes inside P6opaque bodies, `compose` with every key shape the programs have, both serialization
directions and the specializer hook.

Why the first. The plan wants each prefix built at the commit compared, and the control was built three
commits earlier. `control-at-commit.txt` compares that control with its options built at 91c0858e4
(`p6-k-base`): the same file size (11,359,256 bytes), the same size for each of the 27 sections, the same
3,037 exports, and the same strings but for the prefix path (five times) and the version string. The two
files still differ in 182,427 bytes, because the version string sorts elsewhere in the string table and every
reference past it moves; so the bytes cannot show that the two are one library, and the differential was run
on the pair instead.

## 9. Departures from the plan, and what wants a ruling

Departures:

1. Two MoarVM commits for the task, not one: 91c0858e4 has the code, so that `p6-i-base` is built at the
   commit it is compared at, and the commit after it carries this record's pointer.
2. `repr_ops_test.zig`: the default-macro test moved from P6int's table to P6bigint's (section 2).
3. More is shared than spec 5.4 lists (section 3), for the reason the task gives: a function Task 4 would
   have to copy is a defect.
4. `p6/shared.zig` has its own mirror of `MVMOpInfo`'s head (`opcode` and `name`); `vmarray/spesh.zig` has
   one of `opcode` alone. The array's files were not touched.
5. The test file declares the REPR a second time (`TestP6int`, over the testing allocator), because the
   declaration of `P6int.zig` sits beside the exports and cannot be linked into the test root. The shipped
   table is the one the test "the linked library's P6int, P6num and P6str tables have the C tables' shape" of
   `repr_ops_test.zig` dumps in the configurations that select P6int.
6. The second and sixth unit-test configurations are reported by zig as cached (section 5).
7. Two open-bug entries were added, OB35 and OB36.
8. Section 8's two runs, and two scratch prefixes for them (`p6-k-base`, `p6-j-base`; rows in
   `builds-rows.tsv`), are not in the plan.

For a ruling:

- OB35 (`ALIGNOF` on a null pointer; `HAVE_ALIGNOF` defined nowhere): whether the port's `build.zig` should
  define `HAVE_ALIGNOF`, which would change every C file's `ALIGNOF` to `__alignof__`, or leave it for the
  upstream fix. Corrected 2026-12-05 (Task 4 Step 0, the review of this task): this line said `__alignof__`
  gives "the same values". On x86-64 it does; on 32-bit x86 it does not: `__alignof__(int64_t)` and
  `__alignof__(double)` are 8 there (the preferred alignment), while the padding the macro measures today,
  `offsetof` and Zig's `@alignOf` are 4. **Ruled by the controller: the port does not define it;** an
  upstream fix should use `_Alignof` or `offsetof`, which keep today's values. Added 2026-12-05 (Task 5
  Step 0, a finding of Task 4's review): of those two, **`offsetof` is the form that holds on every
  compiler**. On 32-bit x86, GCC before the fix of PR c/52023 (in GCC's `gcc/c/ChangeLog` under 2013-12-04,
  so first released in GCC 4.9.0) gave 8 for C's `_Alignof (double)`; GCC 8's release notes record the same
  correction for C++'s `alignof`. That `long long` behaved as `double` did there is expected from the ABI
  and was not confirmed by a source read; the bug's own page could not be fetched. The sources and what
  was not checked are in OB35 (`cfix-open-bugs.md`).
- OB36 (the REPR data leaks when a read throws in `deserialize_repr_data`; kept in the port): read only.
- The two mirrors of `MVMOpInfo`'s head: one shared home (in `moar.zig`, say) would mean touching the array's
  hook.
