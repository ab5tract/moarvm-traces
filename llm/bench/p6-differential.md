# P6int, P6num, P6str: what the C REPRs print (the differential's control)

```
Date:      2026-12-04
Campaign:  P6 family in Zig, Task 2 Steps 1-5 and 7 (plan traces/llm/plans/2026-12-04-zig-p6-family-reprs.md;
           spec traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md, sections 5.3 and 7)
Programs:  tools/bench/repr/p6int-diff.nqp, p6num-diff.nqp, p6str-diff.nqp, p6-diff.raku, p6-serial.nqp;
           runner tools/bench/repr/diff.sh --programs=p6
Control:   .superpowers/p6/p6-c-base (-Dzig-reprs=VMArray, built at MoarVM 5d2d09091; the commits since
           change records and the traces pointer only): P6int, P6num and P6str are the C files
Runner:    .superpowers/p6/runner (nqp-m), the checkout's rakudo-m with -I<rakudo>/lib
Raw:       traces/llm/bench/p6-differential-raw/
```

This is the record of how the three C REPRs behave before any Zig REPR exists. Task 5 runs the same programs
on a build with the Zig REPRs and compares line by line against the outputs kept here.

## 1. What was measured, what was read, what was not done

Measured (a file in the raw directory holds it):

- The five programs on the control, three runs a side, with the specialiser (`MVM_SPESH_BLOCKING=1`) and
  without (`MVM_SPESH_DISABLE=1`), and the cross-read of the serialization: `diff.sh --programs=p6` with the
  control on both sides, exit 0 (`diff-p6.log`, `diff-p6-load.log`, `diff-p6-libmoar.log`,
  `diff-p6-sha256.txt`; one output per program in `<program>.out`).
- The VMArray set through the changed `diff.sh` on the same control, exit 0 (`diff-vmarray.log` and its
  two logs and checksums).
- The spesh rewrites the programs reach (`spesh-census-<program>.txt`, made by `spesh-census.sh`).
- The dumps of the three C tables (`unit-record-*.log`, `unit-final.log`).

Read only (the C text, no run shows it): marked "read" in the coverage table of section 5 and in
`p6-differences.md`.

Not done:

- No spectest, no `make test` of nqp or Rakudo: Task 2 changes no library code (the controller's decision).
- No safe build and no debug build was run.
- No Zig REPR code exists; nothing here is a comparison of two implementations. Both sides of every run
  are the control.
- The programs were not run with the JIT off or with `MVM_SPESH_NODELAY`; the two settings are the runner's.
- The heap snapshot (`describe_refs`), the debug server and native calls with integer arguments were not
  driven (section 5, gaps).

## 2. The programs

Every line is `<case name>: <result>`; a caught exception prints `<case name>: DIED <message>`. Nothing
printed varies from run to run. With the specialiser and without it each program prints the same bytes
(in `diff-p6-sha256.txt` the twelve run files of a program, both settings, have one checksum).

| Program | Output | Lines | Lines with `DIED` | What it drives |
|---|---|---|---|---|
| `p6int-diff.nqp` | `p6int.out` | 2,521 | 131 | `compose.*` 304, `spec.*` 38, `value.*` 1,404 (37 values boxed with `box_i` and `box_u` into 18 types, read four ways, and the four reads of each type object), `kind.*` 18, `intcache.*` 44, `isint.*` 12, `clone.*` 36, `opaque.*` 635, `loop.*` 29 |
| `p6num-diff.nqp` | `p6num.out` | 524 | 58 | `compose.*`, `spec.*`, `value.*` (30 values into 6 types), `kind.*`, `isnum.*`, `clone.*`, `opaque.*`, `loop.*` |
| `p6str-diff.nqp` | `p6str.out` | 185 | 25 | `compose.*`, `spec.*`, `value.*` (13 strings into 4 types), `kind.*`, `isstr.*`, `clone.*`, `opaque.*`, `gc.*`, `loop.*` |
| `p6-diff.raku` | `p6-raku.out` | 933 | 44 | `type.*` 54, `cstruct.*` 391, `ref.*` 414, `atomic.*` 17, `box.*` 29, `loop.*` 27 |
| `p6-serial.nqp` | `p6-serial.out` | 100 | 6 | 33 cases, three lines each (`.blob`, `.strings`, `.roundtrip`), and `done: 33` |
| `p6-serial.nqp --read=FILE` | `p6-serial-read.out` | 34 | 6 | the same 33 cases read from another run's blobs (`.read`), and `done: 33` |

The Review Focus of the plan, by item:

1. *A native value inside another object's body*: `opaque.*` in the three nqp programs (a P6opaque class
   with the attributes between attributes of other kinds; after every bind the whole object is printed, so a
   neighbour that changes shows), `cstruct.*` in the Raku program (guard bytes between the members),
   `opaque.natives` in `p6-serial.nqp`.
2. *Values at the edge of a width*: `value.*` and `opaque.<attribute>.*` (integers: each width's minimum and
   maximum, one below and above, -1, 2**63 as `i64min` read unsigned, 2**64 - 1 as `minus1` read unsigned;
   nums: NaN with payloads, signalling NaN, negative zero, the infinities, the largest num32 and its
   neighbours, the smallest num32 and its half, 2**24 + 1).
3. *A type composed in an unusual way*: `compose.*` (section 5 names the cases).
4. *A string box across generations*: `gc.*` in `p6str-diff.nqp`.
5. *A type that comes from a precompiled file*: `p6-serial.nqp`, same process (`.roundtrip`) and another
   process (`.read`), including the widths only a failed compose can leave.

## 3. The control runs

All on 2026-12-04, 1-minute load under 2.0 before every run (logged per run), every program under
`systemd-run --user --scope -q -p MemoryMax=10G`.

| Command | Exit | Result line | Wall | Load before the runs |
|---|---|---|---|---|
| `diff.sh --programs=p6 --base=p6-c-base --head=p6-c-base --out=<scratch>/diff-p6` | 0 | `identical (3 runs a side; lines: p6int/spesh 2521 p6int/nospesh 2521 p6num/spesh 524 p6num/nospesh 524 p6str/spesh 185 p6str/nospesh 185 p6-raku/spesh 933 p6-raku/nospesh 933 p6-serial/spesh 100 p6-serial/nospesh 100; cross-read identical)` | 2:11 | 0.45 to 1.22 (64 entries) |
| `diff.sh --programs=vmarray --base=p6-c-base --head=p6-c-base --out=<scratch>/diff-vmarray` | 0 | `identical (3 runs a side; lines: diff-nqp/spesh 11106 diff-nqp/nospesh 11106 diff-raku/spesh 2497 diff-raku/nospesh 2497 serial/spesh 196 serial/nospesh 196 devirt/spesh 10 devirt/nospesh 10; cross-read identical)` | 3:11 | 0.07 to 1.58 |

`diff-p6-sha256.txt` has the checksum of every file of the p6 run: for each of the four differential programs
twelve files with one checksum (2 sides, 2 settings, 3 runs), for `p6-serial` twelve run files with one
checksum and eight files (four cross-read outputs and their four expectations) with another. The run needed
no change for repeatability: the first control run exited 0.

`diff.sh` itself was checked on a copy of the run directory with planted differences (not kept): a changed
line in every run of one side exits 1 and names the line; a changed cross-read output exits 1; a change in
one run of three exits 2; `--programs=nope` and `--programs=all` on a directory made by `--programs=p6` exit
64. `sh -n tools/bench/repr/diff.sh` is clean.

## 4. The `DIED` messages against the throw sites of the three C files

The three files have four `MVM_exception_throw_adhoc` calls (`grep -n MVM_exception_throw_adhoc`): P6int.c
156 and 193, P6num.c 107 and 136, none in P6str.c. All four are reached.

| Site | Message | Lines | Program and cases | Widths in the messages |
|---|---|---|---|---|
| P6int.c 156, `compose` | `MVMP6int: Unsupported int size (<n>bit)` | 27 | `p6int-diff.nqp`: `compose.rejected.*.compose`, `compose.narrowed.*.compose` | -32768, -100, -10, -9, 0, 3, 5, 6, 7, 9, 12, 15, 17, 24, 31, 33, 48, 63, 65, 128, 256 |
| P6int.c 193, `deserialize_repr_data` | the same text | 3 (and 3 in the cross-read) | `p6-serial.nqp`: `int.failed3.roundtrip`, `int.failed0.roundtrip`, `int.failed128.roundtrip` | 0, 3, 128 |
| P6num.c 107, `compose` | `MVMP6num: Unsupported num size (<n>bit)` | 22 | `p6num-diff.nqp`: `compose.rejected.*.compose`, `compose.narrowed.*.compose`, `compose.ctype.m3.compose` | -32768, -100, -4, 0, 1, 2, 4, 8, 16, 31, 33, 63, 65, 80, 128 |
| P6num.c 136, `deserialize_repr_data` | `MVMP6num: Unsupported int size (<n>bit)` | 3 (and 3 in the cross-read) | `p6-serial.nqp`: `num.failed3.roundtrip`, `num.failed0.roundtrip`, `num.failed128.roundtrip` | 0, 3, 128 |

The two P6int sites print the same text; which site a line comes from follows from the operation that died
(a compose in `p6int-diff.nqp`; a deserialization in `p6-serial.nqp`, whose types were composed in
`try` blocks before).

Distinct `DIED` messages (whole text) per program: `p6int` 111 in 131 lines, `p6num` 41 in 58, `p6str` 18 in
25, `p6-raku` 27 in 44, `p6-serial` 6 in 6. With the width, the type name and the object's type replaced by
a placeholder the four nqp outputs hold 39 message shapes: the 3 above from the four sites, and 36 from
shared C (the default box, attribute, positional and associative functions of `src/6model/reprs.c`, the
type object checks of `src/core/interp.c` and others: "This representation (P6int) cannot box a native num
(for type ...)", "Cannot unbox a type object (...) to an int.", "does not support attribute storage", and
so on). Those come from table slots the three REPRs leave at the default; the Zig tables must leave the
same slots at the default (section 6) for these lines to stay.

## 5. Coverage of the C, by hand

For each function of the three tables and each arm of each `switch` or `if`: a case that reaches it.
"Census" means the rewrite is counted in `spesh-census-<program>.txt`. Line numbers are of the three C files
at 5d2d09091.

### P6int.c

| Function (line) | Arm | Case |
|---|---|---|
| `mk_storage_spec` (9) | `is_unsigned` true / false | `spec.u8.type: prim=10 ...` / `spec.i8.type: prim=1 ...` |
| | `case 64`, `32`, `16`, `default` (alignment) | every compose: `compose.bits.64.signed.spec`, `.32.`, `.16.`, and `.8.`, `.4.`, `.2.`, `.1.` for the default. The alignment is not printed by the spec operations; it decides the layout in `opaque.*` and `cstruct.sizeof` |
| `type_object_for` (27) | | every `nqp::newtype(..., 'P6int')`: all `compose.*` |
| `allocate` (shared `MVM_gc_allocate_object`) | | `kind.create`, every `box_i` not rewritten |
| `copy_to` (47) | `case 64`, `32`, `16`, `default` | `clone.i64`, `clone.i32`, `clone.i16`, `clone.i8` (and `clone.i1` to `clone.u4`, `clone.failed3`, `clone.failed0` through the default); out of a P6opaque body `opaque.kind.getattr`; inside a P6opaque clone `opaque.clone`; the narrow copy after a recompose `compose.live.8.signed.clone` |
| `set_uint` (59) | four arms | `value.u64.*.box_u`, `value.u32.*.box_u`, `value.u16.*.box_u`, `value.u8.*.box_u` (default; also the 1, 2, 4-bit and failed types); into a body `opaque.<attribute>.*.bindattr_u`; CStruct `cstruct.<member>.*` |
| `get_uint` (69) | four arms | the `unbox_u=` and `decont_u=` fields of the same lines; `getattr_u` in `opaque.*` |
| `MVMP6int_set_int` (79) | four arms | `value.<type>.*.box_i`; `opaque.<attribute>.*.bindattr_i`; the serializer's reader for a boot box `boot.list` (serialization.c 1934) |
| `MVMP6int_get_int` (89) | four arms | the `unbox_i=` and `decont_i=` fields; `getattr_i` |
| `MVMP6int_is_unsigned` (99) | | **gap**: called only for the integer arguments of a native call (nativecall.c 136); no program here makes a native call. Rakudo's `t/04-nativecall` does (Task 5's suites) |
| `gc_free_repr_data` (104) | | **gap** (no output): called when a type is collected. The programs drop many types, and a full collection frees them, but nothing printed depends on it |
| `get_storage_spec` (119) | REPR data and `bits` non-zero | `spec.*` |
| | `bits` 0: the static default | `spec.failed0.type`, `compose.rejected.after16u.0.spec` |
| | REPR data NULL | **gap** (read): no path leaves a reachable P6int type without REPR data |
| `compose` (127) | no `integer` key | `compose.nointeger.empty.after8u.spec`, `.null.`, `.float.` |
| | `bits` present: each C type code | `compose.ctype.m1.signed.spec` to `compose.ctype.m8.signed.spec` (-7: the `MVM_BOOL` branch of the `#ifdef`, `_Bool` on this platform; the other branch is not compiled) |
| | `bits` present: accepted | `compose.bits.<1,2,4,8,16,32,64>.<signed,unsigned>.spec` |
| | `bits` present: the throw (156) | section 4 |
| | `bits` absent: reset to 64 | `compose.nobits.after8.spec`, `compose.nobits.bits.null.spec` |
| | `unsigned` present / absent | `compose.unsigned.<value>.spec` / `compose.unsigned.sticky.spec` |
| | `if (repr_data->bits)` false: spec not remade | `compose.nointeger.after0.spec` (a type left at 0 bits, composed again without `integer`) |
| | a throw from the info hash's own functions | `compose.badinfo.*` |
| `deserialize_stable_size` (170) | | every type read back: `int.*.roundtrip` |
| `serialize_repr_data` (175) | | `int.*.blob` |
| `deserialize_repr_data` (182) | accepted | `int.i1.roundtrip` to `int.u64.roundtrip`, `int.unsigned2`, `int.unsigned256`, `int.narrowed65544`, and the same `.read` in the other process |
| | the throw (193) with the free (192) | `int.failed3.roundtrip`, `int.failed0`, `int.failed128`; a later case in the same process still works (`int.after.failures`) |
| `deserialize` (201) | | the boxes of `int.*.roundtrip`; inside a P6opaque object `opaque.natives` |
| `serialize` (205) | | the same cases' `.blob` |
| `spesh` (209) | `box_i`: 64 bits and no finalizer; with and without the int cache | census: `box_i into a` own 64-bit types, `BOOTInt` (`sp_fastbox_i_ic`), nqp's `int`; `loop.bootint.cached`, `loop.own64.cached` |
| | `box_i`: not rewritten | census: no `box_i into a` line for a narrower type or for `finalized64`; `loop.i8`, `loop.finalized64` |
| | `box_u`: the same two arms | census: `box_u into a ...`; `loop.u64`, `loop.u8` |
| | `unbox_i`, `decont_i`: 64, 32, 16, 8 | census: `sp_get_i64`, `sp_get_i32`, `sp_get_i16`, `sp_get_i8` |
| | `unbox_i`, `decont_i`: no rewrite (1, 2, 4, 3, 0) | census: no line for `i1`, `i2`, `i4`, `failed3`, `failed0` |
| | `unbox_u`, `decont_u`: the same | census: `sp_get_u64` to `sp_get_u8` |
| table: `initialize`, `gc_mark`, `gc_free`, `describe_refs` and the other NULL slots | | section 6 (the dump); a new object is zero: `kind.create`, `opaque.fresh` |

### P6num.c

| Function (line) | Arm | Case |
|---|---|---|
| `mk_storage_spec` (6) | `case 64`, `case 32` | `compose.bits.64.spec`, `compose.bits.32.spec` |
| | `default` | only from `deserialize_repr_data` with an integer width (`type_object_for` and `compose` call it with 32 or 64): `num.failed16.roundtrip`, `num.failed8.roundtrip`, `num.failed1.roundtrip` |
| `type_object_for` (21) | | all `compose.*` |
| `allocate` | | `kind.create`, every `box_n` not rewritten |
| `copy_to` (39) | `case 32`, `default` | `clone.n32`, `clone.n64` (and `clone.failed16`, `clone.failed0`); `opaque.clone`; `compose.live.64.read.at.32` (its `clone` field) |
| `set_num` (49) | `case 32`, `default` | `value.n32.*`, `value.n64.*`, `value.failed16.*`; `opaque.n32.*`, `opaque.n64.*`; CStruct `cstruct.n32.*`, `cstruct.n64.*`; Rakudo's Num `box.Num.*` |
| `get_num` (57) | `case 32`, `default` | the `unbox_n=` and `decont_n=` fields of the same |
| `gc_free_repr_data` (66) | | **gap** (no output), as P6int |
| `get_storage_spec` (81) | data and `bits` / `bits` 0 / data NULL | `spec.*` / `spec.failed0.type`, `compose.rejected.after32.0.spec` / **gap** (read) |
| `compose` (89) | no `float` key | `compose.nofloat.empty.after32.spec`, `.integer.`, `.null.` |
| | `bits` absent | `compose.nobits.after32.spec` |
| | C type codes -1, -2, -3 | `compose.ctype.m1.spec`, `compose.ctype.m2.spec`, `compose.ctype.m3.compose` |
| | accepted / the throw (107) | `compose.bits.32.spec`, `compose.bits.64.spec` / section 4 |
| | `if (repr_data->bits)` false: spec not remade | `compose.nofloat.after0.spec` (a type left at 0 bits, composed again without `float`) |
| `deserialize_stable_size` (115) | | `num.*.roundtrip` |
| `serialize_repr_data` (120) | | `num.*.blob` |
| `deserialize_repr_data` (126) | accepted, num widths | `num.n32.roundtrip`, `num.n64.roundtrip` |
| | accepted, integer widths | `num.failed16.roundtrip`, `num.failed8.roundtrip`, `num.failed1.roundtrip` |
| | the throw (136) | `num.failed3.roundtrip`, `num.failed0`, `num.failed128` |
| | `if (repr_data->bits)` false (139) | cannot be reached: 0 throws at 133 |
| `deserialize` (144), `serialize` (149) | | the boxes of `num.*`; `opaque.natives` |
| `spesh` (153) | `box_n`: 64 bits and no finalizer / not | census: `box_n into a n64`, `BOOTNum`, `num`; none for `n32`, `failed16`, `finalized64` (`loop.n32`, `loop.finalized64`) |
| | `unbox_n`, `decont_n`: 64 or 0 / not | census: `unbox_n from a n64`, `failed0`; none for `n32`, `failed16` |

### P6str.c

| Function (line) | Arm | Case |
|---|---|---|
| `type_object_for` (8) | | `compose.fresh.spec` |
| `allocate` | | `value.own.create` |
| `copy_to` (21) | | `clone.own`, `clone.own.nullstring`; with old objects `gc.clones.of.old.boxes`, `gc.barrier.clones`; `opaque.clone` |
| `MVMP6str_set_str` (27) | | `value.<type>.<string>` (`box_s`); `opaque.<attribute>.<string>` (`bindattr_s`); old objects given new strings `gc.barrier.round.1` to `3`; the serializer's reader for a boot box `boot.list` (serialization.c 1944); Rakudo's Str `box.Str.*`. The `Str` member of the CStruct class is an object member and does not come here |
| `MVMP6str_get_str` (31) | | the `unbox_s=` and `decont_s=` fields; `getattr_s` |
| `get_storage_spec` (45) | | `spec.own.type`, `spec.bootstr.type` |
| `compose` (50, empty) | | `compose.empty`, `compose.integer`, `compose.float`, `compose.notahash`, `compose.then.use` |
| `gc_mark` (54) | | `gc.boxes.after.one.collection`, `gc.boxes.after.three.collections` (the strings are still read after the boxes moved and were promoted) |
| `deserialize_stable_size` (59) | | `str.own.roundtrip` |
| `deserialize` (63), `serialize` (68) | | `str.own`, `nqp.types`, `opaque.natives` (the null string too) |
| `spesh` (72) | `box_s`: no finalizer / finalizer | census: `box_s into a` every type but `finalized`; `loop.own`, `loop.finalized` |
| | `unbox_s`, `decont_s` | census: `sp_get_s` |
| table: `describe_refs` NULL | | section 6; the effect on a heap snapshot is a **gap** (not run) |

### Outside the tables

| What | Case |
|---|---|
| `isint`, `isnum`, `isstr`: tests of the REPR ID in interp.c, not table functions | `isint.*`, `isnum.*`, `isstr.*`; they keep working only if the Zig tables carry the IDs 8, 9 and 13 (section 6) |
| `nativesizeof` reads `bits / 8` from the REPR data (nativecall.c 874, 876) | `type.*.nativesizeof` |
| P6opaque reads `storage_spec.boxed_primitive` of a flattened P6int (`MVM_p6opaque_attr_offset_and_arg_type`, P6opaque.c 2346, called from the dispatcher's attribute tracking, disp/program.c 1068) | **gap**: whether a program here reaches it with a P6int attribute was not determined |
| The spesh hooks of P6opaque and CStruct for attributes of the three REPRs | `loop.opaque.*`, `loop.cstruct.*` (their rewrites are not counted by the census) |
| Native references to P6opaque attributes | `ref.*`, `loop.ref.*` |
| Atomic operations on an integer attribute | `atomic.*` (only the `atomicint` attribute is accepted) |

Gaps, in one list: `MVMP6int_is_unsigned` (needs a native call); `gc_free_repr_data` of P6int and P6num
(reached without output); `get_storage_spec` with REPR data NULL (unreachable as far as read); the second
branch of the `MVM_BOOL` `#ifdef` (not compiled here); P6str's missing `describe_refs` and the reader of
`boxed_primitive` at P6opaque.c 2346 (not driven); the debug server's read of a `MVMP6strBody` (not driven).

## 6. The table dumps

`src/zig/6model/test/p6int_vtable_c.tsv`, `p6num_vtable_c.tsv`, `p6str_vtable_c.tsv`: the three tables of the
linked library as `dumpOps` (`src/zig/6model/repr.zig`) prints them, one line per slot (60 lines each):
`own` for a slot that holds a function of its own, `default` for one that holds the shared default, `null`,
and the name and ID.

| Table | own | default | null | name | ID |
|---|---|---|---|---|---|
| P6int | 16 | 34 | 8 | P6int | 8 |
| P6num | 14 | 36 | 8 | P6num | 9 |
| P6str | 12 | 36 | 10 | P6str | 13 |

How they were recorded: a test was added to `src/zig/6model/test/repr_ops_test.zig` ("the linked library's
P6int, P6num and P6str tables have the C tables' shape") that dumps each table and compares it with the
embedded file; it was run against empty files, once per table (`unit-record-p6int.log`, `-p6num`, `-p6str`:
the test fails and prints the dump between `BEGIN` and `END`), and the printed dumps became the files. Then
`zig build unit-test --summary all`: exit 0, `Build Summary: 93/93 steps succeeded; 77/77 tests passed`,
`run test repr-test 77 pass (77 total)` (`unit-final.log`; the other test roots were up to date and not run
again; 1-minute load before it 1.80, `unit-final.load`). `zig fmt --check` is clean. The default build
links the C REPRs for these three, so the test now pins the C tables; when a REPR becomes Zig (Tasks 3 and
4) the same test compares the Zig table with the C record.

The three dumps were compared by eye with the tables at the end of the three C files: each `own` slot is a
function named there, each `null` a `NULL` there.

One of the three recording builds started at a 1-minute load of 2.39 (the load was this task's own previous
build); a build's output does not depend on the load, and the final verifying run waited for 1.80.

## 7. What the specialiser rewrites in these programs

`p6-differential-raw/spesh-census.sh` ran each of the four differential programs once on the control (on
2026-12-05, after the control runs of section 3) with
`MVM_SPESH_BLOCKING=1` and `MVM_SPESH_LOG` (load before the runs 0.30 to 0.36; each run's output was compared
with the recorded one by `cmp`: equal). From the log it counts the comments the three hooks write on an
instruction they rewrite ("box_i into a <type>", "unbox_n from a <type>") and the log lines that hold the
instructions the rewrites produce. The whole process is counted, so nqp's own code is in the numbers (the
`BOOTInt`, `BOOTStr`, `BOOTNum` lines mostly); the lines that name a type the program made are the
program's. The files are `spesh-census-<program>.txt`.

| Program | Rewritten (comment lines per type) | Not rewritten (no comment line) | Instructions (log lines) |
|---|---|---|---|
| `p6int-diff.nqp` | `box_i into a`: `i64` 2, `u64` 1, `int` 1, `BOOTInt` 261. `box_u into a`: `i64` 2, `u64` 1, `int` 1, `BOOTInt` 35. `unbox_i`, `decont_i`, `unbox_u`, `decont_u` `from a`: `i8`, `u8`, `i16`, `u16`, `i32`, `u32`, `u64`, `int`, `finalized64` 1 each and `i64` 2, for each of the four operations | box: every type narrower than 64 bits, and `finalized64`. unbox and decont: `i1`, `u1`, `i2`, `u2`, `i4`, `u4`, `failed3`, `failed0` | `sp_fastbox_i` 12, `sp_fastbox_i_ic` 281, `sp_fastbox_u` 12, `sp_fastbox_u_ic` 55, `sp_get_i64` 1241, `sp_get_i32` 20, `sp_get_i16` 20, `sp_get_i8` 20, `sp_get_u64` 105, `sp_get_u32` 20, `sp_get_u16` 20, `sp_get_u8` 20 |
| `p6num-diff.nqp` | `box_n into a`: `n64`, `num`, `BOOTNum` 1 each. `unbox_n from a`: `n64`, `failed0`, `finalized64`, `num` 1 each, `BOOTNum` 19. `decont_n from a`: the same four types 1 each, `BOOTNum` 2 | box: `n32`, `failed16`, `failed0`, `finalized64`. unbox and decont: `n32`, `failed16` | `sp_get_n` 49, `sp_bind_n` 9 |
| `p6str-diff.nqp` | `box_s into a`: `own`, `composed`, `collected`, `str` 1 each, `BOOTStr` 66. `unbox_s from a`: `own`, `composed`, `collected`, `finalized`, `str` 1 each, `BOOTStr` 139. `decont_s from a`: `own`, `composed`, `finalized`, `str` 1 each, `BOOTStr` 8 | box: `finalized` | `sp_get_s` 210, `sp_bind_s_nowb` 106 |
| `p6-diff.raku` | `box_i into a Int` 58, `box_n into a Num` 12, `box_s into a Str` 26 (these three are P6opaque's hook, which writes the same words for a class with a box target), and the boot types | no line for a native type of the program: its integers and nums are CStruct members and P6opaque attributes, whose rewrites belong to those REPRs' hooks | `sp_get_i32`, `_i16`, `_i8`, `_u32`, `_u16`, `_u8` 0; `sp_bind_n` 55, `sp_get_s` 516, `sp_bind_s_nowb` 555 |

A type of the program has one comment line per operation because each loop routine is compiled once per
type and specialised once. What the table settles for the coverage of section 5: every arm of the three
`spesh` functions that rewrites is reached, and so is every arm that leaves the instruction alone (a loop
over such a type is specialised too, the instruction stays the general one, and the checksum it prints is
the one printed without the specialiser).

One thing the census shows that no case prints: specialised code boxes an unsigned value into `BOOTInt`
with `sp_fastbox_u_ic`, which hands out the int cache's object for a value under 15 (interp.c 6392-6397),
while the interpreter's `box_u` always allocates (interp.c 4779, reprconv.c 764). The `intcache.*.box_u`
cases run unspecialised and print 0 with both settings (`p6-differences.md` D9).

## 8. Found on the way

- **OB28** and **OB29** (`cfix-open-bugs.md`; `p6-differences.md` section 4): a P6opaque attribute of 1, 2
  or 4 bits has no room, and the specialiser's box/unbox pair elimination ignores the width of the box
  type. The programs keep the first on record where it is harmless (`opaque.subbyte.*`) and stay clear of
  the second (`hide`).
- nqp compiles `nqp::getattrref_u` with an attribute name that is not a literal to `getattrsref_i`
  (nqp `src/vm/moar/QAST/QASTOperationsMAST.nqp`, the `add_getattr_op('getattrref_u', ...)` line): the
  reference is a signed one. `ref.u8.variable.name: iscont_i=1 iscont_u=0` keeps it on record; every other
  reference case uses literal names. This is nqp's, not MoarVM's.
- In nqp `==` and `+` between two native nums compile to the integer operations; the programs use
  `nqp::iseq_n` and `nqp::add_n`.
- `nqp::getattr_i` of an unsigned attribute goes through the signed getter and `getattr_u` of a signed one
  through the unsigned getter (P6opaque.c 285-290): a `uint8` holding 255 reads -1 with `getattr_i`
  (`p6-differences.md` D2).
- Only an `atomicint` attribute takes the atomic operations (`atomic.i8.load: DIED Can only do an atomic
  integer operation on an atomicint attribute`); `cstruct.clone: DIED cloning a CStruct is NYI`.
