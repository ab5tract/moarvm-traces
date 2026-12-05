# P6int, P6num, P6str: what the C REPRs print (the differential's control)

```
Date:      2026-12-04; re-recorded 2026-12-05 after the fix round of the task's review (the programs, the
           runner and every number below are that day's; section 10 lists what the round changed); the
           P6int program, its output and census, the p6 control run and the planted checks re-recorded
           later on 2026-12-05 for the five minor findings of the second review (section 11)
Campaign:  P6 family in Zig, Task 2 Steps 1-5 and 7 (plan traces/llm/plans/2026-12-04-zig-p6-family-reprs.md;
           spec traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md, sections 5.3 and 7)
Programs:  tools/bench/repr/p6int-diff.nqp, p6num-diff.nqp, p6str-diff.nqp, p6-diff.raku, p6-serial.nqp;
           runner tools/bench/repr/diff.sh --programs=p6
Control:   .superpowers/p6/p6-c-base (-Dzig-reprs=VMArray, built at MoarVM 5d2d09091; the commits since
           change tools, tests, records and the traces pointer, no library source): P6int, P6num and P6str
           are the C files
Runner:    .superpowers/p6/runner (nqp-m), the checkout's rakudo-m with -I<rakudo>/lib
Raw:       traces/llm/bench/p6-differential-raw/
```

This is the record of how the three C REPRs behave before any Zig REPR exists. Task 5 runs the same programs
on a build with the Zig REPRs and compares line by line against the outputs kept here.

## 1. What was measured, what was read, what was not done

Measured (a file in the raw directory holds it):

- The five programs on the control, three runs a side, with the specialiser (`MVM_SPESH_BLOCKING=1`) and
  without (`MVM_SPESH_DISABLE=1`), the cross-read of the serialization, the spesh census of every
  specialised run and the two settings against each other: `diff.sh --programs=p6` with the control on both
  sides (`P6_ALLOW_SAME_SIDE=1`), exit 0 (`diff-p6.log`, `diff-p6-load.log`, `diff-p6-libmoar.log`,
  `diff-p6-sha256.txt`; one output per program in `<program>.out`, one census in `<program>.census`).
- The VMArray set through the changed `diff.sh` on the same control, exit 0 (`diff-vmarray.log` and its
  two logs and checksums).
- `diff.sh`'s new exits on copies of the control's run directory with planted differences
  (`planted-checks.sh`, `planted-checks.txt`).
- The mutation check of the P6str collector cases: four deliberate defects in `P6str.c`, each built and run
  at two nursery sizes, and a fifth variant (`mutation/`; section 9).
- The dumps of the three C tables and the unit tests (`unit-record-*.log` of 2026-12-04, `unit-final.log`,
  `unit-allocate-planted.log`).
- That a P6int object reaches the one caller of `MVMP6int_is_unsigned` (`native-variadic/`, under gdb).

Read only (the C text, no run shows it): marked "read" in the coverage table of section 5 and in
`p6-differences.md`.

Not done:

- No spectest, no `make test` of nqp or Rakudo as part of this record: Task 2 changes no library code (the
  controller's decision). (The base gate's spectest at the latest roast is in `p6-base.md`, section 4.)
- No safe build and no debug build was run.
- No Zig REPR code exists; nothing here is a comparison of two implementations. Both sides of every control
  run are the control; the only two-build comparisons are the mutants of section 9.
- The programs were not run with the JIT off or with `MVM_SPESH_NODELAY`; the two settings are the runner's.
- The heap snapshot (`describe_refs`) and the debug server were not driven (section 5, gaps).
- The benchmark (`p6-bench-control.md`) was not run again; `p6-box-bench.nqp` is unchanged.

## 2. The programs

Every line is `<case name>: <result>`; a caught exception prints `<case name>: DIED <message>`. Nothing
printed varies from run to run. With the specialiser and without it each program prints the same bytes
(in `diff-p6-sha256.txt` the twelve run files of a program, both settings, have one checksum), and
`diff.sh --programs=p6` now fails when one does not.

| Program | Output | Lines | Lines with `DIED` | What it drives |
|---|---|---|---|---|
| `p6int-diff.nqp` | `p6int.out` | 2,541 | 131 | `compose.*` 308, `spec.*` 38, `value.*` 1,404 (37 values boxed with `box_i` and `box_u` into 18 types, read four ways, and the four reads of each type object), `kind.*` 18, `intcache.*` 55, `isint.*` 12, `clone.*` 36, `opaque.*` 638, `loop.*` 31 |
| `p6num-diff.nqp` | `p6num.out` | 528 | 58 | `compose.*` 141, `spec.*` 13, `value.*` 192 (30 values into 6 types), `kind.*` 15, `isnum.*` 12, `clone.*` 12, `opaque.*` 131, `loop.*` 11 |
| `p6str-diff.nqp` | `p6str.out` | 195 | 26 | `compose.*` 8, `spec.*` 9, `value.*` 64 (13 strings into 4 types), `kind.*` 14, `isstr.*` 12, `clone.*` 12, `opaque.*` 48, `gc.*` 19, `loop.*` 8 |
| `p6-diff.raku` | `p6-raku.out` | 956 | 44 | `type.*` 54, `cstruct.*` 391, `ref.*` 414, `atomic.*` 17, `box.*` 29, `native.*` 23, `loop.*` 27 |
| `p6-serial.nqp` | `p6-serial.out` | 106 | 6 | 35 cases, three lines each (`.blob`, `.strings`, `.roundtrip`), and `done: 35` |
| `p6-serial.nqp --read=FILE` | `p6-serial-read.out` | 36 | 6 | the same 35 cases read from another run's blobs (`.read`), after every object was asked for and the collector has run twice with the nursery written over in between, and `done: 35` |

The spesh census of the four differential programs (section 7): `p6int.census` 1,519 lines, `p6num.census`
178, `p6str.census` 133, `p6-raku.census` 490.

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
4. *A string box across generations*: `gc.*` in `p6str-diff.nqp` and the reader of `p6-serial.nqp`; which
   deliberate defect each case catches is in section 9.
5. *A type that comes from a precompiled file*: `p6-serial.nqp`, same process (`.roundtrip`) and another
   process (`.read`), including the widths only a failed compose can leave.

## 3. The control runs

All on 2026-12-05, 1-minute load under 2.0 before every run (logged per run), every program under
`systemd-run --user --scope -q -p MemoryMax=8G` (the runner's own limit).

| Command | Exit | Result line | Wall | Load before the runs |
|---|---|---|---|---|
| `P6_ALLOW_SAME_SIDE=1 diff.sh --programs=p6 --base=p6-c-base --head=p6-c-base --out=.superpowers/p6/step0-diff-p6` (the run of section 11, with the changed `p6int-diff.nqp` and `diff.sh`; it replaces the run of the fix round, whose line was `p6int/spesh 2529`, census `p6int 1462`, 3:51) | 0 | `identical (3 runs a side; lines: p6int/spesh 2541 p6int/nospesh 2541 p6num/spesh 528 p6num/nospesh 528 p6str/spesh 195 p6str/nospesh 195 p6-raku/spesh 956 p6-raku/nospesh 956 p6-serial/spesh 106 p6-serial/nospesh 106; cross-read identical; spesh census identical, lines: p6int 1519 p6num 178 p6str 133 p6-raku 490; the two settings print the same lines)` | 3:52 | 0.85 to 1.40 (64 entries) |
| `P6_ALLOW_SAME_SIDE=1 diff.sh --programs=vmarray --base=p6-c-base --head=p6-c-base --out=<scratch>/fix-diff-vmarray` (the fix round's run; not repeated for section 11, which changes no VMArray program) | 0 | `identical (3 runs a side; lines: diff-nqp/spesh 11106 diff-nqp/nospesh 11106 diff-raku/spesh 2497 diff-raku/nospesh 2497 serial/spesh 196 serial/nospesh 196 devirt/spesh 10 devirt/nospesh 10; cross-read identical)` | 3:11 | 0.70 to 1.27 (52 entries) |

`diff-p6-sha256.txt` has the checksum of every file of the p6 run (92 files): for each of the four
differential programs twelve output files with one checksum (2 sides, 2 settings, 3 runs) and six census
files with one checksum (2 sides, 3 specialised runs); for `p6-serial` twelve run files with one checksum
and eight files (four cross-read outputs and their four expectations) with another. The run needed no
change for repeatability: it was the first full run of the changed P6int program and it exited 0, the
censuses included (the Raku program's too, whose specialiser log is about 990 MB a run; the log is deleted
once reduced). Against the fix round's run only the P6int files differ: the outputs and censuses of the
other four programs and the cross-read have the checksums they had (`cmp` of each against the files kept
here before).

The p6 run takes longer than on 2026-12-04 (2:11) because the specialised runs of four programs now write
the specialiser's log.

`diff.sh`'s new exits were checked on copies of that run directory with planted differences
(`planted-checks.sh step0-diff-p6 step0-planted`, output `planted-checks.txt`; the copies are not kept; first
run on the fix round's directory, repeated on this one with the same exits and the same named lines), all
with `--compare-only --programs=p6`:

| Planted | Exit | What it names |
|---|---|---|
| nothing | 0 | the result line above |
| `sp_fastbox_i_ic` made `sp_fastbox_i` in one line of the head's three p6int censuses | 1 | "the spesh census of base and head differ (p6int)", line 857, `census_bootint_box_i #1` |
| the int cache slot operand of that line made `liti16(1)` | 1 | the same line |
| one instruction changed in run 2 of the base's p6num census | 2 | "base not repeatable (the spesh census of p6num): run 1 against run 2", line 75 |
| a word added to `loop.n64` in all six nospesh outputs of p6num (so base and head agree and each repeats) | 1 | "base prints different lines with the specialiser and without it (p6num)", line 518 |
| one census file moved away | 64 | the missing file |
| one census file made empty (section 11, N4; `step0-review-findings/n5-runs.txt`, its last block) | 4 | "the census of head p6num run 2 is empty" |
| `--base` and `--head` the same directory, without `P6_ALLOW_SAME_SIDE=1` (`--programs=p6`, `vmarray`, `all`; not `--compare-only`) | 64 | "--base and --head are both ...; set P6_ALLOW_SAME_SIDE=1 for a control run against itself", before anything runs |
| the head's `libmoar.so` a copy of the base's in another directory, without the opt-in (section 11, N5) | 64 | "... have the same sha256: the head is the base's library, not another build", before anything runs |
| the head's `libmoar.so` the base's with the prefix name inside it changed to the head's (section 11, N5; `--programs=p6`, `vmarray`, `all`) | 64 | "... have the same sha256 once the two prefix paths are blanked (the same build under two names)", before anything runs |

The checks of 2026-12-04 (a changed line exits 1, a changed cross-read exits 1, a change in one run of three
exits 2, an unknown set and a set the directory was not made with exit 64) were not repeated; that part of
the script is unchanged. `sh -n tools/bench/repr/diff.sh` is clean.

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

Distinct `DIED` messages (whole text) per program: `p6int` 111 in 131 lines, `p6num` 41 in 58, `p6str` 19 in
26, `p6-raku` 27 in 44, `p6-serial` 6 in 6 (counted again on the new outputs with `grep ': DIED '`, `sort
-u`). The `DIED` lines of `p6int`, `p6num`, `p6-raku` and `p6-serial` are the ones of 2026-12-04 (`diff` of
the `DIED` lines of the old and new outputs: empty); `p6str` has one more, from shared C:
`gc.barrier.copy_to.other.type: DIED P6opaque: representation mismatch when storing value (of type BOOTStr)
to attribute (of type collected)`. With the width, the type name and the object's type replaced by
a placeholder the four nqp outputs held 39 message shapes on 2026-12-04, so 40 now: the 3 above from the
four sites, and 37 from shared C (the default box, attribute, positional and associative functions of `src/6model/reprs.c`, the
type object checks of `src/core/interp.c` and others: "This representation (P6int) cannot box a native num
(for type ...)", "Cannot unbox a type object (...) to an int.", "does not support attribute storage", and
so on). Those come from table slots the three REPRs leave at the default; the Zig tables must leave the
same slots at the default (section 6) for these lines to stay.

## 5. Coverage of the C, by hand

For each function of the three tables and each arm of each `switch` or `if`: a case that reaches it.
"Census" means lines of `<program>.census` (section 7), which `diff.sh` compares between the sides; the
routine `census_<type>_<operation>` is the loop routine of the type the program calls `<type>`. Line numbers
are of the three C files at 5d2d09091.

### P6int.c

| Function (line) | Arm | Case |
|---|---|---|
| `mk_storage_spec` (9) | `is_unsigned` true / false | `spec.u8.type: prim=10 ...` / `spec.i8.type: prim=1 ...` |
| | `case 64`, `32`, `16`, `default` (alignment) | every compose: `compose.bits.64.signed.spec`, `.32.`, `.16.`, and `.8.`, `.4.`, `.2.`, `.1.` for the default; the default also with a width no compose accepts, `compose.nointeger.after3.spec` (3) and `compose.nointeger.after128.spec` (128). The alignment is not printed by the spec operations; it decides the layout in `opaque.*` and `cstruct.sizeof` |
| `type_object_for` (27) | | every `nqp::newtype(..., 'P6int')`: all `compose.*` |
| `allocate` (shared `MVM_gc_allocate_object`) | | `kind.create`, every `box_i` not rewritten |
| `copy_to` (47) | `case 64`, `32`, `16`, `default` | `clone.i64`, `clone.i32`, `clone.i16`, `clone.i8` (and `clone.i1` to `clone.u4`, `clone.failed3`, `clone.failed0` through the default); out of a P6opaque body `opaque.kind.getattr`; inside a P6opaque clone `opaque.clone`; the narrow copy after a recompose `compose.live.8.signed.clone` |
| `set_uint` (59) | four arms | `value.u64.*.box_u`, `value.u32.*.box_u`, `value.u16.*.box_u`, `value.u8.*.box_u` (default; also the 1, 2, 4-bit and failed types); into a body `opaque.<attribute>.*.bindattr_u`; CStruct `cstruct.<member>.*` |
| `get_uint` (69) | four arms | the `unbox_u=` and `decont_u=` fields of the same lines; `getattr_u` in `opaque.*` |
| `MVMP6int_set_int` (79) | four arms | `value.<type>.*.box_i`; `opaque.<attribute>.*.bindattr_i`; the serializer's reader for a boot box `boot.list` (serialization.c 1934) |
| `MVMP6int_get_int` (89) | four arms | the `unbox_i=` and `decont_i=` fields; `getattr_i` |
| `MVMP6int_is_unsigned` (99) | | called, its answer not visible: `native.variadic.*` in p6-raku.out give boxes of two own 8-bit types (one unsigned, one signed; not `Int`s, so Rakudo does not unbox them) to the C library's `snprintf` as variadic arguments, the one path to its one caller (`determine_type_from_arg`, nativecall.c 122-141; that the objects arrive there is `native-variadic/gdb-output.txt`). An unsigned long and a long are read with the same signed getter and passed the same way (OB34), so both types print the same (`native.variadic.unsigned8.255.ld: length=2 text=-1`, `.signed8.255.ld` the same): a function that cannot be called would show, one that answers wrongly would not. The answer is held by a unit test since section 11 (N1): "MVMP6int_is_unsigned answers with the 16 bits the REPR data holds" in `src/zig/6model/test/p6int_test.zig`, which composes types with `unsigned` 0, 1, 2, 255, 256, 257, 32767, 32768, -1, 65536 and 65537 at four widths and expects the 16-bit value from the function and the 8-bit one in the storage spec; it passes on the C function |
| `gc_free_repr_data` (104) | | **gap** (no output): called when a type is collected. The programs drop many types, and a full collection frees them, but nothing printed depends on it |
| `get_storage_spec` (119) | REPR data and `bits` non-zero | `spec.*` |
| | `bits` 0: the static default | `spec.failed0.type`, `compose.rejected.after16u.0.spec` |
| | REPR data NULL | **gap** (read): no path leaves a reachable P6int type without REPR data |
| `compose` (127) | no `integer` key | `compose.nointeger.empty.after8u.spec`, `.null.`, `.float.` |
| | no `integer` key after a compose that threw: the spec is remade from the rejected width (165-166) | `compose.nointeger.after3.spec: after the failure prim=10 bits=16 unsigned=1 then prim=10 bits=3 unsigned=1 ...` (empty hash), `compose.nointeger.after128.spec` (null info hash), `compose.nointeger.integer.null.after3.spec`, `compose.nointeger.float.after3.spec` (`p6-differences.md` D13) |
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
| | the narrowing of the width read to 16 bits before the check (186) | **gap** (read): the serializer writes the 16-bit field, so no blob a build makes holds a wider value (`p6-differences.md` D14) |
| | the throw (193) with the free (192) | `int.failed3.roundtrip`, `int.failed0`, `int.failed128`; a later case in the same process still works (`int.after.failures`) |
| `deserialize` (201) | | the boxes of `int.*.roundtrip`; inside a P6opaque object `opaque.natives` |
| `serialize` (205) | | the same cases' `.blob` |
| `spesh` (209) | `box_i`: 64 bits and no finalizer, an int cache type | census: `census_bootint_box_i #1: sp_fastbox_i_ic r2(2), liti16(32), sslot(0), liti16(24), r1(1), liti16(0) # box_i into a BOOTInt` (the last operand is the cache slot), and for the program's own cached type, which is in the cache's second slot, `census_own64_cached_box_i #1: sp_fastbox_i_ic r2(2), liti16(32), sslot(0), liti16(24), r1(1), liti16(1) # box_i into a own64_cached`; values: `loop.bootint`, `loop.bootint.cached`, `loop.own64.cached` (`same.signed=83478`: two boxes of one value in -1..14 are one object; `types=720000`: every box has the type asked for, which a box handed out from BOOTInt's slot would not), `intcache.<value>.own64.cached` |
| | `box_i`: 64 bits and no finalizer, not a cache type | census: `census_i64_box_i`, `census_u64_box_i`, `census_nqpint_box_i`, `census_own64_uncached_box_i`: `sp_fastbox_i ... # box_i into a <type>`; values: `loop.nqpint.cached`, `loop.own64.uncached` (`same.signed=0`) |
| | `box_i`: not rewritten (narrower than 64 bits; a finalizer) | census: `census_<type>_box_i #1: box_i ... # not rewritten, type <type>` for `i1` to `u32`, `failed3`, `failed0`, `finalized64`; values: `loop.i8`, `loop.finalized64` |
| | `box_u`: the same three arms | census: `sp_fastbox_u_ic` (`bootint` with slot `liti16(0)`, `own64_cached` with slot `liti16(1)`), `sp_fastbox_u` (`i64`, `u64`, `nqpint`, `own64_uncached`), `box_u ... # not rewritten` (the others); values: the same loops |
| | `unbox_i`, `decont_i`: 64, 32, 16, 8 | census: `sp_get_i64`, `sp_get_i32`, `sp_get_i16`, `sp_get_i8` in `census_<type>_unbox_i` and `_decont_i` of the types of that width, either signedness |
| | `unbox_i`, `decont_i`: no rewrite (1, 2, 4, 3, 0) | census: `unbox_i ... # not rewritten, type <type>` and `decont_i ...` for `i1`, `u1`, `i2`, `u2`, `i4`, `u4`, `failed3`, `failed0` |
| | `unbox_u`, `decont_u`: the same | census: `sp_get_u64` to `sp_get_u8`, and the `not rewritten` lines of the same eight types |
| | the type of every box | `types=720000` in every `loop.*` line: each of the six boxes of an iteration, read back out of an array slot, has the type that was asked for |
| table: `initialize`, `gc_mark`, `gc_free`, `describe_refs` and the other NULL slots | | section 6 (the dump); a new object is zero: `kind.create`, `opaque.fresh` |

### P6num.c

| Function (line) | Arm | Case |
|---|---|---|
| `mk_storage_spec` (6) | `case 64`, `case 32` | `compose.bits.64.spec`, `compose.bits.32.spec` |
| | `default` | from `deserialize_repr_data` with an integer width: `num.failed16.roundtrip`, `num.failed8`, `num.failed4`, `num.failed2`, `num.failed1`; and from `compose` without a width after a compose that threw (110-111): `compose.nofloat.after16.spec: ... then prim=2 bits=16 ...`, `compose.nofloat.after128.spec`, `compose.nobits.after16.spec`, `compose.nofloat.float.null.after16.spec` (`p6-differences.md` D13). (The record of 2026-12-04 said only the deserializer reaches it: wrong.) |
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
| | accepted, integer widths | `num.failed16.roundtrip`, `num.failed8.roundtrip`, `num.failed4.roundtrip`, `num.failed2.roundtrip`, `num.failed1.roundtrip` (all five: 1, 2, 4, 8, 16) |
| | the narrowing of the width read to 16 bits before the check (130) | **gap** (read), as P6int |
| | the throw (136) | `num.failed3.roundtrip`, `num.failed0`, `num.failed128` |
| | `if (repr_data->bits)` false (139) | cannot be reached: 0 throws at 133 |
| `deserialize` (144), `serialize` (149) | | the boxes of `num.*`; `opaque.natives` |
| `spesh` (153) | `box_n`: 64 bits and no finalizer / not | census: `census_n64_box_n`, `census_bootnum_box_n`, `census_nqpnum_box_n`: `sp_fastcreate` + `sp_bind_n` (`# box_n into a <type>`); `census_n32_box_n`, `census_failed16_box_n`, `census_failed0_box_n`, `census_finalized64_box_n`: `box_n ... # not rewritten, type <type>` (`loop.n32`, `loop.finalized64`) |
| | `unbox_n`, `decont_n`: 64 or 0 / not | census: `sp_get_n` for `n64`, `bootnum`, `nqpnum`, `failed0`, `finalized64`; `unbox_n` and `decont_n ... # not rewritten` for `n32`, `failed16` |

### P6str.c

| Function (line) | Arm | Case |
|---|---|---|
| `type_object_for` (8) | | `compose.fresh.spec` |
| `allocate` | | `value.own.create` |
| `copy_to` (21) | the copy | `clone.own`, `clone.own.nullstring`; `gc.clones.of.old.boxes`, `gc.barrier.clones`; `opaque.clone` |
| | its write barrier (24) | **tested**: `gc.barrier.copy_to.overwritten.round.1` to `3`: `nqp::bindattr` (the object form) of a new box of the attribute's own type into 2,000 old objects, which is P6opaque.c 402-404 calling `copy_to` with the old object as root; then a collection, the nursery written over, a collection, and the read. A build whose `copy_to` stores without the barrier prints other digests in 6 of 6 runs (section 9, mutation b). **Not tested**: the barrier when the destination is an old object reached another way; the clones above make a new, young destination and pass without the barrier (they did on the mutant) |
| `MVMP6str_set_str` (27) | the store | `value.<type>.<string>` (`box_s`); `opaque.<attribute>.<string>` (`bindattr_s`); the serializer's reader for a boot box `boot.list` (serialization.c 1944); Rakudo's Str `box.Str.*`. The `Str` member of the CStruct class is an object member and does not come here |
| | its write barrier (28) | **tested**: `gc.barrier.round.1` to `3` and `gc.barrier.set_str.overwritten.round.1` to `3` (`bindattr_s` into old objects; the census line of `bind_new_strings` is the general `bindattr_s`, so the function is called with both settings). On the build without the barrier the VM dies in `gc.barrier.round.1` in 6 of 6 runs (section 9, mutation a), so the `overwritten` rounds were never reached on it |
| `MVMP6str_get_str` (31) | | the `unbox_s=` and `decont_s=` fields; `getattr_s` |
| `get_storage_spec` (45) | | `spec.own.type`, `spec.bootstr.type` |
| `compose` (50, empty) | | `compose.empty`, `compose.integer`, `compose.float`, `compose.notahash`, `compose.then.use` |
| `gc_mark` (54) | | **tested**: `gc.boxes.made`, `gc.boxes.after.one.collection`, `gc.boxes.after.three.collections`, `gc.boxes.overwritten` (3,000 boxes of the type `collected` whose strings nothing else refers to). A build whose `gc_mark` does nothing for that type differs at `gc.boxes.made` in 6 of 6 runs; one whose `gc_mark` does nothing at all cannot compile the program (section 9, mutations d' and d) |
| `deserialize_stable_size` (59) | | `str.own.roundtrip` |
| `deserialize` (63), `serialize` (68) | the read and the write | `str.own`, `nqp.types`, `opaque.natives` (the null string too) |
| | `deserialize`'s write barrier (64-65) | **tested**: the `.read` lines of the cross-read, `str.own.read`, `nqp.types.read`, `opaque.natives.read` (the objects are allocated old and their strings come from the reader's young string heap; the reader asks for every object, collects, writes the nursery over, collects and describes). A build without the barrier prints empty strings there in 6 of 6 runs (section 9, mutation c). The `.roundtrip` lines of the writing process do not test it (they were equal on the mutant) |
| `spesh` (72) | `box_s`: no finalizer / finalizer | census: `census_<type>_box_s`: `sp_fastcreate` + `sp_bind_s_nowb` (`# box_s into a <type>`) for `own`, `composed`, `bootstr`, `nqpstr`; `census_finalized_box_s #1: box_s ... # not rewritten, type finalized`; `loop.own`, `loop.finalized` |
| | `unbox_s`, `decont_s` | census: `sp_get_s` in `census_<type>_unbox_s` and `_decont_s` of all five types |
| table: `describe_refs` NULL | | section 6; the effect on a heap snapshot is a **gap** (not run) |

### Outside the tables

| What | Case |
|---|---|
| `isint`, `isnum`, `isstr`: tests of the REPR ID in interp.c, not table functions | `isint.*`, `isnum.*`, `isstr.*`; they keep working only if the Zig tables carry the IDs 8, 9 and 13 (section 6) |
| `nativesizeof` reads `bits / 8` from the REPR data (nativecall.c 874, 876) | `type.*.nativesizeof` |
| P6opaque reads `storage_spec.boxed_primitive` of a flattened P6int (`MVM_p6opaque_attr_offset_and_arg_type`, P6opaque.c 2346) | its one caller is the syscall `dispatcher-track-attr` (disp/program.c 1068), and every attribute nqp's and Rakudo's dispatchers track is an object attribute, so no existing program reached it. Driven by two dispatchers made for it: `opaque.tracked.i64: ... recorded primspec=1 ...` (signed: an int argument), `opaque.tracked.u64: results [uint -3] [uint -3] [uint -3] recorded primspec=10 value=-3` (unsigned: a uint argument), `opaque.tracked.i64.value`. 64-bit attributes only (OB31); not through boot-value for the unsigned one (OB32) |
| The spesh hooks of P6opaque for attributes of the three REPRs (they select by the storage spec's `bits`: D15) | values `loop.opaque.*`; census `census_attribute_<name>_getattr_i` and the like: `sp_p6oget_i`/`_i32`/`_u`/`_u32`, `sp_p6obind_i`/`_i32` for the 64 and 32-bit attributes, the general `getattr_i`/`bindattr_i` (`# JIT: devirtualized`) for 8 and 16; `sp_p6oget_n`/`sp_p6obind_n` for `n64`, general for `n32`; `sp_p6oget_s`/`sp_p6obind_s` for the string attributes. An attribute whose type a failed compose left with two widths is kept out (OB30) |
| The spesh hook of CStruct | values `loop.cstruct.*`; the Raku program's census has the routines of its file (`getattr_n`, `bindattr_n` and the reference forms as the specialiser left them) |
| Native references to P6opaque attributes | `ref.*`, `loop.ref.*` |
| Atomic operations on an integer attribute | `atomic.*` (only the `atomicint` attribute is accepted) |

Gaps, in one list (the answer of `MVMP6int_is_unsigned`, which changes nothing visible, OB34, left this list
when the unit test of section 11 took it): the narrowing in the two `deserialize_repr_data` (needs a hand-made blob); `gc_free_repr_data`
of P6int and P6num (reached without output); `get_storage_spec` with REPR data NULL (unreachable as far as
read); the second branch of the `MVM_BOOL` `#ifdef` (not compiled here); P6str's missing `describe_refs`
(heap snapshot not run); the debug server's read of a `MVMP6strBody` (not driven); `copy_to`'s barrier for an
old destination reached other than by P6opaque's object-form bind.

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
`run test repr-test 77 pass (77 total)` (2026-12-04). `zig fmt --check` is clean. The default build
links the C REPRs for these three, so the test now pins the C tables; when a REPR becomes Zig (Tasks 3 and
4) the same test compares the Zig table with the C record.

The three dumps were compared by eye with the tables at the end of the three C files: each `own` slot is a
function named there, each `null` a `NULL` there.

Added 2026-12-05: the dump prints `own` for any function that is not the shared default, so it cannot tell
`MVM_gc_allocate_object` from another function in the `allocate` slot, and the deserializer allocates boot
int and str boxes with `MVM_gc_allocate_object` directly, not through the slot (serialization.c 1933, 1943),
which is right only while the slot holds that function. The same test now also expects, for each of the
three tables, `allocate == MVM_gc_allocate_object`. `zig build unit-test --summary all` after `rm -f
src/gen/config.*`: exit 0, `Build Summary: 93/93 steps succeeded; 254/266 tests passed (12 skipped)`,
`run test repr-test 77 pass (77 total)`, all four test roots run (`unit-final.log`; load before it 0.81,
`unit-final.load`). With `MVM_gc_allocate_type_object` planted as the expected function the test fails:
`P6int: the allocate slot is not MVM_gc_allocate_object`, `repr-test 76 pass, 1 fail`, exit 1
(`unit-allocate-planted.log`; the plant was taken out again and the file compared with its copy).

One of the three recording builds started at a 1-minute load of 2.39 (the load was this task's own previous
build); a build's output does not depend on the load, and the final verifying run waited for 1.80.

## 7. The spesh census

The programs print values, and a REPR whose spesh hook rewrote an instruction the C leaves alone, chose
another instruction, passed another int cache slot or dropped a rewrite can print the same values. So the
instructions are compared as well. `diff.sh --programs=p6` runs every specialised run of the four
differential programs with `MVM_SPESH_LOG`, and `tools/bench/repr/spesh-census.py` reduces the log to
`<side>-<program>-spesh-<i>.census`: for each specialisation of a routine of the program, in the log's
order, one line per box, unbox, decont and attribute instruction of the graph after optimisation:

```
census_i64_box_i #1: sp_fastbox_i r2(2), liti16(32), sslot(0), liti16(24), r1(1) # box_i into a i64
census_bootint_box_i #1: sp_fastbox_i_ic r2(2), liti16(32), sslot(0), liti16(24), r1(1), liti16(0) # box_i into a BOOTInt
census_i8_box_i #1: box_i r2(2), r1(1), r0(2) # not rewritten, type i8
census_i8_unbox_i #1: sp_get_i8 r2(1), r1(2), liti16(24) # JIT: bailed completely because of <sp_get_i8> # unbox_i from a i8
census_finalized_box_s #1: box_s r2(2), r1(1), r0(2) # not rewritten, type finalized
```

The operands are the log's (registers, literals, spesh slot numbers; no address). The comment is the one
the hook wrote on the instruction it rewrote (the JIT's comments on the same instruction come with it). A
general instruction that is still there gets `not rewritten, type <name>`, the type the specialiser knew
for its type operand: the line that says the hook was asked and left it (`not known` when the specialiser
had no type, which is nqp's and Rakudo's own polymorphic code inlined into a routine of the program). The
key is the routine: the loops are compiled per type from a text whose routines are named
`census_<type>_<operation>` (the name the program gives the type), routines of the program file are
`<name>@<line>`. `diff.sh` requires the censuses of a side's runs to be equal (exit 2) and the base's to
equal the head's (exit 1 naming the first differing line); section 3 has the checks of both.

This replaces the counting script of 2026-12-04 (`p6-differential-raw/spesh-census.sh` and its four text
files, removed): that one counted comment lines over the whole process, ran outside `diff.sh`, and was
compared with nothing.

The control's censuses (`<program>.census`, the base's first run; all six census files of a program have
one checksum):

| Program | Lines | Routines | Of them `census_*` | Lines by instruction |
|---|---:|---:|---:|---|
| `p6int-diff.nqp` | 1,519 | 264 | 247 | `sp_fastbox_i` 20, `sp_fastbox_i_ic` 12, `sp_fastbox_u` 20, `sp_fastbox_u_ic` 12, `sp_get_i64` 505, `sp_get_i32` 16, `sp_get_i16` 16, `sp_get_i8` 16, `sp_get_u64` 54, `sp_get_u32` 12, `sp_get_u16` 12, `sp_get_u8` 12, `box_i` 463, `box_u` 62, `unbox_i` 43, `unbox_u` 27, `decont_i` 27, `decont_u` 27, `sp_p6oget_i` 6, `sp_p6oget_i32` 6, `sp_p6oget_u` 6, `sp_p6oget_u32` 6, `sp_p6obind_i` 4, `sp_p6obind_i32` 4, `getattr_i` 12, `getattr_u` 12, `bindattr_i` 8, `bindattr_u` 16, and 33 lines of other kinds; `(none)` 50 |
| `p6num-diff.nqp` | 178 | 49 | 40 | `sp_fastcreate` 26, `sp_bind_n` 6, `sp_get_n` 38, `box_n` 28, `unbox_n` 6, `decont_n` 6, `sp_p6oget_n` 4, `sp_p6obind_n` 4, `getattr_n` 4, `bindattr_n` 4, and 49 lines of other kinds; `(none)` 3 |
| `p6str-diff.nqp` | 133 | 42 | 29 | `sp_fastcreate` 23, `sp_bind_s_nowb` 15, `sp_get_s` 40, `box_s` 21, `sp_p6oget_s` 6, `sp_p6obind_s` 7, `getattr_s` 1, `bindattr_s` 2, `bindattr_o` 1, `sp_get_i64` 16; `(none)` 1 |
| `p6-diff.raku` | 490 | 23 | 0 | `sp_fastbox_bi_ic` 52, `sp_fastbox_i_ic` 3, `box_u` 32, `decont_i` 29, `decont_u` 30, `sp_p6oget_bi` 21, `sp_p6oget_n` 27, `sp_p6oget_s` 81, `sp_p6oget_o` 38, `sp_bind_n` 20, `sp_bind_s_nowb` 28, `sp_fastcreate` 65, and 64 lines of other kinds |

What the three hooks do per type, read off the `census_<type>_<operation> #1` lines (the routine of one
operation, specialised once):

| Type of the loop | `box_i` | `box_u` | `unbox_i`, `decont_i` | `unbox_u`, `decont_u` |
|---|---|---|---|---|
| `i1`, `u1`, `i2`, `u2`, `i4`, `u4`, `failed3`, `failed0` | not rewritten | not rewritten | not rewritten | not rewritten |
| `i8`, `u8` | not rewritten | not rewritten | `sp_get_i8` | `sp_get_u8` |
| `i16`, `u16` | not rewritten | not rewritten | `sp_get_i16` | `sp_get_u16` |
| `i32`, `u32` | not rewritten | not rewritten | `sp_get_i32` | `sp_get_u32` |
| `i64`, `u64`, `nqpint` (nqp's `int`), `own64_uncached` | `sp_fastbox_i` | `sp_fastbox_u` | `sp_get_i64` | `sp_get_u64` |
| `bootint`, `bootint_cached` (BOOTInt) | `sp_fastbox_i_ic`, slot `liti16(0)` | `sp_fastbox_u_ic`, slot `liti16(0)` | `sp_get_i64` | `sp_get_u64` |
| `own64_cached` (an own type made the `int_box` of an HLL configuration, so in the int cache's second slot) | `sp_fastbox_i_ic`, slot `liti16(1)` | `sp_fastbox_u_ic`, slot `liti16(1)` | `sp_get_i64` | `sp_get_u64` |
| `finalized64` | not rewritten | not rewritten | `sp_get_i64` | `sp_get_u64` |

| Type of the loop | `box_n` | `unbox_n`, `decont_n` |
|---|---|---|
| `n64`, `bootnum`, `nqpnum` | `sp_fastcreate` + `sp_bind_n` | `sp_get_n` |
| `n32`, `failed16` | not rewritten | not rewritten |
| `failed0` | not rewritten | `sp_get_n` (C8 of `p6-differences.md`) |
| `finalized64` | not rewritten | `sp_get_n` |

| Type of the loop | `box_s` | `unbox_s`, `decont_s` |
|---|---|---|
| `own`, `composed`, `bootstr`, `nqpstr` | `sp_fastcreate` + `sp_bind_s_nowb` | `sp_get_s` |
| `finalized` | not rewritten | `sp_get_s` |

So every arm of the three `spesh` functions that rewrites has a census line, and every arm that leaves the
instruction alone has a `not rewritten` line with the type's name. The attribute loops
(`census_attribute_<name>_<operation>`) have P6opaque's hook the same way: `sp_p6oget_i`/`_u` and
`sp_p6obind_i` for the 64-bit attributes, the `32` forms for the 32-bit ones, the general instruction
(`# JIT: devirtualized`) for 8 and 16 bits and for `n32`, `sp_p6oget_n`/`sp_p6obind_n` for `n64`,
`sp_p6oget_s`/`sp_p6obind_s` for the string attributes.

The Raku program has no `census_` routine: its census is the 23 routines of its own file that were
specialised (blocks and subs of `p6-diff.raku`, keyed `<name>@<line>`), with Rakudo's Int, Num and Str
boxes (`sp_fastbox_bi_ic`, `sp_bind_n`, `sp_bind_s_nowb`), the native references (`decont_i ... # not
rewritten, type IntAttrRef`) and the attribute reads. It repeats over the three runs like the others.

What the census does not hold: nqp's and Rakudo's own routines (only frames of the program file and
`census_*` frames are read); the instruction a hook's comment was on once the routine was inlined into
another (the inlined copy in `census_<type>_loop` has the instruction without the comment); anything about
code that was never specialised.

One thing the census shows that no case prints (D9 of `p6-differences.md`): specialised code boxes an
unsigned value into `BOOTInt` with `sp_fastbox_u_ic`, which hands out the int cache's object for a value
under 15 (interp.c 6392-6397), while the interpreter's `box_u` always allocates (interp.c 4779, reprconv.c
764). The loops therefore fold only the `box_i` pairs' object identity into what they print
(`same.signed=`); for the `box_u` boxes they print the type check and the values (`types=`, `small=`), and
the instruction and its slot operand are in the census.

## 8. Found on the way

- **OB28** and **OB29** (`cfix-open-bugs.md`; `p6-differences.md` section 4): a P6opaque attribute of 1, 2
  or 4 bits has no room, and the specialiser's box/unbox pair elimination ignores the width of the box
  type. The programs keep the first on record where it is harmless (`opaque.subbyte.*`) and stay clear of
  the second (`hide`).
- **OB30** to **OB34**, added 2026-12-05 (the same two files; each has a reproducer under `ob-repro/` with
  its output on the control): P6opaque's spesh hook and P6int's functions take an attribute's width from
  different places after a failed compose (OB30); a dispatcher that tracks a native attribute reads 64 bits
  whatever the width (OB31); a dispatch whose outcome is a uint value ends the process (OB32, **the first
  draft of `opaque.tracked.u64` did this on the C build**: exit 1, "MoarVM oops: Unknown result kind in
  dispatch value outcome"; the case was changed to give the attribute to a routine and the draft became the
  reproducer); `captureposarg_u` refuses a uint argument (OB33); a native call reads an unsigned long
  argument with the signed getter (OB34). All five are shared C; none is in the compared output.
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
- The control built with a 512 KiB nursery prints the same bytes and the same censuses as the control with
  the default 16 MiB (`mutation/small-control-against-default.txt`): nothing the programs print depends on
  the nursery size.

## 9. The mutation check of the P6str collector cases

Whether the cases see a P6str that does not tell the collector about its string was checked by breaking
`src/6model/reprs/P6str.c` on purpose, one defect at a time, building it like the control and running the
differential against the control. Run on 2026-12-05.

How (`mutation/`): `mutate.sh <mutation> <prefix name> [options]` refuses to start unless the library
sources are clean, applies one replacement (`apply-mutation.py`; the change as a diff is
`<mutation>.diff`), builds with `-Dzig-reprs=VMArray` through `p6-prefixes-raw/build.sh` (load under 2.0,
`MemoryMax=10G`; `builds.tsv` has the 13 builds), restores the file with `git checkout` whether the build
worked or not and fails if `git status` still shows it. After every build `git status --short -- src/`
showed only `src/zig/6model/test/repr_ops_test.zig` (this round's test change) and `git diff --stat --
src/6model/reprs/P6str.c` was empty. No mutation was committed and no two were in the file together. The
scratch prefixes (`p6-m-base`, and `p6-s-base`, `p6-t-base` for the small nursery; names as long as
`p6-c-base`) are removed.

"Caught" means `diff.sh --programs=p6 --base=<control> --head=<mutant>` exits non-zero for a reason that is
the mutation's. `diff.sh` stops at the first run that fails, so where a mutant kills the VM the program was
also run by hand three times with each setting (`runs-by-hand.sh`: the runner's environment without the
stop; `by-hand-<mutation>.txt`).

The nursery size is a compile-time constant (`MVM_NURSERY_SIZE`, `-Dnursery-size=`); there is no environment
variable, and `diff.sh` removes the caller's `MVM_*` anyway. The small-nursery rows are therefore builds
with `-Dnursery-size=524288` on both sides: an unmutated control `p6-s-base` and the mutant `p6-t-base`.

Default nursery (16 MiB), base `p6-c-base`, head `p6-m-base`, three runs a side:

| Mutation | `diff.sh` exit | Caught by | In how many runs |
|---|---:|---|---|
| (a) `MVMP6str_set_str` stores with a plain assignment (`set-str.diff`) | 4 | `p6str-diff.nqp`: the VM dies with SIGSEGV (run exit 139) after printing `gc.barrier.objects.made`, that is in `gc.barrier.round.1`, the first case that binds new strings into old objects and collects. A case that existed before this round | `diff.sh`: the first head run of p6str, where it stops (`diff-set-str.log`). By hand: 6 of 6 (3 with each setting), each exit 139 at the same place, 173 lines (`by-hand-set-str.txt`). The head's 12 runs of p6int and p6num before it were equal to the base's (`set-str-earlier-programs.txt`) |
| (b) `copy_to` stores with a plain assignment (`copy-to.diff`) | 1 | `gc.barrier.copy_to.overwritten.round.1` is the first differing line, with both settings (line 180 of p6str); rounds 2 and 3 and `gc.barrier.copy_to.other.type.kept` differ too (the object's string reads as empty). **New cases of this round**; every line before them is equal, the clone cases included | 6 of 6 head runs (3 with each setting), each exit 0 with the same 4 differing lines (`copy-to-per-run.txt`, `diff-copy-to.log`) |
| (c) `deserialize` stores with a plain assignment (`deserialize.diff`) | 1 | the cross-read: the head reading the base's serialization prints empty strings in `str.own.read` (first differing line, line 20), `nqp.types.read` and `opaque.natives.read`, with both settings. **The reader's collection is new in this round.** The five programs' own outputs are equal (the `.roundtrip` lines too) | `diff.sh`: 2 of 2 cross-reads by the head (`diff-deserialize.log`). By hand: the reader 6 of 6, the same three lines each time; p6str 6 of 6 equal to the control (`by-hand-deserialize.txt`, `deserialize-read-lines.txt`) |
| (d) `gc_mark` does nothing (`gc-mark.diff`) | 4 | every program: nqp's own strings are lost, and the first program does not compile (head p6int, run exit 1, `Use of undeclared variable '$attributes_class'`; `gc-mark-head-p6int-spesh-1.err.head`). No case of the programs is reached | `diff.sh`: the first head run (`diff-gc-mark.log`). By hand p6str: 6 of 6 exit 1 with no output line (`by-hand-gc-mark.txt`) |
| (d') added: `gc_mark` does nothing for a type whose debug name is `collected`, the type of the collector cases, so that nqp works and the cases are reached (`gc-mark-collected.diff`) | not run through `diff.sh` (below) | `gc.boxes.made` is the first differing line in every run (`DIED String corruption detected: bad storage type` or `DIED chars requires a concrete string, but got a type object`); the cases after it differ as well, `gc.boxes.overwritten` among them. `gc.boxes.made` existed before this round | by hand, 30 s a run: 6 of 6 differ; 5 runs then hang until the limit (exit 124) and 1 dies with SIGSEGV (exit 139) (`by-hand-gc-mark-collected.txt`, `by-hand-gc-mark-collected-first-lines.txt`, the six outputs in `by-hand-gc-mark-collected/`) |

Small nursery (512 KiB), base `p6-s-base`, head `p6-t-base`, three runs a side:

| Mutation | `diff.sh` exit | Caught by |
|---|---:|---|
| (a) `set_str` | 4 | the first program: head p6int, first run, SIGSEGV (exit 139) before any line is printed (`diff-small-set-str.log`, `small-set-str-head-p6int-spesh-1.err`). nqp itself does not survive at this nursery size |
| (b) `copy_to` | 4 | `gc.barrier.copy_to.overwritten.round.1` to `3` print `DIED String corruption detected: bad storage type` and `.other.type.kept` an empty string; the run then ends in `loop.finalized` with `MoarVM panic: Internal error: zeroed target thread ID in work pass` (exit 17), which is what `diff.sh` reports (`diff-small-copy-to.log`, `small-copy-to-head-p6str-spesh-1.out`, `.err`) |
| (c) `deserialize` | 1 | the cross-read, `str.own.read` first, both settings, as at the default size (`diff-small-deserialize.log`) |
| (d) `gc_mark` | 4 | the head's nqp probe fails before any program (`index search target requires a concrete string, but got a type object`; `diff-small-gc-mark.log`) |

All four mutations of the brief are caught at both nursery sizes: (b) and (c) only by what this round added,
(a) and (d) already by what was there (and so hard that the added cases are not reached on those builds).

What this does not show, and what was not done:

- (d') was not put through `diff.sh`: the program hangs after the cases that catch it, `diff.sh` would wait
  its 900 s for the first head run and then exit 4. The hand runs used a 30 s limit instead. A first hand
  run of (d'), stopped by hand after three minutes and overwritten by the runs recorded here, first differed
  at `gc.boxes.after.three.collections`, not at `gc.boxes.made`: where a missing mark first shows depends
  on when a collection falls. That observation has no file.
- Whether `gc.barrier.set_str.overwritten.*` alone would catch (a), and `gc.boxes.overwritten` alone (d'),
  is not shown: an earlier case fails first on those builds. On (d') `gc.boxes.overwritten` does print a
  wrong digest in the runs that get that far.
- A mutant of `gc_mark` or of a barrier that is wrong only for some objects (other than (d')) was not built.
- The mutants were run against the control of the same nursery size only; no mutant was run with the JIT
  off, and none on a debug or safe build.
- The small-nursery rows are one `diff.sh` run each; where it stops at the first failed run that is one run.

## 10. What the fix round of 2026-12-05 changed

The review of Task 2 found ways a wrong port could pass. Each, and what closes it:

| Finding | Change | Shown by |
|---|---|---|
| I1: nothing compared the instructions the spesh hooks produce | `tools/bench/repr/spesh-census.py`; `diff.sh --programs=p6` makes a census per specialised run, requires it to repeat and to be equal between the sides; the loops' routines are named per type | sections 3 (planted checks) and 7 |
| I2: the int cache choice and its operand were invisible | the loops print `types=`, `same.signed=`, `small=`; loops for BOOTInt, nqp's `int` (`loop.nqpint.cached`, new) and an own 64-bit type; the slot operand is in the census | `loop.bootint: ... types=720000 same.signed=83478 small=1679874`, `loop.nqpint.cached: ... same.signed=0 ...`; section 7 |
| I3: two of P6str's three write barriers were never exercised | `gc.barrier.copy_to.overwritten.*`, `gc.barrier.set_str.overwritten.*`, `gc.boxes.overwritten`, and the reader of `p6-serial.nqp` collects with the nursery written over | section 9: mutations (b) and (c) are caught only by these |
| I4: a compose without the key after a failed one was not driven | `compose.nointeger.after3.spec`, `.after128.`, `.integer.null.after3.`, `.float.after3.` (p6int); `compose.nofloat.after16.spec`, `.after128.`, `compose.nobits.after16.spec`, `compose.nofloat.float.null.after16.spec` (p6num) | section 5 rows; `p6-differences.md` D13 |
| I5: `diff.sh` compared a side with itself without saying so | exit 64 unless `P6_ALLOW_SAME_SIDE=1`, for every program set | section 3 |
| M1: P6num's deserializer accepts 2 and 4, undriven | `num.failed2`, `num.failed4` in `p6-serial.nqp` | `num.failed2.roundtrip: ... prim=2 bits=2 ...`, `num.failed4.roundtrip` |
| M2: the table dump cannot tell which `allocate` | the test expects `allocate == MVM_gc_allocate_object` for the three tables | section 6 |
| M3: `MVMP6int_is_unsigned` and the reader at P6opaque.c 2346 not driven | `native.variadic.*` in `p6-diff.raku`; `opaque.tracked.*` in `p6int-diff.nqp` | section 5; the answer of `MVMP6int_is_unsigned` stays a gap (OB34) |
| M4: three behaviours missing from `p6-differences.md` | D13 (compose after a failure), D14 (the deserializers narrow before the check), D15 with OB30 (spec width against REPR data width) | that file |
| M5: the two settings were not compared | `diff.sh --programs=p6` fails (exit 1) when a program prints different lines with the two settings on one side | section 3 |

Beyond the findings: `gc.barrier.copy_to.other.type` (the refusal of a box of another type),
`opaque.tracked.i64.value`, the extra compose variants, and the checks that the small-nursery control
equals the default one.

## 11. What Step 0 of Task 3 changed (the five minor findings of the second review, 2026-12-05)

Raw: `p6-differential-raw/step0-review-findings/` and the re-recorded files named in the header. Nothing here
changes library code; `p6-c-base` (built at 5d2d09091) is still the control.

| Finding | Change | Shown by |
|---|---|---|
| N1: the records said the unit tests hold `MVMP6int_is_unsigned`'s answer, and no unit test called it | `src/zig/6model/test/p6int_test.zig` (new; `repr_test.zig` imports it): types composed on a booted VM with `unsigned` 0, 1, 2, 255, 256, 257, 32767, 32768, -1, 65536, 65537 at 8, 16, 32 and 64 bits, a type never composed, one composed without the key, and the stickiness across composes; for each the function's answer (16 bits), the spec's `is_unsigned` (8 bits) and `boxed_primitive` | `zig build unit-test --summary all`: exit 0, `Build Summary: 93/93 steps succeeded; 78/78 tests passed`, `run test repr-test 78 pass (78 total)` (`unit-n1.log`; the 78 of the summary are the tests that ran, the other three linked roots being cached; load before 0.10). The linked P6int is the C file, so this is the C function's answer. With the expectation for 256 changed to 0 the test fails, `expected 0, found 256`, `unsigned => 256, bits => 8`, `repr-test 77 pass, 1 fail` (`unit-n1-planted.log`; the plant was taken out again, the file compared with its copy) |
| N2: the census example lines of `tools/bench/repr/README.md` were not what the census prints | five lines copied from `p6int.census` (the 64-bit box, BOOTInt's box with slot 0, the own cached type's with slot 1, an 8-bit box left alone, an 8-bit unbox) | `grep -F` of each README line in `p6int.census` |
| N3: `loop.own64.cached` ran on a type the int cache does not hold, and no P6int type had a cache slot other than 0 | `p6int-diff.nqp` makes an own 64-bit type the `int_box` of an HLL configuration of its own (`nqp::sethllconfig('p6int-diff-int-cache', ...)`; `MVM_hll_set_config` calls `MVM_intcache_for`), which puts it in the cache's second slot. `loop.own64.cached` now runs on that type, the old case is `loop.own64.uncached`, and `intcache.<value>.own64.cached` (11 lines) prints for each value whether two `box_i` boxes are one object, the value read and whether the box has the type | `loop.own64.cached: low=1030820951520000 high=1030792150800000 xor=0 types=720000 same.signed=83478 small=1679874` and `loop.own64.uncached: ... same.signed=0 ...`, the same with both settings; `intcache.m1.own64.cached: 1 value -1 type 1` to `intcache.14.own64.cached: 1 value 14 type 1`, `intcache.m2.own64.cached: 0 value -2 type 1`, `intcache.15.own64.cached: 0 value 15 type 1`; census `census_own64_cached_box_i #1: sp_fastbox_i_ic r2(2), liti16(32), sslot(0), liti16(24), r1(1), liti16(1) # box_i into a own64_cached`, the `box_u` line with `sp_fastbox_u_ic ... liti16(1)`, and six more lines with slot 1 in the specialised loop. It repeats: three runs a side, one checksum for the twelve outputs and one for the six censuses. Every line of the old output that does not name `own64` is unchanged (`diff` of the two outputs without those lines: empty) |
| N4: a failed run left the specialiser's log (up to about 1 GB) in `--out`; `--compare-only` did not check that a census is not empty | `diff.sh` removes the log of a run that was not reduced when it exits for any reason, unless `P6_KEEP_SPESH_LOG=1`; `--compare-only` exits 4 on an empty census, as the run does | `n4-runs.txt`: with a stand-in for `nqp-m` that writes a log and fails (`failing-nqp.sh`), exit 4, "removed the specialiser's log of the failed run", and the directory holds no `.spesh.log`; with `P6_KEEP_SPESH_LOG=1`, exit 4 and the log is there. `n5-runs.txt`, last block: a copy of a run directory passes `--compare-only`, and with one census truncated exits 4 naming it |
| N5: the same-side refusal went by path only | `diff.sh` also refuses (exit 64, same opt-in) two `lib/libmoar.so` with the same sha256, and two that have the same sha256 once both prefix paths are blanked in both files | `n5-runs.txt`: a copy of the control's library in `.superpowers/p6/p6-y-base` is refused as "the same sha256"; the same file with the five occurrences of `/.superpowers/p6/p6-c-base` changed to `p6-y-base` (five differing bytes, another sha256: what `p6-prefixes.md` records for the same options built under another name) is refused as "the same sha256 once the two prefix paths are blanked", for all three program sets; the comparison alone on `b-zz-base` and `p6-c-base` (two commits) says neither. The scratch prefix is removed |

On N5: the plain sha256 named in the finding catches only a copied library, because a build writes its
prefix path into `libmoar.so`, so the same options built under another name differ in those bytes. The
second comparison is what catches a head built without its Zig REPR selected. It rests on builds of one
commit and one option set being equal but for the path, which is recorded for one pair
(`p6-c-base`/`p6-x-base` in `p6-prefixes.md`), not shown in general: a build that came out different for
another reason would not be refused, and would then have to pass the comparison on its merits.

Not done for section 11: the VMArray set was not re-run (no VMArray program changed; `diff.sh`'s new code
runs before the program set is looked at). The refusals of N5 were not tried on a real second build of the
control's options. `sh -n tools/bench/repr/diff.sh` is clean and `zig fmt --check src/zig build.zig
build/zig tools/zig` is clean.
