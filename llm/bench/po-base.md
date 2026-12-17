# P6opaque: what the C REPR prints (the C baseline)

> **Current C reference: `e35468d15`** (po-interlude.md section 4, seventh run, 2026-12-17, with P6opaque in C on po-c-base;
> the sixth run of 2026-12-16 named `d66b807a7`, the fifth `817a08d33`, the fourth of 2026-12-15 `d82d6761b`, the third
> `f95602a80`). The
> library's C changed between `d82d6761b` and `817a08d33` (the rulings on the gate's ASan stop: OB234, OB235, OB237,
> OB238; po-evidence.md sections 4-4.4) and between `817a08d33` and `d66b807a7` (Task 8's code fix wave:
> `MIN_VERSION` 24, comments, OB240; po-evidence.md sections 6-6.5) and between `d66b807a7` and `e35468d15`
> (repossession in serialization.c: OB241-OB243; po-evidence.md sections 6.6-6.7); the baseline below was not
> re-run at `d82d6761b`, `817a08d33`, `d66b807a7` or `e35468d15`. The baseline below was first
> taken at `4af5a87b0`; section 10 ("After the review") re-ran Steps 4-5 on po-r-base at `f95602a80`, and the
> vtable dump and probes are unaffected (P6opaque.c is unchanged between the two). Section 10's outputs and
> censuses are the ones Tasks 4-7 compare against.
>
> **Line numbers** of the C files: sections 1-9 cite `4af5a87b0`'s source, section 10 `f95602a80`'s. The two
> differ only in `reprconv.c` and `NativeRef.c` (OB221-OB223), so `P6opaque.c`, `interp.c` and `optimize.c`
> lines hold for both, and the `reprconv.c` lines of section 8 (751, 769, 925-934) are `4af5a87b0`'s.

```
Date:      2026-12-13
Campaign:  P6opaque in Zig, Task 3 "The C baseline" (plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md;
           spec traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, section 2)
Programs:  tools/bench/repr/p6opaque-attrs.nqp, p6opaque-autoviv.nqp, p6opaque-box.nqp, p6opaque-mixin.raku,
           p6opaque-serial.nqp, p6opaque-errors.nqp; runner tools/bench/repr/diff.sh --programs=p6opaque
C reference: MoarVM 4af5a87b0; prefix .superpowers/pb/po-r-base, built at a124b944e (po-raw/builds.tsv row of
           2026-12-12 12:46:51; the commits from 4af5a87b0 to the checkout's d21f2e7f7 change only the traces
           pointer). P6opaque is C in every -Dzig-reprs selection; po-r-base is the default selection.
nqp:       /tmp/claude-1000/tune-zig-prefix/bin/nqp-m, the installed nqp of 0a9a097f8 ("nqp version
           2026.11-19-g0a9a097f8"); the nqp checkout is at aedc16465, which adds one test file change to it
           (t/nativecall/01-basic.t)
Rakudo:    the checkout's rakudo-m, 96e42c25eb ("v2026.11-51-g96e42c25eb"), with RAKUDO_NO_PRECOMPILATION=1
           (diff.sh's setting; nothing was written into a precompilation store)
Raw:       traces/llm/bench/po-raw/base/
Commits:   MoarVM 31584addd (the programs, diff.sh, spesh-census.py, README), 1e1430b5f (the table dumps
           and the layout probes), both on d21f2e7f7
```

This is the record of how the C P6opaque behaves before any Zig P6opaque exists. Task 4 onwards run the same
programs on builds with the Zig REPR and compare line by line, census line by census line, against what is
kept here.

Section 10, "After the review" (2026-12-13), corrects sections 5 and 6, changes the box program and the
census, and records Steps 4 and 5 again on the C of f95602a80; sections 1 to 9 are kept as they were written.

## 1. What was measured, what was not done

Measured (a file in the raw directory holds each):

- The six programs on po-r-base against itself, three runs a side, with each of the four settings `spesh`,
  `nospesh`, `spesh-async` and `nojit`, the serialization cross-read, the spesh census of every `spesh` run
  and every setting against the first: `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async
  nojit"`, twice (section 3; `repeat.sh`, `repeat-1.log`, `repeat-2.log` and their load, libmoar and
  sha256 files; one output, one census per program and the cross-read output from run 1; the log of
  an earlier failed attempt in `repeat-failed.log`).
- The old sets with the new runner: `diff.sh --programs=all` on po-r-base against itself, with the scripts
  of d21f2e7f7 and with the new ones, every output file compared (section 4; `old-sets.sh`,
  `old-sets.txt`, `old-sets-old.log`, `old-sets-new.log`, `old-sets-new.sha256`).
- The hook arms each program reaches, from the whole specialiser log of one blocking `spesh` run of each
  program (section 5; `coverage.sh`, `coverage.txt`).
- The throw sites of P6opaque.c each program reaches, from the `DIED` lines of run 1's outputs (section 6;
  `sites.py`, `sites.txt`).
- The dump of the C table (section 7; `unit-dump.log`) and `zig build unit-test` with the new layout
  probes (`unit-probes.log`).
- The finding of section 8.1 (`casattr-null-witness.nqp`).

Not done:

- No spectest and no `make test` of nqp or Rakudo: Task 3 changes no library code.
- No safe, debug or sanitizer build was run; valgrind and rr were not used.
- No Zig P6opaque exists; every run compares the C reference with itself.
- No benchmark.

## 2. The programs

Every line is `<case name>: <result>`; a caught exception prints `<case name>: DIED <message>`. Each program
exits 0 with nothing on stderr. Nothing printed varies from run to run (no addresses, object ids, hash
order or timings; of the threaded cases only the totals; a num as the hex digits of its 64 bits, a long
string as its length and SHA-1). Every program but `p6opaque-serial.nqp` prints the same bytes on all four
settings, which `diff.sh` checks; `p6opaque-serial.nqp` does too (section 3), though `diff.sh` does not
hold it to that. Each specialised case is a loop of at least 100,000 iterations whose result is a checksum.

| Program | Lines (DIED) | Census lines | What it drives |
|---|---|---|---|
| `p6opaque-attrs.nqp` | 1520 (29) | 1480 | Hand-made classes laid out four ways: one class (`single.*`), a parent and a child (`inherit.*`), two parents, the REPR data's MI flag (`mi.*`), an nqp class with hints (`hinted.*`). Per layout every kind (object, int8-int64, uint8-uint64, num32, num64, str, a flattened P6bigint) bound with each value of its kind (the edges of its width, signed and unsigned) and read with every read op, a patterned bind, a clone, boxed reads, `bindattr` of a box; `hint.*` (the hinted ops), `bindbox.*` and `kind.*` (a mismatched box, a type object, the wrong kind). `replaced.*`: an object reblessed through six mixins with one attribute more each, a collection after each, then every attribute read (Review Focus 3). `container.*`: OB67, a container object reblessed to a mixin type and read in a loop (`decont`). `loop.*`: 100,000-iteration bind and read loops per attribute, compiled per attribute (routines `census_<layout>_<attribute>_<op>`), and object creation loops. |
| `p6opaque-autoviv.nqp` | 63 (14) | 60 | Auto-vivification from a list, a hash, a P6opaque template object and a type object, absent, and bound to null, on a plain and a mixin type, with `attrinited` before and after (X3). The atomic attribute operations (`casattr`, `atomicbindattr`, atomic load and store through attribute references, `atomicinc_i`, `atomicdec_i`, `atomicadd_i`, `cas_i`) on one thread, then from four threads at once, 25,000 times each, only the totals printed (`threads.*`: 100000, 300000, 100000); the X2 and X8 refusals. Loops of vivifying reads of fresh objects, plain, mixin, reblessed, and of an nqp class. |
| `p6opaque-box.nqp` | 706 (388) | 332 | Twelve box types (int, int32, uint, int and uint (X1), int, uint and num, num, num32, str, a P6bigint alone and with another attribute, all of int, num and str, and one without a box target), 53 lines each: `box_*`, `unbox_*`, `decont_*` of each value, the storage spec's `can_box` (X1, through the can-unbox-to-* syscalls), the refusals. `uint.*`: the uint edges of Review Focus 2 (0, 2**31-1, 2**31, 2**63-1, 2**63, 2**64-1 through `box_u`, `unbox_u`, `decont_u`) and the negatives into a uint (-1 wraps; -2**31, -2**63 and -2**64, big integers in a P6bigint, are refused: R13/R14). `m10.*`: a P6bigint box reblessed to a mixin type, its big-integer ops and a hot `bool_I` (M10). `del.*`: the positional and associative delegates, bound, unbound with an auto-viv value (vivified) and without (nqp's `@!`/`%!`: VMNull refuses, R21), and a type without a delegate. `loop.*` per box type. A read of a type object prints `refused` without the message (section 8.2). |
| `p6opaque-mixin.raku` | 34 (4) | 196 | Rakudo: a class with roles R1 to R8 mixed in with `does`, a collection between each, every attribute read after each and after all (Review Focus 3), the object written, cloned and mixed into again; `but` and a chain of `but`; `Int`, `Num` and `Str` objects mixed into (box reads through the replaced body; small, zero, seven and big values in loops: M10 through Rakudo's operators); the refusals of `does` (a type object, a `Buf`, an `Array`, an attribute clash) and of `rebless` (not a mixin, another class); loops over constants and boxes of known values (the hook's literal arms). |
| `p6opaque-serial.nqp` | 52 (2) | not taken | One serialization context per case, 17 cases: every attribute kind (four objects: untouched, all ones, distinct values, a big integer past 64 bits with a 3000-character string), inheritance, two parents, auto-viv values (an empty and a vivified object), eight box types, delegates, a reblessed object with a replaced body and a fresh mixin object, objects that refer to each other and to themselves, a class without attributes, and an uncomposed type (refused by the writer: blob `DIED`, site 1210). `.blob`, `.strings`, `.roundtrip`; `--read=FILE` prints `.read`. The reader asks for every object, collects, writes the nursery over and collects again before it describes. |
| `p6opaque-errors.nqp` | 132 (119) | 119 | One case per throw site a program can reach (section 6), with its message; the deserializer's sites through blobs crafted from one the program serialized, by a parser and writer of the REPR data's row (`parse_row`, `emit_row`, `read_crafted`). |

The interlude's behaviours (`po-interlude.md`) and where they are driven: R13/R14 `uint.negative.*` (box);
X1 `*.can_box` and the IntUint types (box); X2, X8 `atomic.*` (autoviv, errors); X6 `flattened.*`
(errors); X3 the auto-viv cases (autoviv) and the vivified delegates (box `del.*`); R21 the unbound nqp
`@!`/`%!` delegates (box `del.*.unbound`); OB67 `container.*` (attrs); M10 `m10.*` (box) and the mixed
`Int` loops (mixin).

Left out on purpose:

- **X13** (OB216, R17): a hot `bool_I` of a type object, lowered by the specialiser without a concreteness
  fact. Fixed in the interlude in `src/spesh/optimize.c`, which is shared code that no Zig P6opaque
  replaces; its probe row (`ob-repro/P6O-X11-get_bigint_offset/`) keeps it. A case here would test the
  specialiser, not the REPR.
- **R20's open case** (OB203 remainder): a delegate bound to a type object. It stays open and crashes; the
  ruling is that no test reproduces it on purpose.
- **OB217's pattern** (R22): a hot sub whose `try` overwrites a variable set before it and whose `CATCH`
  does not set it. The specialised code drops the first write. Every `try` in these programs sets the
  result in its `CATCH` too (`t()`, `read_or_died`, `read_one`).

## 3. Repeatability on the C reference (Step 5)

`repeat.sh <scratch> po-raw/base` ran `P6_ALLOW_SAME_SIDE=1 diff.sh --programs=p6opaque --settings="spesh
nospesh spesh-async nojit" --base=po-r-base --head=po-r-base` twice, under `MemoryMax=10G`:

| Run | Start (CET) | Took | Exit | `diff.sh`'s last line |
|---|---|---|---|---|
| 1 | 2026-12-13 03:02:45 | 207 s | 0 | identical (3 runs a side; cross-read identical; spesh census identical; the settings spesh nospesh spesh-async nojit print the same lines) |
| 2 | 2026-12-13 03:06:12 | 208 s | 0 | the same |

Lines per run file, every setting alike: attrs 1520, autoviv 63, box 706, mixin 34, serial 52, errors 132;
census lines: attrs 1480, autoviv 60, box 332, mixin 196, errors 119. Within a run, each side's three runs
per setting are identical (the repeatability check), the base's equal the head's, and every setting prints
the first setting's lines. Across the two runs, all 342 output files (`repeat-<n>-sha256.txt`, load and
libmoar logs excepted) have the same checksums, so the two runs agree byte for byte too; there are 13
distinct checksums in a run (one per program output over both sides and all settings, one per census, the
serial cross-read, and the empty stderr files). `p6opaque-serial.nqp`, which `diff.sh` does not hold to
the same-lines rule, prints the same bytes on all four settings as well (its 24 run files have one checksum;
its 8 cross-read outputs another).

Earlier attempts, kept as part of the record:

- The first run of Step 5 (02:42, `repeat-failed.log`) exited 2: the census of `p6opaque-autoviv.nqp` was
  not repeatable. The threaded `casattr` body had a retry `getattr_o` inside an inner loop that ran only when
  two threads collided; whether the specialiser had seen it run before it specialised the body decided
  whether the census line was `sp_get_o ... # getattr_o of '$!object' in Atomic` or the unrewritten
  `getattr_o`. Following the plan (remove the varying text, not the case), the `cas_i` and `casattr` loops
  now have one read and one swap per round and retry by not counting the round; the totals and the case are
  unchanged. Eight runs of the changed program on the four settings then gave one census and one output
  (scratch, not kept), and the second full pair of runs (02:51 and 02:55) exited 0 twice.
- After that pair, two subs were added to `p6opaque-mixin.raku` to reach the hook's two literal comments
  (section 5), and the pair above was run again on the final programs. The 02:51 and 02:55 results were
  overwritten by these.
- A first trial of the whole set (before the serial program was final) failed at a parse error in
  `p6opaque-mixin.raku` (`callsame // ''` parsed as a regex), fixed to `callsame() // ''`; a second trial
  passed.

## 4. The old sets are unchanged (Step 4)

`old-sets.sh d21f2e7f7 <scratch> po-raw/base` extracted `tools/bench/repr` of d21f2e7f7 (the scripts before
Steps 2 and 3) with `git archive`, then ran `diff.sh --programs=all` on po-r-base against itself
(`P6_ALLOW_SAME_SIDE=1`, default settings) with the old tree's `diff.sh` (which runs the old
`spesh-census.py`) and with the working tree's, one after the other, and compared every output file of the
two directories (`load.log`, which holds the load before each run, excepted). `old-sets.txt`: the old and new
checksums of both scripts (`diff.sh` 7eb03633dbafd3bc against c880a45c58fbfc16, `spesh-census.py`
6e34914c124eff37 against 3fc9e117fb40e8b4), the VMArray and P6 programs the same in both trees, old run
02:27:29-02:34:52 exit 0, new run 02:34:52-02:42:13 exit 0, 266 files in each directory, **0 differing**.
The checksums of the new run's files are in `old-sets-new.sha256`. This was the second such run; a trial
run at 01:53 (on scripts edited since) gave the same result.

## 5. The hook arms each program reaches

`coverage.sh` ran each program once more with `MVM_SPESH_BLOCKING=1` and `MVM_SPESH_LOG`, and counted, in
the whole log, the lines that show each arm of P6opaque's `spesh` hook: the instruction the arm makes
together with the comment the hook writes on it (`# [NNN] <comment>`). The log prints the comment after a
rewritten instruction and on a line of its own before one the hook left as it was. The counts include the
specialisations of nqp's and Rakudo's own code (the compiler, `NQPMu`, Rakudo's setting), which is why
`sp_getvt_o` runs to hundreds in every program; which arms the programs' own routines reach is in the
censuses (`<program>.census`). The box_i/box_u rewrites to `sp_fastbox_i(_ic)` and `sp_fastbox_u(_ic)` are
P6int's hook (the same comment text) and are not counted; the box_n/box_s comments are also P6num's and
P6str's, so the types they name are listed under the table.

| Arm (what the hook makes) | attrs | autoviv | box | mixin | serial | errors |
|---|---:|---:|---:|---:|---:|---:|
| create: sp_fastcreate | 91 | 39 | 50 | 111 | 54 | 65 |
| getattr_o: sp_get_o | 35 | 25 | 25 | 44 | 23 | 22 |
| getattr_o: sp_getvt_o | 995 | 374 | 534 | 1072 | 585 | 794 |
| getattr_o: sp_getvc_o | 0 | 3 | 0 | 24 | 0 | 0 |
| getattr_o: sp_p6oget_o (mixin) | 4 | 2 | 0 | 0 | 0 | 0 |
| getattr_o: sp_p6ogetvt_o (mixin) | 2 | 2 | 0 | 51 | 0 | 0 |
| getattr_o: sp_p6ogetvc_o (mixin) | 0 | 6 | 0 | 4 | 0 | 0 |
| getattr_i: sp_p6oget_i | 351 | 176 | 182 | 288 | 228 | 275 |
| getattr_i: sp_p6oget_i32 | 27 | 15 | 16 | 10 | 20 | 18 |
| getattr_u: sp_p6oget_u | 12 | 2 | 2 | 2 | 2 | 4 |
| getattr_u: sp_p6oget_u32 | 16 | 6 | 6 | 6 | 6 | 9 |
| getattr_n: sp_p6oget_n | 13 | 0 | 0 | 0 | 0 | 0 |
| getattr_s: sp_p6oget_s | 123 | 61 | 72 | 129 | 77 | 89 |
| bindattr_o: sp_bind_o | 306 | 128 | 162 | 315 | 158 | 227 |
| bindattr_o: sp_p6obind_o (mixin) | 4 | 0 | 0 | 34 | 0 | 0 |
| bindattr_i: sp_p6obind_i | 363 | 149 | 171 | 322 | 207 | 242 |
| bindattr_i: sp_p6obind_i32 | 17 | 1 | 4 | 6 | 6 | 6 |
| bindattr_u: sp_p6obind_u | 4 | 0 | 0 | 0 | 0 | 0 |
| bindattr_u: sp_p6obind_u32 | 3 | 0 | 0 | 0 | 0 | 0 |
| bindattr_n: sp_p6obind_n | 17 | 0 | 0 | 0 | 2 | 2 |
| bindattr_s: sp_p6obind_s | 55 | 14 | 24 | 28 | 23 | 31 |
| getattr/bindattr _i/_u commented, left as it is (the comment on its own line) | 84 | 0 | 0 | 4 | 0 | 0 |
| box_i: sp_fastbox_bi | 0 | 0 | 1 | 0 | 0 | 0 |
| box_i: sp_fastbox_bi_ic | 0 | 0 | 0 | 11 | 0 | 0 |
| box_u: sp_fastbox_bu | 0 | 0 | 0 | 0 | 0 | 0 |
| box_u: sp_fastbox_bu_ic | 0 | 0 | 0 | 0 | 0 | 0 |
| box_i/box_u: could have made literal | 0 | 0 | 0 | 1 | 0 | 0 |
| box_n: sp_fastcreate + sp_bind_n (P6num writes the same comment; types below) | 3 | 0 | 1 | 8 | 0 | 0 |
| box_s: sp_fastcreate + sp_bind_s_nowb (P6str writes the same comment; types below) | 129 | 52 | 82 | 167 | 64 | 69 |
| box_s: would have known literal value | 0 | 0 | 0 | 1 | 0 | 0 |
| unbox_i, decont_i, unbox_u, decont_u: const_i64 (unboxed literal) | 0 | 0 | 0 | 14 | 0 | 0 |
| unbox_i/decont_i: sp_p6oget_bi | 0 | 0 | 6 | 7 | 0 | 0 |
| unbox_u/decont_u: sp_p6oget_bu | 0 | 0 | 0 | 0 | 0 | 0 |
| unbox_n/decont_n: const_n64 (unboxed literal) | 0 | 0 | 0 | 1 | 0 | 0 |
| unbox_n/decont_n: sp_p6oget_n | 0 | 0 | 4 | 9 | 0 | 0 |
| unbox_s/decont_s: sp_getspeshslot (unboxed literal string) | 0 | 0 | 0 | 1 | 0 | 0 |
| unbox_s/decont_s: sp_p6oget_s | 0 | 0 | 4 | 4 | 0 | 0 |
| default: reprop unsupported (any type) | 131 | 65 | 68 | 66 | 75 | 75 |

- attrs: box_n into a BOOTNum (3), box_s into a BOOTStr (126), box_s into a str (3)
- autoviv: box_s into a BOOTStr (52)
- box: box_n into a NumBox (1), box_s into a BOOTStr (81), box_s into a StrBox (1)
- mixin: box_n into a Num (8), box_s into a BOOTStr (160), box_s into a Str (7)
- serial: box_s into a BOOTStr (64)
- errors: box_s into a BOOTStr (69)

Reached by the programs' own routines (from the censuses): every attribute arm (object, auto-viv type
object and container, plain and mixin; int64, int32, uint64, uint32, num64, str get and bind; the 8- and
16-bit attributes commented and left), `sp_fastcreate`, `sp_fastbox_bi`
(`BigBox` in box.nqp) and `sp_fastbox_bi_ic` (Rakudo's `Int`), the box_n and box_s arms (`NumBox`,
`StrBox`, Rakudo's `Num` and `Str`), `sp_p6oget_bi`, `sp_p6oget_n`, `sp_p6oget_s` from unbox and decont,
the literal arms `const_i64` and `const_n64` (mixin, `known_int`, `known_num`), and the two comments on a
box of a known value ("could have made literal", "would have known literal value": mixin's
`box_literal_int` and `box_literal_str`). The string literal arm (`sp_getspeshslot`, "unboxed literal
string") is reached by mixin's `known_str` (one line in its log); the census does not keep
`sp_getspeshslot`. The default arm's comment ("reprop ... unsupported in P6Opaque") is written for every
op the hook has no arm for, in every program.

Not reached by any program: `box_u` into a P6bigint box target (`sp_fastbox_bu`, `sp_fastbox_bu_ic`) and
`unbox_u`/`decont_u` from one (`sp_p6oget_bu`). They need a P6opaque type whose uint box target is a
P6bigint; compose makes a P6bigint the int box target only, and the reader refuses a uint slot of a
P6bigint from a blob (X5). The arms stay in the census set for the Zig hook, which ports them.

## 6. The throw sites

P6opaque.c (at 4af5a87b0) has 77 `MVM_exception_throw_adhoc` and `MVM_exception_throw_adhoc_free` calls.
`sites.py` turns each format string into a pattern and matches it against every `DIED` line of run 1's six
outputs (`sites.txt`: line, programs, first case, format). 61 sites are reached; 16 are not, for the reasons
below. A message that a program prints in brackets (`p6opaque-box.nqp` prints a refused read as `[message]`
inside a line) is not a `DIED` line, so `sites.txt` names only `p6opaque-errors.nqp` for some sites that
`p6opaque-box.nqp` reaches too; every reached site is reached by `p6opaque-errors.nqp`, and 14 by another
program as well (256, 263, 419, 428, 548, 557, 576, 610, 640, 674, 707, 1210, 1807, 1827).

Sites that share one format string cannot be told apart by their message. Reading the code:

- 852 and 857 ("missing attribute name"): both reached; 852 by `compose.no.name` (no name), 857 by
  `compose.name.null.str.box` (a box that holds the null string).
- 1383 and 1541 ("unbox slot ... holds no attribute of REPR id"): both reached; 1383 by
  `reader.unbox.repr.negative`, 1541 by `reader.unbox.not.flattened` and `reader.unbox.other.repr`.
- 1170 and 1319 ("number of attributes out of range"), 1197 and 1348 ("object size out of range"):
  `sites.txt` matches 1319 and 1348, but those messages come from 1170 and 1197, which
  `deserialize_stable_size` throws first for the same value; 1319 and 1348 are among the unreachable.

Unreachable (no program can reach them):

| Sites | Why |
|---|---|
| 112, 275, 403, 495, 533 | "must compose ... before" in initialize, get_attribute, bind_attribute_boxed, is_attribute_initialized, attribute_as_atomic: a concrete object of an uncomposed type cannot exist (allocate throws first, 96), and the interpreter refuses an attribute operation on a type object before it calls the REPR. |
| 318, 383, 474 | "invalid kind in attribute lookup/bind": the callers pass only the five register kinds. |
| 872, 1178, 1336 | "alignment of 0": no storage spec of an inlineable REPR has align 0, and the reader computes the alignment from the flattened type's spec, not from the blob. |
| 1319, 1348 | Same text and same value as 1170 and 1197, which `deserialize_stable_size` throws first. |
| 1358 | "layout needs an object of N bytes and the type's size is M": `deserialize_stable_size` and `deserialize_repr_data` compute both from the same row, so they cannot be made to disagree. |
| 1719 | "Representation of ... must be composed" in serialize: a concrete object without REPR data is impossible. |
| 1733 | "Missing serialize REPR function": X9 (OB209); every inlineable REPR has `serialize`. |

Beyond the throw sites, the hook's box_u/unbox_u arms for a P6bigint unsigned box target (section 5) are
not reached either: compose never makes a P6bigint the uint box target, and the reader refuses such a slot
from a blob (X5).

## 7. The table dump and the layout probes

`src/zig/6model/test/p6opaque_vtable_c.tsv` is `dumpOps` of `MVMP6opaque_initialize` (the C table), 60
rows, recorded as `p6int_vtable_c.tsv` was: a temporary test in `repr_ops_test.zig` compared the dump with
the then empty file and printed it on failure (`unit-dump.log`: the one failure of that run is the temporary
test, `TEMPORARY p6opaque table dump`); the printed rows were written to the file, and the test was taken out
by hand (`git diff` of `repr_ops_test.zig` empty afterwards). The test ran in the checkout's default
selection at d21f2e7f7, whose library source is 4af5a87b0's, po-r-base's; P6opaque is C in every selection.
The row names are `p6int_vtable_c.tsv`'s, in the same order. The table: every slot `own` but
`get_elem_storage_spec`, `pos_as_atomic`, `pos_as_atomic_multidim`, `write_buf` and `read_buf` (`default`),
and `get_value_storage_spec`, `gc_cleanup`, `unmanaged_size` and `describe_refs` (`null`); `name P6opaque`,
`ID 5`.

`src/zig/6model/test/p6opaque_vtable_intended.tsv` holds the one row `spesh	null` (Task 4's table has no
hook until Task 5), in the dump's format.

`src/zig/test/layout_probe.c` has 30 new probes: the sizes of `MVMP6opaqueBody`, `MVMP6opaque`,
`MVMP6opaqueNameMap` and `MVMP6opaqueREPRData` (`moar_probe_sizeof_p6opaque_body`, `_p6opaque`,
`_p6opaque_name_map`, `_p6opaque_repr_data`), and the offset of every field: `replaced` of the body; `common`
and `body` of `MVMP6opaque`; `class_key`, `names`, `slots`, `num_attrs` of the name map; and the 19 fields of
the REPR data, `num_attributes` to `storage_spec` (`moar_probe_offsetof_p6opaque_<struct>_<field>`). Their
test comes in Task 4. `zig build unit-test --summary all` with them: `Build Summary: 93/93 steps succeeded;
206/206 tests passed`, exit 0 (`unit-probes.log`; the count is of the tests that ran, the others were
cached from the dump run, whose summary was 384 of 397 passed, 12 skipped, the temporary test failed).

## 8. Findings

### 8.1 casattr of an empty slot (new; not registered here, registered later as OB220, R25: register only)

`nqp::casattr` on an object attribute of a P6opaque object that was never bound returns the slot's
content, a C NULL, in an object register: `MVM_repr_casattr_o` (`src/6model/reprconv.c` 925-934) returns
what `MVM_casptr` found at the address P6opaque's `attribute_as_atomic` gave, and nothing turns NULL into
VMNull. Passed to a routine under the blocking specialiser, the argument logger reads through it and the
process dies with SIGSEGV in `MVM_spesh_log_entry` (gdb: through `MVM_frame_dispatch`, seen while writing
`p6opaque-autoviv.nqp`); without the specialiser it runs on by accident. Second half: the expected value
`nqp::null()` (VMNull) never matches the empty slot, so a compare-and-swap that means "store if unset"
stores nothing. `casattr-null-witness.nqp` reproduces both on po-r-base (SIGSEGV under
`MVM_SPESH_BLOCKING=1`; "stored: 0", "not null: 0", "done" under `MVM_SPESH_DISABLE=1`).
`p6opaque-autoviv.nqp` keeps the case (`atomic.casattr.empty`) but tests the witness only with
`nqp::isnull` in place. The register number and the owner's ruling (a bug of P6opaque's
`attribute_as_atomic`, of reprconv.c, or not one) are for the controller; nothing was fixed (Task 3
changes no library code). The Zig P6opaque copies the C here until there is a ruling.

### 8.2 Behaviours recorded as they are (no bug claimed)

- The message of an unbox of a P6opaque type object differs between the settings (checked with a
  100,000-iteration loop on po-r-base): `unbox_i` interpreted "Cannot unbox a type object (T) to an int.",
  specialised "Cannot unbox a type object (T) to int."; `unbox_u` interpreted "Cannot unbox a P6opaque (T)
  type object", specialised "Cannot unbox a type object (T) to an unsigned int.". None of these texts is
  P6opaque.c's: the interpreted ones are `src/core/interp.c` 2109 and 4790, the specialised ones
  `src/6model/reprconv.c` 751 and 769 (the specialised code calls the `MVM_repr_get_*` functions), so `p6opaque-box.nqp`
  prints `refused` for every read of a type object.
- `-2**31` made with `nqp::fromstr_I` is held as a big (mp_int) value in a P6bigint, so `unbox_u` of it is
  refused ("Cannot unbox negative bigint into native unsigned integer") while `-1` (a small value) wraps
  to 2**64-1: X12's ruling (R14), seen from the box side.
- A box type whose only box target is a uint refuses `box_i` (P6opaque's `set_int` uses the int slot only).
- `bindattr` of `nqp::null()` into an object attribute stores VMNull: the attribute is then initialised
  and its auto-viv value is not used again.

## 9. Deviations from the plan

1. **`spesh-census.py --ops=p6opaque` keeps two instructions more than the plan names**: `sp_getvc_o` and
   `sp_getvt_o`, besides `const_i64`, `const_n64` and `const_s`. They are what P6opaque's hook makes of a
   `getattr_o` with an auto-viv value on a type that is not a mixin; the default set of interesting
   instructions does not name them (it has the `sp_p6oget*` forms only), so without them the census of
   `p6opaque-autoviv.nqp` would not show the arm. Without `--ops` the output is byte-identical (section 4).
2. **A type object's unbox prints `refused`** in `p6opaque-box.nqp`, not the message (section 8.2): the
   message differs between the settings and is not P6opaque's.
3. **`atomic.casattr.empty` tests the witness only with `isnull` in place** (section 8.1).
4. **The threaded atomics run 25,000 increments per thread**, not the spec's 10,000, so that each of the
   three threaded loops runs 100,000 iterations or more as the plan asks.
5. **Tools beyond the plan's list**, kept in the raw directory: `coverage.sh` (section 5, the whole-log
   count of the hook's arms; the census keeps only the programs' own routines), `sites.py` (section 6),
   `old-sets.sh` and `repeat.sh` (the scripts of Steps 4 and 5).
6. **The table dump came from `zig build unit-test` in the checkout** (default selection), not from a run
   against po-r-base's library: the test links the library it builds. The library source is the same
   (4af5a87b0) and P6opaque is C in every selection.
7. **`p6opaque-autoviv.nqp`'s threaded compare-and-swap loops were restructured** after the first Step 5
   run found their census not repeatable (section 3): the varying text was removed, the cases kept.
8. **Step 5 was run three times in all** (one failed pair start, one passing pair, one passing pair on the
   final programs); the record's two runs are the last pair, the failed run's log is `repeat-failed.log`.

## 10. After the review

```
Date:      2026-12-13
What:      the follow-ups to the review of Task 3 (plan, "The author's rulings after Task 3 ... and the
           review's follow-ups"), and Steps 4 and 5 again on the C as it is after OB221, OB222 and OB223
C reference (candidate): MoarVM f95602a80; prefix .superpowers/pb/po-r-base, built at f95602a80
           (po-raw/builds.tsv row of 2026-12-13 20:54:27, "2026.11-702-gf95602a80"). The commits after it
           change tools, programs, the test-only layout_probe.c and the traces pointer, no library source.
           P6opaque.c is what it was at 4af5a87b0 (git diff 4af5a87b0 f95602a80 --
           src/6model/reprs/P6opaque.c is empty); the C that changed is reprconv.c and NativeRef.c
           (po-interlude.md sections 6-8).
nqp, Rakudo: as in the head of this file (the same installed nqp-m and in-tree rakudo-m, with
           RAKUDO_NO_PRECOMPILATION=1; nothing was written into a precompilation store)
Raw:       traces/llm/bench/po-raw/base-review/ (the files of po-raw/base/ are untouched; its old-sets.sh,
           repeat.sh and sites.py were run as they are, with the new directory for their records):
           old-sets.txt, old-sets-old.log, old-sets-new.log, old-sets-new.sha256 (Step 4); repeat-<n>.log
           and their load, libmoar and sha256 files, one output and one census per program and the
           cross-read from run 1 (Step 5); coverage.sh, coverage.txt; sites.txt; site-533.nqp and its two
           outputs; unit-probes.log
Commits:   MoarVM 0e1f7633c (spesh-census.py, diff.sh, README), f8c28e96f (p6opaque-box.nqp, README),
           ac176277d (layout_probe.c), all on 842c650cb
```

Sections 1 to 9 are Task 3's record as it was written, at the C of 4af5a87b0. This section corrects what the
review found wrong in them and records the runs again; where the two disagree, this section holds.

### 10.1 What the review asked for, and what was done

| Item | What was wrong | What was done |
|---|---|---|
| I1 | `spesh-census.py --ops=p6opaque` dropped two things the hook writes: the default arm's comment and the string fold's | the census keeps them (10.2); `p6opaque-box.nqp` got loops that reach the default arm from its own routines, because no program did (10.2) |
| I3 | section 5's row "unbox_i, decont_i, unbox_u, decont_u: const_i64" mixes a reachable arm with a dead one | corrected in 10.5 |
| section 6 | the reason given for site 533 was wrong at 4af5a87b0 | corrected in 10.6 |
| M1 | OB81 (Review Focus 3, second half) is not driven by these programs, and the record did not say where it is | 10.7 |
| M2 | the negatives into a uint (Review Focus 2) ran once | `uint.negative.loop.*` and `uint.negative.int.loop.*` in `p6opaque-box.nqp` (10.3) |
| M3 | two comments in `p6opaque-box.nqp` said -1, -2**31 and -2**63 wrap | the comments say what the program prints: only -1 wraps (10.3) |
| M4 | a census difference in autoviv's threaded closures could be read as a hook difference | the rule is in 10.7 |
| M5 | `moar_probe_offsetof_p6opaque_body_replaced` was the offset within the body (0), unlike its P6 family siblings | 10.8 |
| M7 | `diff.sh`'s help did not name `sp_getvc_o`/`sp_getvt_o`; stray blanks in README.md; "the settings nospesh print the same lines"; a type object's reads all printed `refused` | all four changed (10.2, 10.3, 10.9) |

Not done here: no spectest and no `make test` (no library code changed); the Step 6 rerun of the C reference
that R26, R28 and R30 ask for is not part of this section, so f95602a80 is the candidate, not the recorded,
C reference; no safe, debug or sanitizer build; no Zig P6opaque exists, every run compares po-r-base with
itself.

### 10.2 The census keeps the default arm's and the string fold's comments (I1)

**The rule.** With `--ops=p6opaque`, `spesh-census.py` now also keeps an instruction of any name when one of
its comments contains `unsupported in P6Opaque ` or is exactly `unboxed literal string`. The first is the
hook's default arm (P6opaque.c 2747, "reprop %s unsupported in P6Opaque %s"): the specialiser asks the hook
about `elems`, `atpos_*`, `atkey_*`, `existskey`, `existspos`, `push_*`, `pop_*`, `shift_*`, `unshift_*`,
`bindpos_*`, `bindkey_*`, `deletekey`, `setelemspos`, `splice` and `assign_*` on a P6opaque type
(`optimize.c`, `optimize_repr_op`), the hook has no arm for them and leaves the instruction with that comment.
The second is the fold of an `unbox_s`/`decont_s` of a known string box into `sp_getspeshslot` (2726).
Neither instruction was in the census's list, so neither line was printed, and a hook that wrote another
text, or none, would have passed. Without `--ops` the script does what it did (Step 4 below). `diff.sh`'s
help and the README name everything the option keeps.

**What the rule alone changes** (one blocking `spesh` run of each program on po-r-base with `MVM_SPESH_LOG`,
the same log reduced with the script of 842c650cb and with the new one; scratch, not kept):

| Program | Lines, old script | Lines, new script | Difference |
|---|---:|---:|---|
| `p6opaque-attrs.nqp` | 1480 | 1480 | none |
| `p6opaque-autoviv.nqp` | 60 | 60 | none |
| `p6opaque-box.nqp` with the changes of 10.3, before the delegate loops below | 369 | 369 | none |
| `p6opaque-mixin.raku` | 196 | 196 | one line: `known_str@217 #1: (none)` is now `known_str@217 #1: sp_getspeshslot r1(1), sslot(1) # unboxed literal string` |
| `p6opaque-errors.nqp` | 119 | 119 | none |

So the string fold is in the census now, and **the default arm was in no census whatever the rule**: no
routine of any program reached it in specialised code. Section 5's "written for every op the hook has no arm
for, in every program" counted the whole log; every one of those comments was on nqp's or Rakudo's own code
(`atkey_o ... # reprop atkey_o unsupported in P6Opaque NQP::Grammar` and the like), which the census does not
keep, and `p6opaque-box.nqp`'s delegate cases (`del.*`) run once, so the specialiser never sees them.

**The loops added for it.** `p6opaque-box.nqp` has five new cases, `loop.del.PosDel`, `loop.del.PosDel_int`,
`loop.del.VivDel`, `loop.del.AssDel` and `loop.del.VivDel_ass`: each delegated operation in a routine of its
own, compiled from text per delegate type (`census_box_del_<type>_<operation>`), called 100,000 times on one
object (an object positional delegate, a native int one, an associative one, and the type whose delegates
vivify from an auto-viv value, for both). The result is a checksum of what was read (`sum=... elems=...`).
This is beyond what the review asked for; without it the rule had nothing to keep for the default arm, and
Review Focus 5 ("each arm reached by a census program") had no line for it.

With the loops and the rule, the box census has 69 lines with the default arm's comment, over 19 ops
(`atkey_o`, `atpos_i`, `atpos_o`, `bindkey_o`, `bindpos_i`, `bindpos_o`, `deletekey`, `elems`, `existskey`,
`existspos`, `pop_i`, `pop_o`, `push_i`, `push_o`, `setelemspos`, `shift_i`, `shift_o`, `unshift_i`,
`unshift_o`) and the types `PosDel`, `AssDel` and `VivDel`: 31 in the routines of one operation, 38 where the
loop has them inlined. Two forms of the line:

    census_box_del_PosDel_elems #1: elems r1(1), r0(2) # JIT: devirtualized # reprop elems unsupported in P6Opaque PosDel
    census_box_del_AssDel_loop #1: deletekey r28(2), r8(3) # not devirtualized in JIT (unimplemented) # reprop deletekey unsupported in P6Opaque AssDel # reprop deletekey unsupported in P6Opaque AssDel

(the JIT's comment stands before the hook's; `deletekey`, which has no specialisation of its own in the log
and stands only inlined in the loop, carries the hook's comment twice: the hook was asked twice about that
instruction, which is the specialiser's doing, not looked into further and recorded as it is).
`splice` and `assign_*` are not driven hot; they go through the same arm.

**New census lines per program** (Step 5's censuses, 10.4, against section 3's):

| Program | Task 3 | Now | What the lines are |
|---|---:|---:|---|
| attrs | 1480 | 1480 | the same file (sha256) |
| autoviv | 60 | 60 | the same file |
| box | 332 | 523 | +37: 33 from the negative loops' routines (10.3, `negative_*`) and 4 more (a second specialisation, `(none)`, of `read_one` and of `uint_text`; two `const_s` lines of the block at line 221); +108 from the delegate loops' routines as the old rule would print them (23 of them `(none)`); +46 from the rule (the 23 `(none)` lines and 46 more are the 69 lines above). Of the 332 old lines 239 are unchanged and 93 changed only a line number, because the program's lines moved: 89 their key, `<name>@<line>`, and 4 the line of an inline's comment (`census_box_NumBox_literal' (208)` became `(224)`, and so on) |
| mixin | 196 | 196 | one line replaced (`known_str`, above) |
| errors | 119 | 119 | the same file |

### 10.3 `p6opaque-box.nqp`: the negatives hot, the comments, a type object's reads (M2, M3, M7)

706 lines became 719: 12 changed, 13 new (8 of this section, the 5 `loop.del.*` of 10.2).

- **M2.** `uint.negative.loop.<value>` reads the box `nqp::fromstr_I(<value>, BigBox)` 100,000 times with
  `unbox_u` and 100,000 times with `decont_u`, through `negative_unbox_u` and `negative_decont_u`, which the
  specialiser compiles (census: `unbox_u ... # not rewritten, type BigBox`, `decont_u ... # not rewritten,
  type BigBox`: the hook is asked and declines, a `BigBox` has no uint box target).
  `uint.negative.int.loop.<value>` boxes the value into `IntBox` 100,000 times. The result of a loop is its
  tally, every distinct outcome with its count in order of first appearance, so one iteration that gave
  something else would show. On all four settings:

      uint.negative.loop.-1: unbox_u 18446744073709551615 x100000; decont_u 18446744073709551615 x100000
      uint.negative.loop.-2147483648: unbox_u [Cannot unbox negative bigint into native unsigned integer] x100000; decont_u [the same] x100000
      uint.negative.int.loop.-1: [P6opaque: get_boxed_ref could not unbox for the representation 'P6bigint' of type IntBox] x100000

  (-2**63 and -2**64 as -2**31.) The uint edges themselves (0 to 2**64-1) still run once by name; the
  `loop.UintBox`, `loop.IntUintBox` and `loop.BigBox_uint` loops read 100,000 hashed 64-bit patterns each,
  not the named edges.
- **M3.** The header and the comment above the cases said -1, -2**31 and -2**63 wrap. The output never did:
  only -1 wraps, -2**31 and below are refused (section 8.2). The comments now say so.
- **M7, a type object's reads.** The twelve `<type>.typeobject` lines printed `refused` for all nine reads.
  Only `unbox_i` and `unbox_u` have a text that depends on the path (section 8.2: the interpreter's own
  texts against those of `MVM_repr_get_int` and `MVM_repr_get_uint`, which JIT-compiled code calls). The
  other seven have one text everywhere: `unbox_n`'s is worded alike in interp.c and in `MVM_repr_get_num`;
  `unbox_s` and the four deconts call the `MVM_repr_get_*` functions on every path; `tostr_I`'s is
  bigintops.c's "Can only perform big integer operations on concrete objects". They print their message
  now, `unbox_i` and `unbox_u` still `refused`:

      IntBox.typeobject: i=refused u=refused n=[Cannot unbox a type object (IntBox) to a num.] s=[... to a str.] di=[... to int.] du=[... to an unsigned int.] dn=[... to a num.] ds=[... to a str.] I=[Can only perform big integer operations on concrete objects]

  Checked before the change with a scratch loop of 100,000 reads of each kind on six types under the four
  settings: one text each for the seven; `unbox_i` gave two under `spesh` and `spesh-async`.

**A behaviour seen while writing the loops (not registered here; for the controller).** Whether `unbox_u` of
a P6bigint box holding -2**31 wraps or is refused depends on how the box was made. `nqp::box_i(-2147483648,
BigBox)` stores a small value and `unbox_u` gives 18446744071562067968; `nqp::fromstr_I('-2147483648',
BigBox)`, and the result of a big-integer op (`sub_I`), hold the same number as a big value and `unbox_u`
is refused. The cause is in `src/math/bigintops.c`: `can_be_smallint` (42-46) tests the magnitude
(`MVM_IS_32BIT_INT(i->dp[0])`), and 2147483648 is not a 32-bit int, so -2**31 stays big after an op, while
`set_int` stores any value of the int32 range small. Under R14 ("`get_uint` keeps wrapping a small negative
and throwing for a big one") the outcome for this one value therefore follows the route. Nothing of
P6opaque's is involved (the Zig P6opaque calls P6bigint's `get_uint` as the C does), and the program has
had both lines since Task 3 (`BigBox.box_i.m2p31`: `u=18446744071562067968`; `BigBox.fromstr_I.m2p31`:
`u=[Cannot unbox negative bigint ...]`). -2147483647 and -2147483649 behave alike on both routes (seen in a
scratch run on po-r-base).

### 10.4 Steps 4 and 5 again, at f95602a80

**Step 4 (the old sets are unchanged).** `base/old-sets.sh 842c650cb <scratch> po-raw/base-review`: the
scripts of 842c650cb (the parent of 0e1f7633c, the first commit of this section) against the working
tree's, `diff.sh --programs=all` on po-r-base against itself with each. `old-sets.txt`: `diff.sh`
c880a45c58fbfc16 against 02232244434963ca, `spesh-census.py` 3fc9e117fb40e8b4 against cc1f9aa59d6bfb10; the
programs of the old tree the same in both but `p6opaque-box.nqp` (changed in 10.2 and 10.3; it is not in
`--programs=all`); old run 21:36:25-21:43:52 exit 0, new run 21:43:52-21:51:21 exit 0; 266 files in each
directory, **0 differing**. The checksum list of the new run (`old-sets-new.sha256`) is byte for byte Task
3's (`base/old-sets-new.sha256`), so the old sets print on the C of f95602a80 what they printed on
4af5a87b0. Load before the runs 0.54 to 1.40. (A first start of the script at 21:36:06 was stopped after
seconds, because of how it had been launched, and started again; nothing of it is kept.)

**Step 5 (repeatability on the C reference).** `base/repeat.sh <scratch> po-raw/base-review`, HEAD ac176277d:

| Run | Start (CET) | Took | Exit | `diff.sh`'s last line |
|---|---|---|---|---|
| 1 | 2026-12-13 21:51:37 | 264 s | 0 | identical (3 runs a side; cross-read identical; spesh census identical; the settings spesh nospesh spesh-async nojit print the same lines) |
| 2 | 2026-12-13 21:56:01 | 264 s | 0 | the same |

Lines per run file, every setting alike: attrs 1520, autoviv 63, box 719, mixin 34, serial 52, errors 132;
census lines: attrs 1480, autoviv 60, box 523, mixin 196, errors 119. All 342 output files have the same
checksums in the two runs (`repeat-1-sha256.txt` and `repeat-2-sha256.txt` are equal), 13 distinct
checksums in a run, as in section 3. `p6opaque-serial.nqp` prints the same bytes on all four settings (24
run files, one checksum; 8 cross-reads, another). Against Task 3's run (`base/repeat-1-sha256.txt`): 306 of
the 342 files have Task 3's checksum; the 36 others are the 24 outputs and 6 censuses of `p6opaque-box.nqp`
and the 6 censuses of `p6opaque-mixin.raku`, all accounted for in 10.2 and 10.3. So nothing a program
prints moved with OB221, OB222 or OB223, as po-interlude.md sections 6 to 8 found fix by fix. Load before
the runs 0.86 to 1.18. One output and one census per program and the cross-read output, from run 1, are in
`po-raw/base-review/`.

`zig build unit-test --summary all` on the tree of ac176277d (default selection; `unit-probes.log`):
`Build Summary: 93/93 steps succeeded; 388/400 tests passed (12 skipped)`, exit 0.

### 10.5 The hook arms: the unsigned P6bigint part is dead (I3), and the counts again

**Correction to section 5.** The whole unsigned P6bigint part of the hook cannot be reached by a program:
`box_u`'s `sp_fastbox_bu` and `sp_fastbox_bu_ic` (P6opaque.c 2443-2478), and in `unbox_u`/`decont_u`
(2614-2683) the decline of a known big negative, the fold into `const_i64` and `sp_p6oget_bu`. Each needs a
type whose uint box target is a P6bigint. Compose makes a P6bigint the int box target only (its storage
spec says `MVM_STORAGE_SPEC_BP_INT`; 877-890), and the reader refuses a uint slot that holds one (X5).
Section 5 said this of `sp_fastbox_bu`, `_bu_ic` and `sp_p6oget_bu`, but its table row "unbox_i, decont_i,
unbox_u, decont_u: const_i64 (unboxed literal) ... 14" put the dead fold in one row with the live one: the
two folds write the same comment ("unboxed literal to value N"), so the log cannot tell them apart, and
**all 14 are `unbox_i`/`decont_i`** (mixin: Rakudo's `Int`, whose int box target is the P6bigint). The row
is "unbox_i/decont_i: const_i64" in `base-review/coverage.sh`. Per the plan ("Review follow-ups to Task
3"), Task 5 covers the unsigned P6bigint arms by unit rows on the arm's decision (decline, fold(value) with
the C's `%ld` comment text, emit), and Review Focus 5 holds for them by review and unit test only.

**The counts again.** `base-review/coverage.sh` (section 5's script with that label, one more row, and a
truer comment on how the log prints comments: after the operands when an instruction has one comment, each
on a line of its own before it when it has more) on po-r-base at f95602a80, `coverage.txt`. attrs, autoviv,
mixin, serial and errors: **every count is section 5's**. box, whose program changed (more routines, and
more of nqp's compiler specialised while it compiles them):

| Arm | box, section 5 | box, now |
|---|---:|---:|
| create: sp_fastcreate | 50 | 65 |
| getattr_o: sp_getvt_o | 534 | 726 |
| getattr_i: sp_p6oget_i | 182 | 215 |
| getattr_u: sp_p6oget_u | 2 | 4 |
| getattr_u: sp_p6oget_u32 | 6 | 9 |
| getattr_s: sp_p6oget_s | 72 | 79 |
| bindattr_o: sp_bind_o | 162 | 240 |
| bindattr_i: sp_p6obind_i | 171 | 199 |
| bindattr_i: sp_p6obind_i32 | 4 | 6 |
| bindattr_s: sp_p6obind_s | 24 | 28 |
| box_s: sp_fastcreate + sp_bind_s_nowb | 82 (81 BOOTStr, 1 StrBox) | 85 (84 BOOTStr, 1 StrBox) |
| default: reprop unsupported (any type) | 68 | 145 |

The other rows of box are section 5's. The new row, a commented `getattr`/`bindattr` `_i`/`_u` left as it
is with the comment after the operands, is 0 in every program (the JIT's comment always stands beside the
hook's there, so the log prints both on lines of their own, which section 5's row counts: 84 and 4).
Reached by the programs' own routines, beyond section 5's list: the default arm (box, 10.2) and the string
fold's line (mixin, 10.2). Not reached by any program: the unsigned P6bigint part, above.

### 10.6 The throw sites: site 533 (correction to section 6)

Section 6 lists 533 ("must compose ... before using get_attribute", the text `attribute_as_atomic` shares
with 275) among the sites no program can reach, because "the interpreter refuses an attribute operation on
a type object before it calls the REPR". At the C that section records, 4af5a87b0, that was wrong for the
atomics: neither `casattr`, `atomicbindattr` nor the integer atomics of an attribute reference refused a
type object (OB221), so `casattr` on the type object of an uncomposed type reached 533
(`ob-repro/P6O-OB221/out`, case `cas-uncomposed`: 533's text, after a read past the type object). At
4af5a87b0 the truth was 62 sites a program could reach, 61 of them reached by the six programs, and 15
unreachable.

Since OB221's fix (27e61ceb1) the three entry points refuse a type object before `attribute_as_atomic` is
called: `MVM_repr_atomic_bind_attr_o` and `MVM_repr_casattr_o` (reprconv.c; "Cannot bind attributes in a %s
type object. Did you forget a '.new'?") and `MVM_nativeref_as_atomic_attribute_i` (NativeRef.c; "Cannot look
up attributes in a %s type object. ..."). `attribute_as_atomic` has no other caller, and a concrete object
of an uncomposed type cannot exist. So **at f95602a80 533 is unreachable**, for the reason section 6 gives
with one word changed: the refusal is in reprconv.c and NativeRef.c, not in the interpreter.
`base-review/site-533.nqp` tries each atomic on the type object of an uncomposed and of a composed type on
po-r-base, with and without the specialiser (`site-533-spesh.out`, `site-533-nospesh.out`, equal): `casattr`
and `atomicbindattr` are refused with the bind text, `atomicload_i`, `atomicinc_i` and `cas_i` through an
attribute reference with the lookup text; none prints 533's.

The counts at f95602a80 are section 6's: P6opaque.c is byte for byte what it was (77 sites, the same
lines), `sites.py` on run 1's outputs gives `sites.txt` equal to `base/sites.txt`, **61 sites reached, 16
not**, the same 16 with the same reasons but for the wording above. The refusals OB221 added are not
P6opaque.c's and no program drives them (po-interlude.md section 6: "No case of any comparison changed");
their rows are the unit test's and the probe's.

### 10.7 Notes for the tasks that follow (M1, M4)

- **M1: where OB81 is covered.** The second half of Review Focus 3, "a repossessed STable over a stub that
  already has objects ... OB81's refusal", is not driven by any of the six programs: no program can build
  that state (the route of `ob-repro/P6O-OB81/` ends in "No STable at index 3 ..."; po-interlude.md section
  2). The refusal ("the repossessed type %s already has objects of %u bytes and the row needs %u.",
  serialization.c) is reached by the unit row "a repossession of another size over a sized stub with
  objects is refused" (`src/zig/6model/test/serialization_demand_test.zig`), and the repossession exchange
  it sits beside is driven by the KB2 rows (`ob-repro/KB2-repossession/`: 588 and 117 lines a side and
  setting, which the interlude compared fix by fix on the C; their outputs do not contain the refusal's
  text). Against the Zig P6opaque: the unit row runs in every selection of the gate's unit-test row, and
  Task 7's KB rows run KB2 again on the control and the head. Spec 4.1's table and the plan's Task 7 do not
  name the KB rows as this is written; that they are part of Task 7 is the controller's follow-up to the
  review.
- **M4: a census difference in autoviv's threaded closures.** The three bodies `run_threads` starts in
  `p6opaque-autoviv.nqp` (the census's `<block>@300`, `<block>@306` and `<block>@317`: `atomicinc_i`,
  `cas_i`, `casattr` from four threads) are specialised while four threads run them, and what the
  specialiser has seen of such a body can depend on which thread got where first; section 3's first Step 5
  run failed on exactly such a line. The bodies were restructured and have repeated since: the twelve
  autoviv censuses of 10.4's two runs are one file, and it is section 3's. Still: a census line of one of
  these three blocks that differs between a control and a head is run again (the same `diff.sh` command)
  before it is read as a difference of the hook. A hook difference repeats on every run and shows in the
  single-threaded routines too (`census_*` and the other blocks); a timing difference does not repeat, and
  is then a finding about the program, to be reported as section 3 reports the first.

### 10.8 The layout probe of `replaced` (M5)

`moar_probe_offsetof_p6opaque_body_replaced` returned `offsetof(MVMP6opaqueBody, replaced)`, which is 0
whatever lies before the body, while the probes of the same name for the P6 family
(`moar_probe_offsetof_p6int_body_value`, `_p6num_body_value`, `_p6str_body_value`) are offsets within the
whole object. Now (ac176277d):

| Probe | Is |
|---|---|
| `moar_probe_offsetof_p6opaque_body_replaced` | `offsetof(MVMP6opaque, body.replaced)`: what the JIT hard-codes (`P6OPAQUE:reg->body.replaced` in emit.dasc, `(^getf ,a MVMP6opaque body.replaced)` in macro.expr), named as its P6 family siblings |
| `moar_probe_offsetof_p6opaque_replaced_in_body` | `offsetof(MVMP6opaqueBody, replaced)` (0, the body's first field): what `MVM_p6opaque_real_data` and the REPR functions, which are handed the body, go by |
| `moar_probe_offsetof_p6opaque_body` | `offsetof(MVMP6opaque, body)`, as before; the first is this plus the second |

**Task 4's layout test compares the first** (the plan: "its layout test uses `offsetof(MVMP6opaque,
body.replaced)` as the JIT does"); the second is there so that the test can also say where in the body the
pointer lies. Section 7's count of probes is 31 now. No test reads them yet.

### 10.9 `diff.sh` and README.md (M7)

- `diff.sh --help` names everything `--ops=p6opaque` keeps: the three constants, `sp_getvc_o` and
  `sp_getvt_o` (which were missing), and the two comments of 10.2.
- The closing line of a run with one setting said "the settings nospesh print the same lines". It says "one
  setting, nospesh: no two settings to compare" now. With the default list the text is what it was ("the
  two settings print the same lines"), and with any other list of two or more too ("the settings nospesh
  nojit print the same lines"); seen with `--compare-only` on run 1's directory.
- README.md: the stray blanks in the P6opaque control's command line are gone; the rows of
  `spesh-census.py` and `p6opaque-box.nqp` say what 10.2 and 10.3 changed.
