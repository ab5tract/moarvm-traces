# P6opaque: what the C REPR prints (the C baseline)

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

### 8.1 casattr of an empty slot (new; not registered here)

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
