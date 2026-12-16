# P6opaque in Zig: the specialiser hook (Task 5)

```
Date:      2026-12-14
Campaign:  P6opaque in Zig, Task 5 "The hook" (plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md; spec
           traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, section 3.9 and Review Focus 5)
Measured:  MoarVM 8d4f9bac0 + the held-back line (branch zig-p6opaque)
C reference: P6opaque.c of f95602a80, lines 2067-2751 (unchanged by the hook's commits and the review's
           wave, sections 1-8; no C file of the library changes there). Sections 11-13 record C changes
           made under the author's rulings: optimize.c (f398ebefa, 01f6c438a, 143455958, d652a39bc,
           d82d6761b) and the C hooks with containers.h (0bbe7c736)
Prefixes:  .superpowers/pb/po-c-base  -Dzig-reprs=VMArray,P6int,P6num,P6str           (the control: the hook is C)
           .superpowers/pb/po-o-base  -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque  (the head: the hook is Zig)
           both built at 8d4f9bac0 + the held-back line (po-raw/builds.tsv, rows of 2026-12-14 13:49 and 13:50;
           po-raw/spesh-8d4f9bac0/build.tsv)
nqp:       /tmp/claude-1000/tune-zig-prefix/bin/nqp-m with LD_LIBRARY_PATH=<prefix>/lib
Rakudo:    /home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m, RAKUDO_NO_PRECOMPILATION=1
Raw:       traces/llm/bench/po-raw/spesh-8d4f9bac0/, po-raw/spesh-before-hook/,
           ob-repro/P6O-decont-container/
Commits:   MoarVM 4b7e3a4d9 (the hook), 4707038b4 (the decision rows), 8d4f9bac0 (the slot, the emptied
           list, the hook tests), all on 575413e4f
After the review: MoarVM ba87694e2 (comments only), dbc6059c5 (tests only); the author's rulings, OB225 and
           the probes of its siblings in section 8; raw po-raw/spesh-dbc6059c5/
The siblings: MoarVM fe93b36b6 (tests), 73015a25d (the P6 family's Zig hooks leave a container's decont);
           OB226 and OB227 registered; section 9; raw po-raw/siblings-73015a25d/, po-raw/siblings-fe93b36b6-red/,
           ob-repro/P6O-contspec-setup/; po-c-base and po-o-base rebuilt at 73015a25d + the held-back line
The box/unbox site: MoarVM f398ebefa (optimize.c: box_keeps_value says no for a type with a container
           spec), the author's ruling of 2026-12-15; section 11; raw po-raw/ob225-box-f398ebefa/,
           ob-repro/P6O-decont-container/out-f398ebefa/box-then-decont/; po-f-base, po-c-base and po-o-base
           rebuilt at f398ebefa + the held-back line
           then MoarVM 01f6c438a (a decont_X user is removed only when the box's type is known), the
           author's second ruling of 2026-12-15; section 11, the addendum; raw po-raw/ob225-box-01f6c438a/;
           the three prefixes rebuilt at 01f6c438a + the held-back line
The C hooks: MoarVM b0d6c6d90 (tests), 0bbe7c736 (the C hooks of P6int, P6num, P6str and P6opaque leave a
           container's decont), 143455958 (optimize.c, the review's minors), 4c15b2a89 (the Zig hooks'
           comments), the author's third ruling of 2026-12-15; OB225 fixed at every site, OB233 registered;
           section 12; raw po-raw/c-hooks-4c15b2a89/, po-raw/c-hooks-b0d6c6d90-red/,
           ob-repro/P6O-box-s-no-str-target/; the three prefixes rebuilt at 4c15b2a89 + the held-back line
The marker and OB233: MoarVM 2e665f7dd (tests), 8f3ef42b1 (MVM_zig_repr_ops, the library's marker of its
           Zig REPR tables; exports 3050, 3051 with -Ddebug-helpers), d652a39bc (optimize.c: a str box is
           paired only in a known type that boxes a str, OB233 facet a), the author's rulings of 2026-12-15;
           facet b not fixed and back with the author; section 13; raw po-raw/ob233-d652a39bc/,
           po-raw/marker-2e665f7dd-red/; po-f-base, po-c-base, po-o-base and po-o-dbgh rebuilt at
           d652a39bc + the held-back line
           then MoarVM d82d6761b (a comment: why CStr is not paired), after the audit of CStr the author
           asked for; OB233 facet b ruled register only; section 13, the addendum; raw
           po-raw/cstr-d82d6761b/; the four prefixes rebuilt at d82d6761b + the held-back line
```

## 1. Result

Every check of Step 3 passes. One defect of the C's hook was found and is not in the port (section 5); it
needed the author's ruling, and so did what the table test now tells the linked table by (section 6). Both
are ruled (2026-12-14, section 8): the defect is OB225, registered and left open in the C, the port keeps
its decline, and the table test keeps telling by it.

| Check | Result | Raw (`po-raw/spesh-8d4f9bac0/`) |
|---|---|---|
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical; cross-read identical; **spesh census identical** (attrs 1480, autoviv 60, box 523, mixin 196, errors 119 lines); the four settings print the same lines | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings | exit 0: identical; cross-read identical; spesh census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines); the four settings print the same lines | `diff-all.log`, `diff-all/` |
| the control's census against the C baseline's (`base-review/*.census`, po-base.md 10) | equal, all five programs | `verify.log` |
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 621 of 637 passed, 16 skipped; repr-test 226 of 226 | `unit/` |
| the same with `-Doptimize=safe -Dstrip=false` | exit 0; the same counts; no "panic" in any of the eight logs | `unit-safe/` |
| the table test's assertion on the linked table (section 6) | holds in the four selections | the same |
| boot, `nqp-m -e 'say(42)'` under po-o-base (and po-c-base) | 42, exit 0 | `boot.txt` |
| exported dynamic symbols, po-o-base against po-c-base | equal, 3049 names each | `exports*.txt` |
| nqp `make test` under po-o-base | PASS, Files=150, Tests=13746 | `maketest/` |
| the hook arms reached, po-o-base against po-c-base | every count equal, and equal to the C baseline's (section 2) | `coverage-po-*.txt` |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean | `verify.log` |
| no `MVM_malloc`/`calloc`/`realloc`/`free` call under `src/zig/6model/reprs/` | none | `verify.log` |

That po-o-base holds the Zig hook and po-c-base the C's: the probe of section 5 reads `own` once
specialised on po-c-base and `held` on po-o-base (`ob-repro/P6O-decont-container/out-8d4f9bac0/summary.tsv`), and the
string `P6opaque copy_to: no REPR data`, which only the Zig P6opaque has, is in po-o-base's `libmoar.so`
and not in po-c-base's (`spesh-8d4f9bac0/which-p6opaque.txt`).

## 2. The steps

### Step 1: the tests, failing first

Three records under `po-raw/spesh-before-hook/`, each `po-raw/unit.sh` on the control selection:

| Record | State of the tree | Result |
|---|---|---|
| `vtable/` | 575413e4f + the held-back line, with `p6opaque_vtable_intended.tsv` emptied, no hook | exit 1: the table test fails, `spesh null` where the C dump has `spesh own`; 220 of 221 pass |
| `rows/` | the decision rows and the twin test written, `spesh.zig` moved away | exit 1: repr-test does not compile, `unable to load "spesh.zig": FileNotFound` (the two other errors there, a parameter and a local named `box` that shadowed the import, were the test file's own and are fixed) |
| `container/` | everything in place, the hook's `decontIsAFetch` line switched off | exit 1: the container test fails (`expected 632, found 905`: `decont_i` expected, `sp_p6oget_bi` found); 225 of 226 pass |

What `p6opaque_test.zig` gained (226 tests in repr-test; 221 before):

- **The decision of the unsigned big-integer unbox arm, row by row** (`bigIntegerUnboxDecision(.unsigned,
  ...)`, the function the arm's decision was factored into: decline, fold a value, emit the read). Each
  row runs with the object known to be concrete and not.

  | Known body | Decision | The comment, as the C's `snprintf` prints it |
  |---|---|---|
  | small 5 | fold 5 | `unboxed literal to value 5` |
  | small -1 | fold -1, the bits of 2\*\*64 - 1 | `unboxed literal to value -1` |
  | small -2\*\*31 | fold -2147483648 | `unboxed literal to value -2147483648` |
  | big 2\*\*63 | fold, the bits of 2\*\*63 | `unboxed literal to value -9223372036854775808` |
  | big 2\*\*64 - 1 | fold, the bits of 2\*\*64 - 1 | `unboxed literal to value -1` |
  | big 2\*\*64 | emit for a concrete object, decline for one not known to be | none |
  | big -2\*\*63, big -2\*\*64, big -2\*\*31 | decline, concrete or not | none |
  | no known body | emit for a concrete object, decline otherwise | none |

  The comment of a fold is not compared with a string written in the test. `expectFoldComment` calls the C
  library's `snprintf` twice: with the C's format literal and the C's argument (`body->u.smallint.value`,
  or `mp_get_mag_u64(i)` converted to the `MVMint64` the C stores it in), and with the hook's format
  constant (`spesh.zig`'s `unboxed_integer_comment`, the one the arm passes to
  `MVM_spesh_graph_add_comment`) and the value the decision folds; the two texts must be equal. The C
  prints the unsigned value with `%ld`, so 2\*\*63 reads as -9223372036854775808 and 2\*\*64 - 1 as -1:
  reproduced, not corrected.
- **The signed half of the same function** (`unbox_i`/`decont_i`, which programs reach): small -1; big
  ±2\*\*62, 2\*\*63 - 1, -2\*\*63 fold; 2\*\*63, -(2\*\*63 + 1), ±2\*\*64 emit (decline when not known to be
  concrete).
- **`box_u`'s instruction** (`bigIntegerBoxOp`): `sp_fastbox_bu` for a type outside the int cache (place
  -1), `sp_fastbox_bu_ic` for places 0 and 3; `sp_fastbox_bi` and `sp_fastbox_bi_ic` for `box_i`; each
  opcode also held to the name the VM's op table has for it.
- **A twin test on the hooks themselves** (beyond what the plan asks): the Zig hook and the linked
  library's, which is the C's in the control selection, are handed the same made-up instructions, and what
  each leaves is compared as text: the instruction and its operands, its comments in the order written,
  each register's facts, whether its guard is kept and whether the instruction still reads it, what the
  target is known to be, the spesh slots. The instruction is a specialiser graph made by hand with one
  instruction and three registers (`MadeUpInstruction`); the type is one composed with a big integer as
  its box target and then given that slot as its uint box target by hand, since compose never makes one.
  24 rows: `unbox_u` and `decont_u` of a known 5, -1, 2\*\*63, 2\*\*64 - 1, 2\*\*64 (with and without the
  concreteness fact), -2\*\*63, -2\*\*31 read from a string, an object known to be concrete and one not;
  `box_u` of a known and an unknown value into a type outside and inside the int cache. The transcript
  the two sides agree on is `spesh-8d4f9bac0/twin-transcript.txt`. It shows R14 and OB116 as ruled: the
  declined rows keep no guard ("guard not used"), the folded and the emitted ones do.
- **The container test** (section 5), on the Zig hook only.
- **The table test's tail** (section 6).

### Step 2: the port

`src/zig/6model/reprs/p6opaque/spesh.zig`, 762 lines (the C's hook with its two helpers is 685,
P6opaque.c 2067-2751), about 270 of them doc comments. `table.zig` declares
`pub const spesh = spesh_file.spesh;`; `p6opaque_vtable_intended.tsv` is empty. No other file of the port
changed but for header comments (`P6opaque.zig`, `table.zig`). `repr.zig` did not change for the hook
(section 3).

The arms, and where the port has one body for several of the C's:

| C arms (P6opaque.c) | Zig |
|---|---|
| `create` 2106-2128 | `create` |
| `getattr_o`/`getattrs_o` 2129-2178, `bindattr_o`/`bindattrs_o` 2278-2304 | `referenceAttribute(access, ...)`, one function per `Access` (get, bind) |
| the eight native attribute arms, `getattr_i` ... `bindattrs_s`, 2179-2277 and 2305-2407 | `nativeAttribute(access, native, ...)`, driven by `nativeArm(access, native)`: the REPR, the instruction per width, and whether the comment is written before the arm decides |
| `box_i` 2408-2442, `box_u` 2443-2478 | `boxBigInteger(signedness, ...)`; the instruction from `bigIntegerBoxOp` |
| `box_n` 2479-2512, `box_s` 2513-2550 | `boxNative(native, ...)` |
| `unbox_i`/`decont_i` 2551-2613, `unbox_u`/`decont_u` 2614-2683 | `unboxBigInteger(signedness, ...)`; the decision from `bigIntegerUnboxDecision` |
| `unbox_n`/`decont_n` 2684-2716 | `unboxNum` |
| `unbox_s`/`decont_s` 2717-2745 | `unboxStr` |
| `default` 2746-2750 | the `else` of `spesh`'s switch |
| `add_slot_name_comment` 2068-2087, `spesh_attr_name` 2088-2099 | `addSlotNameComment`, `attributeName` |

Kept as the C has it, because the census reads it:

- every comment's format, byte for byte: "%s of '%s' in %s of a %s", "%s of '%s' in %s", "%s of a %s"
  (create: the op's name is read after the change, so it says `sp_fastcreate`), "box_i into a %s", "box_u
  into a %s", "could have made literal", "box_n into a %s", "box_s into a %s", "would have known literal
  value", "unboxed literal to value %ld", "%s a %s", "unboxed literal to value %f", "unboxed literal
  string", "reprop %s unsupported in P6Opaque %s" (capital O);
- the order of the calls that number things (`MVM_spesh_add_spesh_slot`, the comments);
- which facts are relied on and when (`MVM_spesh_get_and_use_facts` against `MVM_spesh_get_facts`): the
  attribute arms use the object's and the handle's facts before they decide; the signed unbox arm uses
  the object's at once, the unsigned one only where it rewrites (R14, 5b1767821); the box arms use none;
- the quirk of the integer reads: `getattr_i` and `getattr_u` write the slot-name comment before they look
  at the REPR and the width, so a narrow attribute's instruction is commented and left; the other eight
  native arms comment only what they rewrite (`NativeArm.comments_before_deciding`);
- the decline conditions: X7 (a num32 box target is not lowered by `box_n` nor read by `sp_p6oget_n`),
  R14, OB116 (`sp_fastbox_bu`), a type with a finalizer, more than one attribute, `initialize_slots`.

The hook calls the Zig name lookup, `layout.tryGetSlot`. Its allocations are the graph's
(`MVM_spesh_alloc`: operands and the inserted `sp_fastcreate`; the comments, which
`MVM_spesh_graph_add_comment` copies). There is no `MVM_malloc`, `MVM_calloc`, `MVM_realloc` or `MVM_free`
call under `src/zig/6model/reprs/` (`grep` in `spesh-8d4f9bac0/verify.log`).

### Step 3: verification

Both prefixes were rebuilt at 8d4f9bac0 + the held-back line with `po-raw/build.sh` (`PB_BUILD_MAX_LOAD=12`;
no timed run in this task). Everything below ran one job at a time, the long ones under
`systemd-run --user --scope -q -p MemoryMax=...`, with `ulimit -c 0`. `verify.log` has the order and the
exit statuses.

- **`diff.sh`, both sets, four settings.** The table of section 1 has the result lines. `diff.sh` compares
  the census of every spesh run of the head with the base's; beside that, `verify.log` has a `cmp` of each
  of the 27 census files of the head against the base's (15 of the p6opaque set, 12 of the old sets): all
  equal. The control's census of run 1 is, for each of the five p6opaque programs, the file
  `base-review/p6opaque-<program>.census` that Task 3 recorded on the C reference at f95602a80. No stderr
  file of the 360 runs and the cross-reads has a byte. M4's caution (po-base.md 10.7: a difference in
  autoviv's threaded blocks is rerun before it is read as the hook's) did not come up: there was no
  difference. The outputs are kept as checksums (`diff-*/sha256.txt`, with `libmoar.log` and `load.log`),
  as in Task 4's record.
- **Unit tests.** `unit/unit.tsv` and `unit-safe/unit.tsv`, one row per selection; a fresh cache directory
  each, so no test is reported from the checkout's cache.
- **Exports, boot, make test, fmt, the allocator rule:** as the table says.

### The hook's arms: reached by the census, or by unit rows only (Review Focus 5)

`spesh-8d4f9bac0/coverage.sh` is `base-review/coverage.sh` (po-base.md 10.5) with the prefix as an
argument: the whole specialiser log of one blocking run of each p6opaque program, every comment the hook
writes counted with the instruction it stands on. Run on po-c-base (the C hook) and on po-o-base (the Zig
hook): **the two files are equal, byte for byte** (`cmp`), and equal to `base-review/coverage.txt`, the C
reference at f95602a80. So every arm the baseline reached is reached by the Zig hook the same number of
times, with the same comment on the same instruction. The counts (the same for both prefixes):

| Arm: what the instruction becomes | attrs | autoviv | box | mixin | serial | errors | total |
|---|---:|---:|---:|---:|---:|---:|---:|
| create: sp_fastcreate | 91 | 39 | 65 | 111 | 54 | 65 | 425 |
| getattr_o: sp_get_o | 35 | 25 | 25 | 44 | 23 | 22 | 174 |
| getattr_o: sp_getvt_o | 995 | 374 | 726 | 1072 | 585 | 794 | 4546 |
| getattr_o: sp_getvc_o | 0 | 3 | 0 | 24 | 0 | 0 | 27 |
| getattr_o: sp_p6oget_o (mixin) | 4 | 2 | 0 | 0 | 0 | 0 | 6 |
| getattr_o: sp_p6ogetvt_o (mixin) | 2 | 2 | 0 | 51 | 0 | 0 | 55 |
| getattr_o: sp_p6ogetvc_o (mixin) | 0 | 6 | 0 | 4 | 0 | 0 | 10 |
| getattr_i: sp_p6oget_i | 351 | 176 | 215 | 288 | 228 | 275 | 1533 |
| getattr_i: sp_p6oget_i32 | 27 | 15 | 16 | 10 | 20 | 18 | 106 |
| getattr_u: sp_p6oget_u | 12 | 2 | 4 | 2 | 2 | 4 | 26 |
| getattr_u: sp_p6oget_u32 | 16 | 6 | 9 | 6 | 6 | 9 | 52 |
| getattr_n: sp_p6oget_n | 13 | 0 | 0 | 0 | 0 | 0 | 13 |
| getattr_s: sp_p6oget_s | 123 | 61 | 79 | 129 | 77 | 89 | 558 |
| bindattr_o: sp_bind_o | 306 | 128 | 240 | 315 | 158 | 227 | 1374 |
| bindattr_o: sp_p6obind_o (mixin) | 4 | 0 | 0 | 34 | 0 | 0 | 38 |
| bindattr_i: sp_p6obind_i | 363 | 149 | 199 | 322 | 207 | 242 | 1482 |
| bindattr_i: sp_p6obind_i32 | 17 | 1 | 6 | 6 | 6 | 6 | 42 |
| bindattr_u: sp_p6obind_u | 4 | 0 | 0 | 0 | 0 | 0 | 4 |
| bindattr_u: sp_p6obind_u32 | 3 | 0 | 0 | 0 | 0 | 0 | 3 |
| bindattr_n: sp_p6obind_n | 17 | 0 | 0 | 0 | 2 | 2 | 21 |
| bindattr_s: sp_p6obind_s | 55 | 14 | 28 | 28 | 23 | 31 | 179 |
| getattr_i/_u of a narrow attribute: commented and left | 84 | 0 | 0 | 4 | 0 | 0 | 88 |
| box_i: sp_fastbox_bi | 0 | 0 | 1 | 0 | 0 | 0 | 1 |
| box_i: sp_fastbox_bi_ic | 0 | 0 | 0 | 11 | 0 | 0 | 11 |
| box_i: "could have made literal" | 0 | 0 | 0 | 1 | 0 | 0 | 1 |
| box_n: sp_fastcreate + sp_bind_n, into a P6opaque type (NumBox, Rakudo's Num) | 0 | 0 | 1 | 8 | 0 | 0 | 9 |
| box_s: sp_fastcreate + sp_bind_s_nowb, into a P6opaque type (StrBox, Rakudo's Str) | 0 | 0 | 1 | 7 | 0 | 0 | 8 |
| box_s: "would have known literal value" | 0 | 0 | 0 | 1 | 0 | 0 | 1 |
| unbox_i/decont_i: const_i64 (the fold) | 0 | 0 | 0 | 14 | 0 | 0 | 14 |
| unbox_i/decont_i: sp_p6oget_bi | 0 | 0 | 6 | 7 | 0 | 0 | 13 |
| unbox_n/decont_n: const_n64 (the fold) | 0 | 0 | 0 | 1 | 0 | 0 | 1 |
| unbox_n/decont_n: sp_p6oget_n | 0 | 0 | 4 | 9 | 0 | 0 | 13 |
| unbox_s/decont_s: sp_getspeshslot (the fold) | 0 | 0 | 0 | 1 | 0 | 0 | 1 |
| unbox_s/decont_s: sp_p6oget_s | 0 | 0 | 4 | 4 | 0 | 0 | 8 |
| default: "reprop ... unsupported in P6Opaque" | 131 | 65 | 145 | 66 | 75 | 75 | 557 |
| **box_u: sp_fastbox_bu** | 0 | 0 | 0 | 0 | 0 | 0 | **0** |
| **box_u: sp_fastbox_bu_ic** | 0 | 0 | 0 | 0 | 0 | 0 | **0** |
| **unbox_u/decont_u: sp_p6oget_bu** (and its fold and its decline, which the log cannot name) | 0 | 0 | 0 | 0 | 0 | 0 | **0** |

The box_n and box_s rows count only the comments that name a P6opaque type; the script's own rows count
P6num's and P6str's too (`box_n into a BOOTNum` 3, `box_s into a BOOTStr` 555, `box_s into a str` 3,
the same on both prefixes), since those hooks write the same text. The script's row for a commented
attribute instruction that carries the comment after its operands is 0 in every program, as in the
baseline. These counts are of the whole log, nqp's and Rakudo's own frames included; the census, which
keeps the programs' own routines, is what `diff.sh` holds equal line for line.

**Evidenced by the census and the coverage counts:** every arm but the three in bold: create; the
reference reads in their six forms and the reference binds in their two; the native reads and binds of
every kind at 64 bits and of the integers at 32; the narrow integer read that is commented and left; box_i
in both forms and its literal comment; box_n and box_s and the string's literal comment; the folds and the
reads of unbox/decont for i, n and s; the default arm.

**Not counted by the log:** the paths on which an arm declines without a comment (a flattened attribute
read as a reference, a num32 attribute or box target, a narrow integer bind, a type with a finalizer or
with more than one attribute at a box, an object not known to be concrete). They write nothing, so the
coverage script cannot count them, and this record does not list which of them the programs carry. Where
a program has such an instruction, the census shows it unchanged in the same place on both sides; where
none has, the path is held by reading the port against the C only.

**Review Focus 2 (unsigned values at the edge).** `p6opaque-box.nqp` carries them: 0, 2\*\*31 - 1, 2\*\*31,
2\*\*63 - 1, 2\*\*63 and 2\*\*64 - 1 through `box_u`, `unbox_u` and `decont_u` of a uint, an int and a
big-integer box target, and -1, -2\*\*31, -2\*\*63 and -2\*\*64 into a uint, once and hot. Its 719 lines
are the same on spesh, nospesh, spesh-async and nojit and the same on the two prefixes (the first row of
section 1), so each value reads back the same, or is refused with the same text, specialised and not, with
the C hook and with the Zig one. What a program cannot reach of it, the hook's arms for a P6bigint as the
uint box target, is held by the unit rows and the twin rows only.

Unit rows only (no program can make the type; the author's ruling after Task 3, po-base.md 10.5):
`box_u`'s `sp_fastbox_bu` and `sp_fastbox_bu_ic`, and of `unbox_u`/`decont_u` the decline of a known big
negative, the fold into `const_i64` and `sp_p6oget_bu`. They are held by the decision rows and, beyond the
ruling, by the twin test on the hooks themselves (Step 1), which compares the Zig arm with the C arm in
the control selection.

## 3. What `repr.zig` needed

Nothing for the hook (to `dbc6059c5`); the marker (section 13, `8f3ef42b1`) added `ZigReprOps`.

## 4. Built differently from the plan

- **The slot is set in `p6opaque/table.zig`, not `P6opaque.zig`** (po-port.md section 4: the table lives
  there so that the tests can build it).
- **Three commits in another grouping than the plan's** ("tests; spesh.zig + the slot; tsv"), so that every
  commit builds and passes its tests in the four selections: the hook's file first, referenced by nothing
  (4b7e3a4d9); the decision rows, which import it (4707038b4); then the slot, the emptied list, the twin
  and container tests and the table test's tail together (8d4f9bac0), because emptying the list and
  setting the slot change what the table test can go by (section 6).
- **At 4b7e3a4d9 the hook's file is not compiled.** Nothing refers to `spesh.zig` there, and Zig analyses
  only what is referred to: the commit builds because the file is not looked at, not because it was
  checked. 4707038b4 compiles the two public decision functions the rows call
  (`bigIntegerUnboxDecision`, `bigIntegerBoxOp`). `spesh()` and every arm are compiled for the first time
  at 8d4f9bac0, where the table takes the slot; that is the first commit at which the port as a whole is
  known to build, and the one everything was measured at.
- **4707038b4's message says more than the test did.** It says the comment of each fold "is compared with
  what the C library's snprintf prints for the C's format and the C's argument, not with a string written
  here". The C library does print both texts, but the format on the C's side is a copy by hand of the
  literal at P6opaque.c 2594 and 2663: a test cannot reach the string in the C file. And the signed rows
  printed the row's expected value on both sides. The history is not rewritten; the test's comment says
  what is compared, and the signed rows compare against the C's own argument since dbc6059c5 (section 8).
- **`freeEncodedName` frees through `moar.mvm_allocator`**, not through the REPR's `Source`: the block is
  `MVM_string_utf8_encode_C_string`'s, the VM's, whatever allocator the REPR's own blocks have. It is
  encoded only when the specialiser logs, as in the C.
- **The unused argument of one comment is not passed.** The C's "unboxed literal string" call hands
  `MVM_spesh_graph_add_comment` a format without a directive and one argument (`result`), which the
  function never reads. The Zig call passes none; the text is the same.
- **The twin test on made-up instructions** is more than the plan's unit rows (Step 1). It needs one field
  of the instance set in the test (`spesh_log_fh`, opened on /dev/null, so that the comments are written)
  and a REPR data patched by hand.

## 5. The standing rule: a defect of the C's hook

**The decont of a container type is rewritten into a read of the type's own box target.**

- *What the C does.* `decont_i`, `decont_u`, `decont_n` and `decont_s` are, for a concrete object whose
  type has a container spec, the spec's `fetch_i`/`_u`/`_n`/`_s` (`MVM_6model_container_decont_*`,
  containers.c 934-970): the native value of what the container holds. For any other object they are the
  unbox. The specialiser hands every `decont_*` of a known type to the REPR's hook without asking for a
  container spec (optimize.c `post_inline_visit_bb`, "possible decont that would be an unbox", 2733-2745),
  and P6opaque's hook does not ask either (P6opaque.c 2551-2745): for a type with the box target it
  rewrites the instruction into `sp_p6oget_bi`/`_bu`/`_n`/`_s`, or folds a known object's own box target.
- *Reproduced.* `ob-repro/P6O-decont-container/decont-container-box.nqp`: a P6opaque type with
  `value_desc_cont`, `$!value`, `$!descriptor` and a str and a num box target of its own; a container
  holding a box of "held" (99.5) whose own box targets are "own" (7.5). On po-c-base `decont_s` and
  `decont_n` read held and 99.5 without the specialiser and on the first call, and **own and 7.5 once
  specialised** (`out-8d4f9bac0/summary.tsv`; the same with the JIT off, in a run that was not kept).
- *Reach.* A type that is a container and has a box target. Rakudo's `Scalar` has no box target and its
  box types no container spec, so nothing in Rakudo or nqp is known to reach it; a hand-made type does.
  The signed big-integer arm (`decont_i` of a container with a P6bigint box target) has the same shape and
  was not run. The sibling in the P6 family's hooks was first asked with a P6str type with the `code_pair`
  spec handed to a routine as an argument (`decont-container-p6str.nqp`), which reads held in every
  setting. That was the probe's shape and not the hooks': section 8 has the probe that reaches them, and
  they have the defect, in C and in Zig.
- *The port.* Not copied: `spesh.zig`'s `decontIsAFetch` leaves a `decont_*` of a type with a container
  spec as it is (no comment, no fact relied on); `unbox_*` of the same type is lowered as before, since
  the unbox reads the box target whatever the type is. On po-o-base the probe reads held and 99.5 in
  every setting. The C is not changed.
- *What it costs the comparison.* Nothing in the census: no program has such a type, and the census of
  the two prefixes is equal (section 2). The two hooks differ on that one shape only; the container test
  holds the Zig side to it.
- *Ruled (2026-12-14):* a bug, register only. It is OB225 of `cfix-open-bugs.md`; the C stays as it is,
  and the Zig hook keeps `decontIsAFetch`.

Nothing else in the hook was found to be wrong.

## 6. What the table test tells the linked table by

Task 4's fix wave (po-port.md section 7, M2) made the table test hold the library side to the build's
selection: the linked table must be the C's exactly when the selection does not name P6opaque, or the twin
tests would compare the Zig code with itself. It told the two tables apart by the dump, which differed in
the one slot the Zig table lacked. With the hook ported the two tables dump alike, slot for slot, and the
libraries are stripped and export the same names: nothing structural tells them apart from the test binary.

The test now asks the linked hook the one thing the two hooks do differently (section 5): the `decont_s`
of a container type on a made-up instruction. The C's rewrites it, the Zig one leaves it
(`hookRewritesTheDecontOfAContainer`). The assertion holds in the four selections (Step 3).

This rests on OB225, a defect that is registered and not fixed. The author ruled (2026-12-14) that the
test keeps this way of telling. When it stops telling, and how that shows:

| What changes | What the table test does |
|---|---|
| OB225 is fixed inside the C's hook (P6opaque.c) | fails in the two selections whose P6opaque is C (`false` and the control): it expects the linked hook to rewrite, and the hook no longer does |
| OB225 is fixed at the hook's caller instead (optimize.c `post_inline_visit_bb`) | goes on passing and telling: the test calls the hook itself on a made-up instruction, and the specialiser's passes do not run |
| `decontIsAFetch` is taken out of the Zig hook | fails in every selection: its first assertion is that the Zig table's hook does not rewrite |

Each failure is an assertion that fails. In none of the three does the test pass without telling the tables
apart.

The way that would not rest on behaviour: a table of the selected Zig REPRs' ops exported with default
visibility from `src/zig/root.zig` (`MVM_zig_repr_ops`), which the test would compare the linked table's
address with; estimated here at about ten lines, it was 75 lines in seven files when built (`8f3ef42b1`,
section 13). It adds one exported name, 3050 for 3049, in both prefixes alike. The author ruled it out for
now; it is not built here (the author ruled it in on 2026-12-15: section 13).

## 7. State at hand-back

- MoarVM `zig-p6opaque` at 8d4f9bac0 plus the traces pointer commit after it; nothing pushed, nothing
  merged. (After the review: section 8.)
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-c-base` and `po-o-base` are at 8d4f9bac0 + the held-back line.
- Untracked and not added: `.superpowers/`, `tools/lib/MAST/Ops.rakumod`; in traces,
  `ob-repro/KB2-repossession/out-part2-final*`.

## 8. Fix wave after the review

The review (Opus, 2026-12-14) read the port arm by arm against the C and raised nothing against it: no
Critical finding, three Important ones on registration and tests, six Minor. With it came the author's two
rulings on sections 5 and 6:

- **The container decont lowering is a bug, register only.** The C stays as it is; the Zig hook keeps
  `decontIsAFetch`.
- **The table test keeps the behavioural discriminator.** The structural marker is not built.

No library code changed in the wave: `spesh.zig` changed in comments only (ba87694e2; the diff has no line
that is not a comment), and the tests changed (dbc6059c5). So the prefixes were not rebuilt, and the
differential runs, the exports and nqp's `make test` of section 1 stand as measured at 8d4f9bac0.

| Finding | What was done |
|---|---|
| I1: the defect of section 5 had no number | **OB225** in `cfix-open-bugs.md`, a row in the summary table and one in the state table ("open, register only (author 2026-12-14)"), with the three C sites, the probe and the sibling sites of I3. `spesh.zig`'s header and `decontIsAFetch`, and the comments of the container test, of `hookRewritesTheDecontOfAContainer` and of the table test, cite OB225 where they pointed at this record |
| I2, M6: the table test's comment and section 6 did not say when the discriminator breaks | both say it now, case by case (the table of section 6): a fix in the C's hook fails the selections with a C P6opaque; a fix at the caller in optimize.c leaves the test passing and telling; removing `decontIsAFetch` fails every selection; each failure is a failing assertion; the structural alternative and its cost are named, ruled out for now |
| I3: the P6 family's hooks have the same shape | probed, below. Nothing of the P6 family was changed |
| M1: `Access.objectOperand` and `nameOperand` had no doc comment, `handleOperand`'s did not say what it generates | each says which operand it is and that it generates a constant per `access`, with the two values |
| M2: `lowerToRead`'s comment covered only an object that is not a known one | it names the second way in: a known object of the two big-integer arms whose value is too big to fold |
| M3: the signed fold rows compared the row's expected value with itself; the claim "not with a string written here" | the signed rows print the value the hook's decision folds against the C's argument, computed in the test from the C's two expressions (`signedFoldArgumentOfTheC`: P6opaque.c 2576 and 2582), as the unsigned rows did with theirs; the small -1 row is compared too. `expectFoldComment`'s comment says the C's format is a copy by hand of the literal at 2594 and 2663. The claim in 4707038b4's message is corrected by the note in section 4, not in the history |
| M4: Review Focus 2 was not named | the paragraph before "Unit rows only" in section 2 |
| M5: at 4b7e3a4d9 the hook's file was unreferenced | the first note of section 4 |

### I3: the siblings in the P6 family's hooks

The P6 family's hooks lower `decont_*` the same way, and do not ask for a container spec either:
P6int.c 348-370 (`decont_i`) and 373-396 (`decont_u`), P6num.c 266-284 (`decont_n`), P6str.c 102-121
(`decont_s`), and their merged Zig ports, `p6/int.zig` 681-682, `p6/num.zig` 431 and `p6/str.zig` 211, all
through `p6/shared.zig`'s `lowerToDirectRead`.

**Which container spec can sit on a P6int, P6num or P6str type.** The VM has three (`containers.c`
887-889). `ob-repro/P6O-decont-container/other-specs.nqp`:

- `value_desc_cont`: its configuration asks P6opaque for the offsets of two attributes and refuses any other
  REPR ("P6opaque: cannot get the offset of an attribute of ..., a type of the representation P6str"). Its
  fetch never runs code, which would have made it the easy probe. Seen on the way and not registered:
  `setcontspec` sets the spec before it configures it (interp.c 2905-2906), so after that refusal the type
  is a container all the same (`iscont` of a box gives 1), with offsets that were never computed.
- `native_ref`: accepted on a P6int type without a check, and `decont_i` of a box then throws "This
  container does not reference a native integer": the fetch reads the type's REPR data as a NativeRef's.
  Also seen on the way and not registered.
- `code_pair`: can be set, and its fetch is code the program gives. This is the one the probe uses.

**Why the first probe showed nothing.** `code_pair`'s fetch may run code (`fetch_never_invokes` is 0), so
the specialiser's log records no decontainerized type for such an object, and the statistics drop a type
tuple that has a concrete container without one (`spesh/stats.c` `incomplete_type_tuple`). A routine that
takes the container as an ARGUMENT therefore gets only a specialization without types ("Certain
specialization"), in which the operand's type is not known and the `decont_s` is never handed to the hook:
`decont-container-p6str.nqp` reads held in every setting, on every prefix. The type has to become known
another way.

**The probe that reaches the hooks.** `decont-container-p6family.nqp`: a P6int, an unsigned P6int, a P6num
and a P6str type, each with `code_pair` whose fetch gives the "held" value (99, 99, 99.5, "held"), and a box
of each that holds its "own" (7, 7, 7.5, "own"). Each `decont_*` takes its operand from an outer lexical,
from a call's result, or from a list, 200,000 calls a round, two rounds (a routine may be specialised only
after its first round has ended). Prefixes: `po-f-base` (every REPR is C; built at 9db531de3, and no file of
the P6 family, of `src/spesh` or `containers.c` changed since), `po-c-base` (the P6 family is Zig, P6opaque
C) and `po-o-base` (P6opaque Zig too), the last two at 8d4f9bac0 + the held-back line. `MVM_SPESH_BLOCKING=1` for the specialised
runs, `MVM_SPESH_DISABLE=1` for the others; `spesh-log.sh` reads the routines out of `MVM_SPESH_LOG`.

| Operand from | Unspecialised (all three prefixes) | Specialised: `decont_i`, `decont_u`, `decont_n` | Specialised: `decont_s` | What the log shows |
|---|---|---|---|---|
| an outer lexical | held | **own** (from the first round on) | **own** (from the first round on) | `sp_getlex_o`, `sp_guardconc`, then `sp_get_i64` / `sp_get_u64` / `sp_get_n` / `sp_get_s` with the hook's comment ("decont_i from a ..."), the operand KnTyp Concr |
| a call's result | held | **own** in the second round (held in the first, whose loop ends before the routine is specialised) | held in both rounds | i, u, n: the callee inlined, `sp_guardconc` on its result, then `sp_get_*` with the hook's comment, KnTyp Concr; s: no specialization of the routine in the log |
| a list (`atpos`) | held | held | held | `atpos_o`, then the `decont_*` unchanged ("type unknown"); s: no specialization in the log |
| an argument (the first probe, s only) | held | | held | "Certain specialization", `decont_s` unchanged ("type unknown") |

The three prefixes print the same lines for this program in each setting (`out-8d4f9bac0/<prefix>.<setting>.txt`;
`out-8d4f9bac0/spesh-log.po-f-base.txt` and `...po-c-base.txt` are equal, and `...po-o-base.txt` differs from them
only in the two routines of the P6opaque program). So:

- **Is `decont_s` / `decont_i` specialised with KNOWN_TYPE and CONCRETE?** Yes, when the type reaches the
  operand through a guard on a logged value (an outer lexical; a call's result for i, u and n). Not when the
  container is an argument, and not from `atpos`.
- **Does the result differ unspecialised against specialised?** Yes: the fetch's value unspecialised, the
  box's own value specialised, for all four ops.
- **C against Zig:** the same. The C hooks of P6int, P6num and P6str (`po-f-base`) and their Zig ports
  (`po-c-base`, `po-o-base`) lower alike and read the same wrong value. The Zig ports carry the defect as
  the C has it; it was not known when they were ported.
- **P6opaque again, on the three prefixes** (`decont-container-box.nqp`): own / 7.5 once specialised with
  the C hook (`po-f-base`, `po-c-base`: `sp_p6oget_s`, `sp_p6oget_n`, KnTyp Concr), held / 99.5 with the Zig
  hook (`po-o-base`: the `decont_s` and `decont_n` stay).

Nothing of the P6 family was changed. OB225's row names the sibling sites and these results; the author
rules on them.

### Checks at dbc6059c5 + the held-back line

| Check | Result | Raw (`po-raw/spesh-dbc6059c5/`) |
|---|---|---|
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 621 of 637 passed, 16 skipped; repr-test 226 of 226 | `unit/` |
| the same with `-Doptimize=safe -Dstrip=false` | exit 0; the same counts; no "panic" in any of the eight logs | `unit-safe/` |
| the table test's assertion on the linked table | holds in the four selections | the same |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean | `verify.log` |
| library code changed since 8d4f9bac0 | none: `git diff 8d4f9bac0 dbc6059c5 -- src/zig/6model/reprs` has comment lines only | `verify.log` |
| the probes of OB225 and its siblings | as above | `ob-repro/P6O-decont-container/out-8d4f9bac0/` |

### State after the wave

- MoarVM `zig-p6opaque` at dbc6059c5 plus the traces pointer commit after it; nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-c-base` and `po-o-base` are still at 8d4f9bac0 + the held-back line (no library code changed).
- Waiting for the author: the siblings of OB225 in the P6 family's hooks, C and Zig; and, seen on the way and
  not registered, the two things `other-specs.nqp` shows of `setcontspec` (a refused `value_desc_cont`
  leaves the type a container; `native_ref` is accepted on a type that is no NativeRef). (Ruled the same
  day: section 9.)

## 9. The P6 family siblings (author's ruling)

**The ruling (2026-12-14).** The P6 family's Zig hooks are fixed now; the C is not. A `decont_i`, `decont_u`,
`decont_n` or `decont_s` of a type with a container spec is declined, as P6opaque's hook declines it;
`unbox_*` is still lowered. The C hooks of P6int, P6num and P6str stay as they are: OB225 remains register
only for the C. Tests first. The two things seen of `setcontspec` are registered as OB226 and OB227, both
register only.

### The fix (73015a25d)

One helper, shared by the four hooks:

- `decontIsAFetch(st, opcode)` moved from `p6opaque/spesh.zig` into `p6/shared.zig`, as it was (a `decont_*`
  of a type whose `container_spec` is not null).
- `shared.lowerToDirectRead`, which is the one place the three native box REPRs lower an unbox or a decont
  through, asks it first, before it reads the operand's facts: a declined instruction keeps its operands,
  gets no comment and keeps no guard. P6int's, P6num's and P6str's own files change in their comments only.
- P6opaque's hook asks the same helper where it asked its own (`shared.decontIsAFetch`), first thing.
- **Shared without a new import.** `p6opaque/spesh.zig` already imported `../p6/shared.zig` (for the pointer
  types of the hook's signature), as `layout.zig`, `compose.zig` and `serial.zig` do. So nothing new crosses
  the REPR families, and the two are not kept separate.
- `unbox_i`, `unbox_u`, `unbox_n` and `unbox_s` are lowered as before, on a container type too.
- No C file changes. P6int.c 348-396, P6num.c 266-284 and P6str.c 102-121 lower the decont of a container as
  they did.

### The tests (fe93b36b6, first)

One test per REPR, in `p6int_test.zig`, `p6num_test.zig` and `p6str_test.zig`, over
`expectUnboxLoweredAndContainerDecontLeft` of `p6_support.zig`. For a type and a pair of instructions
(`decont_X`, `unbox_X`) it calls the hook on an instruction made by hand whose operand is known to be a
concrete object of the type, four times:

| The type has | `decont_X` | `unbox_X` |
|---|---|---|
| no container spec | lowered: `sp_get_*`, the operand, the value's offset; a comment; the guard kept | the same |
| a container spec | **left**: the op, its operands, no comment, no guard kept, the target's facts untouched | lowered as above |

A type the hook lowers nothing of (a P6int of 4, 2 or 1 bits; a P6num of 32) is left in all four.

- P6int: the seven widths, a signed and an unsigned type of each, the pairs `decont_i`/`unbox_i` and
  `decont_u`/`unbox_u` (the instruction's signedness picks the read, not the type's).
- P6num: 64 and 32 bits. P6str: a type of the Zig table and one of the library's.
- Each asks the Zig table's hook in every selection, and the linked library's hook too where the selection
  makes that REPR the Zig one (`support.libraryHasZig`). The C library's hook is not asked: it lowers the
  decont (OB225, open in the C), and nothing here is held to that.
- The instruction made by hand (`MadeUpInstruction`) moved from `p6opaque_test.zig` to `p6_support.zig`, so
  that the four test files share it; what prints it for P6opaque's transcripts stayed, as a function.

**Red, then green.** At fe93b36b6, before the fix, the three tests fail, each on the row of the table's lower
left cell (`po-raw/siblings-fe93b36b6-red/`, one selection, the control: repr-test 226 pass, 3 fail; "decont_i
of a type with a container spec, which the hook left as sp_get_i64", and the same with `sp_get_n` and
`sp_get_s`). Each test stops at its first failing `try`, so what the red run observed is that row failing and
the rows the test runs before it passing (the two rows without a container spec, of the first type the test
asks); the `unbox_X` row with a container spec and every later type were not run at red, and no other
selection was run red. At 73015a25d repr-test has 229 tests and all pass.

### The probe again

`ob-repro/P6O-decont-container/`, the same programs, after the rebuild of `po-c-base` and `po-o-base` at
73015a25d + the held-back line (`out/` then, kept as `out-73015a25d/` since section 12; the outputs of section 8,
with the prefixes at 8d4f9bac0 + the held-back line, are kept as `out-8d4f9bac0/`).
`po-f-base` is the all-C prefix, not rebuilt: no C file changed.

`decont-container-p6family.nqp` (P6int, unsigned P6int, P6num and P6str types with `code_pair`):

| Operand from | Unspecialised (three prefixes) | Specialised, `po-f-base` (the C hooks) | Specialised, `po-c-base` and `po-o-base` (the Zig hooks) |
|---|---|---|---|
| an outer lexical | held | **own**, `decont_i`/`_u`/`_n`/`_s`, from the first round on | held |
| a call's result | held | **own** in the second round for `decont_i`/`_u`/`_n`; held for `decont_s` | held |
| a list (`atpos`) | held | held | held |
| an argument (`decont-container-p6str.nqp`, s only) | held | held | held |

- `po-f-base`: its four output files and its log extract are byte for byte what they were (12 lines read
  "own" specialised).
- `po-c-base`, `po-o-base`: no line of the P6 family program reads "own" in either setting. In the
  specialiser's log (`out-73015a25d/spesh-log.<prefix>.txt`) the routines that had `sp_get_i64`, `sp_get_u64`,
  `sp_get_n` and `sp_get_s` with the hook's comment now have `decont_i`, `decont_u`, `decont_n` and
  `decont_s` ("JIT: devirtualized": the compiled code calls the container's fetch), seven lines in each
  extract (four from an outer lexical, i, u, n and s; three from a call's result, i, u and n; `diff` of
  `out-8d4f9bac0/` against `out-73015a25d/`); the `sp_getlex_o` and the `sp_guardconc` before them are as they were, and nothing else differs
  but the number of a comment on three `atpos_o` lines.
- The unspecialised outputs are the same on the three prefixes and the same as before.
- `decont-container-box.nqp`, P6opaque's own case, is as in section 8: own / 7.5 once specialised where
  P6opaque is C (`po-f-base`, `po-c-base`), held / 99.5 where it is Zig (`po-o-base`). So on `po-o-base`
  every specialised output of the directory now equals the unspecialised one.

### OB226 and OB227

Registered in `cfix-open-bugs.md`, both "open, register only (author 2026-12-14)". Their probe is
`ob-repro/P6O-contspec-setup/` (`run.sh`; each case a process of its own; `out/summary.tsv`); the three
prefixes give the same lines.

| | What | The probe shows |
|---|---|---|
| OB226 | `setcontspec` sets the spec, then configures it (interp.c 2905-2906); a configuration that throws leaves the type a container, and a second `setcontspec` is refused | `refused-configure.nqp`. A P6opaque type whose configuration lacks a key: a container afterwards, cannot be given the spec again, and `decont` of an object gives a null in place of the value its attribute holds (the offsets are 0). A P6str type: `decont` of a box gives something that is neither null nor the box without the specialiser, and ends the process on SIGSEGV with `MVM_SPESH_BLOCKING=1` |
| OB227 | `native_ref` is accepted on a type of any REPR, and its fetches read the type's REPR data as a NativeRef's | `native-ref-on-a-box.nqp`. A P6int of 64 bits: `decont_i` dies with "This container does not reference a native integer". An unsigned P6int of 1 bit (whose REPR data reads as "an int, a lexical reference"): SIGSEGV. A P6str type (no REPR data): SIGSEGV |

So both reach further than the two lines `other-specs.nqp` showed. Each can end a process on a signal:
OB226 after an error the program caught, OB227 without any error before it. That is for the author to weigh;
they stay register only.

**In the Zig port?** Neither. The op is interp.c's and the configurers and fetches are containers.c's; no Zig
file ports either. Looked for the same shapes in the port:

- OB226's (a state set before a step that can throw): `grep -rn 'set_container_spec\|configure_container_spec'
  src/zig` finds one place, a helper of `p6opaque_test.zig` that makes a container type for a test, in the
  op's order, with a configuration that is accepted. `MVM_p6opaque_attr_offset`'s refusal of a type that is
  not a P6opaque (in `p6opaque/attrs.zig` where P6opaque is Zig) is one of the throws that reach the shape,
  and is right in itself.
- OB227's (a REPR's data read as another REPR's on the strength of a container spec): nothing ported puts
  a container spec on a type or reads REPR data because of one; the casts are containers.c's. Not audited
  beyond that. Of the functions of P6opaque.h that are handed a type from outside, the two offset functions
  ask for its REPR first (`attrs.zig` `reprDataForAttrOffset`, as P6opaque.c does);
  `MVM_p6opaque_box_keeps_value`, `MVM_p6opaque_get_bigint_offset` and `MVM_p6opaque_offset_to_attr_idx`
  leave that to their callers, in the C and in the port alike.

### Checks at 73015a25d + the held-back line

`po-c-base` and `po-o-base` rebuilt through `po-raw/build.sh` (both carry the P6 family in Zig, so both carry
the fix); `po-f-base` as it was.

| Check | Result | Raw (`po-raw/siblings-73015a25d/`) |
|---|---|---|
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical; cross-read identical; spesh census identical (attrs 1480, autoviv 60, box 523, mixin 196, errors 119 lines); the four settings print the same lines | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings and prefixes | exit 0: identical; cross-read identical; spesh census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines); the four settings print the same lines | `diff-all.log`, `diff-all/` |
| `diff.sh --programs=all`, the same settings, **po-f-base against po-c-base** (the all-C reference against the fixed P6 family in Zig) | exit 0: identical; cross-read identical; **spesh census identical**, the C hooks against the fixed Zig ones (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines); no line to report | `diff-all-f-c.log`, `diff-all-f-c/` |
| the censuses against those of 8d4f9bac0 (`po-raw/spesh-8d4f9bac0/`) | every census file and every first output of the three runs has the checksum it had there (270 files; 0 differ): no program of the two sets has a decont of a container type with a box value of its own, so the fix changes no line of theirs | `census.txt` |
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 624 of 640 passed, 16 skipped; repr-test 229 of 229 (three more than at dbc6059c5: the three tests) | `unit/` |
| the same with `-Doptimize=safe -Dstrip=false` | exit 0; the same counts; no "panic" in any of the eight logs | `unit-safe/` |
| exported dynamic symbols | 3049 names in each of po-f-base, po-c-base and po-o-base; the three lists are equal | `exports-*.txt` |
| nqp `make test` under po-o-base | PASS: 150 files, 13746 tests (the probe before it maps `po-o-base/lib/libmoar.so`) | `maketest/` |
| the probes | as above | `ob-repro/P6O-decont-container/out-73015a25d/`, `ob-repro/P6O-contspec-setup/out/` |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean | `verify.log` |
| `MVM_malloc`/`calloc`/`realloc`/`free` called under `src/zig/6model/reprs/` | none | `verify.log` |

The raw outputs of the three `diff.sh` runs are not kept: each directory has `sha256.txt` (every output and
census file), `libmoar.log` and `load.log`, as `po-raw/spesh-8d4f9bac0/` does, and `census.txt` has the
comparisons. The red run of the tests is `po-raw/siblings-fe93b36b6-red/`: it ran on the tests' tree just
before it was committed as fe93b36b6 (its `commit.txt` names 3c2252829 and the five changed test files).

### State after the siblings

- MoarVM `zig-p6opaque` at 73015a25d plus the traces pointer commit after it; nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-c-base` and `po-o-base` are at 73015a25d + the held-back line; `po-f-base` at 9db531de3.
- OB225: open in the C (P6opaque.c, P6int.c, P6num.c, P6str.c), register only; not in any Zig hook.
  OB226, OB227: open, register only; C only.

## 10. Probes after the siblings review

A review of the siblings work (section 9) raised two points to probe: a site of OB225 outside the REPR hooks
(P1), and whether the hooks' decline moved OB227 into the JIT (P2). Probes only: no code changed and nothing
is ruled here. Prefixes as they stand (`po-f-base`: every REPR C, built at 9db531de3; `po-c-base`: the P6
family Zig, P6opaque C; `po-o-base`: P6opaque Zig too; these two built at 7eecc5948 + the held-back line,
`builds.tsv` 2026-12-14 23:36-23:37), run 2026-12-15 00:33 with `/tmp/claude-1000/tune-zig-prefix/bin/nqp-m`.
`P6O-lib.sh` gained `P6O_OUT_DIR`, so that a second run script of a probe directory keeps its outputs apart
from the first's (default unchanged).

### P1: the box/unbox elimination turns a decont of a box into a set

**The site.** `post_inline_visit_bb` (optimize.c 2714-2725) hands every `box_X` to
`try_eliminate_box_unbox_pair` (2635-2658) with `decont_X` as well as `unbox_X`. When `box_keeps_value`
(2599-2634) says the box keeps the value, every `decont_X` of the box's result (directly, or through `set`s:
`walk_set_looking_for_unbox`, 2582-2594) becomes `set` of the boxed native (`try_eliminate_one_box_unbox`,
2567-2581), and the box goes once unused. `box_keeps_value` says yes for a str box of any type; for P6int and
P6num, a composed 64-bit type; for P6opaque it asks `MVM_p6opaque_box_keeps_value` (P6opaque.c 2907-2945;
Zig `p6opaque/box.zig` `boxKeepsValue`, 188-212, on `po-o-base`): yes for a 64-bit int or num box target
(or big integer for int/uint). Nothing on that path asks for a container spec, and none of it is a REPR hook,
so `decontIsAFetch` is not on it. Unspecialised, `decont_X` of a box of a container type is the container's
fetch (containers.c 934-970).

**The probe.** `ob-repro/P6O-decont-container/run-box-then-decont.sh` (outputs `out/box-then-decont/` then,
kept as `out-7eecc5948/box-then-decont/` since section 11):
one routine per op, `nqp::decont_X(nqp::box_X(own, $type))`, the type an outer lexical (logged, so the box's
type operand has a known type), 200,000 calls a round, two rounds; the fetch gives "held".

- `box-then-decont.nqp`: P6int (`decont_i`), unsigned P6int (`decont_u`), P6num, P6str, each with `code_pair`.
- `box-then-decont-p6opaque.nqp`: P6opaque types with `code_pair` and one box target each: int (for `decont_i`
  and `decont_u`), num, str.

Each cell is "first call / after 200,000 calls", round 1 then round 2. The three prefixes print the same lines
in each setting (`out-7eecc5948/box-then-decont/<prefix>.<setting>.txt`, `summary.tsv`).

| Routine | Unspecialised (`MVM_SPESH_DISABLE=1`), all three | Specialised (`MVM_SPESH_BLOCKING=1`), `po-f-base` | `po-c-base` | `po-o-base` |
|---|---|---|---|---|
| `decont_i` of `box_i`, P6int | held/held, held/held | held/**own**, **own**/**own** | the same | the same |
| `decont_u` of `box_u`, unsigned P6int | held/held, held/held | held/held, **own**/**own** | the same | the same |
| `decont_n` of `box_n`, P6num | held/held, held/held | held/held, **own**/**own** | the same | the same |
| `decont_s` of `box_s`, P6str | held/held, held/held | held/**own**, **own**/**own** | the same | the same |
| `decont_i` of `box_i`, P6opaque (int box target) | held/held, held/held | held/**own**, **own**/**own** | the same | the same |
| `decont_u` of `box_u`, P6opaque (int box target) | held/held, held/held | held/held, held/**own** | the same | the same |
| `decont_n` of `box_n`, P6opaque (num box target) | held/held, held/held | held/held, **own**/**own** | the same | the same |
| `decont_s` of `box_s`, P6opaque (str box target) | held/held, held/held | held/held, **own**/**own** | the same | the same |

**It reproduces**, for all eight routines, on all three prefixes alike: specialised, each reads the box's own
value where unspecialised it reads the fetch's. The Zig hooks' decline does not reach it (`po-c-base`,
`po-o-base`), and on `po-o-base` the Zig `boxKeepsValue` says yes as the C does.

**The log** (`out-7eecc5948/box-then-decont/spesh-log.<prefix>.txt`; the three extracts are equal but for addresses).
Each routine has one "Observed type specialization"; before optimization it has the pair, after it the pair is
gone and the decont is a `set` of the boxed native's register; the box's result register is left with no user
and a dead writer. `box_decont_s` of the P6str program, the same shape in all eight:

    before: box_s             r1(3),   r0(1),   r1(2)
    before: decont_s          r0(2),   r1(3)
    after:  sp_getlex_o       r1(4), lex(idx=8,outers=1,$str_type)
    after:  sp_guardtype      r1(2),   r1(4), sslot(0), litui32(0)
    after:  set               r0(2),   r0(1)
    after:  return_s          r0(2)
    facts   r1(3): usages=0, flags=2057  KnTyp Concr KBxSr DeadWriter (type: )

(`r0(1)` is the `const_s` of "own".) The same with `box_i`/`decont_i` → `set` + `return_i`, `box_u`/`decont_u`
→ `return_u`, `box_n`/`decont_n` → `return_n`, in both programs.

**For the author** (not ruled here): whether this is a bug of OB225's kind (a decont of a container type read
as an unbox) and, if so, what the Zig `boxKeepsValue` should do. The site is optimize.c's, which no Zig file
ports; `boxKeepsValue` is the one Zig function on the path, and it is reached for P6opaque int, uint and num
only (a str box is answered in `box_keeps_value` itself, for any type).

### P2: OB227 reaches the JIT's devirtualization at compile time

**The path.** The JIT's `consume_reprop` (jit/graph.c 757-760, then 1197-1253) takes a `decont_*` whose
operand is known by type and concrete; when the type has a container spec (the null check is 1217-1220)
it calls `MVM_container_devirtualize_fetch_for_jit` (1222; containers.c 766), which for the `native_ref` spec casts the
STable's REPR data to `MVMNativeRefREPRData` and switches on `ref_kind`. On `po-f-base` the C hooks lower a
concrete P6str's `decont_s` (and a P6int's of 8, 16, 32 or 64 bits) before the JIT sees it; since the Zig
hooks decline a decont of a container type, on `po-c-base` and `po-o-base` the decont reaches the JIT.

**The probe.** `ob-repro/P6O-contspec-setup/run-native-ref-jit.sh` (outputs `out/native-ref-jit/` then, kept
as `out-7eecc5948/native-ref-jit/` since section 12),
`MVM_SPESH_BLOCKING=1`, the JIT on (jit) or `MVM_JIT_DISABLE=1` (nojit):

- `native-ref-on-a-box.nqp`, OB227's probe as it is: the decont once, in the mainline ("once").
- `native-ref-hot.nqp`: the same types; a routine reads the box from an outer lexical on every call and
  decont-s it only when a flag is set, so the 200,000 calls of the warm-up specialise and compile it without
  ever running the decont; then the flag is set and the routine called once ("hot"). A process that ends
  before "warm-up done" ended while the routine was specialised or compiled.

| Case | `po-f-base` jit | `po-f-base` nojit | `po-c-base` jit | `po-c-base` nojit | `po-o-base` jit | `po-o-base` nojit |
|---|---|---|---|---|---|---|
| once, P6int 64 | dies "This container does not reference a native integer", 0 | the same | the same | the same | the same | the same |
| once, unsigned P6int 1 | SIGSEGV, 139 | 139 | 139 | 139 | 139 | 139 |
| once, P6str | SIGSEGV, 139 | 139 | 139 | 139 | 139 | 139 |
| hot, P6int 64 | warm-up done; reads 1 (the box's own, OB225), 0 | the same | warm-up done; dies "This container does not reference a native integer", 0 | the same | the same as `po-c-base` | the same |
| hot, unsigned P6int 1 | warm-up done; SIGSEGV in `MVM_nativeref_read_lex_i` called from compiled code, 139 | warm-up done; SIGSEGV in the interpreter's fetch, 139 | the same as `po-f-base` jit | the same as `po-f-base` nojit | the same | the same |
| hot, P6str | warm-up done; reads "own" (OB225), 0 | the same | **SIGSEGV during the warm-up, on the spesh thread, in `MVM_container_devirtualize_fetch_for_jit`**, 139 | warm-up done; SIGSEGV in the interpreter's fetch, 139 | **the same as `po-c-base` jit** | the same as `po-c-base` nojit |

**Where it crashes** (`out-7eecc5948/native-ref-jit/gdb.<prefix>.<case>.<jit|nojit>.txt`, gdb on the host; the
libraries have no debug information, so static functions show as `??`):

- P6str, jit, `po-c-base` and `po-o-base`: thread "spesh optimizer", `MVM_container_devirtualize_fetch_for_jit+20`,
  `movzwl 0x2(%rax),%eax` with rax 0: the read of `ref_kind` (offset 2 of `MVMNativeRefREPRData`) from the
  P6str type's REPR data, which is NULL. Backtrace: `MVM_container_devirtualize_fetch_for_jit` ← two frames
  without a symbol ← `MVM_jit_try_make_graph` ← `MVM_spesh_candidate_add` ← ... ← `MVM_interp_run` of the
  spesh thread. **A crash at JIT compile time**, before the program ran the decont once.
- P6str, nojit, `po-c-base` and `po-o-base`: main thread, a function without a symbol called from
  `MVM_interp_run`, `cmpw $0x3,(%rax)` with rax 0: `native_ref_fetch_s` comparing `primitive_type` with
  `MVM_STORAGE_SPEC_BP_STR` (3) through the NULL REPR data (containers.c 558-561). The crash OB227's probe has.
- Unsigned P6int of 1 bit, all three prefixes: no compile-time crash (its REPR data is there). With the JIT,
  `MVM_container_devirtualize_fetch_for_jit` returns `MVM_nativeref_read_lex_i` (the REPR data read as "an
  int, a lexical reference") and the compiled code calls it: SIGSEGV in it at `mov 0x10(%rax),%rax`, rax 1.
  Without, the same instruction in the interpreter's fetch. The C hook does not lower it either (P6int.c
  348-370 lowers 8, 16, 32 and 64 bits only), so `po-f-base` already compiled this decont through the
  devirtualization before the Zig hooks declined anything.
- P6int of 64 bits, `po-c-base` and `po-o-base`: the devirtualization finds no `ref_kind` it knows (it reads
  the P6int REPR data's `is_unsigned`, 0) and returns NULL, and the compiled code calls the spec's `fetch_i`, which
  throws as the interpreter's does.

**So**: yes, OB227 moved. With the Zig hooks, a hot `decont_s` of a P6str box whose type has `native_ref`
ends the process while the routine is JIT-compiled, on the spesh thread, before the decont first runs; the C
hooks (`po-f-base`) lower that decont into a read of the box's own string (OB225), so the same program
completes there and reads "own". With the JIT off the Zig prefixes crash where the interpreter does, when
the decont runs. `po-c-base` and `po-o-base` agree in every case (P6opaque is not involved). The reach is
OB227's: a `native_ref` spec put by hand on a type that is no NativeRef.

### Records

- `cfix-open-bugs.md` OB225: the description no longer says that nothing asks for a container spec (the Zig
  hooks do, by `decontIsAFetch`; the C hooks and their caller do not); the box/unbox elimination is added as a
  further site, with P1's result; a note that the decline reads `container_spec` when the routine is
  specialised and leaves no guard, so a type given its spec after a routine was specialised keeps a stale
  lowering, in the C and the Zig alike (by the code; not probed).
- OB227: P2's result; its citation of the check that is there corrected to containers.c 897-930.
- Section 9's red run: worded as what it observed (above).

### State after the probes

- MoarVM `zig-p6opaque` at 37876565d plus the traces pointer commit after it; nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- No prefix rebuilt. Waiting for the author: P1 (whether the elimination of a decont of a box of a container
  type is OB225's bug, and what the Zig `boxKeepsValue` should do); P2 is recorded on OB227, register only as
  ruled.

## 11. The box/unbox site fixed (author's ruling)

**The ruling (2026-12-15).** P1 of section 10 is a bug, OB225's. It is fixed in the C `optimize.c`:
`box_keeps_value` answers no for any type with a container spec (`st->container_spec != NULL`), before it
asks anything else, the str shortcut included. optimize.c is not ported and the Zig `boxKeepsValue` is only
reached through `box_keeps_value`, so the one C change is in every build. The hooks' site stays as ruled on
2026-12-14: register only in the C.

**In short.** The site is fixed for every type the specialiser knows, on all three prefixes: the pair stays.
Two things are not as the ruling expected, and both are for the author (below): a prefix with a C hook still
reads the box's own value, because that hook lowers the decont that now stays (the hooks' site, register
only); and a str box into a type that is **not known** still loses its `decont_s`, on every prefix. The
second point is ruled and fixed since (01f6c438a, the addendum at the end of this section); the first stands.

### The fix (f398ebefa)

- `box_keeps_value` (optimize.c 2602-2636, its comment from 2595) now reads the type that the box
  instruction's facts know first (a known type, else a known value). When there is one and its STable has a
  `container_spec`, it returns 0. The rest is as it was: a str box says yes; a type that is not known says
  no; P6bigint, P6int, P6num and P6opaque answer by what they keep (OB29).
- **Its callers: one.** `try_eliminate_box_unbox_pair` (2637-2660), which `post_inline_visit_bb` calls for
  `box_i`, `box_n`, `box_s` and `box_u` (2716-2727). `walk_set_looking_for_unbox` and, for a box,
  `try_eliminate_one_box_unbox` are reached only under its yes. The boolification pair
  (`try_eliminate_bool_unbool_pair`, `walk_set_looking_for_unbool`) calls `try_eliminate_one_box_unbox`
  without asking, as before; it has no decont in it. `MVM_p6opaque_box_keeps_value` (P6opaque.c 2907; Zig
  `p6opaque/box.zig` `boxKeepsValue`) is called by `box_keeps_value` alone (2632), after the container spec
  was asked for, and by the unit tests' table. No caller needs a container type to say yes. No Zig file
  changes.
- **The answer covers the pair's `unbox_X` too.** `unbox_X` reads the box's own value with a container spec
  as without (interp.c 2106-2114), so a box/unbox pair of a container type could still be a `set`; with the
  ruling's shape it stays a pair, which is correct and only not lowered. A narrower shape, declining the
  `decont_X` users alone, would keep that lowering. The ruling's shape is what was implemented.
- The commit was first made as ec75175e2 and then amended in its message only (the same tree). The
  `builds.tsv` rows of 00:46 to 00:48 name ec75175e2; what was measured are the rows of 00:52 and 00:53, at
  f398ebefa.
- **A word of the commit's message is narrower than the code** (found by the review of the two optimize.c
  commits, 2026-12-15; the history is not rewritten). f398ebefa's message says that `box_keeps_value` said
  yes "for a composed 64-bit P6int or P6num". The code says, and said before the commit, composed **or
  used**: `repr_data->composed || STABLE(type)->type_has_been_used` (optimize.c 2627-2638 at 4c15b2a89, the
  width is final either way; OB29). The commit did not touch that condition; only the message's summary of
  it is short.

### The probe, before and after

`ob-repro/P6O-decont-container/run-box-then-decont.sh` on the three prefixes rebuilt at f398ebefa + the
held-back line (`out/box-then-decont/` then, kept as `out-f398ebefa/box-then-decont/` since the addendum; the
outputs of section 10 are kept as `out-7eecc5948/box-then-decont/`).
Unspecialised (`MVM_SPESH_DISABLE=1`) every routine reads held/held in both rounds on all three prefixes,
before and after. Specialised (`MVM_SPESH_BLOCKING=1`), each cell "first call / after 200,000 calls", round 1
then round 2:

| Routine | Before, all three prefixes | After, `po-f-base` (every hook C) | After, `po-c-base` (P6 family Zig, P6opaque C) | After, `po-o-base` (every hook Zig) |
|---|---|---|---|---|
| `decont_i` of `box_i`, P6int | held/**own**, **own**/**own** | held/**own**, **own**/**own** (`sp_get_i64`) | held/held, held/held | held/held, held/held |
| `decont_u` of `box_u`, unsigned P6int | held/held, **own**/**own** | held/held, **own**/**own** (`sp_get_u64`) | held/held, held/held | held/held, held/held |
| `decont_n` of `box_n`, P6num | held/held, **own**/**own** | held/held, **own**/**own** (`sp_get_n`) | held/held, held/held | held/held, held/held |
| `decont_s` of `box_s`, P6str | held/**own**, **own**/**own** | held/**own**, **own**/**own** (`sp_get_s`) | held/held, held/held | held/held, held/held |
| `decont_i` of `box_i`, P6opaque (int box target) | held/**own**, **own**/**own** | held/held, held/held | held/held, held/held | held/held, held/held |
| `decont_u` of `box_u`, P6opaque (int box target) | held/held, held/**own** | held/held, held/held | held/held, held/held | held/held, held/held |
| `decont_n` of `box_n`, P6opaque (num box target) | held/held, **own**/**own** | held/held, **own**/**own** (`sp_p6oget_n`) | held/held, **own**/**own** (`sp_p6oget_n`) | held/held, held/held |
| `decont_s` of `box_s`, P6opaque (str box target) | held/held, **own**/**own** | held/held, **own**/**own** (`sp_p6oget_s`) | held/held, **own**/**own** (`sp_p6oget_s`) | held/held, held/held |

**The site is fixed on all three prefixes.** In every one of the eight routines the log now has, after
optimization, the box and the decont (or what a hook made of each) and no `set`; the box's result register
has its user and no dead writer (`out-f398ebefa/box-then-decont/spesh-log.<prefix>.txt`). `box_decont_s` of the P6str
program:

    before:               box_s             r1(3),   r0(1),   r1(2)
    before:               decont_s          r0(2),   r1(3)
    after, section 10:    set               r0(2),   r0(1)
    after, po-o-base:     sp_fastcreate     r1(3), litui16(32), sslot(1)  # box_s into a
                          sp_bind_s_nowb    r1(3), litui16(24),   r0(1)
                          decont_s          r0(2),   r1(3)  # JIT: devirtualized
    after, po-f-base:     sp_fastcreate, sp_bind_s_nowb as above
                          sp_get_s          r0(2),   r1(3), litui16(24)  # decont_s from a
    facts   r1(3): usages=2, flags=2057  KnTyp Concr KBxSr (type: )

**Not every specialised result reads "held".** It does on `po-o-base`, all eight. Where a hook is C, the
decont that now stays goes to that hook, as every `decont_X` of a known type does (`post_inline_visit_bb`,
the `decont_*` arm, 2731-2747), and the C hooks lower a decont of a container type into a read of the box's
own value: that is OB225's site in the hooks, which the ruling of 2026-12-14 leaves in the C. So:

- `po-f-base`: the P6 family's four read own as before (`sp_get_i64`, `sp_get_u64`, `sp_get_n`, `sp_get_s`),
  and P6opaque's `decont_n` and `decont_s` (`sp_p6oget_n`, `sp_p6oget_s`). P6opaque's `decont_i` and
  `decont_u` now read held: its C hook lowers those only for a big-integer box target (P6opaque.c
  2551-2640), and the box target here is a native int.
- `po-c-base`: the P6 family's four read held (the Zig hooks decline); P6opaque's `decont_n` and `decont_s`
  read own (the C hook).
- In round 1 the first call reads held everywhere, and some of the routines that end on own still read held
  after its 200,000 calls, as in section 10's table.

The ruling's "that fixes the C and Zig builds alike" holds for the site, not for what a build with a C hook
prints: there the same program still reads the box's own value, by the other site.

### The type not known: a str box still loses its decont

`box_keeps_value` can ask only a type that the box instruction's facts know. For int, uint and num a type
that is not known was a no already (OB29). For str the shortcut says yes without a type, and it still does:
the ruling's wording ("any type with a container spec") does not reach a type that cannot be asked.

**Probed.** `box-then-decont-unknown-type.nqp` (run by `run-box-then-decont.sh`, the third case): the P6
family's four routines, each type an outer lexical that alternates on every call between two container
types of its kind, so the log gives the lexical no stable type, the routine gets no guard and the box's type
operand has no facts. Specialised, on `po-f-base`, `po-c-base` and `po-o-base` alike (the same lines;
unspecialised all held/held):

| Routine | Round 1 | Round 2 | The log, after optimization |
|---|---|---|---|
| `decont_i` of `box_i`, one of two P6int types | held/held | held/held | `box_i`, `decont_i` ("JIT: not devirtualized (type unknown)") |
| `decont_u` of `box_u`, one of two unsigned P6int types | held/held | held/held | `box_u`, `decont_u` |
| `decont_n` of `box_n`, one of two P6num types | held/held | held/held | `box_n`, `decont_n` |
| `decont_s` of `box_s`, one of two P6str types | held/**own** | **own**/**own** | `return_s r0(2)` alone; the box's result `usages=0 ... DeadWriter` |

No hook is on that path (a hook is asked only for an operand of a known type), so the three prefixes agree,
Zig hooks or C.

**For the author** (not ruled; nothing was changed for it):

- Whether the str shortcut should hold only for a type that is known and has no container spec. That closes
  this shape; a `box_s`/`unbox_s` pair of a type that is not known would then stay a pair too. Or the
  narrower shape: only the `decont_X` users need a known type without a container spec, and the `unbox_X`
  users are lowered as before OB225's fix, container or not.
- Whether the C hooks' site stays register only, now that the box/unbox site hands them the decont: on
  `po-f-base` this probe prints what it printed before the fix, but for P6opaque's `decont_i` and `decont_u`.

### Checks at f398ebefa + the held-back line

`po-f-base` (`-Dzig-reprs=false`, as each time before), `po-c-base` and `po-o-base` rebuilt through
`po-raw/build.sh` (`PB_BUILD_MAX_LOAD=12`); raw `po-raw/ob225-box-f398ebefa/`.

| Check | Result | Raw |
|---|---|---|
| the probe | the table above; all 18 cases exit 0 | `ob-repro/P6O-decont-container/out-f398ebefa/box-then-decont/` |
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical; cross-read identical; spesh census identical (attrs 1480, autoviv 60, box 523, mixin 196, errors 119 lines); the four settings print the same lines | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings and prefixes | exit 0: identical; cross-read identical; spesh census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines); the four settings print the same lines | `diff-all.log`, `diff-all/` |
| `diff.sh --programs=all`, the same settings, po-f-base against po-c-base | exit 0: identical; cross-read identical; spesh census identical (the same line counts); the four settings print the same lines | `diff-all-f-c.log`, `diff-all-f-c/` |
| the censuses against the records before: po-c-base and po-o-base against `po-raw/dump-fix-7eecc5948/` (both sets), po-f-base and po-c-base against `po-raw/siblings-73015a25d/diff-all-f-c/` | every census file and every first output of the three runs has the checksum it had there (270 files; 0 differ); the 39 census pairs are equal head to base. **No census line changed**: no program of the two sets has a box/decont or box/unbox pair on a type with a container spec | `census.txt` |
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 627 of 643 passed, 16 skipped; repr-test 229 of 229 | `unit/` |
| exported dynamic symbols | 3049 names in each of po-f-base, po-c-base and po-o-base; the three lists are equal | `exports-*.txt`, `verify.log` |
| nqp `make test` under po-o-base | PASS: 150 files, 13746 tests (the probe before it maps `po-o-base/lib/libmoar.so`) | `maketest/` |

The raw outputs of the three `diff.sh` runs are not kept: each directory has `sha256.txt`, `libmoar.log` and
`load.log`, and `census.txt` has the comparisons. The Zig sources did not change, so `zig fmt` and the
`MVM_malloc` grep were not run again.

### Records

- `cfix-open-bugs.md` OB225: the box/unbox site is fixed in the C at f398ebefa (description, lines, the probe
  after the fix, the fix column and the state row); the hooks' site stays register only in the C; the str
  box into a type that is not known is recorded as left, not ruled.
- `run-box-then-decont.sh` runs the third program; its header names the lines since the fix.

### State after the fix of the site

- MoarVM `zig-p6opaque` at f398ebefa plus the traces pointer commit after it; nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-f-base`, `po-c-base` and `po-o-base` are at f398ebefa + the held-back line.
- OB225: the box/unbox site fixed in the C for a known type; the hooks' site open in the C (P6opaque.c,
  P6int.c, P6num.c, P6str.c), register only; not in any Zig hook. Waiting for the author on the two points
  above.

### Addendum: a decont needs a known type (author's second ruling)

**The ruling (2026-12-15), on the type that is not known:** "Decont needs known type". In the pair
elimination a `decont_X` user may be removed only when the box's type is known and has no container spec. An
`unbox_X` user keeps its answer, the str shortcut for a type that is not known included, so the ordinary str
box/unbox elimination does not change. The other point put to the author, the C hooks' site, is not touched
by it and stays register only.

**The fix (01f6c438a).**

- `try_eliminate_box_unbox_pair` (optimize.c 2645-2673) removes the `decont_X` users of the box, directly or
  through `set`s (`walk_set_looking_for_unbox`), only when the box instruction's facts know the type. When
  they do not, it looks for `unbox_X` users alone.
- **f398ebefa's check is kept in `box_keeps_value` as it is** (2615-2644), not folded into the new one: a
  known type with a container spec says no, for the decont and the unbox alike. So "known and without a
  container spec" is the two together: `box_keeps_value` said yes, and the type is known.
- The lookup of the type in the facts (a known type, else a known value) moved into `known_box_type`
  (2595-2604), which both functions ask. The comment above `box_keeps_value` says that its yes for a type
  that is not known holds for the `unbox_X` users only.
- For int, uint and num a type that is not known was a no already, so the change is felt by str alone.
- The commit was first made as 520b7c48b and amended in its message only (the same tree); the `builds.tsv`
  rows of 08:47 and 08:48 name 520b7c48b, the measured prefixes are the rows of 08:50 and 08:51, at 01f6c438a.

**The probe** (`run-box-then-decont.sh`, the three programs, the three prefixes rebuilt at 01f6c438a + the
held-back line; `out/box-then-decont/` then, kept as `out-01f6c438a/box-then-decont/` since section 12; the
outputs at f398ebefa are kept as `out-f398ebefa/box-then-decont/`). Specialised,
"first call / after 200,000 calls", round 1 then round 2; unspecialised all held/held as before:

| Routine, the type not known | At f398ebefa, all three prefixes | At 01f6c438a, `po-f-base` | `po-c-base` | `po-o-base` |
|---|---|---|---|---|
| `decont_i` of `box_i`, one of two P6int types | held/held, held/held | the same | the same | the same |
| `decont_u` of `box_u`, one of two unsigned P6int types | held/held, held/held | the same | the same | the same |
| `decont_n` of `box_n`, one of two P6num types | held/held, held/held | the same | the same | the same |
| `decont_s` of `box_s`, one of two P6str types | held/**own**, **own**/**own** | held/held, held/held | held/held, held/held | held/held, held/held |

The log of `box_decont_s`, after optimization, the same on the three prefixes (no hook is asked about an
operand whose type is not known):

    at f398ebefa:   return_s          r0(2)
                    facts   r1(3): usages=0, flags=2056  Concr KBxSr DeadWriter
    at 01f6c438a:   sp_getlex_o       r1(2), lex(idx=8,outers=1,$current_str_type)
                    box_s             r1(3),   r0(1),   r1(2)
                    decont_s          r0(2),   r1(3)  # JIT: not devirtualized (type unknown)
                    return_s          r0(2)
                    facts   r1(3): usages=1, flags=2056  Concr KBxSr

Every other line of the three programs' outputs and of the log extracts is as at f398ebefa (compared file by
file with `out-f398ebefa/`). So, specialised:

- `po-o-base` (every hook Zig): **all 24 lines read held/held**, as unspecialised.
- `po-c-base`: held but for P6opaque's `decont_n` and `decont_s` in round 2 (the C hook's `sp_p6oget_n`,
  `sp_p6oget_s`).
- `po-f-base`: the P6 family's four and P6opaque's `decont_n` and `decont_s` read own as in the table above
  (the C hooks); the rest held. Those are the hooks' site, register only in the C.

**The unbox side, by the code and the censuses.** An `unbox_X` user is matched as before (the same
comparison with `unbox_op`, in both functions), whatever is known of the type. It could not be shown by a
probe of this shape from nqp: `nqp::unbox_s` deconts its operand first, so with a type that is not known the
`unbox_s` reads the result of that `decont`, not the box, and the pair was not removed at f398ebefa either
(tried in the scratch directory; not kept). The censuses below did not move.

**Checks at 01f6c438a + the held-back line** (raw `po-raw/ob225-box-01f6c438a/`):

| Check | Result | Raw |
|---|---|---|
| the builds through `po-raw/build.sh`, `po-f-base` with `-Dzig-reprs=false` | exit 0, three times | `build.tsv` |
| the probe | above; all 18 cases exit 0 | `ob-repro/P6O-decont-container/out-01f6c438a/box-then-decont/` |
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical; cross-read identical; spesh census identical (attrs 1480, autoviv 60, box 523, mixin 196, errors 119 lines); the four settings print the same lines | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings and prefixes | exit 0: identical; cross-read identical; spesh census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines); the four settings print the same lines | `diff-all.log`, `diff-all/` |
| `diff.sh --programs=all`, the same settings, po-f-base against po-c-base | exit 0: identical; cross-read identical; spesh census identical (the same line counts); the four settings print the same lines | `diff-all-f-c.log`, `diff-all-f-c/` |
| the censuses against `po-raw/ob225-box-f398ebefa/`, each run against its own | every census file and every first output has the checksum it had there (270 files; 0 differ); the 39 census pairs are equal head to base. **No census line moved**: no program of the two sets has a `decont_s` of a str box into a type that is not known | `census.txt` |
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 627 of 643 passed, 16 skipped; repr-test 229 of 229 | `unit/` |
| exported dynamic symbols | 3049 names in each of po-f-base, po-c-base and po-o-base; the three lists are equal, and equal to those at f398ebefa | `exports-*.txt`, `verify.log` |
| nqp `make test` under po-o-base | PASS: 150 files, 13746 tests (the probe before it maps `po-o-base/lib/libmoar.so`) | `maketest/` |

The raw outputs of the three `diff.sh` runs are not kept, as above. Before these runs the runner's link
`/tmp/claude-1000/tune-zig-prefix` was gone (the first probe run of the morning failed on it:
`systemd-tmpfiles-clean` had run at 07:54 and the link was ten days old); it was made again as
`p6-prefixes.md` has it (`ln -s <MoarVM>/.superpowers/p6/runner /tmp/claude-1000/tune-zig-prefix`), both
runners print 42, and every result here is from after that.

**Records.** `cfix-open-bugs.md` OB225: the str box into a type that is not known marked fixed in the C at
01f6c438a (description, lines, the probe after it, the fix column, the state row). The probe program's and
the run script's headers name the fix and the lines since it.

**State after the addendum.**

- MoarVM `zig-p6opaque` at 01f6c438a plus the traces pointer commit after it; nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-f-base`, `po-c-base` and `po-o-base` are at 01f6c438a + the held-back line.
- OB225: the box/unbox site fixed in the C, for a known type (f398ebefa) and for a type that is not known
  (01f6c438a). The hooks' site open in the C (P6opaque.c, P6int.c, P6num.c, P6str.c), register only; not in
  any Zig hook. Nothing of OB225 waits for the author but whether that register-only ruling stands now that
  the site hands the C hooks the decont.

## 12. The C hooks fixed (author's ruling)

**The ruling (2026-12-15), the third on OB225:** "Fix C hooks now". OB225's last site, the C REPR hooks, is
fixed in the C as the Zig hooks are: a `decont_i`, `decont_u`, `decont_n` or `decont_s` of a type whose
STable has a `container_spec` is left as it is; the `unbox_X` arms are lowered as before. This replaces the
register-only ruling of 2026-12-14 for the hooks' site (sections 5 and 8).

**In short.** Every hook gives the same result in the C and in the Zig now. Specialised, every line of the
hooks' probe and of the box-then-decont probe reads held on **all three prefixes**, `po-f-base` included,
and is the line the unspecialised run prints. No census line moved. OB225 is fixed at every site. Three
things are for the author (the end of this section): the table test no longer has anything to tell the
linked P6opaque table by; a case found by the review reproduces and is registered as **OB233**, open and
not ruled; and OB227's compile-time crash is now what the all-C build does too.

### The fix (0bbe7c736)

- **One shared helper**, not four inlined checks: `MVM_6model_container_decont_is_a_fetch(st, opcode)`, a
  static inline in `src/6model/containers.h` (115), yes for `decont_i`, `decont_u`, `decont_n` and
  `decont_s` of an STable with a `container_spec`, no for every other opcode. It is the C twin of
  `p6/shared.zig` `decontIsAFetch`. One C commit for the four hooks: the helper and its four users read as
  one change.
- **The position is the Zig's: before the operand's facts are read or used**, so a declined instruction
  gets no comment, keeps no guard and no usage changes.
  - `P6int.c` (359 and 387, the signed and the unsigned unbox arms), `P6num.c` (272), `P6str.c` (108): in
    the arm's condition, after the width's own test and before `MVM_spesh_get_and_use_facts`. The Zig asks
    inside `lowerToDirectRead`, which its callers reach after the width.
  - `P6opaque.c` (2109): at the head of the hook, after the test for REPR data and before the switch, as
    `p6opaque/spesh.zig` has it. That covers the big-integer, num and str arms, their known-value folds
    (`const_i64`, `const_n64`, `sp_getspeshslot`) and `sp_p6oget_bi`, `sp_p6oget_bu`, `sp_p6oget_n` and
    `sp_p6oget_s`.
- `unbox_i`, `unbox_u`, `unbox_n` and `unbox_s` are lowered as before, on a container type too.

### The tests (b0d6c6d90, first)

The hook tests of `p6int_test.zig`, `p6num_test.zig`, `p6str_test.zig` and `p6opaque_test.zig` (and a doc
comment of `p6_support.zig`, the fifth file of the commit) held the
library's hook to the decline only where it was Zig and expected the rewrite where it was C. They now hold
it to the decline in every selection (the `libraryHasZig` conditions are gone; in `p6opaque_test.zig` the
test "the hook leaves the decont of a container type to the container's fetch, and lowers its unbox" runs
on the Zig side and on the library side). The commit is red where a hook is C until 0bbe7c736, and that is
its record (`po-raw/c-hooks-b0d6c6d90-red/`, `unit.sh` at b0d6c6d90, fresh cache):

| Selection | At b0d6c6d90 | The failures |
|---|---|---|
| `false` | exit 1: 623 of 643 passed, 4 failed | the hook tests of P6int, P6num, P6str and P6opaque, e.g. "decont_i of a type with a container spec, which the hook left as sp_get_i64" |
| `VMArray,P6int,P6num,P6str` (the control) | exit 1: 626 passed, 1 failed | P6opaque's |
| `VMArray,P6int,P6num,P6str,P6opaque` | exit 0: 627 passed | none |
| `P6opaque` | exit 1: 624 passed, 3 failed | P6int's, P6num's, P6str's |

With 0bbe7c736 the four selections pass (the checks below).

**The table test lost its tell.** Section 6: the test of the linked table told the C's P6opaque table from
the Zig one by the one thing the two hooks did differently, the rewrite of a container's `decont_s`
(`hookRewritesTheDecontOfAContainer`). With the C hook fixed they do the same, as section 6's first row
said they would. The assertion and its helper are removed; the test still compares the dumps and holds both
hooks to the decline, and a comment in its place says that nothing in it tells the two tables apart any
more and names the way that does not rest on behaviour (the exported `MVM_zig_repr_ops`, ruled out on
2026-12-14 while the hooks still differed). **No other difference of behaviour between the two tables is
known. This needs the author's ruling.**

### The review's minors (143455958) and the Zig comments (4c15b2a89)

A read-only review of f398ebefa and 01f6c438a had no Critical and no Important finding. Its minors:

- **M1, the comment above `box_keeps_value`** (optimize.c 2605-2616) contradicted itself: a container type
  "never keeps the pair's value", then a str box keeps its string "whatever the type". It now says that
  such a type "is never paired with its unbox or decont", and that a string box "into any other type" keeps
  its string.
- **M3, the decont rule was encoded by repeating `unbox_op`** (`removable_decont_op = known ? decont_op :
  unbox_op`), and `known_box_type` ran twice. `try_eliminate_box_unbox_pair` (2645-2674) now reads the type
  once, hands it to `box_keeps_value(tc, type, kind)`, and passes an explicit `decont_users_removable`
  (`box_type != NULL`) to `walk_set_looking_for_unbox` (2582-2594) beside `decont_op`. **No behaviour
  changes**: the censuses and the box-then-decont probe below are as at 01f6c438a.
- **M4, a word of f398ebefa's message**: noted in section 11 ("composed" for "composed or used"); the
  history is not rewritten.

4c15b2a89 brings the Zig comments in line: `p6/shared.zig`, `p6/int.zig`, `p6/num.zig`, `p6/str.zig` and
`p6opaque/spesh.zig` said that the decline was "open in the C"; they now say that the C hooks do the same.
Comments only; `zig fmt --check` is clean.

### The probes, before and after

The three prefixes rebuilt at 4c15b2a89 + the held-back line. Specialised is `MVM_SPESH_BLOCKING=1`,
unspecialised `MVM_SPESH_DISABLE=1`.

**The hooks' probe** (`ob-repro/P6O-decont-container/run.sh`: a `decont_X` of a container from an argument,
a lexical, a call and a list; `out/`; the last outputs before the fix kept as `out-73015a25d/`).
Specialised:

| Prefix | Before (the C hooks as they were) | At 4c15b2a89 |
|---|---|---|
| `po-f-base` (every hook C) | 13 lines read the box's own value: P6opaque's `decont_s` own and `decont_n` 7.5 after 200,000 calls; the P6 family's `decont_i/u/n/s` from a lexical (both rounds) and from a call (round 2, but for `decont_s`). 9 instructions lowered in the log (`sp_get_i64`, `sp_get_u64`, `sp_get_n`, `sp_get_s`, `sp_p6oget_n`, `sp_p6oget_s`) | **every line held / 99.5**; no `sp_get_*`, no `sp_p6oget_*` in the log |
| `po-c-base` (P6opaque's hook C) | 2 lines: P6opaque's `decont_s` own, `decont_n` 7.5; 2 instructions lowered (`sp_p6oget_s`, `sp_p6oget_n`) | **every line held / 99.5**; none lowered |
| `po-o-base` (every hook Zig) | every line held / 99.5; none lowered | the same file, byte for byte |

At 4c15b2a89 the three prefixes' specialised outputs are equal to each other and to each prefix's
unspecialised output (43 lines), and the three log extracts are equal: the `decont_X` stays, e.g.

    Observed type specialization of 'decont_s_once'
       sp_getarg_o       r0(2), liti16(0)
       decont_s          r1(1),   r0(2)  # [000] JIT: devirtualized

**The box-then-decont probe** (`run-box-then-decont.sh`, the three programs, 24 lines a prefix;
`out/box-then-decont/`; the outputs at 01f6c438a kept as `out-01f6c438a/box-then-decont/`). Specialised:

| Prefix | At 01f6c438a | At 4c15b2a89 |
|---|---|---|
| `po-f-base` | 8 of 24 lines read own: the P6 family's four (`decont_i` and `decont_s` from round 1 on, `decont_u` and `decont_n` in round 2), P6opaque's `decont_n` and `decont_s` in round 2; 6 instructions lowered in the log | **all 24 held**; none lowered |
| `po-c-base` | 2 of 24: P6opaque's `decont_n` and `decont_s` in round 2; 2 lowered | **all 24 held**; none lowered |
| `po-o-base` | all 24 held; none lowered | the same files, byte for byte (outputs and log) |

At 4c15b2a89 the three specialised outputs are equal, equal to the unspecialised ones, and the three log
extracts are equal.

### A box that cannot be made (OB233, probed and not fixed)

The review's question: `box_keeps_value`'s str shortcut says yes for a known type that cannot box a string
at all (a P6int or P6num without a container spec, a P6opaque without a str box target). The pair is
removed and the `box_s`, then unused, is deleted (optimize.c 2671-2673). The interpreter throws at the box;
does the specialised routine return the native instead?

**It reproduces, the same on the three prefixes** (`ob-repro/P6O-box-s-no-str-target/`: ten routines, one
a process by `PROBE_CASE`, each called once, 200,000 times, and once more, in two rounds; `out/summary.tsv`,
`out/spesh-log.<prefix>.txt`):

| Routine | Unspecialised, every call | Specialised: first call | Specialised: after 200,000 calls, and round 2 |
|---|---|---|---|
| `unbox_s` of `box_s` into a P6int type | throws "This representation (P6int) cannot box a native string" | throws the same | **returns own** |
| `decont_s` of `box_s` into a P6int type | throws the same | throws | **returns own** |
| `unbox_s` and `decont_s` of `box_s` into a P6num type | throws "This representation (P6num) cannot box a native string" | throws | **returns own** |
| `unbox_s` and `decont_s` of `box_s` into a P6opaque type with an int box target | throws "This type cannot box a native string: P6opaque" | throws | **returns own** |
| `unbox_s` and `decont_s` of `box_s` into a P6opaque type without attributes | throws the same | throws | **returns own** |
| a `box_s` into a P6int type that nobody reads | throws "This representation (P6int) cannot box a native string" | throws | **no throw** |
| a `box_i` into a P6str type that nobody reads | throws "This representation (P6str) cannot box a native int" | throws | **no throw** |

The log after optimization: a pair is `const_s`, `sp_getlex_o`, `sp_guardtype`, `set`, `return_s`, with no
`box_s` left; an unused box is `const_s`, `return_s`.

Two facets, both older than this campaign and neither touched by OB225's fixes:

- **(a) the str shortcut** asks nothing of the type but its container spec, so the pair of a type that
  cannot box a string becomes a `set`. It is the str analogue of OB29.
- **(b) a box without a user is deleted whatever `box_keeps_value` said**, for every kind
  (`try_eliminate_box_unbox_pair` 2671-2673, and `post_inline_pass` 2812-2815 the same way). The last row
  shows it for a `box_i` into a P6str type: **wider than the review's str case**.

Registered as **OB233**, "open, not ruled" (`cfix-open-bugs.md`). Not fixed; the author rules.

### OB227 on the all-C build

OB227 (section 10, P2): with `native_ref` set on a P6 family box, a hot `decont_X` reaches the JIT's
devirtualization at compile time. While the C hooks lowered the decont first, `po-f-base` never got there
and read the box's own value instead. With the hooks declining it prints what `po-c-base` and `po-o-base`
print (`ob-repro/P6O-contspec-setup/run-native-ref-jit.sh`, `out/native-ref-jit/`; before kept as
`out-7eecc5948/native-ref-jit/`):

| Case, `po-f-base`, hot | Before | At 4c15b2a89 (as `po-c-base` and `po-o-base` before and now) |
|---|---|---|
| P6int 64, JIT and no JIT | did not die, read 1 (the box's own) | dies "This container does not reference a native integer", as the run that deconts once |
| P6str, JIT | did not die, read own | SIGSEGV (exit 139) on the spesh thread in `MVM_container_devirtualize_fetch_for_jit` during the warm-up |
| P6str, no JIT | did not die, read own | SIGSEGV (exit 139) at the decont, as the run that deconts once (the spec's fetch, OB227 too) |

The other rows did not move. The three prefixes' summaries are equal now. OB227's cells say so; it stays
open as it was, and its crash is no longer hidden on the all-C build.

### Checks at 4c15b2a89 + the held-back line

Raw `po-raw/c-hooks-4c15b2a89/`.

| Check | Result | Raw |
|---|---|---|
| the builds through `po-raw/build.sh`, `po-f-base` with `-Dzig-reprs=false` | exit 0, three times (10:16, 10:16, 10:17) | `build.tsv` |
| the probes | above; every case exit 0 but the crashes of OB227, which are those cases' result | `ob-repro/` |
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical; cross-read identical; spesh census identical (attrs 1480, autoviv 60, box 523, mixin 196, errors 119 lines); the four settings print the same lines | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings and prefixes | exit 0: identical; cross-read identical; spesh census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines); the four settings print the same lines | `diff-all.log`, `diff-all/` |
| `diff.sh --programs=all`, the same settings, po-f-base against po-c-base | exit 0: identical; cross-read identical; spesh census identical (the same line counts); the four settings print the same lines | `diff-all-f-c.log`, `diff-all-f-c/` |
| the censuses against `po-raw/ob225-box-01f6c438a/`, each run against its own | every census file and every first output has the checksum it had there (270 files; 0 differ); the 39 census pairs are equal head to base. **No census line moved**: no program of the two sets deconts a container type that a C hook lowered | `census.txt` |
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 627 of 643 passed, 16 skipped; repr-test 229 of 229 | `unit/` |
| exported dynamic symbols | 3049 names in each of po-f-base, po-c-base and po-o-base; the three lists are equal, and equal to those at 01f6c438a | `exports-*.txt`, `verify.log` |
| nqp `make test` under po-o-base | PASS: 150 files, 13746 tests (the probe before it maps `po-o-base/lib/libmoar.so`) | `maketest/` |
| nqp `make test` under po-f-base, whose C hooks changed | PASS: 150 files, 13746 tests (the probe maps `po-f-base/lib/libmoar.so`); the two lists of test files are equal | `maketest/` |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | exit 0 | `verify.log` |

The raw outputs of the three `diff.sh` runs are not kept, as before (`sha256.txt`, `libmoar.log` and
`load.log` of each are).

### Records

- `cfix-open-bugs.md`: OB225's description, repro and fix cells name the C hooks' fix, and its state is
  **fixed**, every site. OB227's repro and fix cells say that `po-f-base` prints what `po-c-base` prints
  since 0bbe7c736. OB233 is new: its description row and its state row, "open, not ruled (2026-12-15)".
- `ob-repro/P6O-decont-container/`: the two run scripts' headers; `out/` and `out/box-then-decont/` at
  4c15b2a89; the outputs before as `out-73015a25d/` and `out-01f6c438a/box-then-decont/`.
- `ob-repro/P6O-contspec-setup/`: `run-native-ref-jit.sh`'s header; `out/native-ref-jit/` at 4c15b2a89; the
  outputs before as `out-7eecc5948/native-ref-jit/`.
- `ob-repro/P6O-box-s-no-str-target/`: the program, `run.sh` and `out/` (OB233).
- `po-raw/c-hooks-b0d6c6d90-red/` (the red run), `po-raw/c-hooks-4c15b2a89/` (the checks), `po-raw/builds.tsv`.

### State after the C hooks

- MoarVM `zig-p6opaque` at 4c15b2a89 (on 143455958, 0bbe7c736, b0d6c6d90) plus the traces pointer commit
  after it; nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-f-base`, `po-c-base` and `po-o-base` are at 4c15b2a89 + the held-back line.
- **OB225 is fixed at every site**, in the C and in the Zig: the hooks (0bbe7c736; the Zig P6opaque hook since
  4b7e3a4d9, the P6 family's Zig hooks since 73015a25d) and the box/unbox elimination (f398ebefa, 01f6c438a).
- For the author:
  1. the table test tells the linked P6opaque table from the Zig one by nothing now (above; section 6);
  2. OB233, open and not ruled, with its two facets;
  3. OB227 crashes at JIT compile time on the all-C build too, now that the C hooks do not hide it.

## 13. The marker, and OB233 (author's rulings)

**The rulings (2026-12-15).** Two of section 12's three points for the author:

1. "Structural marker": the library exports a table of its Zig REPR tables, and the table test tells the
   linked table by it.
2. "Bug (a)+(b), fix now": OB233's two facets are bugs and are fixed in the C `optimize.c`: (a) the str
   shortcut says yes only for a known type that boxes a str; (b) a box that nobody reads is deleted, at the
   two places section 12 named, only when it cannot throw.

**In short.** The marker is in and the tests hold every linked table to it; libmoar exports 3050 names, the
same list on `po-f-base`, `po-c-base` and `po-o-base` (the selections `false`, the control and the head; 3051
with `-Ddebug-helpers`). Facet (a) is fixed: every pair of the probe
throws when specialised as it does unspecialised, on the three prefixes, and no census line moved. **Facet
(b) is not fixed and is back with the author**: the two places the ruling names are not what deletes the
box. Section 12's account of (b) was incomplete, and that was this record's error: `box_i`, `box_n`, `box_s`
and `box_u` are `:pure`, and the dead instruction pass deletes every unused pure instruction before the
box/unbox elimination runs and after it. The ruled fix changes nothing that can be observed (tried), and a
fix that works reaches a general pass, which is a wider shape than was ruled (below).

### The marker (2e665f7dd tests, 8f3ef42b1)

- **Shape.** `src/zig/root.zig` exports `MVM_zig_repr_ops`, a `repr.ZigReprOps` (`6model/repr.zig`): an
  extern struct of five optional table pointers, one per REPR with a Zig port, the fields named as the
  [zig-reprs] lines of `build/sources.list`: `VMArray`, `P6int`, `P6num`, `P6str`, `P6opaque`. An entry is
  the address of the library's Zig table of that REPR where `-Dzig-reprs` selected it, and null where the
  REPR is C.
- It is exported **in every build with the Zig implementations, whatever the selection**:
  `-Dzig-reprs=false` exports it with five nulls. Its visibility is default under `-Dlto` too (the Zig
  functions are protected there; this is read from outside the library only). Nothing in the VM reads it,
  and no C header declares it.
- Each REPR file names its table's address as `ops_table`; an entry reads it under `reprSelected`, as the
  import lines do, so an unselected REPR's file is still not compiled. `root.zig` refuses to compile a
  selected REPR without an entry.
- **The tests** (`test/p6_support.zig` `expectLinkedTableAsSelected(repr_name, linked_table)`): where the
  build selected the REPR, the linked table must be the marker's entry; where it did not, the entry must be
  null, and so differs from the linked table.
  - `p6opaque_test.zig`: the table test asserts it for P6opaque, in place of the comment that section 12
    left there. The assertion that b0d6c6d90 removed is back in this form.
  - **VMArray and the P6 family too**; it was cheap: `repr_ops_test.zig` already dumps the linked tables of
    the array, P6int, P6num and P6str, and one new test there asserts the four (and that what `initialize`
    returns is what `MVM_repr_get_by_id` hands out). repr-test has 230 tests for 229.
- **The red run** (`po-raw/marker-2e665f7dd-red/`, `unit.sh` at 2e665f7dd): exit 1 in the four selections,
  one compile error each, `repr` "has no member named 'ZigReprOps'" (`p6_support.zig`); the other test
  roots pass (398 of 414, 16 skipped). The tests cannot fail by assertion before the marker exists, so one
  entry was pointed at another REPR's table to see them fail (P6int's at P6num's, the head's selection, not
  kept): the new test of `repr_ops_test.zig` failed with "P6int: the build selected the Zig REPR, and the
  linked table is not the library's Zig table (the marker's entry is another table)".
- **Exports.** 3050 names in `po-f-base`, `po-c-base` and `po-o-base`, the three lists equal; the one more
  name against section 12's lists is `MVM_zig_repr_ops`. `po-o-dbgh`, rebuilt for this, has 3051:
  `MVM_dump_p6opaque` more than `po-o-base`, as before. **Task 7's gate compares a default build's exports
  with `po-o-base`'s** (plan, Task 7 Step 6): the lists to compare with are those of
  `po-raw/ob233-d652a39bc/exports-*.txt` from here on; the 3049 and 3050 of `po-dump.md`, `po-port.md` and
  the earlier sections of this file are the counts before the marker. No script and no test hard-codes the
  count (searched `tools/`, `build/`, `build.zig`, `src/zig`, the scripts of `po-raw/` and `ob-repro/`, the
  plan and the spec); the one mention in the source was the comment this replaced.

### OB233 facet (a): the str pair (d652a39bc)

- `box_keeps_value` (optimize.c 2626-2655, its comment from 2605) has no str shortcut any more. A str box
  says yes only when the type is known, has no container spec, and is
  - a **P6str**, or
  - a **P6opaque with a str box target**: its storage spec has `MVM_STORAGE_SPEC_CAN_BOX_STR`, asked
    through the REPR table (`get_storage_spec`), so the C and the Zig P6opaque answer alike. P6opaque sets
    that bit for a str box target alone.
- That is what the interpreter's `box_s` takes (`MVM_repr_box_str`: `allocate`, `initialize`, `set_str`),
  but for one REPR: **CStr** has a `set_str` too and says no here. It encodes the string for a native call,
  which was not looked into, and the pair of such a type is not removed any more. Every other REPR has the
  default `set_str`, which throws.
- **A type that is not known says no for a str box too**, as it did for the other kinds. **This supersedes
  01f6c438a's rule** (section 11, the addendum) that the `unbox_s` users of a str box into a type that is
  not known are still removed. No user of such a box is removed now, so the `decont_users_removable` flag
  of 143455958 is gone and `walk_set_looking_for_unbox` is as it was before 01f6c438a.
- The P6int arm said yes for any kind but a num, a str included; only the shortcut above it kept a str from
  reaching it. It now names int and uint.

**The probe** (`ob-repro/P6O-box-s-no-str-target/`, the three prefixes at d652a39bc + the held-back line; `out/`; the outputs of
section 12 kept as `out-4c15b2a89/`). Four control routines were added: the same pair into a type that does
box a string. The lines are the same on `po-f-base`, `po-c-base` and `po-o-base` (outputs and log extracts
compared file by file):

| Routine | Unspecialised, every call | Specialised at 4c15b2a89, after 200,000 calls and in round 2 | Specialised at d652a39bc |
|---|---|---|---|
| `unbox_s` and `decont_s` of `box_s` into a P6int type | throws | returns own | **throws at every call** |
| the same into a P6num type | throws | returns own | **throws at every call** |
| the same into a P6opaque type with an int box target | throws | returns own | **throws at every call** |
| the same into a P6opaque type without attributes | throws | returns own | **throws at every call** |
| control: the same into a P6str type | returns own | (new) | returns own; the pair is a `set` |
| control: the same into a P6opaque type with a str box target | returns own | (new) | returns own; the pair is a `set` |
| a `box_s` into a P6int type that nobody reads | throws | no throw | **no throw still** (facet b) |
| a `box_i` into a P6str type that nobody reads | throws | no throw | **no throw still** (facet b) |

The log of `unbox_p6int`, after optimization:

    at 4c15b2a89:   set               r0(2),   r0(1)
                    return_s          r0(2)
    at d652a39bc:   box_s             r2(2),   r0(1),   r1(2)
                    unbox_s           r0(2),   r2(2)
                    return_s          r0(2)

The hooks' probe and the box-then-decont probe (`ob-repro/P6O-decont-container/`) were run again on the
three prefixes: every output file and log extract is byte for byte the one of section 12 (all held).

### OB233 facet (b): not fixed, and why

**What deletes the box.** Section 12 named `try_eliminate_box_unbox_pair` (now 2680-2682) and
`post_inline_pass` (2821-2824). There is a third and earlier place, and it is the one that acts:
`box_i`, `box_n`, `box_s` and `box_u` are `:pure` in `src/core/oplist` (339-341, 771), and
`MVM_spesh_eliminate_dead_ins` (`spesh/dead_ins_elimination.c` 21-29) deletes every instruction whose
`info->pure` is set and whose result has no user. It runs in fact discovery, before the optimizer
(`facts.c` 799), after the optimizer's first pass (`optimize.c` 2947) and after `post_inline_pass` (2963).
A box that nobody reads is gone before the box/unbox elimination sees it.

**Two trials on `po-o-base`**, neither committed (`po-raw/ob233-d652a39bc/trial-b/`: the two diffs, the
probe's summaries, the log extract of the second):

| Trial | The two unread rows, specialised |
|---|---|
| the ruling as worded: the two deletions in optimize.c only when the box cannot throw | **no throw still**, both rows, as without it |
| the same, and the dead instruction pass keeps an unused `box_X` unless it cannot throw | **throw at every call**, both rows; the log keeps the box, and with it the read of the type and its guard (`sp_getlex_o`, `sp_guardtype`, `box_s`) |

So the ruled change alone would be code that nothing reaches for these boxes, and it was not committed.

**Why this went back to the author and was not widened here.**

- The change that works is in a general pass (or in the ops' `:pure` mark), not at the two places ruled. It
  keeps every unused box whose type is not known or not on the list below, in all specialised code. Its
  cost was not measured (the censuses below are of facet a alone).
- The same pass deletes every other unused pure instruction that can throw: an `unbox_X` of a type object,
  a `decont_X`, and more. An unused instruction that would have thrown is dropped by design there, upstream
  too. A rule for the four box ops alone would be a special case of that; whether OB233 (b) is to be such a
  special case, a wider rule, or the pass's accepted behaviour, is the author's ruling.
- After facet (a) every box that the *pair elimination itself* makes unused is one that `box_keeps_value`
  said yes for, and those can be made. What is left of (b) is the box that was never read.

**What "cannot throw" was taken to mean in the trial** (`MVM_spesh_box_cannot_throw` of the trial's diff;
not in the tree). The interpreter's box is `allocate`, `initialize` and the kind's setter on the type
operand's STable (`MVM_repr_box_int`, `_uint`, `_num`, `_str`; the int cache before the first two cannot
throw). It was read for five REPRs, and every other REPR is a no:

| The type | May be deleted unread | Why not more |
|---|---|---|
| not known to the box instruction's facts | never | nothing can be asked of it |
| P6int | `box_i`, `box_u` | the default `set_num` and `set_str` throw |
| P6bigint | `box_i`, `box_u` | the same |
| P6num | `box_n` | the default `set_int`, `set_uint`, `set_str` throw |
| P6str | `box_s` | the default `set_int`, `set_uint`, `set_num` throw |
| P6opaque, composed (REPR data and a size; `allocate` throws before) | `box_i` with an int box target; `box_u` with a uint or an int box target; `box_n` with a num box target; `box_s` with a str box target | the setters throw without the target. The storage spec's `CAN_BOX_INT` is not enough for `box_i`: a uint box target sets it too, and `set_int` does not take that target |
| any other REPR, CStr included | never | not read |

Decided on the way, for the author to confirm or change if (b) is taken up:

- **A type object or a concrete object as the type operand makes no difference**: the box uses the
  operand's STable alone and never asks whether it is concrete.
- **A container spec does not make a box throw**: the box does not fetch. The trial does not ask for it.
- **Running out of memory is not counted** (P6bigint's `set_int` throws when libtommath cannot allocate; the
  collector panics).
- **Not a throw, but a side effect: the `allocate` of P6int and P6num marks the type as used**
  (`MVM_6model_note_type_used`), after which a compose to another width is refused. Deleting an unread box
  of such a type drops that mark. The trial does not account for it; for the pair elimination it does not
  matter, since `box_keeps_value` asks for a type that is composed or used already.

### Checks at d652a39bc + the held-back line

Raw `po-raw/ob233-d652a39bc/`.

| Check | Result | Raw |
|---|---|---|
| the builds through `po-raw/build.sh`: `po-f-base`, `po-c-base`, `po-o-base`, `po-o-dbgh` | exit 0, four times (12:59 to 13:01) | `build.tsv` |
| the probes | above; every case exit 0 | `ob-repro/` |
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical; cross-read identical; spesh census identical; the four settings print the same lines | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings and prefixes | exit 0: identical; cross-read identical; spesh census identical; the four settings print the same lines | `diff-all.log`, `diff-all/` |
| `diff.sh --programs=all`, the same settings, po-f-base against po-c-base | exit 0: the same | `diff-all-f-c.log`, `diff-all-f-c/` |
| the censuses against `po-raw/c-hooks-4c15b2a89/`, each run against its own | every census file and every first output has the checksum it had there (270 files; 0 differ); the 39 census pairs are equal head to base. **No census line moved, in any program or setting**: no program of the two sets has a str box into a type that is not known, or into one that boxes no string, whose pair was removed before | `census.txt` |
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 628 of 644 passed, 16 skipped; repr-test 230 of 230 | `unit/` |
| exported dynamic symbols | 3050 in each of po-f-base, po-c-base and po-o-base, the three lists equal; 3051 in po-o-dbgh | `exports-*.txt`, `verify.log` |
| nqp `make test` under po-o-base | PASS: 150 files, 13746 tests (the probe maps `po-o-base/lib/libmoar.so`) | `maketest/` |
| nqp `make test` under po-f-base | PASS: 150 files, 13746 tests (the probe maps `po-f-base/lib/libmoar.so`); the two lists of test files are equal | `maketest/` |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | exit 0 | `verify.log` |

The census did not move, so there is nothing to judge for facet (a): the pairs it no longer removes do not
occur in the measured programs. What facet (b) would move was not measured.

The raw outputs of the three `diff.sh` runs are not kept, as before. Three rows of `builds.tsv` are not
measured prefixes: 12:54:12 (named 8f3ef42b1; built with facet (a) in the tree before its commit) and
12:56:46 and 12:57:56 (named d652a39bc; the two trials of facet (b) on `po-o-base`).

### Records

- `cfix-open-bugs.md` OB233: the description and the lines name the dead instruction pass; the repro cell
  has the probe after (a) and the two trials; the fix cell and the state row say (a) fixed (d652a39bc), (b)
  open and back with the author.
- `ob-repro/P6O-box-s-no-str-target/`: the four control routines, the headers, `out/` at d652a39bc, the
  outputs before as `out-4c15b2a89/`.
- `po-raw/marker-2e665f7dd-red/` (the red run), `po-raw/ob233-d652a39bc/` (the checks, `trial-b/`),
  `po-raw/builds.tsv`.

### State after the marker and facet (a)

- MoarVM `zig-p6opaque` at d652a39bc (on 8f3ef42b1, 2e665f7dd) plus the traces pointer commit after it;
  nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-f-base`, `po-c-base`, `po-o-base` and `po-o-dbgh` are at d652a39bc + the held-back line.
- OB233: (a) fixed in the C. **(b) open, for the author**: leave it to the dead instruction pass as
  upstream does; or keep an unread `box_X` there unless it cannot throw (the trial; with the table above
  and the question of the used mark); or take `:pure` off the four ops.

### Addendum: facet (b) register only, and the audit of CStr (author's rulings)

**The rulings (2026-12-15), on the two points this section put to the author.**

1. **OB233 facet (b): register only.** Nothing is committed for it. The trial stays under
   `po-raw/ob233-d652a39bc/trial-b/` as the record of the option. `cfix-open-bugs.md` has the state
   "(a) fixed d652a39bc; (b) open, register only (author 2026-12-15)", and the (b) entry names the dead
   instruction pass, the `:pure` box ops, the three options with the trials' results, and the question of the
   type-used mark.
2. **CStr: audit and allow.** Allow a known CStr type without a container spec in `box_keeps_value` only if
   the audit finds that its box keeps every value and cannot throw where a `set` would not.

**The audit's result: CStr stays a no.** The round trip keeps the value, but the box can throw where a
`set` does not, for two inputs that `box_s` is given like any other string. Allowing it would be OB233 (a)
again for those.

**What was read** (`src/6model/reprs/CStr.c`, `src/strings/utf8.c`, `src/strings/ops.c`, `ops.h`):

| Question | Finding |
|---|---|
| Does unboxing give back the same string? | Yes, for every box that was made. `set_str` stores the `MVMString` it is given in `body->orig` (35) and `get_str` returns `body->orig` (45): the same object, not a decoding of the C string. `unbox_s` and, with no container spec, `decont_s` both end in `get_str` |
| Embedded NULs | Kept. The C string beside it ends at the first NUL for whoever reads it as C; `orig` is untouched. Probed: a string of 3 chars with a NUL in the middle comes back with 3 chars |
| The encoding | UTF-8, by `MVM_string_utf8_encode_C_string_malloc` (with mimalloc) or `MVM_string_utf8_encode_C_string`. Only `body->cstr` is made from it; nothing reads it back |
| **A string UTF-8 cannot encode** | **`set_str` throws.** `utf8_encode` (utf8.c 132-165) returns 0 for a codepoint that is neither a character nor a noncharacter, a surrogate among them, and the encoder then throws (`MVM_string_utf8_throw_encoding_exception`). Such a string exists: `MVM_string_chr` (ops.c 3098) takes every codepoint from 0 to 0x10FFFF, so `nqp::chr(0xD800)` is a string. Probed: "Error encoding UTF-8 string: could not encode Unicode Surrogate codepoint 55296 (0xD800)" |
| **A null string** | **`set_str` throws.** The encoder starts with `MVM_string_graphs`, whose check refuses null (ops.h 43-46). Probed: "chars requires a concrete string, but got null". A P6str and a P6opaque's str box target store a null string and give it back (probed for P6str) |
| A type object as the string | Not a case: a str register holds an `MVMString` or null |
| `allocate`, `initialize` | `MVM_gc_allocate_object`, and none: no throw |
| Running out of memory | The encoder throws when libc's `malloc` or `realloc` fails; not counted, as for the other REPRs |
| Malformed or invalid encodings | Not a case on this path: the box encodes a string, it decodes nothing. A string made by decoding malformed bytes as utf8-c8 holds synthetics, which the codepoint iterator hands the encoder as their codepoints (0x10FFFD, `x` and two hex digits), all of which it can encode (read, not probed) |

**The probe** (`ob-repro/P6O-box-s-no-str-target/`, seven routines added, 21 in all; the three prefixes at
d82d6761b + the held-back line; the lines are the same on `po-f-base`, `po-c-base` and `po-o-base`, outputs and log extracts
compared file by file):

| Routine | Unspecialised, every call | Specialised, every call |
|---|---|---|
| `unbox_s` and `decont_s` of `box_s('own', CStr type)` | returns own | returns own (the pair stays: the log keeps `box_s` and its `unbox_s`/`decont_s`) |
| `unbox_s` of a `box_s` of a string with a NUL in it | returns a string of 3 chars | the same |
| `unbox_s` and `decont_s` of `box_s(chr(0xD800), CStr type)` | throws the encoding error | **throws the same** |
| `unbox_s` of `box_s(null string, CStr type)` | throws "chars requires a concrete string, but got null" | **throws the same** |
| control: `unbox_s` of `box_s(null string, P6str type)` | returns a null string | the same; the pair is a `set` |

The fourteen routines of before read as in the table above (the eight pairs throw both ways, the four
controls return own, the two unread boxes stop throwing once specialised: facet b, register only).

**The counterexample, shown** (`po-raw/cstr-d82d6761b/trial-cstr-allow/`: the diff, the probe's summary and
log extract; `po-o-base` only, not committed). With `case MVM_REPR_ID_MVMCStr: return kind == MVM_reg_str;`
in `box_keeps_value`:

| Routine, specialised with CStr allowed | First call | After 200,000 calls, and round 2 |
|---|---|---|
| `unbox_s` and `decont_s` of `box_s(chr(0xD800), CStr type)` | throws the encoding error | **returns** "a string that starts with codepoint 55296" |
| `unbox_s` of `box_s(null string, CStr type)` | throws | **returns** "a null string" |

**What changed in the tree (d82d6761b).** A comment only: the paragraph above `box_keeps_value` that said
CStr "was not looked into" now gives the two inputs its `set_str` throws for. No behaviour changes. A test
before it was not possible in the unit tests (optimize.c has none of its own); the probe's CStr rows are
the test, and they were run at d652a39bc before the comment was written (the same lines).

**Checks at d82d6761b + the held-back line** (raw `po-raw/cstr-d82d6761b/`):

| Check | Result | Raw |
|---|---|---|
| the builds through `po-raw/build.sh`: `po-f-base`, `po-c-base`, `po-o-base`, `po-o-dbgh` | exit 0, four times (14:00 to 14:02) | `build.tsv` |
| the probes: OB233's with the CStr rows, the hooks' probe, the box-then-decont probe | above; every case exit 0. The hooks' and the box-then-decont outputs and log extracts are byte for byte those of section 12 (all held) | `ob-repro/` |
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical; cross-read identical; spesh census identical; the four settings print the same lines | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings and prefixes | exit 0: the same | `diff-all.log`, `diff-all/` |
| `diff.sh --programs=all`, the same settings, po-f-base against po-c-base | exit 0: the same | `diff-all-f-c.log`, `diff-all-f-c/` |
| the censuses against `po-raw/ob233-d652a39bc/`, each run against its own | every census file and every first output has the checksum it had there (270 files; 0 differ); the 39 census pairs are equal head to base. No census line moved | `census.txt` |
| `po-raw/unit.sh`, four selections, fresh cache | exit 0; in each 628 of 644 passed, 16 skipped; repr-test 230 of 230 | `unit/` |
| exported dynamic symbols | 3050 in each of po-f-base, po-c-base and po-o-base, 3051 in po-o-dbgh; each list the one of d652a39bc | `exports-*.txt`, `verify.log` |
| nqp `make test` under po-o-base and under po-f-base | PASS, twice: 150 files, 13746 tests; the two lists of test files are equal | `maketest/` |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | exit 0 | `verify.log` |

The raw outputs of the three `diff.sh` runs are not kept. One row of `builds.tsv` is not a measured prefix:
13:58:00 (named b9f9fdf67, `po-o-base`), the trial that allowed CStr.

**Records.** `cfix-open-bugs.md` OB233: the state row and the (b) entry as ruled; the fix cell has the
audit of CStr. The probe program and `run.sh`: the seven routines and the headers; `out/` at d82d6761b (the
fourteen routines of before print what they printed at d652a39bc). `po-raw/cstr-d82d6761b/`.

**State after the addendum.**

- MoarVM `zig-p6opaque` at d82d6761b (on b9f9fdf67) plus the traces pointer commit after it; nothing pushed,
  nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and not committed.
- Prefixes `po-f-base`, `po-c-base`, `po-o-base` and `po-o-dbgh` are at d82d6761b + the held-back line.
- OB233: (a) fixed d652a39bc; (b) open, register only. CStr audited and not allowed. Nothing of this
  section waits for the author.
