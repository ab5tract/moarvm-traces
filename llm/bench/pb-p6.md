# Ported-bugs interlude: P6int and P6num (Task 2, areas A, B, C, D)

Plan `traces/llm/plans/2026-12-06-ported-bugs-interlude.md` (Task 2), spec
`traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md` ("What each fix defines", areas A to D, and
"Amendments after task 1"). Written 2026-12-07. The raw files named are in `pb-p6-raw/` (copies of what the
runs left in `.superpowers/pb/task2/`, which is not committed) and in `ob-repro/pb-out-task2/`.

Every fix is made in the C (`src/6model/reprs/P6int.c`, `P6num.c`) and in the Zig
(`src/zig/6model/reprs/p6/int.zig`, `num.zig`, `shared.zig`) alike, a C commit and then a Zig commit, so
that a build with the box REPRs in C (`-Dzig-reprs=VMArray`) and the default build (all four in Zig) go on
printing the same lines.

## 1. Commits

MoarVM, branch `zig-ported-bugs`, in order (the branch's start is `ba905bb5a`; `1ab876daa` is Task 1's
pointer commit):

| commit | what | area |
|---|---|---|
| `0756b9f51` | traces pointer: the amended spec and plan, and Step 0 (traces `474e09d`) | - |
| `75c55e65f` | the unit tests of the fixed behaviour, before any fix (14 fail on it: section 4.1) | A, B, C |
| `06da51ea0` | C: read at 64 bits, check, then store; the deserializers read and check before they allocate; the two arms for a width of 0 removed | A, C |
| `0f59bb09c` | Zig: the same | A, C |
| `1b05cf264` | a correction of one unit test's child (section 4.3) | - |
| `d9d291a3b` | C: P6num's deserializer accepts 32 and 64 and says "num size" | B |
| `3a918559c` | Zig: the same | B |
| `43a7c6fa0` | C: the "used" byte of `MVMSTable`, the "composed" byte of the two REPR data structs, and every place that sets them but compose | D (the flag) |
| `1bbb6e31e` | Zig: the same, with the layout probes and a unit test of the two bytes | D (the flag) |
| `58f1ce770` | C: the refusal, and compose sets "composed" | D |
| `57d6ee2d9` | Zig: the same, and the unit tests of the refusal | D |
| `43911f13e` | Zig comments only: the C line numbers the doc comments name, and four notes about widths "a failed compose left" | - |
| `c7ee0108f` | the new cases of the differential programs | A, B, D |

Area C has no commit of its own: the deserializers' reads, checks and allocation are the lines area A
rewrites, as the spec allows; `06da51ea0` and `0f59bb09c` say so in their messages.

## 2. What changed, per area

### 2.1 Area A: a width is checked before it is stored

Before: `compose` narrowed `bits` to the REPR data's 16-bit field, stored it, and then checked it; `unsigned`
was stored after that at 16 bits (8 in the spec); the spec was remade last. A compose that threw left the
rejected width in the type and the old spec beside it. The deserializers narrowed the same way.

Now (P6int.c `compose` 154-206, `deserialize_repr_data` 223-244; P6num.c 114-148, 164-182; Zig `compose`
and `deserializeReprData` of `int.zig` and `num.zig`):

- `compose` reads `bits` into a 64-bit local, maps a C type code to its width, checks the 64-bit value with
  `width_is_supported` (P6int 1, 2, 4, 8, 16, 32, 64; P6num 32, 64), reads `unsigned` into a second local
  as 0 or 1, and only then stores the width, the signedness and the spec. A compose that throws, at either
  read or at the check, leaves the type as it was. A compose without the key (`integer`, `float`) does
  nothing; before, it remade the spec from the REPR data.
- `unsigned` is stored as 0 or 1 by compose and by the deserializer (any non-zero value is 1), so the REPR
  data, the spec and `MVMP6int_is_unsigned` agree.
- The deserializers read into 64-bit locals and check with the same function before anything is allocated
  or stored. A stored width of 65544 is refused, not read as 8.
- Message text: the format changes from `%d` to the 64-bit value (`%"PRId64"`, Zig `c.PRId64`), so the
  number printed is the one given or read: `MVMP6int: Unsupported int size (65544bit)` where the C printed
  `(8bit)` or accepted the width, `(-8bit)`, `(4294967297bit)`. The rest of the text is unchanged.

| | before | now |
|---|---|---|
| P6int compose | `MVMP6int: Unsupported int size (%dbit)`, the narrowed value | `MVMP6int: Unsupported int size (%"PRId64"bit)`, the value given |
| P6int deserializer | the same text, the narrowed value | the same text, the value read |
| P6num compose | `MVMP6num: Unsupported num size (%dbit)`, the narrowed value | `MVMP6num: Unsupported num size (%"PRId64"bit)`, the value given |
| P6num deserializer | `MVMP6num: Unsupported int size (%dbit)` (and 1, 2, 4, 8, 16 accepted) | `MVMP6num: Unsupported num size (%"PRId64"bit)` (area B) |

**The arms removed, with the argument (the spec's last bullet of area A).** Two arms existed only for a type
whose width is 0: `get_storage_spec`'s `repr_data->bits == 0` half (P6int and P6num: answer the static
default spec), and the `bits == 0` half of P6num's unbox rewrite. A width of 0 can be stored at three places
only, the writers of `repr_data->bits`: `type_object_for` (stores 64), `compose` (stores after
`width_is_supported`, which 0 fails) and `deserialize_repr_data` (the same check before the store). Nothing
else writes the field: `grep -n 'bits *=' src/6model/reprs/P6int.c P6num.c` shows those three and
`mk_storage_spec`'s copy into the spec, and the readers outside the two files (`p6-differences.md` D12) only
read. REPR data is not copied between STables (no `memcpy` of an STable or of REPR data of these REPRs; the
collector moves an STable whole). So no type holds 0, and both halves are removed, in the C and in the Zig.
What stays, as the controller settled: `get_storage_spec`'s test for missing REPR data, which a stub STable
read from a precompiled file reaches (`pb-survey.md`, U1). Also left: `mk_storage_spec`'s `default:` arms.
P6int's is the arm of the legal 8, 4, 2 and 1; P6num's (`default: spec->align = ALIGNOF(MVMnum64)`) is now
unreachable, since only 32 and 64 arrive, and is left as it is harmless and the same alignment as 64.

**OB30** closes by this: the spec's width and the REPR data's are stored together or not at all.

Reproduction (`ob-repro/PB-A-compose-width.nqp`, 24 checks; `PB-run.sh`):

| build | before (`ob-repro/pb-out/`) | after (`ob-repro/pb-out-task2/`) |
|---|---|---|
| box REPRs in C | `pb0-c3`: BUG in 20 of 24 checks, spesh and nospesh | `pbt-c3`: fixed (24 checks), both settings |
| default (Zig) | `pb0-zz`: BUG in 20 of 24 checks, both settings | `pbt-zz`: fixed (24 checks), both settings |

`ob-repro/OB30-attribute-width-spec-against-repr-data.nqp` printed `DIFFERENT` at the start (first call 120,
after 200,000 calls 305419896) and prints `same` on both builds now.

### 2.2 Area B: P6num's deserializer accepts num widths

Before, P6num's `deserialize_repr_data` accepted the integer widths (1, 2, 4, 8, 16, 32, 64) and said
`MVMP6num: Unsupported int size`. Now it asks the function compose asks (32, 64) and says
`MVMP6num: Unsupported num size (<the value read>bit)`. Commits `d9d291a3b` (C), `3a918559c` (Zig).

Since area A no compose stores another width, so only a crafted blob reaches the check; the reproduction and
the new `num.crafted.*` cases of `p6-serial.nqp` replace the REPR data in a written blob.

Reproduction (`ob-repro/PB-B-p6num-deserialize-widths.nqp`, 10 checks): BUG in 8 of 10 on `pb0-c3` and
`pb0-zz`, both settings; fixed (10 checks) on `pbt-c3` and `pbt-zz`, both settings.

### 2.3 Area C: the deserializer does not leak when a read throws (OB36)

Before, both deserializers allocated the REPR data and then read; a read that threw left the block
unreferenced. Now both read and check first and allocate after the last place that can throw. In the commits
of area A (`06da51ea0`, `0f59bb09c`).

Reproduction (`ob-repro/PB-C-run.py`: 100,000 failing loads of a blob whose read throws after the
allocation against 100,000 whose read throws before it, the bytes still allocated taken from mimalloc's
statistics; run without the specialiser): 15.7 bytes kept per load for P6int and for P6num on `pb0-c3` and
`pb0-zz` (BUG in 2 of 2 checks); 0.0 bytes per load on `pbt-c3` and `pbt-zz` (fixed, 2 checks). The unit
test "deserialize_repr_data checks what it read before it allocates, ..." counts the blocks the Zig
deserializer allocates when a width is refused or the blob ends early: none.

What a throw there leaves in a *repossessed* STable is not this leak and is not closed: OB38 (section 8).

### 2.4 Area D: a type that is composed or in use is not recomposed to something else

Before, every compose took effect: boxes and attribute slots that existed were then read through the new
width (D5), and the specialiser's fast box of a type composed afterwards wrote 64 bits into a narrower box.

Now a compose with its key whose result would be another width (P6int: or another signedness) than the type
has is refused when the type is **composed** or **has been used**:

- `MVMP6int: Type %s is already composed with another width or signedness`
- `MVMP6num: Type %s is already composed with another width`

(`%s` is the type's debug name, `<anon>` when it has none.)

**Note 2026-12-07 (Task 7, after the hand-back; the spec's "Amendment after the hand-back").** Those two
texts are now the refusal of a type that is **composed** (by a compose with its key, or read from a file),
whether or not it has also been used. A type that was **never composed and is in use** is refused with a
text of its own: `MVMP6int: Type %s is already in use and cannot be composed with another width or
signedness`, `MVMP6num: Type %s is already in use and cannot be composed with another width`. Which
composes are refused, the order inside compose and what a refused compose leaves are unchanged (C
`cb2293623`, Zig `0d5e680cc`; lists `pb-expected/D2.tsv`; `pb-evidence.md` section 16). Wherever this record
and the lists of Tasks 1 to 5 print the first text for a type that was only used (`compose.instance.first.*`,
`opaque.slot.type.unused`, the element types of the array's `elemtype.*` and `late.elemtype` cases, checks 5
and 6 of PB-D-recompose and PB-D-fast-emission), the builds from Task 7 on print the second.

A compose whose result is what the type is stays
accepted and changes nothing; so does the first compose of a type that is neither composed nor used. A
second compose that leaves `unsigned` out keeps the type's signedness, which with the same width is the same
result (settled by the controller). The order inside compose: read `bits`, map a type code, check the width,
read `unsigned`, the refusal, the stores; so an illegal width is reported as such whatever the type's state.

**"Composed"** is a byte added to the REPR data: `MVMuint8 composed` at the end of `MVMP6intREPRData` (the
struct goes from 16 to 18 bytes, the byte at offset 16) and of `MVMP6numREPRData` (14 to 16, at offset 14).
Set by a compose with its key that passed every check, and by `deserialize_repr_data`; 0 from
`type_object_for`.

**"Used"** is `MVMuint8 type_has_been_used` in `MVMSTable` (`6model.h`), in the padding at the struct's end:
offset 162, the struct stays 168 bytes (compile-time asserts in `shared.zig`, probes in
`src/zig/test/layout_probe.c`). `MVM_6model_note_type_used(st)` tests the byte before it stores it, so a
type in use is not written on every allocation. It is called:

| where | C | Zig |
|---|---|---|
| the REPR's `allocate`, now a function of its own (the slot was `MVM_gc_allocate_object` itself) | P6int.c 49-52, P6num.c 41-44 | `shared.allocate`, the slot of both tables |
| where the REPR's `spesh` emits a fast box (`sp_fastbox_i[_ic]`, `sp_fastbox_u[_ic]`; `sp_fastcreate` and `sp_bind_n`) | P6int.c `spesh` (`box_i`, `box_u`), P6num.c `spesh` (`box_n`) | `int.zig` `boxRewrite`, `num.zig` `spesh` |
| `deserialize_repr_data` (a type read from a blob counts as composed and as used) | both | both |
| P6opaque, where it lays an attribute slot out from a type: after the assignment to `flattened_stables[...]` in `compose` and in `deserialize_repr_data`, on the slot's type's STable whatever its REPR | P6opaque.c (4 lines) | - (P6opaque is C) |

Nothing is set where a fast allocation runs (the interpreter, the JIT): the byte is set once, when the
instruction is emitted. Neither byte is serialized: the format does not change.

**Where STables are made, and whether the byte can be right for each** (read; the stop rule's last item).
Every STable comes from `MVM_gc_allocate_stable`, which zeroes it: the REPRs' `type_object_for`,
`bootstrap.c` and the deserializer's stub (`serialization.c`). The collector moves an STable whole, with the
byte. A repossessed STable is the same STable (the byte stays, and `deserialize_repr_data` sets it again).
*Corrected 2026-12-07 (Task 3 Step 0): that sentence is true of the byte and wrong as a verdict on
repossession.* `deserialize_stable` frees the repossessed STable's REPR data (serialization.c 2535-2537) and
the REPR's `deserialize_repr_data` then stores whatever width and signedness the blob holds, without
comparing them with what the STable had, while `type_has_been_used` stays set and the boxes and slots laid
out at the old width exist. A blob with another width for a type in use therefore does what area D refuses
of a compose. A build with these fixes does not write such a blob (no compose changes the width of a type in
use), so it takes a crafted file or one written by a build before the fixes. Not fixed here: the comparison
has to be made in `serialization.c`, or on a copy of the STable. Entered as OB40 (section 8).
No code copies an STable; `MVM_repr_clone` of a type object returns the object. The boot types the
deserializer allocates directly, without the slot (`BOOTInt` for the int cache, `serialization.c`), are in
use from VM start: the int cache is filled through the slot (`intcache.c`, `MVM_repr_alloc_init`), and
nothing composes them. No place was found where the byte cannot be right. What it does not cover is in
section 8 (OB37, OB39).

Reproductions (`ob-repro/PB-D-recompose.nqp`, 22 checks; `ob-repro/PB-D-fast-emission.nqp`, 3 checks, added
in Step 0: a box in a branch that is specialised and never taken before the compose):

| program | before, `pb0-c3` and `pb0-zz` | after, `pbt-c3` and `pbt-zz` |
|---|---|---|
| PB-D-recompose | BUG in 16 of 22 checks, both settings | fixed (22 checks), both settings |
| PB-D-fast-emission, spesh | BUG in 3 of 3 checks | fixed (3 checks) |
| PB-D-fast-emission, nospesh | fixed (3 checks): nothing is emitted | fixed (3 checks) |

All "after" verdicts are of the scratch pair built at the task's last commit (`c7ee0108f`: `pbt-c3`,
`-Dzig-reprs=VMArray`, and `pbt-zz`, the default), run 2026-12-07 with the 1-minute load at 0.71 to 0.91
(`ob-repro/pb-out-task2/verdicts.tsv`, `load.log`, one file per program, setting and build). The same
verdicts were printed by the pair built at `57d6ee2d9`, before the two commits that change no code of the
library. The programs of the other areas still print their bug on this pair, as they must until their tasks
(PB-E 4 of 4, PB-F, PB-G 5 of 9, PB-H 3 of 11, as at the start).

## 3. The differential programs

### 3.1 The older cases against the lists

`diff.sh --programs=p6` with the programs as they were before `c7ee0108f`, base `pbt-c3` and head `pbt-zz`
built at `57d6ee2d9`: exit 0, lines p6int 2,541, p6num 528, p6str 195, p6-raku 956, p6-serial 106, the same
counts as at the start (`pb-p6-raw/diff-old-programs.log`). `pb-p6-raw/compare.py` holds the head's lines to
the start's (`pb-expected/base-lines/`) and to the lists:

| program | lines | changed | on A.tsv | on D.tsv | changed and unlisted | listed and unchanged or other |
|---|---|---|---|---|---|---|
| p6int | 2,541 | 243 | 186 | 57 | 0 | 0 |
| p6num | 528 | 77 | 72 | 5 | 0 | 0 |
| p6-serial | 106 | 29 | 29 | 0 | 0 | 0 |
| p6-serial-read (the cross-read) | 36 | 14 | 14 | 0 | 0 | 0 |

No line was added or removed. Every changed line is on a list with the text the list gives, and every listed
line changed (`pb-p6-raw/compare-old-programs.txt`, `findings: 0`). With `E.tsv` added the only findings are
its 13 rows, unchanged as they must be until Task 3. `p6str` and `p6-raku` print what they printed at the
start, both settings (`cmp` against `.superpowers/pb/base/diff-c4/`). No row of a list needed a correction
in this task.

### 3.2 The new cases

Commit `c7ee0108f`; the list is `pb-expected/new-cases.tsv`. All are after the older cases of their program,
so no older line moves; no older case is changed or removed.

| program | cases | lines |
|---|---|---|
| p6int-diff.nqp | `compose.unsigned.<v>.stores` (12 values); `compose.second.same.<bits>.<signed\|unsigned>.spec/.stores` and `compose.second.same.unsigned.omitted.spec/.stores`; `compose.instance.first.<box\|create\|clone>.<8\|16u>`, `.same`, `.attribute` | 50 (2,541 to 2,591) |
| p6num-diff.nqp | `compose.rejected.after64.<0\|16\|128>.spec/.stores`; `compose.second.same.<32\|64>.spec/.stores`; `compose.instance.first.<box\|clone>.32`, `.same` | 13 (528 to 541) |
| p6-serial.nqp | `int.crafted.<65544\|32768\|3\|0\|128\|m8>`, `int.crafted.unsigned.<2\|256>`, `num.crafted.<16\|8\|4\|2\|1\|3\|0\|128\|32\|64>`, `int.recomposed.after.read`: 19 cases of three lines (`.blob`, `.strings`, `.roundtrip`) | 57 (106 to 163; the cross-read 36 to 55) |

The crafted cases replace the REPR data of the written type in the blob (`with_repr_data`, as
`ob-repro/PB-A-compose-width.nqp` does it): since area A that is the only way to the deserializers' checks.
`num.crafted.32` and `num.crafted.64` are the controls of the crafting: the REPR data of a 32-bit and of a
64-bit type replaced by the width it has, which reads as `num.n32` and `num.n64` do, as the list says.
`int.recomposed.after.read` composes the type to 8 bits after its context was read and described; the
compose is registered by case name (`%after_read`) so that the cross-read's reader does it too.

### 3.3 The differential at the task's last commit

`diff.sh --programs=p6 --base=pbt-c3 --head=pbt-zz`, both built at `c7ee0108f`, with the programs of that
commit: **exit 0** ("identical", 3 runs a side, both settings; `pb-p6-raw/diff-tip.log`).

| program | lines, spesh and nospesh | at the start |
|---|---|---|
| p6int | 2,591 | 2,541 |
| p6num | 541 | 528 |
| p6str | 195 | 195 |
| p6-raku | 956 | 956 |
| p6-serial | 163 | 106 |

The cross-read is identical (55 lines a side; 36 at the start), the spesh census is identical (lines: p6int
1,783, p6num 178, p6str 133, p6-raku 490; at the start p6int 1,521, the others the same), and the two
settings print the same lines.

Against the start (`compare.py`, `pb-p6-raw/compare-tip.txt`) and the new-cases list
(`new-cases-check.py`, `pb-p6-raw/new-cases-tip.txt`), on the head's lines:

| program | changed | on A.tsv and D.tsv | added | added and as their rule says | removed |
|---|---|---|---|---|---|
| p6int | 243 | 243 | 50 | 50 | 0 |
| p6num | 77 | 77 | 13 | 13 | 0 |
| p6-serial | 29 | 29 | 57 | 19 `.roundtrip` lines; the other 38 are the cases' `.blob` and `.strings` lines | 0 |
| p6-serial-read | 15 | 14 | 19 | 19 `.read` lines | 0 |

**One changed line is on no list:** the cross-read's last line, `done: 35`, is now `done: 54`. It is the
number of cases the reader read, and 19 cases were added (section 3.2); the writer's `done: 1` is unchanged.
It follows from the new cases, not from a fix, and no list was changed for it: it is reported as a finding.
`p6str` and `p6-raku` print what they printed at the start, both settings.

`compare.py` and `new-cases-check.py` are in `pb-p6-raw/` with the four outputs they were run on
(`pb-p6-raw/tip-lines/`), so both can be run again without the builds:

```
python3 pb-p6-raw/compare.py pb-expected/base-lines pb-p6-raw/tip-lines pb-expected/A.tsv pb-expected/D.tsv
python3 pb-p6-raw/new-cases-check.py pb-p6-raw/tip-lines/head-p6int-spesh-1.out \
    pb-p6-raw/tip-lines/head-p6num-spesh-1.out pb-p6-raw/tip-lines/head-p6-serial-spesh-1.out \
    pb-p6-raw/tip-lines/head-p6-serial-read-spesh.out
```

## 4. Unit tests

`zig build test --summary all` at `c7ee0108f`, one selection at a time under `MemoryMax=10G`, with
`src/gen/config.*` removed before each (`pb-p6-raw/unit/unit.tsv` and the three logs):

| selection | exit | steps | tests | repr-test | load before | at the start |
|---|---|---|---|---|---|---|
| default | 0 | 107/107 | 302 of 314 passed, 12 skipped | 124 of 124 | 0.91 | 297 of 309, 12 skipped; repr-test 119 |
| `-Dzig-reprs=VMArray` | 0 | 107/107 | 302 of 314 passed, 12 skipped | 124 of 124 | 0.86 | the same |
| `-Dzig-reprs=false` | 0 | 107/107 | 302 of 314 passed, 12 skipped | 124 of 124 | 0.81 | the same |

No test fails; the steps that skip tests, and how many each skips, are the start's (the logs' lines that
name a skip differ from the start's in the summary line only). Five tests more than at the start: tests
were added for the fixed behaviour and tests that pinned a bug were removed or replaced (section 4.2).
`zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0 (`pb-p6-raw/unit/fmt.txt`).

### 4.1 Tests first

`75c55e65f` has the tests of areas A, B and C before any fix. On it the default selection ran 312 tests:
286 passed, 12 skipped, 14 failed (`pb-p6-raw/unit/tests-first-default.log`). The 14 are the tests of the
fixed behaviour; each passes from the commit of its area on. ~~The tests of area D came with the commits of
area D (`1bbb6e31e`, `57d6ee2d9`), not before them: they need the two bytes to exist to compile.~~

*Corrected 2026-12-07 (Task 3 Step 0; `git show 75c55e65f`, and the names in `tests-first-default.log`):*
`75c55e65f` already has the tests of area D that need no field: the refusal tests ("a compose to another
width or signedness is refused once the type is composed or used" in `p6int_test.zig`, "a compose to another
width is refused once the type is composed or used" in `p6num_test.zig`) and the allocate-slot tests ("the
Zig table's allocate slot marks the type: its first compose to another width is refused", one in each file).
These four are among the 14 failures of that commit, so the headline of section 1's row for `75c55e65f`
("A, B, C") should read "A, B, C, D". Only the test that reads the two bytes ("the type's used byte and the
REPR data's composed byte are set where the type is used and composed", one in each file) came later, with
`1bbb6e31e`: it needs the bytes to exist to compile. `57d6ee2d9` added no test; it changed the ones that
were there.

A path that throws is run in a forked child (`childRun` in `p6int_test.zig`): the child calls the function,
prints the type's state from an exit handler, and the parent reads "Unhandled exception: <message>" and the
state. That is how "a compose that throws leaves the type as it was" is checked at each place compose can
throw (the read of `bits`, the check, the read of `unsigned`, the refusal), on the C table and on the Zig
one (`both_sides`).

### 4.2 Tests that changed because they pinned a bug

| test (file) | what it required | why it changed |
|---|---|---|
| the `allocate` slot: the linked tables and the paper table of P6int (`repr_ops_test.zig`), and the slot assertions of `p6int_test.zig` and `p6num_test.zig` | the slot of P6int and P6num is `MVM_gc_allocate_object` itself | area D: the two REPRs have an `allocate` of their own that marks the type as used. P6str's slot is still `MVM_gc_allocate_object` and is still required to be. The deserializer's direct allocation of `BOOTInt` stays right: the type is in use from VM start (the int cache is filled through the slot) and nothing composes it |
| "a width the REPR data holds after a failed compose is stored as one byte" (P6int); "... or a deserialization is stored as 64 bits" (P6num) | what the functions do with a width of 3, 0, 128 or 16 in the REPR data | removed: no path stores such a width (area A) |
| `get_storage_spec`, the part for a width of 0 | the static default spec for `bits == 0` | replaced by a type that was never composed: the arm is removed (section 2.1) |
| the compose sequences of both files | one type composed through every width in turn; `unsigned` kept at its 16 bits; narrowed values accepted | one type per width (area D refuses the second compose); the narrowed values are now refusals with the value in the message; `unsigned` is 0 or 1 |
| "compose after a failed compose makes the spec from the width that was left" | D13 | replaced by "a compose that throws leaves the type as it was" |
| "MVMP6int_is_unsigned answers with the 16 bits ..." | the 16-bit `unsigned` (C3) | now "answers 0 or 1" |
| the `type_object_for` tests | boxed a value on the type and then composed the same type | the 64-bit box is made on a twin type: a first compose after a use is refused |
| P6num `copy_to` and the serialization tests | ran over 16, 8, 1, 0 as well | run on 32 and 64, the widths a type can have |
| "deserialize_repr_data narrows ..." (both files) | D14 | replaced by "reads the seven widths, and `unsigned` as 0 or 1" and "checks what it read before it allocates, and a type it read is composed and used" |

### 4.3 Two corrections of the tests themselves

- `1b05cf264`: the child of the deserializer test now enters the gen2 default before the read. A read past
  the blob's end goes through `fail_deserialize`, which leaves the gen2 default; without the enter the child
  died with "Cannot leave gen2 allocation without entering it" instead of the message under test.
- In `57d6ee2d9`: the test of the two bytes allocated on a zeroed stub STable with no REPR; the stub now has
  the table under test and the second-generation flag.

## 5. Suites and builds

### 5.1 The suites, against the base's verdict lists

`pb-maketest-driver.sh` with `nqp:pbt-zz rakudo:pbt-zz` (the checkouts as they are, every process mapping
the scratch default build's library: the probes name `.superpowers/pb/pbt-zz/lib/libmoar.so`), 2026-12-07,
`pb-p6-raw/suites/`:

| suite | exit | Files, Tests | result | load before | verdict list against the base's (`pb-base-raw/suites/`) |
|---|---|---|---|---|---|
| nqp (`prove -j0 -r -e ./nqp-m t/nqp t/hll t/qregex t/p5regex t/qast t/moar t/serialization t/nativecall t/concurrency`) | 0 | Files=150, Tests=13746 | PASS | 1.68 | `cmp` exit 0: 150 files, all `ok` |
| Rakudo `make test` | 2 | Files=600, Tests=11182 | FAIL | 1.55 | `cmp` exit 0: 600 files, one `notok` |

Rakudo's one failure is the base's: `t/04-nativecall/02-simple-args.t`, tests 17-18 of 24. The numbers of
files and tests are the base's. Neither output has a line with one of the refusals' texts ("already
composed", "Unsupported int size", "Unsupported num size": 0 lines in each).

The checkouts' precompiled files were written by a library of before the fixes and are read by the fixed
one here: they stay readable (every type read from them counts as composed and as used, and nothing composes
one to something else).

### 5.2 The nqp build and the Rakudo build under the fixed library

Not asked by Step 7; the spec's stop rule names the builds. `pb-survey-raw/run-survey.sh` with the library
of `pbt-zz` and the stages `nqp-build rakudo-build`: plain copies of the two checkouts outside every
repository, configured as the checkouts are, `make clean` then `make`, nothing installed
(`pb-p6-raw/builds-under-pbt-zz-stages.log`):

| stage | time | load before | exit | the built runner maps |
|---|---|---|---|---|
| nqp build | 00:32:27 to 00:32:45 | 1.17 | 0 | `.superpowers/pb/pbt-zz/lib/libmoar.so` |
| Rakudo build | 00:32:46 to 00:36:21 | 1.19 | 0 | the same |

No line of either build's output has a refusal's text. The built `nqp-m` refuses a second compose to another
width with area D's message and the built `rakudo-m` runs a program with `int8`, `num32` and `uint16`
natives. **No refusal was met in a build or a suite.** The spectest was not run (Step 7 does not have it;
it is Task 5's).

### 5.3 The scratch builds and the exports

Built one at a time by `pb-base-raw/build.sh` at `c7ee0108f` (`pb-p6-raw/builds.tsv`; the rows of
`57d6ee2d9` are the first pair, section 3.1):

| prefix | options | finished | seconds | load before | libmoar.so bytes | `.text` bytes | at the start (`pb0-c3`, `pb0-zz`) |
|---|---|---|---|---|---|---|---|
| `pbt-c3` | `-Dzig-reprs=VMArray` | 00:16:20 | 45 | 0.25 | 11,360,216 | 2,361,221 | 11,359,192 and 2,360,533 |
| `pbt-zz` | (default) | 00:16:58 | 38 | 1.13 | 11,360,536 | 2,361,461 | 11,359,768 and 2,360,853 |

`moar --version` of both: `2026.11-462-gc7ee0108f`, built with JIT support. The library's code grows by
688 bytes with the box REPRs in C and by 608 with them in Zig.

Exports (`nm -D --defined-only`, the names sorted): 3037 symbols in each, and each list is byte-identical to
the start's of its selection and to the other's (`pb-p6-raw/exports/exports-cmp.txt`: three `cmp`, exit 0).
`MVM_6model_note_type_used` is a static inline function and adds no symbol. `pbt-zz` runs nqp through the
runner and reports its own prefix (`exports/boot.txt`).

Both prefixes are removed at the task's end, as the plan has it; `pb0-c4`, `pb0-c3` and `pb0-zz` are
untouched.

## 6. Step 0 and the lists

Step 0 (traces `474e09d`, before any fix) brought the records in line with the amendments: `pb-survey.md`
(the native-call rows are CStruct and its kin, not boxes; test code does compare the `allocate` slot),
`pb-mechanism.md` (a dated note: the flag is a byte of `MVMSTable`), `pb-expected/generate.py` (area H's
code taken out; each open assumption settled or marked void), `H.tsv` header only, `new-cases.tsv`
restated, `PB-D-recompose.nqp` extended and `PB-D-fast-emission.nqp` added. A.tsv to G.tsv came out
byte-identical when the lists were generated again. Those are the only corrections of lists; none was needed
after a fix (section 3.1).

## 7. Departures from the plan

1. **The C commit of the flag carries the Zig layout asserts** (`43a7c6fa0`: the `@sizeOf` and `@offsetOf`
   lines of `int.zig` and `num.zig`). The Zig REPRs assert the size of the C structs at compile time; a C
   commit that grows a struct without them does not build in the default selection.
2. **Compose sets "composed" in the refusal commits** (`58f1ce770`, `57d6ee2d9`), the field and the
   deserializer's store are in the flag commits. Setting it in compose without the refusal would have
   changed nothing a test could see.
3. **The child helper of the unit tests lives in `p6int_test.zig`** and `p6num_test.zig` imports it;
   `p6_support.zig`, where it would belong, is not on the task's file list.
4. **`layout_probe.c` is `src/zig/test/layout_probe.c`**, not under `src/zig/6model/test/` as the task's
   list has it.
5. **P6opaque's two calls are placed literally at the slot's assignment.** A class compose that throws
   later (another attribute refused) still leaves the earlier attribute types marked as used.
6. **A reproduction was added** (`ob-repro/PB-D-fast-emission.nqp`) for the emission site, which no check
   of `PB-D-recompose.nqp` reached.
7. **The emission sites and P6opaque's two calls have no unit test of their own.** The unit tests cover the
   slot, the deserializer and the refusal on both tables; the specialiser's sites and P6opaque are covered
   by `PB-D-fast-emission.nqp`, `PB-D-recompose.nqp` and the differential cases
   `compose.instance.first.attribute` and `opaque.retyped.*`.
8. **A commit of comments** (`43911f13e`) that the plan does not name: the Zig doc comments cite the C by
   line, and the fixes moved the lines.
9. **The nqp build and the Rakudo build were run** under the fixed library (section 5), which Step 7 does
   not ask for; the spec's stop rule names them.

## 8. Found outside the areas

Entered in `cfix-open-bugs.md`, not fixed here, not reproduced in new Zig code:

- **OB37** (the known limit the owner ruled to record): the refusal is not airtight between threads. The
  windows are named in the entry: a compose that reads the byte clear while another thread allocates the
  type's first object; the specialiser emitting a fast box while a compose changes the width; two composes
  of one fresh type at once; the unsynchronized byte itself.
- **OB38**: `serialization.c` frees a repossessed STable's REPR data and leaves the pointer; a
  `deserialize_repr_data` that then throws leaves it dangling (a later read, and a second free). Shared C,
  not a file of this task; by reading only. *Corrected 2026-12-07 (Task 3 Step 0):* the window is wider. The
  block is freed before anything else of the STable is read (serialization.c 2535-2537), so any throw between
  there and the store at the end of `deserialize_repr_data` leaves the pointer dangling; the entry lists the
  reads in between.
- **OB39**: only P6opaque marks a type as used when it lays storage out from it. CStruct, CUnion and
  CPPStruct lay inlined members out from a type's spec and VMArray and MultiDimArray take an element's size
  from it; none marks the type. A type that is composed first, or read from a file, is covered; one that is
  used as a member or element type and only then composed for the first time is not. By reading only.
  *Corrected 2026-12-07 (Task 3 Step 0):* CArray was missing (it fixes the element size at compose and reads
  and writes through the element type's box functions at its present width), and the entry now says per REPR
  and per direction what happens: a widened type damages memory in CStruct, CPPStruct, CUnion and CArray, a
  narrowed one gives wrong values there; VMArray and MultiDimArray never read through the element type, so
  the harm is wrong values after a serialization round trip of the array type. A first compose of a type that
  was never composed can only narrow it (it starts at 64 bits, the widest), so the memory-damage direction
  needs OB40 or a window of OB37. VMArray's case is for Task 4 of this interlude; the others are open for the
  next campaign.
- **OB40** (added 2026-12-07, Task 3 Step 0): a repossession stores the blob's width in a P6int or P6num type
  that is in use, without comparing (section 2.4's correction). By reading only; not fixed here.

Noted, no entry:

- A stub P6int or P6num STable (no REPR data yet) answers `get_storage_spec` with the 64-bit default,
  whatever the type will be once read (`pb-survey.md`, U1). Unchanged; the test for missing REPR data stays.
- P6num's `mk_storage_spec` `default:` arm is unreachable since area A (section 2.1) and left.

## 9. What rests on a run and what on reading

On a run: the reproductions before and after, on both builds and both settings; the differential (exit 0,
the line counts, the comparison with the lists, the new cases against their rules); the unit tests in three
selections; the exports; the two suites; the two builds.

On reading only:

- that no path stores a width of 0 (section 2.1): the writers of `bits` were found with `grep` and read;
- the audit of where STables are made and copied (section 2.4);
- the thread windows of OB37, and OB38 and OB39: none was run;
- that the P6opaque calls cover `deserialize_repr_data` of a class: the differential's
  `compose.instance.first.attribute` and `PB-D-recompose.nqp` run the compose path; the class read from a
  blob with an attribute type that is then composed for the first time is not run (such a type is itself
  read from the blob and so already counts as composed and used);
  *2026-12-07 (Task 3 Step 0): the last half is not the whole truth, and the call gets a case.* The attribute
  type need not come from a blob: a class's blob names it by its context's handle and its index there, and
  the reader's process can hold, under that handle and index, a live type that it made itself and never
  composed or used. Then P6opaque's call in `deserialize_repr_data` (P6opaque.c 1175) is the only thing that
  marks the type, and a first compose of it to another width is refused with the call and accepted without
  it. Task 3 adds that as the case `opaque.slot.type.unused` of `p6-serial.nqp` (the cross-read is the half
  that isolates the call: in the writer's own process the class's compose has marked the type already);
  `pb-layout.md` has the run, with the line the reader prints when the call is taken out;
- that the JIT needs no change: it emits no fast box of its own, it compiles the instructions the `spesh`
  functions emitted;
- the C deserializers' allocation count on a throw is shown by `PB-C-run.py`'s measurement, not by a unit
  test (the unit test counts the Zig side's blocks).
