# po interlude: the records of the P6opaque campaign's interlude

```
Date:       2026-12-11
Plan:       traces/llm/plans/2026-12-11-zig-p6opaque-repr.md, Task 1 (records); Task 2 (fixes) appends below
Spec:       traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, section 1.1 (the candidate table)
MoarVM:     zig-p6opaque at 0db6c385c; prefixes po-r-base, po-r-asan, po-r-dbug (po-prefixes.md)
Probes:     traces/llm/bench/ob-repro/P6O-<item>/ (run.sh, the programs, out/); shared code P6O-lib.sh;
            crafted files by P6O-row.py
Register:   cfix-open-bugs.md OB201-OB216, state rows of OB67, OB79, OB80, OB81, OB116; Task 2: their states
            (section 3) and OB217
Changed:    nothing in src/ in Task 1 (records only); Task 2: section 3
```

## 1. The read (Step 4)

`P6opaque.c` was read end to end at `0db6c385c` with spec 1.1 beside it, and the code each candidate
reaches outside it (`optimize.c` 1885-1960, 2220-2250, 2700-2790; `interp.c`'s `sp_p6oget_bi`,
`sp_fastbox_bi[_ic]`, `sp_bool_I`, `sp_add_I`; `containers.c` 195-470; `P6bigint.c`; `NativeRef.c`;
`reprconv.c` 915-934; `syscall.c`'s `can-unbox-to-*`; `serialization.c` 2703-2900).

Corrections to spec 1.1:

- **OB67, the sites.** Besides `read_container_value`/`read_container_descriptor` (208-216) and
  `atomic_load` (364-368), the container's specialiser hook `value_desc_cont_spesh` (332-347) lowers
  `decont` to `sp_get_o` at the value offset, and `fetch_i/u/n/s` (223-237) read through
  `read_container_value`; all of them read `(char *)cont + offset`.
- **OB67, the route.** nqp decontainerizes both operands of `rebless` (QASTOperationsMAST.nqp 3584,
  `:decont(0, 1)`), so a container can be reblessed from nqp only if it deconts to itself; the probe binds the
  container into its own value attribute.
- **X10 and L are one root cause**: the first pass of the reader never asks `inlineable`. For a fresh STable
  the size check at 1332 refuses the row by accident (its text is about sizes); on a read-aside the exchange
  compares flattened STables by identity (`p6opaque_layout_differs` 2711-2713), except where the held STable
  has no REPR data (`repossessed_layout_differs` 2751-2752).
- **M10 does not depend on OB81.** `change_type` replaces the body of any object reblessed to a mixin type
  (P6opaque.c 1040-1089, the only change_type route; `rebless` to a non-mixin type is refused, "is not a mixin
  type"), and the specialiser's bigint lowerings read the inline copy. Spec 1.1 and R9 expected M10 closed by
  OB81; the probe reproduces it before any fix.
- **X12 is relied on.** Roast `S02-types/signed-unsigned-native.t` 60-70 (roast `9d4a9873c`) assigns -1 to
  `uint8`/`uint16`/`uint32`/`uint64`/`uint` and expects 255 ... 18446744073709551615; under gdb, `my uint $u =
  -1` in Rakudo reaches P6bigint's `get_uint` with the small value -1 from P6opaque's `get_uint` (676) and
  `MVM_repr_get_uint` (reprconv.c 770). R13's "get_uint throws for a negative small integer" would break it.
- **X9**: by reading, neither throw is reachable (see the probe). **X11**: of the eight sites, only
  `MVM_p6opaque_get_bigint_offset` is reached by a program; the others are behind a concreteness check, an
  allocation that needs a composed type, or a composed-only caller.
- **The dump**: `DEBUG_HELPERS` is defined by `Configure.pl --debug` (568); the Zig build defines it nowhere.

New candidate (found by a probe, not by the read):

- **X13**: `optimize_bigint_bool_op` (`optimize.c` 1936-1957) lowers `bool_I` to `sp_bool_I` for a known P6opaque
  type without asking that the operand is concrete; `sp_bool_I` then reads the P6bigint at the type object's
  address + offset. Found as the "control" of the X11 probe: the type object of a composed big-integer box
  type crashes, with the JIT and without. `optimize_bigint_binary_op` (1880-1930) has the same gap by reading.
  Outside the files of spec 1.1.

## 2. The probes (Step 5)

Settings: "spesh" is `MVM_SPESH_BLOCKING=1`, "nospesh" `MVM_SPESH_DISABLE=1`, "default" neither. Every probe
ran on po-r-base, po-r-asan and po-r-dbug; the three builds agree in every case below (ASan adds a report
where the others crash). Exit 139 is a segmentation fault under `timeout`; 66 is ASan's exit code.

| Item | OB | Probe | Settings | Result | Evidence (one line) |
|---|---|---|---|---|---|
| OB79 | 79 | `P6O-OB79/` | default | reproduced | crafted (null class key of P6OMapMid): loads; `$!mid`, `$!top`: "no such attribute"; `$!base` found |
| OB80 | 80 | `P6O-OB80/` | spesh, nospesh | reproduced | crafted (null name `$!first`): every lookup through P6OPair "equal requires a concrete string, but got null"; spesh: "MoarVM exception in spesh thread treated as oops", exit 1 |
| OB116 | 116 | `P6O-OB116/` | spesh, nospesh | reproduced (crafted) | spesh `box_u` of 2**63 prints -9223372036854775808, of 2**64-1 prints -1; nospesh and the unedited file right |
| X1 | 201 | `P6O-X1/` | default | reproduced | int + uint box targets: `can-unbox-to-int 0, -num 2`; + num: `0, 0, 4`; one target: `1, 0, 0` |
| X2 | 202 | `P6O-X2/` | default | reproduced | `atomicbindattr` into int8 `$!a`: `a=0 b=7 c=9` becomes e.g. `a=-104 b=-63 c=72` (the pointer's bytes); a str slot reads "" after two collections; `casattr` on int8 compares 8 bytes, did not swap |
| X3 | 203 | `P6O-X3/` | default | reproduced | push/elems/atkey on an unbound delegate, `@!` delegate, delegate bound to `NQPArray`: exit 139; ASan SEGV `push src/6model/reprs/P6opaque.c:1852`; bound control works |
| X4 | 204 | `P6O-X4/` | spesh, nospesh | reproduced (crafted) | spesh `unbox_u` of 2**63: "Cannot unbox 64 bit wide bigint into native integer"; of -2**70: "71 bit wide" (nospesh: "Cannot unbox negative bigint into native unsigned integer") |
| X5 | 205 | `P6O-X5/` | spesh, nospesh | reproduced | both crafted rows (P6bigint as uint box target; unsigned P6int as int box target) load without an exception |
| X6 | 206 | `P6O-X6/` | default | reproduced | `bindattr(..., int)` x=73014444036; `num` 1.445079133651e-311; `str`: exit 139, ASan SEGV in `moar.worklistAdd` at the next collection |
| X7 | 207 | `P6O-X7/` | spesh, nospesh | reproduced (spesh) | num32 box of 1.5 reads 0; num32 holding 2.5 unboxes to 5.315350785e-315; nospesh 1.5 and 2.5; num64 right |
| X8 | 208 | `P6O-X8/` | default | reproduced | `atomicinc_i` of an attribute reference to a P6bigint box target returns 180388626431 (41 << 32 \| 0xFFFFFFFF); the next unbox: exit 139 / ASan SEGV |
| X9 | 209 | `P6O-X9/` | source check | not reproduced | no concrete object without REPR data can be serialized; every inlineable REPR has `serialize` |
| X10 | 210 | `P6O-X10/` | default | not reproduced (refused by accident) | crafted (int `$!a` flattened as an own P6opaque type, before and after it in the unit): "P6opaque's layout needs an object of 40 bytes and the type's size is 48." |
| X11 box | 211 | `P6O-X11-box/` | default | not reproduced | uncomposed type object: unbox_i/n/s/u refused by reprconv ("Cannot unbox a type object"), box_i "must compose ... before allocating" |
| X11 copy_to | 211 | `P6O-X11-copy_to/` | default | not reproduced | `clone` of the type object returns it |
| X11 delegates | 211 | `P6O-X11-delegates/` | default | not reproduced | elems/push: "requires a concrete object"; atkey returns null |
| X11 get_boxed_ref | 211 | `P6O-X11-get_boxed_ref/` | default | not reproduced | `tostr_I`: "Can only perform big integer operations on concrete objects" |
| X11 change_type | 211 | `P6O-X11-change_type/` | default | not reproduced | to the type object: "is not a mixin type"; to an uncomposed mixin: "must compose ... before using change_type" |
| X11 deserialize | 211 | `P6O-X11-deserialize/` | source check | not reproduced | every P6opaque row read makes REPR data; an emptied STable's objects are refused |
| X11 get_bigint_offset | 211 | `P6O-X11-get_bigint_offset/` | spesh, nospesh | reproduced (spesh) | uncomposed type object, hot `bool_I`: ASan SEGV `MVM_p6opaque_get_bigint_offset P6opaque.c:2828` from `optimize_bigint_bool_op`, on the specialiser's thread; nospesh: refused |
| X11 offset_to_attr_idx | 211 | `P6O-X11-offset_to_attr_idx/` | source check | not reproduced | one caller, pea.c 396, for `sp_fastcreate` allocations only (composed types) |
| X12 | 212 | `P6O-X12/` | default + gdb | reproduced; relied on | `unbox_u` of -1: 18446744073709551615, of -5: 18446744073709551611, of -2**70: refused; roast and gdb as in section 1 (`out/gdb-rakudo-reliance.txt`) |
| X13 | 216 | `P6O-X11-get_bigint_offset/` (case composed) | spesh, nospesh | reproduced (spesh) | composed big-box type object, hot `bool_I`: exit 139, JIT and `MVM_JIT_DISABLE=1` alike; nospesh: refused |
| L | 213 | `P6O-L/` | default | not reproduced | the fresh-STable half refused as X10; the read-aside half has no route (section 1) |
| OB67 | 67 | `P6O-OB67/` | spesh, nospesh | reproduced | after the rebless and a bind of "new": getattr "new", decont/atomicload/specialised decont the container itself (stale); after two collections decont crashes (ASan SEGV `MVM_interp_run interp.c:2873`, spesh: `MVM_spesh_log_decont`) |
| OB81 | 81 | `P6O-OB81/` | spesh, nospesh | not reproduced (as expected) | the review's route on the po prefixes: "No STable at index 3 ... the slot is empty and the context has no reader" on all six runs |
| M10 | 214 | `P6O-M10/` | spesh, nospesh | reproduced on a mixin | non-mixin rebless refused ("is not a mixin type"); mixin: getattr_i/tostr_I 0, hot `bool_I` 1 with spesh, 0 without; `add_I` 0 (not lowered: no intcache index) |
| dump leak | 215 | `P6O-dump-leak/` | source check | read | three `MVM_string_utf8_maybe_encode_C_string` results (2903-2905) never freed |

Remarks:

- The crafted edits keep each file's length (`P6O-row.py`: a field that gets shorter is followed by a number
  written again in a longer form, which the reader accepts); every probe's unedited copy is its control and
  passes.
- OB80's specialiser oops: the specialiser looks the name up with `try_get_slot` on its own thread (P6opaque.c
  2035), as the refresh synthesis (B3) expected.
- X2's `casattr` case did not swap (the 8 bytes at the int8 slot are not the expected NULL), so it shows no
  overrun; the store path (`atomicbindattr`) does.
- The M10 probe was asked (plan Task 1 Step 5) only to record whether a non-mixin object with a replaced body
  can be built: it cannot from nqp (`rebless` refuses; `deserialize` replaces a body only for an object whose
  size differs from its STable's, P6opaque.c 1643; that route was not built here). It also ran
  the mixin route, which reproduces; Task 2 Step 4's condition ("a route: stop and report the fix shapes")
  is met already.

## 3. The fixes (Task 2, Steps 1-5)

```
MoarVM:     zig-p6opaque, from 073598196 (the amendment's base) to f9781d4a8 (18 commits)
Rulings:    R14-R19 (plan, "The author's rulings on the amendment")
Scripts:    po-raw/t2/: unit.sh (zig build unit-test, selections default and -Dzig-reprs=false),
            compare.sh (diff.sh --programs=all and the KB2/KB3 rows, po-r-prnt = the parent, po-r-base = the
            fix), probe.sh (a P6O probe on both prefixes, outputs to ob-repro/P6O-<item>/out-t2-<name>/),
            cycle.sh (build po-r-base, compare, probes, build po-r-prnt at the fix for the next one),
            nox5.sh (rows 5 and 6: po-r-nox5, the commit with X5's hunk reverted in the working tree for
            the build only), maketest.sh (nqp make test on po-r-base), handler-sets.sh (X11/X13 variant)
Records:    po-raw/t2/<name>/ per fix: unit.tsv and logs of the row before (<name>-before) and after
            (<name>-after), cycle.log, diff.log, the rows' logs, rows-compare.txt, maketest/
```

Every fix: the unit row (or, for a specialiser arm, the probe) fails on the parent and passes on the fix;
`zig build unit-test` passes in both selections; diff.sh `--programs=all` reports no difference (exit 0)
and each of the six KB2/KB3 reports (KB2 rows, KB2 part 2, KB3, each with and without the specialiser)
has 0 differing lines between the parent and the fix, as the amendment's "unchanged" says for every row;
nqp `make test` under po-r-base passes (150 files, 13746 tests) after each fix from row 5 on (the op
additions) to the last, but row 7 (X1), which has no `maketest/` record (`po-raw/t2/x1/`).

| # | Item | OB | Commit | Row (failed on the parent, then passed) | Probe on the fix (parent → fix) | Against the expected differences |
|---|---|---|---|---|---|---|
| 1 | OB79 | 79 | `b6250b905` | "the reader refuses a class key that is null": the load returned → refused, "Serialization error: P6opaque's class 1 of the name map has no class key." | `P6O-OB79` edited case: loads, `$!mid`/`$!top` "no such attribute" → load refused, "class 2 of the name map has no class key" (the crafted file's middle class) | unchanged, as expected |
| 2 | OB80 | 80 | `8a6b591c3` | "the reader refuses an attribute name that is null": returned → refused, "P6opaque's name 1 of class 0 of the name map is null." | `P6O-OB80` null-name: loads, lookups throw, spesh oops (exit 1) → load refused, exit 0, no oops | unchanged |
| 3 | X5 | 205 | `1c478d35e` | "the reader refuses a box slot whose type does not box that kind": the four rows loaded → refused, e.g. "P6opaque's uint box slot 0 is an attribute of REPR P6bigint, which compose would not make the uint box target."; five sound rows read | `P6O-X5` both edited cases loaded → refused (uint/P6bigint, int/P6int); `P6O-OB116`, `P6O-X4` edited cases refused at load | unchanged |
| 4 | X10 + L | 210, 213 | `5eef84126` | "the reader refuses a flattened type that is not inlineable": held 0 and 40 gave the alignment/size texts → "P6opaque's attribute 0 is flattened as a type that is not inlineable (P6opaque)." | `P6O-X10` and `P6O-L` edited cases: the size text → the new text | unchanged; not reproduced as a wrong layout (R19 keeps the row) |
| 5 | OB116 | 116 | `b8cec5ae9` | no unit row (spesh arm); ops `sp_fastbox_bu` 974, `sp_fastbox_bu_ic` 975 | on po-r-nox5 (X5 reverted for the build only): spesh `box_u` of 2**63 and 2**64-1 → 9223372036854775808 and 18446744073709551615, as nospesh (Task 1: -9223372036854775808 and -1) | unchanged (no `--programs=all` program boxes a uint into a P6bigint type) |
| 6 | X4 | 204 | `9e8300590` | no unit row (spesh arm); op `sp_p6oget_bu` 976 | po-r-nox5 at `b8cec5ae9` (parent): spesh `unbox_u` of 2**63 "Cannot unbox 64 bit wide bigint into native integer"; at `9e8300590`: 2**63, 2**64-1 right, -5 → 18446744073709551611 (wraps, R14), -2**70 "Cannot unbox negative bigint into native unsigned integer"; spesh = nospesh | unchanged |
| 7 | X1 | 201 | `25405f5d1` | "the storage spec says once that a type with an int and a uint box target boxes an int": can_box 2 (case int+uint) → 1, 1, 1, 3 | `P6O-X1`: int+uint `0, 2, 0` → `1, 0, 0`; +num `0, 0, 4` → `1, 2, 0` | unchanged |
| 8 | X2 | 202 | `ee4776fbe` | "an atomic object operation on a flattened attribute is refused": reference given → refused, "Can only perform atomic operations on object or atomicint attributes" | `P6O-X2` narrow: `a=-72 b=-75 c=72` → refused; cas, str: refused; reference unchanged | unchanged |
| 9 | X3 | 203 | `4e1c94243` | "a delegate that was never bound is auto-vivified as get_attribute does": SEGV → push/elems/at_key without a value refused by VMNull ("This representation (Null) does not support positional access (for type VMNull)", "... elems ...", "... associative access ..."); with an auto-viv list: pushed, 1 element, elems 0 | `P6O-X3`: four unbound cases exit 139 → refused: nqp's `$!` attribute has the auto-viv value NQPMu (a type object, bound, then "This type (NQPMu) does not support positional operations" / "elems" / "associative operations"); `push-autoviv` → "Null does not support positional access" (see below); `push-typeobject` still exit 139 (stopped, below) | unchanged |
| 10 | X6 | 206 | `b0f267cfe` | "binding a type object into a flattened attribute is refused": bound, read 0 → refused, "P6opaque: cannot store a type object (of type Flat) into the flattened attribute '$!x' of type Flat" (int, num, str); boxes still copied | `P6O-X6` int 73014444036, num denormal, str exit 139 → refused (R18's text); concrete unchanged | unchanged |
| 11 | X7 | 207 | `8bf8c9e33` | no unit row (spesh arm) | `P6O-X7` spesh: num32 box 1.5 read 0 → 1.5; num32 2.5 unboxed 5.3e-315 → 2.5; num64 unchanged; census on the fix (MVM_SPESH_LOG): `box_n` and `unbox_n` lowered for P6ONum64Box only, none for P6ONum32Box | unchanged |
| 12 | X8 | 208 | `c2c3882ee` | "an atomic integer operation on a big-integer attribute is refused": given → refused, "Can only do an atomic integer operation on an atomicint attribute"; int64 given | `P6O-X8` big: 180388626431 then exit 139 → refused; int unchanged | unchanged |
| 13 | X11 at get_bigint_offset | 211 | `d60a84f43` | "the big-integer offset of an uncomposed type is 0": SEGV → 0 | `P6O-X11-get_bigint_offset` uncomposed spesh: still exit 139, now on the main thread (a specialiser fault of its own, below); `handler-sets.nqp` (the value set in the CATCH): uncomposed with the specialiser "last thrown" | unchanged |
| 14 | dump leak | 215 | `b0fb57c93` | none (not compiled); `po-raw/t2/dump/dump-check.sh` compiles P6opaque.c with `DEBUG_HELPERS` and the Zig build's flags: no warning before and after, `MVM_dump_p6opaque` defined | none | unchanged (the code is not in any build) |
| 15 | OB67 | 67 | `39ceccd1d` | "a container whose body was replaced reads its value from the new body": "fetch First, atomic load First, can store 0" → "fetch Second, atomic load Second, can store 1" | `P6O-OB67`: decont/atomicload/loop "itself", then exit 139 after the collections → "new" everywhere, exit 0, spesh and nospesh | unchanged |
| 16 | M10 | 214 | `31db690c4` | no unit row (R16: the probe) | `P6O-M10` mixin, hot `bool_I`: 1 with spesh, 0 without → 0 with spesh (JIT and `MVM_JIT_DISABLE=1`) and without; `add_I` is not lowered there (no intcache index) | unchanged |
| 17 | X13 | 216 | `ab565e0c7` | no unit row (spesh) | `handler-sets.nqp` composed with the specialiser, JIT and not: exit 139 → "last thrown", as nospesh; `uncomposed-bool.nqp` still exit 139 (the specialiser fault below) | unchanged: diff.sh identical, census included |
| 18 | OB81 | 81 | `f9781d4a8` | "a repossession of another size over a sized stub with objects is refused" (`serialization_demand_test.zig`): "held size 40, REPR data the row's" (objects of 32 bytes) → refused, "Serialization error: the repossessed type Held already has objects of 32 bytes and the row needs 40."; a stub of the row's size takes the row | `P6O-OB81`: refused at the stub, as before | unchanged |

OB212 (X12): not a bug (the author's ruling R14); no fix. `get_uint` is unchanged; X4's `sp_p6oget_bu` copies it.

New ops (appended to `src/core/oplist`; `tools/update_ops.raku` regenerated `ops.h`, `ops.c`, `oplabels.h` and
`lib/MAST/Ops.nqp`, which lists no specialiser-only op and is unchanged; `git diff src/core/ops.h | grep
'^-#define MVM_OP_'` empty each time): `sp_fastbox_bu` 974, `sp_fastbox_bu_ic` 975, `sp_p6oget_bu` 976.
New exports: `MVM_p6bigint_store_uint64_as_mp_int`, `MVM_p6bigint_get_uint64` (P6bigint.c, declared in
P6bigint.h; P6bigint's `set_uint` and `get_uint` use them). `po-raw/t2/exports-po-r-base-f9781d4a8.txt` (`nm -D
--defined-only` of po-r-base at the tip) is `po-raw/exports-po-r-base.txt` plus these two.

Stopped, recorded, and reported (the stop rule):

- **X3, `push-typeobject`.** A delegate bound to a type object (`nqp::bindattr($o, C, '$!list', NQPArray)`,
  then `push`) still crashes: the slot is not empty, so R15's vivification does not apply, and the delegate's
  REPR is called with a type object's absent body. Not covered by R15; shapes: refuse a delegate that is not
  concrete (a new message, as `die_no_pos_del`), or leave it to the delegate's REPR.
- **X3, `push-autoviv`.** R15 expected the `@!list` case to work through vivification. nqp gives an `@!`
  attribute no REPR auto-vivification value (`nqp::getattr` of the unbound `@!list` is null on po-r-base; the
  nqp compiler vivifies on access, not the REPR), so "as get_attribute does" is VMNull here, which refuses
  ("This representation (Null) does not support positional access (for type VMNull)"). The fix follows the
  ruling's letter; the unit row shows the working case with a REPR auto-viv value.

New finding (not a P6opaque bug, not fixed):

- **The specialiser loses a value written before a `try` that the `try` overwrites.**
  `P6O-X11-get_bigint_offset/uncomposed-bool.nqp`'s `truth_once` sets `$answer := 'thrown'`, then in a
  `try` `$answer := nqp::bool_I($object)`; when the `bool_I` throws, the handler path should return
  'thrown'. Specialised (spesh and JIT alike) the first write (`set r1(2), r3(4)`) is gone and the handler
  paths' PHIs merge `r1(0)`, never written: the sub returns NULL and the caller's `decont` crashes
  (`interp.c:2873` under gdb on po-r-tdbg, a `-Doptimize=debug` build of `d60a84f43`, removed afterwards;
  `out-t2-x11/spesh-handler-path.txt`). Without the specialiser: "last thrown". It was hidden behind X11's
  crash on the specialiser's thread, and is behind X13's in the composed case. Registered as OB217 (open),
  for the author.

Deviations from the plan:

- OB81's refusal is in `deserialize_stable`, next to the layout conflict check, not in
  `exchange_with_read_aside_stable` (the exchange is written not to throw between its stores).
- The dump's check is a compile of P6opaque.c with `DEBUG_HELPERS` and the Zig build's flags, not a scratch
  `Configure.pl --debug` build (that writes generated files into the checkout).
- OB116's and X4's probes ran on po-r-nox5 (X5's hunk reverted in the working tree for the build, then
  applied again; never committed; the prefix removed afterwards), as the amendment allows ("with row 3
  reverted locally").
- X11's and X13's probe rows use `handler-sets.nqp`, a variant of the probe's program, because of the
  specialiser fault above.
- The X7 census was taken on the fix only (po-r-prnt had been rebuilt at the fix when it was taken).

### Fix wave after the review (2026-12-12; rulings R20-R23)

```
MoarVM:     zig-p6opaque, 9b66c8693 to 6b556bd1d (4 commits)
Rulings:    R20-R23 (plan, before "### Task 3"; spec R20-R23; traces 6b91927)
Scripts:    po-raw/t2/ as above, and unit-options.sh (zig build unit-test with build options),
            x3-mutations.sh (one root of get_delegate taken out in the working tree for a unit run, put back)
Records:    po-raw/t2/ob81s-before, ob81s-after, ob81s (cycle, maketest), x4f (unit, cycle, maketest, nox5),
            x3gc and x3gc2 (unit runs, gc-debug runs, mutations)
```

| Item | Commit | Row | Comparison (parent prefix → fix prefix) |
|---|---|---|---|
| 1. OB81 / R23 | `586313d49` | "a repossession of another size over a sized stub with objects is refused", rewritten: no hand-set flag; an object of `Held` is written into a context of its own and read back while `Held` is a 48-byte stub, so the reader's `stub_object` allocates it. Without the C change (`ob81s-before`, the row on `9b66c8693`): "object of Held: 48 bytes; Held used: no", then "held size 40, REPR data the row's" (the 40-byte row installed over a 48-byte object), returned. With it (`ob81s-after`): "Held used: yes", refused, "Serialization error: the repossessed type Held already has objects of 48 bytes and the row needs 40."; a 40-byte stub takes the row. Both selections pass. | po-r-prnt `f9781d4a8` → po-r-base `586313d49`: diff.sh `--programs=all` exit 0; KB2 rows, KB2 part 2, KB3, spesh and nospesh: 0 differing lines each; `P6O-OB81` report identical to `out-t2-ob81`; nqp `make test` PASS (150 files, 13746 tests) |
| 2. fastcreate comment | `07e21f294` | none (a move: `bigint_operand_body` before the comment that describes `fastcreate`) | covered by item 3's comparison |
| 3. X4 facts | `5b1767821` | none (spesh arm); unit tests pass in both selections (`x4f`) | po-r-prnt `586313d49` → po-r-base `5b1767821` (items 2 and 3): diff.sh exit 0; the six reports 0 differing lines; nqp `make test` PASS (13746); `P6O-X4` on po-r-nox5 at `5b1767821` (X5 reverted for the build only, prefix removed afterwards): summary identical to `out-t2-x4-nox5` (spesh = nospesh; 2**63, 2**64-1 right, -5 wraps, -2**70 refused) |
| 4. X3 GC rooting | `6b556bd1d` | new row "a delegate auto-vivified in a collection keeps the object, the value and the key" (push, elems, at_key with a hash auto-viv value; the object, value and key in the nursery; the nursery's limit set so the first allocation inside the operation collects; the row checks that the object moved) | unit only (test code); see below |

Item 1, the readers of `type_has_been_used` (`grep -rn` over `src/`): P6int.c 202 and P6num.c 147 (compose
refusals), VMArray.c 1543 and `vmarray/serial.zig` 359 (first compose of an array type), `spesh/optimize.c` 568,
2622, 2627 (P6int/P6num storage spec and box target are final), `serialization.c` 2923 (the exchange copies the
read-aside STable's byte; a read-aside STable never has stub objects) and 3135 (OB81's check). P6int, P6num and
VMArray note their own type in `allocate` (which `stub_object` calls) and in `deserialize_repr_data` already, so
for them the byte is unchanged; every other reader looks only at those REPRs. The new mark reaches OB81's check
only: there it can fire for a type of another REPR (P6opaque first) whose STable has no REPR data, a size, and a
row of another size. A type object stub is not marked (it has no body of the type's size). The comparison above
found no difference. Only concrete stubs are marked; the ruling's "when it allocates stub objects" is read so.

Item 4, the result:
- the new row passes in both selections (`x3gc2/unit.tsv`) and on a `-Dgc-debug=1` build (`x3gc2/gcdebug1.log`,
  where `MVM_ASSIGN_REF` panics on a pointer into the nursery's old space: the bind of the delegate, the push of
  the value). That build's four other failures are tests that bind into zeroed STables on the stack (owner 0,
  "Invalid assignment"): `p6int_test`, `p6num_test`, `vmarray_elements_test`, `vmarray_serial_test`, the "used
  byte" rows; not the wave's;
- mutations (`x3gc/mutation-*.diff`, default selection): without the root of the object the row fails ("the
  delegate bound has 0 elements, the first another; elems 0": the clone was bound into the old copy); without the
  value's root it fails ("the first another"; a first run with a boxed 1 as the value passed, as small boxed
  integers come from the integer cache and never move: `mutation-value-intcache`, the row now pushes a list);
  without the key's root it passes: the key's old copy reads as the key until the next collection, so the row does
  not see that root;
- `-Dgc-debug=3` (old space overwritten with 0xef after each collection) is not usable for the unit tests: the
  suite has 43 failures there across 11 files (`x3gc/gcdebug3.log`; `str_test` reads a fresh string's
  `cached_hash_code` as 0xEFEFEFEFEFEFEFEF, the VMArray files crash), and a child that collects stalls until the
  60-second alarm, the new row's push case and OB193's collection row alike. Not looked into (not P6opaque).

Item 5, records:
- **OB81's commit message (`f9781d4a8`) overstates "The STable keeps what it held".** The refusal comes after
  `deserialize_stable` has read the row's HOW (lazily), WHAT, WHO, mode flags, HLL owner and role, the parametric
  type's lookup and parameterizer or the parameterized type's parametric type and parameters (with the type pushed
  onto the parametric type's lookup) and `is_mixin_type` into the STable itself, and cleared `being_repossessed`.
  What the STable keeps is its layout: REPR data, size, and the read-aside fields (type check cache,
  boolification and container specs, debug name). The register's OB81 row says so.
- **`sp_p6oget_bu` is `w(uint64)`**, not the plan's `w(int64)`: a deviation, and the correct type (the register
  holds the uint64 `get_uint` gives).
- **`sp_p6oget_bu` has no expression-JIT template** (`core_templates.expr` has `sp_p6oget_bi` only); the lego
  JIT emits it (`emit.dasc` 772-773, 869, beside `sp_p6oget_bi`; `jit/graph.c` 1742-1743). An asymmetry, not a
  fault.
- **P6bigint's `set_uint` keeps a value as a small integer only below 2147483647** (`P6bigint.c` 139, `<`), while
  `sp_fastbox_bu` (`interp.c` 6400, 6469) and the JIT keep 2147483647 itself small (`<=`). 2147483647 is then an
  `mp_int` through one path and a small integer through the other: two representations of the same value, read
  alike. Recorded; no change.
- **M10's add/sub/mul JIT hop has never run.** The lowering asks that all three types are the language's int box
  type, which a reblessed object is not (section 3, row 16); the hop in `emit.dasc` for `sp_add_I`, `sp_sub_I`,
  `sp_mul_I` is unrun (its `bool_I` sibling ran).
- **X3: the vivification of a type-object auto-viv value reaches the open type-object case.** `get_delegate`
  binds such a value as it is (as `get_attribute` does) and then calls its REPR with a type object; for nqp's
  `NQPMu` that REPR refuses, for an array type it would read an absent body as `push-typeobject` does. Added to
  OB203's open remainder (R20: register only).
- **States**: OB203's remainder and OB217 are register only (R20, R22); OB81 stays "fixed in the port", now with
  `586313d49` (item 1's row passed).

## 4. C reference (Task 2 Step 6): the C reference is `e35468d15`

Seven runs. The first (at `f36b7896b`, below as "First run") stopped on a new failure against `0db6c385c`
(`S02-names/name.t`, `isrwcont` of a type object through OB67's reader); R24 and its fixes (OB218 `f5e3e1b30`,
OB219 `4af5a87b0`; section 5) followed. The second run (at `a124b944e`, "Second run") was clean and named
`4af5a87b0`. The library's C changed again after it (R26-R30: OB221 `27e61ceb1`, OB222 `c4238bbb2`, OB223
`f95602a80`; sections 6-8), so the step ran a third time (at `9db531de3`, "Third run" at the end of this
section): clean, no failure against `0db6c385c`, and named `f95602a80`. The library's C changed again after it
(the author-ruled fixes of OB225, the box/unbox site `f398ebefa`, `01f6c438a`, `143455958` and the C REPR
hooks `0bbe7c736`, po-spesh.md sections 11-12; OB233 (a) `d652a39bc` and a comment `d82d6761b`, po-spesh.md
section 13; the DEBUG_HELPERS dump fixes OB228-OB231 `6a13e4869`, `1adadb866`, `d9ba7d382`, `a04c326bb`,
po-dump.md), so the step ran a fourth time (at `9aba135de` + the held-back line, "Fourth run"): clean, no
failure against `0db6c385c`, and named `d82d6761b` (`9aba135de` after it changes the traces pointer only). The
library's C changed again after it (the rulings on the gate's ASan stop: OB234, OB235, OB237, OB238;
po-evidence.md sections 4-4.4), so the step ran a fifth time (at `6ac64ec3b` + the held-back line, "Fifth run"
at the end of this section): clean, no failure against `0db6c385c`, and named `817a08d33` (the last commit that
changes the library's C before the gate's second pass; `817a08d33..6ac64ec3b` changes the traces pointer only). The fourth and fifth runs tested P6opaque in C on `po-c-base`
(`-Dzig-reprs=VMArray,P6int,P6num,P6str`) in place of a default `po-r-base`: see the fourth run's note.

Task 8's code fix wave (po-evidence.md sections 6-6.5) changed the library's C again: `52b1f16cd` (`MIN_VERSION`
24; the version tests in `P6opaque.c` and `CPointer.c` removed), `b169c3420` (comments in `P6bigint.c` and
`P6opaque.c`) and `d66b807a7` (OB240: MVMContinuation's `elems` = `MVM_REPR_DEFAULT_ELEMS`). So the step ran a
sixth time (at `a24d8401c`, "Sixth run" at the end of this section): clean, no failure against `0db6c385c`, and
named `d66b807a7`. The library's C changed again after it (OB241 `ea0aff227`, OB242 `335804518`, OB243
`e35468d15`, in `serialization.c`; po-evidence.md sections 6.6-6.7), so the step ran a seventh time (at
`d248b4d82`, with the gate's rows at the final tree, po-evidence.md section 7; "Seventh run" at the end of this
section): clean, no failure against `0db6c385c`. **The C reference commit is `e35468d15`** (the last commit that
changes the library's C; `e35468d15..d248b4d82` changes a Zig unit test only).

### First run (STOPPED)

```
Date:       2026-12-12 (CET)
MoarVM:     zig-p6opaque at f36b7896b (last code commit 6b556bd1d; f36b7896b changes only the traces pointer)
Prefixes:   po-r-base (default) and po-f-base (-Dzig-reprs=false) rebuilt at f36b7896b; po-b-base (default) at
            0db6c385c from a `git archive` copy (po-raw/build-base.sh: the 3rdparty submodules at the
            commits 0db6c385c records, P's zig-pkg/ copied in; nothing checked out in the main checkout);
            po-r-tdbg (-Doptimize=debug at f36b7896b) for the backtrace below, kept for the follow-up
Runner:     /tmp/claude-1000/tune-zig-prefix (nqp-m), <rakudo>/rakudo-m; nqp aedc16465, rakudo 96e42c25eb
Roast:      9d4a9873ce59181809ab05b9b60995bbcb9d1430 (fetched 09:57:27, already origin/master; po-raw/cref/spectest-roast.txt)
Scripts:    po-raw/build-base.sh, po-raw/cref/rows.sh (KB2/KB3 on the two prefixes, compare.sh's form),
            po-raw/maketest-driver.sh (ob-repro/maketest-driver.sh re-pointed), po-raw/spectest-driver.sh
            (p6-spectest-driver.sh re-pointed: four runs, MemoryMax=10G with the scope's memory.events read),
            po-raw/cref/spectest-lists.sh (verdict lists), p6-spectest-raw/analyze.py (unchanged),
            po-raw/cref/rerun.sh (one file alone N times a side, alternating)
Records:    po-raw/builds.tsv, po-raw/exports-po-b-base.txt; po-raw/cref/{rows,maketest,spectest,rerun-name,name-t}/
```

**Result of the first run: the C reference is not established.** `t/spec/S02-names/name.t` fails on po-r-base and not on
po-b-base: a segmentation fault in `value_desc_cont_can_store`, reached by `isrwcont` on the `Scalar` type
object, through the OB67 fix (`39ceccd1d`). Stopped here as the plan says (Step 6: "Any new failure against
`0db6c385c` ... stops the task for a report"); nothing fixed. Everything else matches `0db6c385c`.

#### Builds

| Prefix | Commit | Options | Exit | Time | 1-min load before | `moar --version` |
|---|---|---|---|---|---|---|
| `po-r-base` | `f36b7896b` | (default) | 0 | 56 s | 1.64 | 2026.11-688-gf36b7896b, JIT |
| `po-f-base` | `f36b7896b` | `-Dzig-reprs=false` | 0 | 46 s | 1.93 | the same |
| `po-b-base` | `0db6c385c` (archive copy) | (default) | 0 | 76 s | 1.95 | 2026.11 (no .git in the copy; the row names the commit) |
| `po-r-tdbg` | `f36b7896b` | `-Doptimize=debug` | 0 | 8 s (cache) | 2.09 | 2026.11-688-gf36b7896b |

`PB_BUILD_MAX_LOAD=12` (no timing is compared here). Each boots nqp (`say(42)`). Exports: po-b-base 3047,
equal to `po-raw/exports-po-r-base.txt` (Task 1); po-r-base at the tip adds the two P6bigint exports of
section 3 (`po-raw/t2/exports-po-r-base-f9781d4a8.txt`).

#### KB2/KB3 rows (po-b-base against po-r-base)

`po-raw/cref/rows.sh`, 09:41-09:44 (load 2.0-2.3): KB2 rows 588 lines a side and setting, KB2 part 2 117,
KB3 357 (spesh) and 350 (nospesh): **0 differing lines in all six reports** (`rows/rows-compare.txt`; the
reports and summaries are in `rows/`). The interlude's fixes change no KB row, as every fix row expected.

#### nqp and Rakudo `make test`

`po-raw/maketest-driver.sh` (MemoryMax=10G, probe of the mapped libmoar.so before each run):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-b-base | 0 | 19 s | 1.72 | 150 / 13746 | PASS |
| nqp | po-r-base | 0 | 20 s | 1.97 | 150 / 13746 | PASS |
| rakudo | po-b-base | 2 | 211 s | 1.55 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-r-base | 2 | 223 s | 1.55 | 600 / 11182 | FAIL (1 file) |

**The per-file verdict lists are byte-identical between the sides** (`cmp`: nqp 150 lines, rakudo 600).
Rakudo's one failing file on both is the pre-existing `t/04-nativecall/02-simple-args.t` subtests 17-18 (as
in z017-suites.md and every campaign since); the TODO-passed file is `t/12-rakuast/xx-fixed-in-rakuast.rakutest`
71-72 on both. (The template's list marks nqp's three skipped files `t/hll/02-modules.t`, `03-exports.t`,
`04-import.t` "notok": a quirk of its awk, the same on both sides.)

#### The spectest

`po-raw/spectest-driver.sh <out> po-b-base po-r-base`, order base head head base, `TEST_JOBS=24`,
`make -o spectest_update spectest` through `timev.py`, `.precomp` under t/spec removed before each run, the
mapped libmoar.so probed, no `raku`/`moar` process before any run; each run under `MemoryMax=10G` (the
dispatching session's rule; the earlier campaigns used 24G): peak 6.10-6.33 GB, `oom` and `oom_kill` 0 in
every run (`runs.log`). The 1-minute load was waited down below 2.0 before each run (`loads.log`):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 09:59:37 | 1.85 5.01 4.42 | 2 | 1365 / 138712 | S03-sequence/misc.t | 501.84 s | 789,012 kB |
| 2 | head | 10:10:00 | 1.86 12.75 11.67 | 2 | 1365 / 138712 | S03-sequence/misc.t | 500.91 s | 799,204 kB |
| 3 | head | 10:20:22 | 1.95 13.75 15.30 | 2 | 1365 / 138710 | **S02-names/name.t** (SIGSEGV after 26 of 28), S03-sequence/misc.t | 502.42 s | 789,852 kB |
| 4 | base | 10:30:50 | 1.87 13.79 17.21 | 2 | 1365 / 138712 | S03-sequence/misc.t | 500.54 s | 789,988 kB |

Verdict lists (`spectest/run*.list`, `lists-summary.txt`): runs 1, 2 and 4 identical; run 3 differs in
`t/spec/S02-names/name.t` only. `S03-sequence/misc.t` ("You planned 33 tests but ran 32") is the known
newer-roast-than-Rakudo file of pb-evidence.md section 9, on every run. TODO passed:
`S02-types/native.rakudo.moar` 50, every run. Wall medians: base 501.19 s, head 501.67 s (head/base 1.001;
`spectest/analysis.txt`; not a timing comparison). The walls are 8:20 against 5:40 in earlier campaigns:
each run started with the 5- and 15-minute loads high from the run before (the driver waits on the 1-minute
load only).

#### The one-sided file: `t/spec/S02-names/name.t`

`po-raw/cref/rerun.sh <out> t/spec/S02-names/name.t 20`, alone, alternating sides, as the harness runs it
(`./rakudo-m FILE`, `RAKULIB=./lib` as `t/harness5` sets it; a first attempt without `RAKULIB` could not load
Test on either side and was discarded):

| Side | Runs | Exit | Plan / ok |
|---|---|---|---|
| po-b-base | 20 | 0 in all 20 | 1..28 / 28 |
| po-r-base | 20 | 139 in all 20 | 1..28 / 26 (dies in test 27) |

**Classification: a new failure of the head, deterministic when the file runs alone** (it passed on the head
inside run 2 of the harness, so its outcome depends on what lies in memory next to an object, below). Not a
roast or Rakudo matter, not the specialiser's: test 27 is `is-deeply $a.VAR.+name, ('$a',), ...`; the reduced
program `name-t/varname.raku` (`use Test; my $a = 1; is-deeply $a.VAR.+name, ("$a",), "x";`) exits 0 on
po-b-base and 139 on po-r-base in the default setting, with `MVM_SPESH_DISABLE=1` and with
`MVM_JIT_DISABLE=1`; `say $a.VAR.+name` alone (without Test) prints `($a)` on both.

Backtrace on po-r-tdbg (`name-t/gdb-varname.txt`, `gdb-varname2.txt`):

```
#0 read_container_descriptor (cont=0x2000150af08) at src/6model/containers.c:224
     return *container_attribute_address(tc, cont, data->descriptor_offset);
#1 value_desc_cont_can_store at src/6model/containers.c:363
#2 MVM_interp_run at src/core/interp.c:4693          (the op: isrwcont)
cont->header: flags1 1 (type object), size 24; debug name "Scalar"; descriptor_offset 32; STable size 48;
the word at cont + 24 (read as the P6opaque body's replaced pointer): 0x1d00000013
```

The cause, by reading: `isrwcont` (interp.c 4688-4697) calls the container spec's `can_store` for any
non-null object, a type object included. `value_desc_cont_can_store` reads the descriptor. At `0db6c385c`
that was `*(MVMObject **)((char *)cont + 32)`: a read 8 bytes past the end of the 24-byte type object, whose
value (the neighbour's memory, not NULL) decided the answer. Since `39ceccd1d` (OB67, row 15 of section 3)
`container_attribute_address` first calls `MVM_p6opaque_real_data` on `OBJECT_BODY(cont)`, which reads the
word at cont + 24 (the neighbour's header here) as the body's `replaced` pointer and follows it: the
segmentation fault. The same helper is under `read_container_value` (fetch, fetch_i/u/n/s), whose callers
were not all checked for type objects here: `decont` (interp.c 2881) and `spesh/log.c` 99 ask for a
concrete object first; `isrwcont` does not; `spesh/arg_guard.c` 514 (`DEREF_RW`) was not followed back. The out-of-bounds read at `0db6c385c` is
a pre-existing defect the fix turned into a crash; neither is in the register yet.

**C reference commit (first run): none named.** The candidate was `6b556bd1d`; the author's ruling on the fix (for
example `can_store`/the readers answering for a type object without touching its body) comes first, then this
step again.

### Second run (after R24): clean (superseded by the third run)

```
Date:       2026-12-12 (CET), 12:46-13:29
MoarVM:     zig-p6opaque at a124b944e (last code commit 4af5a87b0); the tree: `? traces` and the two untracked
            paths only
Prefixes:   po-r-base and po-f-base rebuilt at a124b944e; po-b-base reused (0db6c385c, the first run's
            build: `moar --version` "2026.11", libmoar.so of 09:41:02, its row in builds.tsv names 0db6c385c,
            its exports equal po-raw/exports-po-b-base.txt)
Roast:      9d4a9873ce59181809ab05b9b60995bbcb9d1430 again (fetched 12:58:02, origin/master unchanged;
            po-raw/cref2/spectest-roast.txt); all four runs on it
Scripts:    the first run's; po-raw/cref/rows.sh now takes its record directory as an argument (cref2/rows)
Records:    po-raw/builds.tsv; po-raw/cref2/{rows,maketest,spectest}/, cref2/spectest-roast.txt
```

**Builds** (`PB_BUILD_MAX_LOAD=12`): po-r-base exit 0, 48 s, load 1.14; po-f-base (`-Dzig-reprs=false`) exit
0, 39 s, load 1.42; both `2026.11-692-ga124b944e`, JIT. Each boots nqp (`say(42)`), po-b-base too. po-r-base
exports 3049 (po-b-base's 3047 and the two P6bigint exports of section 3).

**KB2/KB3 rows** (`rows.sh cref2/rows`, 12:47-12:50, load 1.1-1.3): 0 differing lines in all six reports
(KB2 rows 588 lines, KB2 part 2 117, KB3 357 spesh and 350 nospesh), as in the first run.

**make test** (`po-raw/maketest-driver.sh`):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-b-base | 0 | 17 s | 0.66 | 150 / 13746 | PASS |
| nqp | po-r-base | 0 | 17 s | 0.80 | 150 / 13746 | PASS |
| rakudo | po-b-base | 2 | 131 s | 0.83 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-r-base | 2 | 129 s | 1.08 | 600 / 11182 | FAIL (1 file) |

The verdict lists are byte-identical between the sides (nqp 150 lines, rakudo 600) and to the first run's;
Rakudo's one failing file on both is `t/04-nativecall/02-simple-args.t` 17-18, TODO passed
`xx-fixed-in-rakuast.rakutest` 71-72 on both.

**The spectest** (`po-raw/spectest-driver.sh`, as the first run; `MemoryMax=10G`: peak 6.08-6.32 GB, `oom` and
`oom_kill` 0 in every run):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 12:59:08 | 1.76 3.49 2.79 | 2 | 1365 / 138712 | S03-sequence/misc.t | 353.84 s | 775,872 kB |
| 2 | head | 13:07:05 | 1.87 12.29 9.20 | 2 | 1365 / 138712 | S03-sequence/misc.t | 353.67 s | 785,916 kB |
| 3 | head | 13:15:02 | 1.97 13.79 12.76 | 2 | 1365 / 138712 | S03-sequence/misc.t | 354.60 s | 790,888 kB |
| 4 | base | 13:22:59 | 1.96 14.57 15.18 | 2 | 1365 / 138712 | S03-sequence/misc.t | 355.10 s | 788,304 kB |

- **The four verdict lists are byte-identical** (`cref2/spectest/lists-summary.txt`), and equal to the first
  run's base list (`cref/spectest/run1-base.list`). No file fails on one side only, so none was run again.
  `S02-names/name.t` passes in both head runs.
- The one failing file, `S03-sequence/misc.t` (planned 33, ran 32), is the known newer-roast-than-Rakudo file
  (pb-evidence.md section 9), on every run. TODO passed: `S02-types/native.rakudo.moar` 50, every run.
- One SIGSEGV per run in `coredumpctl` (13:04:21, 13:12:17, 13:20:17, 13:28:13), all a NativeCall test's own
  `rakudo -e 'use NativeCall; sub strdup(...` child, on both sides alike (the first run had the same one per run).
- Wall medians: base 354.47 s, head 354.13 s (head/base 0.999); peak RSS 1.008; user 0.994, system 1.009
  (`cref2/spectest/analysis.txt`; not a timing comparison).

**C reference commit (second run): `4af5a87b0`.** Against `0db6c385c` (po-b-base): no new failure in the KB2/KB3
rows, nqp and Rakudo `make test`, or the spectest. Superseded by the third run.

### Third run (after R26-R30): clean (superseded by the fourth run)

```
Date:       2026-12-13 (CET), 22:06-22:54
MoarVM:     zig-p6opaque at 9db531de3 (last commit changing the library's C: f95602a80; then 0e1f7633c,
            f8c28e96f, ac176277d: tests, tools, probes; and traces pointers); the tree: `? traces` and the two
            untracked paths only
Prefixes:   po-r-base and po-f-base rebuilt at 9db531de3; po-b-base reused (0db6c385c: `moar --version`
            "2026.11", libmoar.so of 2026-12-12 09:41:02, its exports equal po-raw/exports-po-b-base.txt)
Roast:      9d4a9873ce59181809ab05b9b60995bbcb9d1430 again (fetched 22:18:24, origin/master unchanged;
            po-raw/cref3/spectest-roast.txt); all four runs on it
Scripts:    the second run's (rows.sh cref3/rows)
Records:    po-raw/builds.tsv; po-raw/cref3/{rows,maketest,spectest}/, cref3/spectest-roast.txt
```

**Builds** (`PB_BUILD_MAX_LOAD=12`): po-r-base exit 0, 46 s, load 0.06; po-f-base (`-Dzig-reprs=false`) exit
0, 38 s, load 1.15; both `2026.11-707-g9db531de3`, JIT. Each boots nqp (`say(42)`), po-b-base too. po-r-base
exports 3049, as in the second run.

**KB2/KB3 rows** (`rows.sh cref3/rows`, 22:07-22:10, load 1.1-1.3): 0 differing lines in all six reports
(KB2 rows 588 lines, KB2 part 2 117, KB3 357 spesh and 350 nospesh).

**make test** (`po-raw/maketest-driver.sh`):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-b-base | 0 | 17 s | 0.96 | 150 / 13746 | PASS |
| nqp | po-r-base | 0 | 17 s | 0.89 | 150 / 13746 | PASS |
| rakudo | po-b-base | 2 | 146 s | 1.54 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-r-base | 2 | 149 s | 0.94 | 600 / 11182 | FAIL (1 file) |

The verdict lists are byte-identical between the sides (nqp 150 lines, rakudo 600) and to the second run's;
Rakudo's one failing file on both is `t/04-nativecall/02-simple-args.t` 17-18, TODO passed
`xx-fixed-in-rakuast.rakutest` 71-72 on both.

**The spectest** (`po-raw/spectest-driver.sh`; `MemoryMax=10G`: peak 6.01-6.15 GB, `oom` and `oom_kill` 0 in
every run; the 1-minute load waited below 2.0 before each run, `loads.log`):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 22:20:29 | 1.01 3.29 2.45 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.58 s | 796,916 kB |
| 2 | head | 22:29:31 | 0.94 10.25 8.53 | 2 | 1365 / 138712 | S03-sequence/misc.t | 359.55 s | 784,316 kB |
| 3 | head | 22:38:33 | 0.82 11.28 11.84 | 2 | 1365 / 138712 | S03-sequence/misc.t | 362.81 s | 793,004 kB |
| 4 | base | 22:47:40 | 0.80 11.84 13.96 | 2 | 1365 / 138712 | S03-sequence/misc.t | 362.59 s | 780,888 kB |

- **The four verdict lists are byte-identical** (`cref3/spectest/lists-summary.txt`), and equal to the second
  run's (`cref2/spectest/run1-base.list`). No file fails on one side only, so none was run again.
- The one failing file, `S03-sequence/misc.t` (planned 33, ran 32), is the known newer-roast-than-Rakudo file
  (pb-evidence.md section 9), on every run. TODO passed: `S02-types/native.rakudo.moar` 50, every run.
- One SIGSEGV per run in `coredumpctl` (22:25:50, 22:34:52, 22:43:56, 22:53:04), each the NativeCall test's own
  `rakudo -e 'use NativeCall; sub strdup(int64) ...` child, on both sides alike, as in the earlier runs.
- Wall medians: base 361.58 s, head 361.18 s (head/base 0.999); peak RSS 1.000; user 0.992, system 1.006
  (`cref3/spectest/analysis.txt`; not a timing comparison).

**C reference commit (third run): `f95602a80`.** Against `0db6c385c` (po-b-base): no new failure in the KB2/KB3
rows, nqp and Rakudo `make test`, or the spectest. (`po-base.md`, Task 3's record, names `4af5a87b0` as the C
reference it was taken at; not changed here.) Superseded by the fourth run.

### Fourth run (after OB225, OB233 (a) and OB228-OB231): clean (superseded by the fifth run)

```
Date:       2026-12-15 (CET), 14:51-15:36
MoarVM:     zig-p6opaque at 9aba135de (last commit changing the library's C: d82d6761b, a comment in optimize.c;
            `git log --format=%h f95602a80..9aba135de -- '*.c' '*.h' src/core/oplist` lists d82d6761b d652a39bc
            143455958 0bbe7c736 01f6c438a f398ebefa a04c326bb d9ba7d382 1adadb866 6a13e4869, and ac176277d,
            which changes src/zig/test/layout_probe.c only, a test probe outside the library); the tree: the
            held-back line in build/sources.list (R11), `? traces` and the two untracked paths
Prefixes:   po-c-base (-Dzig-reprs=VMArray,P6int,P6num,P6str) and po-f-base (-Dzig-reprs=false), built at
            d82d6761b + the held-back line (po-raw/builds.tsv rows of 2026-12-15 14:00:50 and 14:00:11; both
            `moar --version` "2026.11-760-gd82d6761b", JIT; d82d6761b..9aba135de changes the traces pointer only,
            so not rebuilt); po-b-base reused (0db6c385c: `moar --version` "2026.11", libmoar.so of 2026-12-12
            09:41:02)
Roast:      9d4a9873ce59181809ab05b9b60995bbcb9d1430 again (fetched 14:51:50, origin/master unchanged;
            po-raw/cref4/spectest-roast.txt); all four runs on it
Runner:     /tmp/claude-1000/tune-zig-prefix/bin/nqp-m (`say(42)` prints 42), <rakudo>/rakudo-m (`say 42`);
            nqp aedc16465, rakudo 96e42c25eb
Scripts:    the third run's; po-raw/cref/rows.sh now takes the head prefix as a second argument (default
            po-r-base; `rows.sh cref4/rows po-c-base`); maketest-driver.sh given the four project:prefix pairs
            with po-c-base; spectest-driver.sh `po-b-base po-c-base`
Records:    po-raw/cref4/{rows,maketest,spectest}/, cref4/spectest-roast.txt
```

**The head prefix is `po-c-base`, not `po-r-base`.** The working tree holds the held-back line (R11), which makes
P6opaque Zig in a default build; the C reference must test the library with P6opaque in C, so no default
po-r-base was built from this tree. `po-c-base` is what a default build was before the line: the four REPRs
of the P6 family and VMArray in Zig, P6opaque in C. The library's own marker (`MVM_zig_repr_ops`, 8f3ef42b1)
read through `ctypes` from each prefix's libmoar.so: po-c-base VMArray, P6int, P6num, P6str Zig and P6opaque
C; po-f-base all five C (these readings were not saved: `cref4/` has no `marker.txt`). Each prefix boots nqp (`say(42)`, mapping its own libmoar.so), po-b-base too. As in
the earlier runs, po-f-base is built and checked to boot; the checks below run on po-c-base.

**KB2/KB3 rows** (`rows.sh cref4/rows po-c-base`, 14:52-14:55, load 1.1-2.2): 0 differing lines in all six
reports (KB2 rows 588 lines, KB2 part 2 117, KB3 357 spesh and 350 nospesh); po-b-base's six reports are
byte-identical to the third run's.

**make test** (`po-raw/maketest-driver.sh`):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-b-base | 0 | 17 s | 1.84 | 150 / 13746 | PASS |
| nqp | po-c-base | 0 | 18 s | 1.71 | 150 / 13746 | PASS |
| rakudo | po-b-base | 2 | 147 s | 1.49 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-c-base | 2 | 152 s | 1.30 | 600 / 11182 | FAIL (1 file) |

The verdict lists are byte-identical between the sides (nqp 150 lines, rakudo 600) and to the third run's;
Rakudo's one failing file on both is `t/04-nativecall/02-simple-args.t` 17-18, TODO passed
`xx-fixed-in-rakuast.rakutest` 71-72 on both.

**The spectest** (`po-raw/spectest-driver.sh`; `MemoryMax=10G`: peak 6.02-6.11 GB, `oom` and `oom_kill` 0 in
every run; the 1-minute load waited below 2.0 before each run, `loads.log`; no `raku` or `moar` process before
any run):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 15:05:01 | 1.11 3.44 2.95 | 2 | 1365 / 138712 | S03-sequence/misc.t | 357.63 s | 787,972 kB |
| 2 | head | 15:13:03 | 1.97 12.24 9.27 | 2 | 1365 / 138712 | S03-sequence/misc.t | 362.23 s | 787,052 kB |
| 3 | head | 15:21:10 | 1.75 13.95 13.05 | 2 | 1365 / 138712 | S03-sequence/misc.t | 363.65 s | 787,704 kB |
| 4 | base | 15:29:17 | 1.92 13.96 15.01 | 2 | 1365 / 138712 | S03-sequence/misc.t | 359.97 s | 781,004 kB |

- **The four verdict lists are byte-identical** (`cref4/spectest/lists-summary.txt`), and equal to the third
  run's (`cref3/spectest/run1-base.list`). No file fails on one side only, so none was run again.
- The one failing file, `S03-sequence/misc.t` (planned 33, ran 32), is the known newer-roast-than-Rakudo file
  (pb-evidence.md section 9), on every run. TODO passed: `S02-types/native.rakudo.moar` 50, every run.
- One SIGSEGV per run in `coredumpctl` (15:10:19, 15:18:24, 15:26:32, 15:34:36), each the NativeCall test's own
  `rakudo -e 'use NativeCall; sub strdup(int64) ...` child, on both sides alike, as in the earlier runs.
- Wall medians: base 358.80 s, head 362.94 s (head/base 1.012); peak RSS 1.004; user 1.002, system 1.025
  (`cref4/spectest/analysis.txt`; not a timing comparison; every run after the first started with the 5- and
  15-minute loads high from the run before, as in the earlier runs).

**C reference commit: `d82d6761b`.** Against `0db6c385c` (po-b-base): no new failure in the KB2/KB3 rows, nqp
and Rakudo `make test`, or the spectest, with P6opaque in C (po-c-base). `po-base.md`'s header note now names
it; its baseline was not re-run here.

### Fifth run (after OB234, OB235, OB237 and OB238): clean (superseded by the sixth run)

```
Date:       2026-12-16 (CET), 12:00-12:52
MoarVM:     zig-p6opaque at 6ac64ec3b (last commit changing the library's C: 817a08d33; `git log --format=%h
            d82d6761b..6ac64ec3b -- '*.c' '*.h' '*.dasc' '*.expr' src/core/oplist` lists 817a08d33 5ba35fe37
            2683329be f5457bcd1 b981f199a 01d8fc6c9 19ac7e214 8b47532f1 52d07eb51 a9b1c57f2 87cc76f7e ec1848876
            c4e847233 d362b00b2 9d6ce945b; `git diff --stat 817a08d33 6ac64ec3b -- . ':!traces'` is empty);
            the tree: the held-back line in build/sources.list (R11), `? traces` and the two untracked paths
Prefixes:   po-c-base (-Dzig-reprs=VMArray,P6int,P6num,P6str, P6opaque in C), built at 6ac64ec3b + the
            held-back line with the gate's other seven (po-raw/builds.tsv row of 2026-12-16 12:00:59;
            `moar --version` "2026.11-792-g6ac64ec3b", JIT; po-raw/evidence2/builds/); marker: VMArray,
            P6int, P6num, P6str Zig, P6opaque C (saved only in evidence2/perl/build.txt); exports 3050.
            po-f-base (-Dzig-reprs=false) built in the same batch, all five C (a reading not saved: neither
            cref5/ nor evidence2/ has a marker.txt), boots. po-b-base reused (0db6c385c: `moar --version` "2026.11", libmoar.so of
            2026-12-12 09:41:02)
Roast:      9d4a9873ce59181809ab05b9b60995bbcb9d1430 again (fetched 2026-12-16 12:00:05 CET, origin/master
            unchanged; po-raw/cref5/spectest-roast.txt); all four runs on it
Runner:     /tmp/claude-1000/tune-zig-prefix/bin/nqp-m (`say(42)` prints 42), <rakudo>/rakudo-m; nqp
            aedc16465, rakudo 96e42c25eb
Scripts:    the fourth run's (`rows.sh cref5/rows po-c-base`; maketest-driver.sh with the four
            project:prefix pairs; spectest-driver.sh `po-b-base po-c-base`, four runs)
Records:    po-raw/cref5/{rows,maketest,spectest}/, cref5/spectest-roast.txt
```

**KB2/KB3 rows** (`rows.sh cref5/rows po-c-base`, 12:07-12:10, load 0.9-1.1): 0 differing lines in all six
reports (KB2 rows 588 lines, KB2 part 2 117, KB3 357 spesh and 350 nospesh).

**make test** (`po-raw/maketest-driver.sh`):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-b-base | 0 | 18 s | 0.95 | 150 / 13746 | PASS |
| nqp | po-c-base | 0 | 17 s | 1.02 | 150 / 13746 | PASS |
| rakudo | po-b-base | 2 | 150 s | 1.07 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-c-base | 2 | 151 s | 1.27 | 600 / 11182 | FAIL (1 file) |

The verdict lists are byte-identical between the sides (nqp 150 lines, rakudo 600) and to the fourth run's;
Rakudo's one failing file on both is `t/04-nativecall/02-simple-args.t` 17-18.

**The spectest** (`po-raw/spectest-driver.sh`; `MemoryMax=10G`: peak 6.03-6.17 GB, `oom` and `oom_kill` 0 in
every run; the 1-minute load waited below 2.0 before each run; no `raku` or `moar` process before any run; a
first start at 12:16 was refused by the driver for a relative output path and ran nothing):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 12:19:48 | 1.35 3.96 2.94 | 2 | 1365 / 138712 | S03-sequence/misc.t | 355.00 s | 788,600 kB |
| 2 | head | 12:28:45 | 0.98 10.29 8.73 | 2 | 1365 / 138712 | S03-sequence/misc.t | 353.63 s | 787,336 kB |
| 3 | head | 12:36:42 | 1.86 13.33 12.49 | 2 | 1365 / 138712 | S03-sequence/misc.t | 355.61 s | 793,756 kB |
| 4 | base | 12:45:39 | 0.75 11.83 14.06 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.23 s | 791,252 kB |

- **The four verdict lists are byte-identical** (`cref5/spectest/lists-summary.txt`), and equal to the fourth
  run's (`cref4/spectest/run1-base.list`). No file fails on one side only, so none was run again.
- The one failing file, `S03-sequence/misc.t` (planned 33, ran 32), is the known newer-roast-than-Rakudo file,
  on every run. TODO passed: `S02-types/native.rakudo.moar` 50, every run.
- One SIGSEGV per run in `coredumpctl` (12:25:03, 12:33:58, 12:41:57, 12:50:57), each the NativeCall test's own
  `rakudo -e 'use NativeCall; sub strdup(int64) ...` child, on both sides alike, as in the earlier runs.
- Wall medians: base 357.62 s, head 354.62 s (head/base 0.992); peak RSS 1.001; user 0.988, system 0.987
  (`cref5/spectest/analysis.txt`; not a timing comparison).

**C reference commit: `817a08d33`.** Against `0db6c385c` (po-b-base): no new failure in the KB2/KB3 rows, nqp
and Rakudo `make test`, or the spectest, with P6opaque in C (po-c-base). `817a08d33..6ac64ec3b` changes the
traces pointer only. `po-base.md`'s header note now names it; its baseline was not re-run here.

### Sixth run (after Task 8's code fix wave and OB240): clean (superseded by the seventh run)

```
Date:       2026-12-16 (CET), 19:01-19:46
MoarVM:     zig-p6opaque at a24d8401c (last commit changing the library's C: d66b807a7; `git log --format=%h
            817a08d33..a24d8401c -- '*.c' '*.h' '*.dasc' '*.expr' src/core/oplist` lists d66b807a7 b169c3420
            52b1f16cd; `git diff --stat d66b807a7 a24d8401c -- . ':!traces'` shows four Zig files, comments: repr.zig,
            delegate.zig, layout.zig, vmarray/elements.zig); the held-back line committed since 555370bb3, so the
            tree is the commit (`? traces` and the two untracked paths)
Prefixes:   po-c-base (-Dzig-reprs=VMArray,P6int,P6num,P6str, P6opaque in C), built at a24d8401c for OB240's
            checks (po-raw/builds.tsv row of 2026-12-16 18:32:38; `moar --version` "2026.11-812-ga24d8401c", JIT;
            exports 3050, po-evidence.md 6.5), not rebuilt. po-b-base reused (0db6c385c: `moar --version`
            "2026.11", libmoar.so of 2026-12-12 09:41:02)
Roast:      9d4a9873ce59181809ab05b9b60995bbcb9d1430 again (fetched 2026-12-16 19:01:40 CET, origin/master
            unchanged; po-raw/cref6/spectest-roast.txt); all four runs on it
Runner:     /tmp/claude-1000/tune-zig-prefix/bin/nqp-m (`say(42)` prints 42), <rakudo>/rakudo-m; nqp
            aedc16465, rakudo 96e42c25eb
Scripts:    the fifth run's (`rows.sh cref6/rows po-c-base`; maketest-driver.sh with the four project:prefix
            pairs; spectest-driver.sh `po-b-base po-c-base`, four runs; cref/spectest-lists.sh;
            p6-spectest-raw/analyze.py), one after another (cref6/steps-master.log)
Records:    po-raw/cref6/{rows,maketest,spectest}/, cref6/spectest-roast.txt, cref6/steps-master.log
```

**KB2/KB3 rows** (`rows.sh cref6/rows po-c-base`, 19:01:56-19:04:35, load 0.1-1.0): 0 differing lines in all six
reports (KB2 rows 588 lines, KB2 part 2 117, KB3 357 spesh and 350 nospesh).

**make test** (`po-raw/maketest-driver.sh`, 19:04:35-19:12:46):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-b-base | 0 | 17 s | 1.00 | 150 / 13746 | PASS |
| nqp | po-c-base | 0 | 18 s | 1.07 | 150 / 13746 | PASS |
| rakudo | po-b-base | 2 | 167 s | 0.96 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-c-base | 2 | 169 s | 1.32 | 600 / 11182 | FAIL (1 file) |

The verdict lists are byte-identical between the sides (nqp 150 lines, rakudo 600) and to the fifth run's;
Rakudo's one failing file on both is `t/04-nativecall/02-simple-args.t` 17-18 (TODO passed
`xx-fixed-in-rakuast.rakutest` 71-72).

**The spectest** (`po-raw/spectest-driver.sh`, 19:12:46-19:45:53; `MemoryMax=10G`: peak 6.02-6.27 GB, `oom` and
`oom_kill` 0 in every run; the 1-minute load waited below 2.0 before each run; no `raku` or `moar` process
before any run):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 19:14:46 | 1.06 3.63 2.74 | 2 | 1365 / 138712 | S03-sequence/misc.t | 357.84 s | 789,012 kB |
| 2 | head | 19:22:48 | 1.74 11.81 8.80 | 2 | 1365 / 138712 | S03-sequence/misc.t | 358.48 s | 794,304 kB |
| 3 | head | 19:31:50 | 0.77 11.52 11.99 | 2 | 1365 / 138712 | S03-sequence/misc.t | 362.59 s | 791,432 kB |
| 4 | base | 19:39:57 | 1.81 13.69 14.56 | 2 | 1365 / 138712 | S03-sequence/misc.t | 356.34 s | 782,592 kB |

- **The four verdict lists are byte-identical** (`cref6/spectest/lists-summary.txt`), and equal to the fifth
  run's (`cref5/spectest/run1-base.list`). No file fails on one side only, so none was run again.
- The one failing file, `S03-sequence/misc.t` (planned 33, ran 32), is the known newer-roast-than-Rakudo file,
  on every run. TODO passed: `S02-types/native.rakudo.moar`, every run.
- One SIGSEGV per run in `coredumpctl` (19:20:03, 19:28:06, 19:37:12, 19:45:11), each the NativeCall test's own
  `rakudo -e 'use NativeCall; sub strdup(int64) ...` child, on both sides alike, as in the earlier runs.
- Wall medians: base 357.09 s, head 360.53 s (head/base 1.010); peak RSS 1.009; user 1.001, system 1.029
  (`cref6/spectest/analysis.txt`; not a timing comparison: runs 2-4 start with the 5- and 15-minute loads high
  from the run before).

**C reference commit: `d66b807a7`.** Against `0db6c385c` (po-b-base): no new failure in the KB2/KB3 rows, nqp
and Rakudo `make test`, or the spectest, with P6opaque in C (po-c-base). `d66b807a7..a24d8401c` changes Zig
comments and unit tests only. `po-base.md`'s header note now names it; its baseline was not re-run here.

### Seventh run (after OB241, OB242 and OB243): clean

```
Date:       2026-12-17 (CET), 13:08-14:13
MoarVM:     zig-p6opaque at 419bae1b7 (the code of d248b4d82; the commit after it moves the traces pointer only).
            Last commit changing the library's C: e35468d15; `git log --format=%h d66b807a7..419bae1b7 -- '*.c'
            '*.h' '*.dasc' '*.expr' src/core/oplist` lists e35468d15 335804518 ea0aff227; `git diff --stat
            e35468d15 419bae1b7 -- . ':!traces'` shows src/zig/6model/test/serialization_demand_test.zig only
Prefixes:   po-c-base (-Dzig-reprs=VMArray,P6int,P6num,P6str, P6opaque in C), rebuilt at 419bae1b7 by the
            builds stage of po-evidence.md section 7 (po-raw/builds.tsv row of 2026-12-17 13:09:17; `moar
            --version` "2026.11-820-g419bae1b7", JIT; marker: P6opaque C; exports 3050, equal to
            fixwave/elems/exports/); po-b-base reused (0db6c385c, libmoar.so of 2026-12-12 09:41:02)
Roast:      9d4a9873ce59181809ab05b9b60995bbcb9d1430 again (fetched 2026-12-17 13:08:09 CET, origin/master
            unchanged; po-raw/evidence3/spectest-roast.txt), so po-b-base's sixth-run lists are the base
Runner:     as the sixth run
Scripts:    `rows.sh cref7/rows po-c-base` (it runs both sides); `make test` and the spectest are section 7's
            stages (evidence3/stage.sh maketest and spectest, po-c-base against po-o-base), whose po-c-base
            lists are compared here with the sixth run's po-b-base lists; nothing of po-b-base was run again
            but the KB rows
Records:    po-raw/cref7/rows/, cref7/steps-master.log; po-raw/evidence3/maketest/, evidence3/spectest/
```

**KB2/KB3 rows** (`rows.sh cref7/rows po-c-base`, 13:14:25-13:17:06, load 1.1): 0 differing lines in all six
reports (KB2 rows 588 lines, KB2 part 2 117, KB3 357 spesh and 350 nospesh); po-b-base's six reports are
byte-identical to the sixth run's.

**make test** (section 7, 13:32:40-13:40:45): `po-c-base` nqp PASS (150 / 13746), Rakudo exit 2 (600 / 11182,
one failing file, `t/04-nativecall/02-simple-args.t` 17-18; TODO passed `xx-fixed-in-rakuast.rakutest`
71-72). Both per-file verdict lists are byte-identical to the sixth run's po-b-base lists
(`cref6/maketest/nqp-po-b-base.list`, `rakudo-po-b-base.list`).

**The spectest** (section 7, 13:40:45-14:12:52, four runs, two on po-c-base): every list is byte-identical to the
sixth run's po-b-base list (`cref6/spectest/run1-base.list`); the one failing file `S03-sequence/misc.t`. No
build of another agent ran beside it (the zig build processes were sampled every 30 s while it ran: none).

**C reference commit: `e35468d15`.** Against `0db6c385c` (po-b-base): no new failure in the KB2/KB3 rows, nqp
and Rakudo `make test`, or the spectest, with P6opaque in C (po-c-base). `e35468d15..d248b4d82` changes a Zig
unit test only. `po-base.md`'s header note now names it; its baseline was not re-run here.

## 5. R24: `isrwcont` of a type object (OB218, OB219)

```
Date:       2026-12-12
MoarVM:     zig-p6opaque, 6e33f86c9 (Step 6's pointer) to 4af5a87b0 (2 code commits)
Ruling:     R24 (plan, before "### Task 3"; spec rulings table; traces b580056)
Scripts:    ob-repro/P6O-isrwcont/run.sh (the reduced program of po-raw/cref/name-t/ on po-b-base and
            po-r-base, settings default, MVM_SPESH_DISABLE=1, MVM_JIT_DISABLE=1); po-raw/cref/rerun.sh (name.t
            alone, 20 runs a side, alternating, RAKULIB=./lib); po-raw/t2/ unit.sh, cycle.sh, maketest.sh
Records:    ob-repro/P6O-isrwcont/out-before, out-ob218, out-ob219; po-raw/t2/ob218/ and ob219/ (cycle,
            diff, rows, maketest, rerun-name), po-raw/t2/ob219-before/, ob219-after/ (unit)
```

Registered: OB218 (the three forms of `isrwcont` disagree: the interpreter and the expression JIT's template
ask `can_store` of a type object, the lego JIT's `MVM_6model_container_iscont_rw` does not) and OB219
(`value_desc_cont`'s `fetch` and `can_store` read the body of a type object). One commit each.

| OB | Commit | Row (before → after) | Comparison (po-r-prnt = the parent, po-r-base = the fix) |
|---|---|---|---|
| 218 | `f5e3e1b30` | `P6O-isrwcont` on po-r-base at `f36b7896b` (the same code as `6e33f86c9`): exit 139 in all three settings, po-b-base `ok 1 - x` (`out-before`) → po-r-base at `f5e3e1b30`: `ok 1 - x`, exit 0, in all three (`out-ob218`); `S02-names/name.t` alone: po-r-base 20 of 20 exit 0, plan 1..28, 28 ok; po-b-base the same (`ob218/rerun-name/`) | po-r-prnt `5b1767821` (the code of `6e33f86c9`) → po-r-base `f5e3e1b30`: diff.sh `--programs=all` exit 0; KB2 rows, KB2 part 2, KB3, spesh and nospesh: 0 differing lines each; nqp `make test` PASS (150 files, 13746 tests); unit tests pass in both selections |
| 219 | `4af5a87b0` | unit row "a container's type object is not read as a container" (`p6opaque_test.zig`; a type object of a `value_desc_cont` type with a list allocated right after it): "fetch gives another object, can store 1" on `f5e3e1b30` (`ob219-before`) → "fetch gives the type object, can store 0" (`ob219-after`, both selections) | po-r-prnt `f5e3e1b30` → po-r-base `4af5a87b0`: diff.sh exit 0; the six reports 0 differing lines; nqp `make test` PASS (13746); `P6O-isrwcont` `ok 1 - x` in all three settings; name.t alone 20 of 20 pass on both sides (`ob219/rerun-name/`) |

OB218, the fix: the interpreter's `OP(isrwcont)` is now `MVM_6model_container_iscont_rw` (null, type object, no
spec: 0), the lego JIT's function; the expression JIT's template (`core_templates.expr`) tests `^is_type_obj`
after `^is_vmnull` and gives 0, as its `decont` template does. The specialiser's `optimize_container_check`
answers `isrwcont` only from the `RW_CONT` fact, which the log sets only for a concrete object (`log.c` 98), so
it already agreed. Before OB67's fix (`39ceccd1d`) the interpreter read the descriptor from the neighbour of the
type object without a crash (a wrong answer); OB67's `real_data` hop follows the neighbour's first word as a
replaced body (po-raw/cref/name-t/gdb-varname2.txt: the word 0x1d00000013).

OB219, the entry points of `value_desc_cont` and who reaches them with a type object:
- `fetch`: reached without a concrete check by `args.c` `decont_arg` (the unboxing of an object argument to a
  native parameter, `autounbox`) and `decont_result` (an object result to a native return), a native callback's
  result (`nativecall.c` 1876, `nativecall_libffi.c` 336, `nativecall_dyncall.c` 342) and the debug server's
  decont (`debugserver.c` 2011). **Guarded**: a type object's fetch gives the type object, as `decont` and
  `sp_decont` give it (interp.c, `IS_CONCRETE` test); the unboxing that follows then refuses it as any unbox of a
  type object does. Not built as a program here (a Scalar type object passed to a native parameter);
  the unit row shows the read.
- `can_store`: reached with a type object by OB218's two forms only; `MVM_6model_container_iscont_rw`, the
  specialiser's log (`log.c` 98, `IS_CONCRETE`) and the arg guard (below) ask for a concrete object.
  **Guarded** (R24): 0 for a type object.
- `fetch_i`, `fetch_u`, `fetch_n`, `fetch_s`: reached through `MVM_6model_container_decont_*` (`IS_CONCRETE`) and
  the JIT's devirtualized `decont_*` (`jit/graph.c`, on facts of a known concrete type). **Not reachable** with a
  type object; unchanged.
- `atomic_load`: reached through `MVM_6model_container_atomic_load` (`IS_CONCRETE`, else "Cannot perform atomic
  load from ... type object") and `sp_atomicload_o` (emitted on facts `CONCRETE` and `KNOWN_TYPE`, optimize.c
  1855). **Not reachable**; unchanged.
- `store`, `store_i/_u/_n/_s`, `store_unchecked`, `cas`, `atomic_store`: read no body in C; they pass the
  container to the language's code (Rakudo's Scalar code then sees a type object). Unchanged.

The arg guard (`src/spesh/arg_guard.c`), read for R24: `MVM_SPESH_GUARD_OP_DEREF_RW` (`can_store`) and
`MVM_SPESH_GUARD_OP_DEREF_VALUE` (`fetch`) **cannot see a type object**, so they are unchanged. Both nodes are
built only on the `yes` edge of a type-check node of a type with `rw` or `is_container` set
(`add_nodes_for_typed_argument`: `add_rw_node` after the type node; the decont level is the `yes` of the type or
rw node). Those flags come from the stats' type tuple: `rw_cont` from the same log entry as `type_concrete`
(stats.c 565-568), set only for a concrete object (`log.c` 98-99: `cs && IS_CONCRETE(param) &&
fetch_never_invokes`), and `decont_type` only from a `PARAMETER_DECONT` entry, logged only for a concrete object
(`log.c` 102). So the type node before them is `STABLE_CONC`, whose `yes` needs `IS_CONCRETE(test)`
(arg_guard.c 494-497). Within the decont level `search_rw` is 0 (no rw node there), and the `no` edges lead to
other type nodes, never to a deref node.

Note: the first chain of OB218 was stopped at 11:49 because the edit of `containers.c` (OB219's) was in the
working tree for about 40 seconds while its po-r-base build ran; the edit was taken out (saved as a patch), the
chain started again, and the edit put back after its builds (`ob218/cycle-stopped.log`). The OB219 "before" unit
row ran between the two, on that tree (the row, without the `containers.c` change).

## 6. R26: OB221, the attribute atomics on a type object

```
Date:       2026-12-13
MoarVM:     zig-p6opaque, 1bc60f5ed (Task 3's pointer) to 27e61ceb1 (1 code commit)
Ruling:     R26 (plan, "The author's rulings after Task 3"; spec rulings table); R25 for OB220
Scripts:    ob-repro/P6O-OB221/run.sh (atomic-type-object.nqp, seven cases, po-r-base and po-r-asan, spesh and
            nospesh); po-raw/t2/ob221-verify.sh (the builds at the fix, compare.sh, diff.sh --programs=p6opaque,
            cref/rows.sh, maketest.sh, probe.sh); po-raw/t2/unit.sh
Records:    ob-repro/P6O-OB221/out (before, at 1bc60f5ed) and out-t2-ob221 (the fix); po-raw/t2/ob221-before,
            ob221-before-cas, ob221-before-ref, ob221-after (unit); po-raw/t2/ob221/ (verify.log, diff.log,
            diff-p6opaque*, the rows, cref-rows/, maketest/, posref-type-object.*); po-raw/builds.tsv
Register:   OB220 (R25: open, register only), OB221 (fixed, 27e61ceb1), OB222 (new, open)
```

**The defect.** `atomicbindattr_o` and `casattr_o` (`src/core/interp.c` 5226-5237) call
`MVM_repr_atomic_bind_attr_o` and `MVM_repr_casattr_o` (`src/6model/reprconv.c` 915-934), and the integer
atomics of an attribute reference (`atomicload_i`, `atomicstore_i`, `cas_i`, `atomicinc_i`, `atomicdec_i`,
`atomicadd_i`, through `native_ref_as_atomic_i` in `containers.c`) call `MVM_nativeref_as_atomic_attribute_i`
(`src/6model/reprs/NativeRef.c` 764). Each passed `OBJECT_BODY` of its object to the REPR's
`attribute_as_atomic` without asking whether the object is concrete; `attrref` (NativeRef.c 424) makes a
reference to an attribute of a type object without asking. P6opaque's `attribute_as_atomic` (the only one)
calls `MVM_p6opaque_real_data` on that "body" first: for a type object (24 bytes) it reads the word after it
as the replaced pointer and answers an address after the type object, or wherever that word points.

**Who reaches the three entry points** (read for the fix): the two ops have no specialised form and no JIT
form (`grep casattr\|atomicbindattr src/spesh src/jit`: nothing; a frame with one is not compiled), so the
interpreter's call is the only one; the integer atomics are `MVM_6model_container_*` functions in the
interpreter and in the JIT alike (`jit/graph.c` 406-414), all through `native_ref_as_atomic_i`.
`attribute_as_atomic` has no other caller (`grep -rn attribute_as_atomic src`).

**The probe before the fix** (`P6O-OB221/out`, po-r-base and po-r-asan built at `1bc60f5ed`; spesh and nospesh):

| Case | po-r-base | po-r-asan |
|---|---|---|
| `cas-uncomposed` (`casattr` on an uncomposed type object) | "P6opaque: must compose  before using get_attribute", after the read past the type object (both settings) | the same |
| `bind-class` (`atomicbindattr` on the class's own type object, then two collections) | "stored", then spesh: no more output until the 120 s timeout (exit 124); nospesh: "MoarVM panic: Internal error: invalid thread ID -2140201120 in GC work pass" (exit 17) | "stored", then the timeout (exit 124) in both settings |
| `cas-class` (`casattr`, expected null) | "returned not null" (the word found there; nothing stored), exit 0 | the same |
| `bind-neighbour` (a type made at run time, a list allocated right after it) | "stored"; spesh: the list then reads as a type object ("elems requires a concrete object (got a NQPArray type object instead)", exit 1); nospesh: 3 elements, then the collection panics "invalid thread ID 1886329088" (exit 17) | "stored", then "elems requires a concrete object (got a NQPArray type object instead)" (exit 1), both settings |
| `int-ref` (`getattrref_i` of `$!i` of the type object; `atomicload_i`, `cas_i`, `atomicinc_i`) | each returns a pointer's value (5678773046120 with spesh, 6288926838120 without), then exit 139 | each returns a pointer's value (139268275964392, 139197058779624), then "AddressSanitizer: SEGV on unknown address", a READ in `gc.collect.markCollectable` (`collect.zig:632`), exit 66 |
| `plain` (control: `getattr`, `bindattr`, `attrinited`, `decont_i` and `assign_i` through a reference, all of the type object) | refused: "Cannot look up attributes in a P6OHolder type object. Did you forget a '.new'?" (getattr, attrinited, decont_i), "Cannot bind attributes in a P6OHolder type object. Did you forget a '.new'?" (bindattr, assign_i) | the same |
| `concrete` (control: the atomics on an object) | work | work |

AddressSanitizer sees none of the stores themselves (the nursery and the second generation's pages are the
VM's own blocks); its one report is the crash that follows. What the stored pointer overwrites is the next
object's header word of owner, flags and size (`$!x`, the first attribute, lies 8 bytes into the "body"),
hence "invalid thread ID" and the list that reads as a type object; `$!i` lies on the next object's STable
pointer, which `atomicinc_i` increments.

**The fix** (`27e61ceb1`, one commit): the three entry points refuse a type object, as `get_attribute` and
`bind_attribute` are guarded in the interpreter (interp.c 1850-2084) and in reprconv.c (829-901), with their
texts. `MVM_repr_atomic_bind_attr_o` and `MVM_repr_casattr_o` (they store): "Cannot bind attributes in a %s
type object. Did you forget a '.new'?". `MVM_nativeref_as_atomic_attribute_i` (one function under the loads
and the stores): "Cannot look up attributes in a %s type object. Did you forget a '.new'?", what a read
through the same reference gets from `MVM_repr_get_attr_i`. The checks are in the callers because
`attribute_as_atomic` is given the body, not the object: P6opaque.c is unchanged, and the Zig P6opaque of
Task 4 has nothing to mirror. Which of the two texts each entry point takes is this task's choice within the
ruling ("the same check and message"); the author may want the lookup text for `casattr`, or the bind text
for the reference.

| OB | Commit | Row (before → after) | Comparison (po-r-prnt = `1bc60f5ed`, po-r-base = `27e61ceb1`) |
|---|---|---|---|
| 221 | `27e61ceb1` | unit row "an atomic operation on an attribute of a type object is refused" (`p6opaque_test.zig`; a type object of a composed type in the nursery with a list right after it; each of `MVM_repr_atomic_bind_attr_o`, `MVM_repr_casattr_o` and `MVM_6model_container_atomic_load_i` of an attribute reference, on the type object and on an object). On `1bc60f5ed` (`ob221-before`): atomic bind "the list right after the type object: yes", "the list's header and STable: changed", returned. With the bind's check only (`ob221-before-cas`): compare-and-swap returned. With both of reprconv.c's (`ob221-before-ref`): the integer load returned. With the three (`ob221-after`, default and `-Dzig-reprs=false`): refused with the texts above, the object's cases return; 385 of 397 tests pass, 12 skipped, in both selections | diff.sh `--programs=all` exit 0 (identical); diff.sh `--programs=p6opaque`, the four settings, exit 0 (identical, census included), and all 171 output and census files of the fix's side have the sha256 of Task 3's baseline (`po-raw/base/repeat-1-sha256.txt`; `ob221/diff-p6opaque-against-baseline.txt`); KB2 rows, KB2 part 2, KB3, spesh and nospesh: 0 differing lines each against po-r-prnt, and 0 each against po-b-base (`0db6c385c`; `ob221/cref-rows/`); nqp `make test` under po-r-base PASS (150 files, 13746 tests) |

**No case of any comparison changed**: none of the differential programs or the KB rows runs an atomic on a
type object (`p6opaque-autoviv.nqp`'s atomics are all on the object `$cell`), so nothing "now refuses"
there; the cases that now refuse are the probe's.

**The probe on the fix** (`P6O-OB221/out-t2-ob221`, po-r-base and po-r-asan built at `27e61ceb1`): every case
exits 0 in both settings on both builds, no AddressSanitizer report. `cas-uncomposed`: "Cannot bind attributes
in a  type object. Did you forget a '.new'?" (the type has no name); `bind-class`, `cas-class`: "Cannot bind
attributes in a P6OHolder type object. Did you forget a '.new'?", then the two collections run;
`bind-neighbour`: refused, the list has 3 elements before and after the collections; `int-ref`:
`atomicload_i`, `cas_i`, `atomicinc_i` each "Cannot look up attributes in a P6OHolder type object. Did you
forget a '.new'?"; `plain` and `concrete` as before.

Notes:

- `po-base.md` section 6 lists `attribute_as_atomic`'s "must compose ... before using get_attribute" (P6opaque.c
  533) as unreachable because "the interpreter refuses an attribute operation on a type object before it calls
  the REPR". For the atomics that was not so (`cas-uncomposed` reached it); since `27e61ceb1` it is.
- **OB222 (new, open, not fixed).** The integer atomics of a positional or multi-dimensional reference have the
  same gap: `MVM_nativeref_as_atomic_positional_i` and `MVM_nativeref_as_atomic_multidim_i` (NativeRef.c
  770-783) pass a type object's absent body to `pos_as_atomic` (VMArray in C and in Zig, MultiDimArray), which
  reads the element count from the memory after it. One run (`po-raw/t2/ob221/posref-type-object.nqp`, `.out`):
  `atomicload_i` of `atposref_i` of an int array type object answers "Index out of bounds in atomic operation on
  array" where `decont_i` of the same reference answers "atpos_i requires a concrete object". R26 names the
  attribute atomics, and the text to refuse with is another ("... requires a concrete object"), so it is
  registered and left for the author's ruling.
- OB220 (R25) is in the register now, from `po-base.md` 8.1: open, register only.
- The C reference of section 4 (`4af5a87b0`) predates this commit; R26 asks for Step 6 again at the fix, which
  this section does not contain (no spectest was run here).
- The 1-minute load was 0.1 to 1.6 before every build and run (`builds.tsv`, `ob221/verify.log`, the probes'
  `load.log`); builds with `PB_BUILD_MAX_LOAD=12`, no timing compared.

## 7. R28: OB222, the integer atomics of a reference into an array type object

```
Date:       2026-12-13
MoarVM:     zig-p6opaque, 8ce1c97dd (R26's pointer) to c4238bbb2 (1 code commit)
Rulings:    R27 (OB221's two texts accepted as committed), R28 (OB222 fixed now) (plan, "After OB221"; spec
            rulings table; traces 4b32068)
Scripts:    ob-repro/P6O-OB222/run.sh (atomic-array-type-object.nqp, seven cases, po-r-base and po-r-asan, spesh
            and nospesh); po-raw/t2/ob222-verify.sh (ob221-verify.sh with the names changed); po-raw/t2/unit.sh
Records:    ob-repro/P6O-OB222/out (before; po-r-base and po-r-asan at 27e61ceb1, the code of 8ce1c97dd) and
            out-t2-ob222 (the fix); po-raw/t2/ob222-before, ob222-before-nd, ob222-after (unit);
            po-raw/t2/ob222/ (verify.log, diff.log, diff-p6opaque*, the rows, cref-rows/, maketest/);
            po-raw/builds.tsv
Register:   OB222 (fixed, c4238bbb2), OB223 (new, open)
```

**The defect.** `atomicload_i`, `atomicstore_i`, `cas_i`, `atomicinc_i`, `atomicdec_i` and `atomicadd_i` on a
positional or a multi-dimensional reference get the element's address from
`MVM_nativeref_as_atomic_positional_i` or `MVM_nativeref_as_atomic_multidim_i` (`src/6model/reprs/NativeRef.c`
776-789 at `8ce1c97dd`, through `native_ref_as_atomic_i` in `containers.c`). Both passed `OBJECT_BODY` of the referenced array
to the REPR's `pos_as_atomic` / `pos_as_atomic_multidim` without asking whether it is concrete; `posref` and
`multidimref` make a reference to a type object. VMArray's function (VMArray.c 1381; the Zig
`vmarray/elements.zig` `posAsAtomic`) reads the element count, the start and the slots pointer from that
"body", MultiDimArray's (MultiDimArray.c 820) the dimensions and the slots pointer.

**The text to refuse with** (the ruling: what `decont_i` of the same reference gives). `decont_i` of a positional
reference is `MVM_nativeref_read_positional_i`, which calls `MVM_repr_at_pos_i` (reprconv.c 109):
`CHECK_CONCRETE(obj, "atpos_i")`, that is `MVM_exception_throw_not_concrete` (`src/core/exceptions.c` 974):
"%s requires a concrete object (got a %s type object instead)" with the op's name. The fix calls the same
function with "atpos_i". **For a multi-dimensional reference there is no such text**: `decont_i` of one is
`MVM_repr_at_pos_multidim_i`, which does not check at all (OB223, below; the probe's `plain` case returns 0).
The fix names the op of that read, `atposnd_i`, in the same text; this is the task's choice, for the author to
confirm (it is the text OB223's fix would give the read if it follows OB23's shape).

**Where the check belongs; the mirror rule.** In NativeRef.c only. The two functions are the only callers of
`pos_as_atomic` and `pos_as_atomic_multidim` (`grep -rn 'pos_as_atomic\|posAsAtomic' src`: besides the table
slots, VMArray's and MultiDimArray's own multidim/one-index forms calling each other on the body they were
given, in C and in Zig). The REPR functions are unchanged: VMArray.c, MultiDimArray.c and the Zig VMArray
leave concreteness to the caller, as `at_pos` and `bind_pos` do (reprconv.c's `CHECK_CONCRETE`, the
interpreter's ops). NativeRef.c is C in every build, so **no Zig code has the fixed lines and none changed**;
the ruling's "in C and in VMArray's Zig alike" holds through the caller: the unit row and the probe run the Zig
VMArray (default selection, po-r-base) and the C one (`-Dzig-reprs=false`).

**The other atomic entry points, read for the same gap** (none found):
- `MVM_nativeref_as_atomic_lex_i`: a lexical of a frame, no object.
- `MVM_nativeref_as_atomic_attribute_i`: OB221, fixed (`27e61ceb1`).
- `native_ref_as_atomic_i` (containers.c 1086), under the six integer ops in the interpreter and the JIT
  (`jit/graph.c` 407-414, the same C functions): asks that the reference itself is a concrete NativeRef.
- `MVM_6model_container_cas`, `_atomic_load`, `_atomic_store` (the object atomics, interpreter and JIT):
  `IS_CONCRETE(cont)`, else "Cannot perform atomic ... type object"; `sp_cas_o`, `sp_atomicload_o`,
  `sp_atomicstore_o` are emitted only on the facts `CONCRETE` and `KNOWN_TYPE` (optimize.c 1855).
- `MVM_repr_atomic_bind_attr_o`, `MVM_repr_casattr_o`: OB221, fixed.
- reprconv.c has no positional atomic function; nothing else calls a REPR's `*_as_atomic`.

**The probe before the fix** (`P6O-OB222/out`; each type object is made at run time with a list after it):

| Case | po-r-base (spesh and nospesh) | po-r-asan (spesh and nospesh) |
|---|---|---|
| `pos-vmarray` (`atposref_i` of a VMArray type object; `atomicload_i`, `cas_i`, `atomicinc_i`) | each "Index out of bounds in atomic operation on array" (a count of 0 read after the type object), exit 0 | the same |
| `pos-multidim` (the same for a one-dimensional MultiDimArray type) | exit 139 at the first atomic | "AddressSanitizer: SEGV", a READ at the zero page in `indices_to_flat_index` (MultiDimArray.c 27) from `pos_as_atomic_multidim`, `pos_as_atomic`, `MVM_6model_container_atomic_load_i`; exit 66 |
| `nd-vmarray` (`multidimref_i`, one index, of the VMArray type object) | "Index out of bounds in atomic operation on array", exit 0 | the same |
| `nd-multidim` (`multidimref_i`, two indices, of a two-dimensional MultiDimArray type object) | exit 139 | the same SEGV, from `MVM_nativeref_as_atomic_multidim_i` (NativeRef.c 787); exit 66 |
| `plain` (control: the reads and writes that are no atomics) | `atpos_i`, `decont_i` of a positional reference (to the VMArray and to the MultiDimArray type object): "atpos_i requires a concrete object (got a  type object instead)"; `bindpos_i`, `assign_i`: "bindpos_i requires ..."; **`atposnd_i` of the VMArray type object: returned 0; `decont_i` of a multi-dimensional reference to it: returned 0** (OB223) | the same |
| `concrete` (control: the atomics through both kinds of reference into arrays that exist, VMArray and MultiDimArray) | work | work |
| `nd-store` (OB223's: `bindposnd_i` into the VMArray type object) | exit 139 | "AddressSanitizer: SEGV", a WRITE in `memset` under `vmarray/storage.zig` `setSize`; exit 66 |

**The fix** (`c4238bbb2`, one commit): `MVM_nativeref_as_atomic_positional_i` throws through
`MVM_exception_throw_not_concrete(tc, "atpos_i", obj)` for a type object, `MVM_nativeref_as_atomic_multidim_i`
with "atposnd_i", before it reads the indices.

| OB | Commit | Row (before → after) | Comparison (po-r-prnt = `8ce1c97dd`, po-r-base = `c4238bbb2`) |
|---|---|---|---|
| 222 | `c4238bbb2` | unit row "an integer atomic through a reference to an element of an array type object is refused" (`reprconv_test.zig`; `MVM_6model_container_atomic_load_i` of a positional and of a multi-dimensional reference into a VMArray and into a one-dimensional MultiDimArray; a type object in the nursery with a list right after it, and an array holding 41). On `8ce1c97dd` (`ob222-before`): the positional reference into the VMArray type object: "the list right after the type object: yes", then "Index out of bounds in atomic operation on array". With the positional check only (`ob222-before-nd`): the two positional cases pass, the multi-dimensional reference into the VMArray type object throws the same "Index out of bounds". With both (`ob222-after`): refused with "atpos_i requires a concrete object (got a BOOTIntArray type object instead)" / "... Grid ..." and "atposnd_i requires ...", the arrays' cases load 41; default and `-Dzig-reprs=false`: 386 of 398 tests pass, 12 skipped; `-Dzig-reprs=VMArray,P6int,P6num,P6str` is the default selection today and the build answers it from its cache ("93/93 steps succeeded", the test step cached) | diff.sh `--programs=all` exit 0 (identical); diff.sh `--programs=p6opaque`, the four settings, exit 0 (identical, census included), all 171 output and census files of the fix's side with the sha256 of Task 3's baseline (`ob222/diff-p6opaque-against-baseline.txt`); KB2 rows, KB2 part 2, KB3, spesh and nospesh: 0 differing lines each against po-r-prnt, and 0 each against po-b-base (`0db6c385c`; `ob222/cref-rows/`); nqp `make test` under po-r-base PASS (150 files, 13746 tests) |

**No case of any comparison changed**: every output of both sides is identical, so no differential program
or KB row runs an integer atomic through a reference into an array type object; the cases that now refuse
are the probe's.

**The probe on the fix** (`P6O-OB222/out-t2-ob222`, po-r-base and po-r-asan built at `c4238bbb2`, both
settings): `pos-vmarray` and `pos-multidim`: `atomicload_i`, `cas_i`, `atomicinc_i` each "atpos_i requires a
concrete object (got a  type object instead)" (the types have no name); `nd-vmarray` and `nd-multidim`: each
"atposnd_i requires a concrete object (got a  type object instead)"; all four exit 0, the lists after the type
objects keep their 3 elements over two collections, no AddressSanitizer report. `plain` and `concrete` as
before. `nd-store` as before (exit 139; the SEGV under AddressSanitizer): it is OB223's, which this fix does
not touch, and the only AddressSanitizer report left in the probe.

**OB223 (new, open, not fixed).** reprconv.c's `at_pos_multidim`, `at_pos_2d`, `at_pos_3d`,
`bind_pos_multidim`, `bind_pos_2d` and `bind_pos_3d` (197-430) call the REPR's `at_pos_multidim` /
`bind_pos_multidim` with `OBJECT_BODY` of whatever they are given. The interpreter's `atposnd_*`, `atpos2d_*`,
`atpos3d_*`, `bindposnd_*`, `bindpos2d_*`, `bindpos3d_*` (interp.c 4504-4663; no JIT form) call them with no
check of their own, and so do the reads and writes through a multi-dimensional reference. OB23 gave the
one-index functions `CHECK_CONCRETE`; these were left out. The probe's `plain` and `nd-store` cases show it, on
the parent and on the fix alike: a read answers from the memory after the type object, a write grows an
"array" whose body is the next object's header and crashes. Not in R28 (the integer atomics); registered for
the author's ruling.

Notes:

- The 1-minute load was 0.0 to 2.1 before every build and run (`builds.tsv`, `ob222/verify.log`, the probes'
  `load.log`); builds with `PB_BUILD_MAX_LOAD=12`, no timing compared.
- The C reference is still section 4's (`4af5a87b0`); the Step 6 rerun the rulings ask for comes after this
  fix and is not in this section (no spectest was run here).

## 8. R30: OB223, the multi-index positional functions on a type object

```
Date:       2026-12-13
MoarVM:     zig-p6opaque, 1a1e9d7b2 (R28's pointer) to f95602a80 (1 code commit)
Rulings:    R29 (OB222's "atposnd_i" text accepted), R30 (OB223 fixed now, in OB23's shape) (plan, "After OB222";
            spec rulings table; traces 7ade76f)
Scripts:    ob-repro/P6O-OB223/run.sh (multi-index-type-object.nqp: 76 cases on a type object, 28 of them again
            1000 times in one process, one control; po-r-base and po-r-asan, spesh and nospesh) and groups.py;
            po-raw/t2/ob223-verify.sh (ob222-verify.sh with the names changed and OB222's probe again);
            po-raw/t2/ob223-spesh-log.sh; po-raw/t2/unit.sh
Records:    ob-repro/P6O-OB223/out (before; po-r-base and po-r-asan at c4238bbb2, the code of 1a1e9d7b2; the 76
            cases and the control, run before the 1000-times cases were written), out-t2-ob223-prnt (before,
            every case; po-r-prnt at 1a1e9d7b2) and out-t2-ob223 (the fix), each with groups.tsv (the cases
            that did the same thing on one line); ob-repro/P6O-OB222/out-t2-ob223 (OB222's probe on the fix);
            po-raw/t2/ob223-before, ob223-before-bind, ob223-after (unit); po-raw/t2/ob223/ (verify.log,
            diff.log, diff-p6opaque*, the rows, cref-rows/, maketest/, spesh-log.txt); po-raw/builds.tsv
Register:   OB223 (fixed, f95602a80)
```

**The defect.** `atposnd_*`, `atpos2d_*`, `atpos3d_*`, `bindposnd_*`, `bindpos2d_*` and `bindpos3d_*` (`_i`, `_u`,
`_n`, `_s`, `_o`: thirty ops, interp.c 4504-4663) call `MVM_repr_at_pos_multidim_*`, `MVM_repr_at_pos_2d_*`,
`MVM_repr_at_pos_3d_*` and the three bind forms (`src/6model/reprconv.c`), whose six static helpers
(`at_pos_multidim`, `at_pos_2d`, `at_pos_3d`, `bind_pos_multidim`, `bind_pos_2d`, `bind_pos_3d`; 197-430 at
`1a1e9d7b2`) passed `OBJECT_BODY` of the object to the REPR's `at_pos_multidim` / `bind_pos_multidim` without
asking whether it is concrete. A type object has no body: VMArray's functions (which take one index and
answer any other count with "A dynamic array can only be indexed with a single dimension") read the element
count, the start and the slots pointer from the memory after it, MultiDimArray's the dimensions and the slots
pointer.

**OB23's shape and its texts.** OB23's commit is `b65a073ba` ("The positional and associative ops refuse a
type object in JIT-compiled code (OB23, OB117)"): each of the 39 one-index `MVM_repr_*` functions does
`CHECK_CONCRETE(obj, "<op>")` before it calls the REPR, that is `MVM_exception_throw_not_concrete`
(`src/core/exceptions.c` 974) with the name of the interpreter's op: "%s requires a concrete object (got a %s
type object instead)". The fix does the same in the six helpers; the name of the op (`atposnd_i` ...
`bindpos3d_o`, the interpreter's names) is passed by each of the thirty functions, since a helper serves five
ops. OB23 kept `MVM_repr_at_pos_o` and `MVM_repr_at_key_o` handing a type object back as null because the
interpreter's `atpos_o` and `atkey_o` do so; the interpreter's multi-index `_o` ops do nothing of the kind
(they call the function straight), so **the `_o` forms refuse like the others**.

**The paths that reach the REPR's two functions** (read for one that goes round the check; none found):
- The interpreter: the thirty ops call the thirty functions and nothing else (interp.c 4504-4663); the only
  other callers of the functions in `src` are NativeRef.c's below (a grep for the six name stems).
- The REPRs' `at_pos_multidim` / `bind_pos_multidim` slots are called from the six helpers only; VMArray's (C
  and Zig) and MultiDimArray's own functions call each other on the body they were given.
- The JIT has no form of any of the ops (a grep of `src/jit` and `src/spesh` for the six op stems and for
  "multidim" finds nothing): a frame with one is not compiled ("JIT: bailed completely because of
  <atposnd_i>", `jit/graph.c` 1629).
- The specialiser has no rewrite of them: the specialised code keeps the op and the interpreter runs it.
  `ob223/spesh-log.txt` (the `_i` op of each family 1000 times on a type object, po-r-base at the fix,
  `MVM_SPESH_BLOCKING=1`, `MVM_SPESH_LOG`): the op stands in three specialisations of the log, each with the
  JIT's "bailed completely" comment on it, and all 1000 calls are refused.
- The read forms are `:pure` in `src/core/oplist` (as `elems`, `existspos` and `unbox_i` are, which throw
  too), so the specialiser's dead-instruction pass may remove one whose result nothing uses, and then
  nothing is refused; so it was before the fix for their other throws (an index out of range). Not changed;
  the probe uses every result.
- A read through a multi-dimensional reference (`decont_*`: `MVM_nativeref_read_multidim_*`, NativeRef.c
  606-621) calls `MVM_repr_at_pos_multidim_*`, a write (`assign_*`: `MVM_nativeref_write_multidim_*`, 734-749)
  `MVM_repr_bind_pos_multidim_*`: **they get the check by reuse**, with `atposnd_*`'s and `bindposnd_*`'s
  text. `decont_i` of a multi-dimensional reference into a type object so gives "atposnd_i requires a
  concrete object ...", the very text OB222's check in `MVM_nativeref_as_atomic_multidim_i` names (R29).

**The probe before the fix** (`P6O-OB223/out`, `out-t2-ob223-prnt`; each type object is made at run time with
a list of three integers after it; each case a process of its own; spesh and nospesh alike):

| Cases | po-r-base, po-r-prnt | po-r-asan |
|---|---|---|
| VMArray type object: `atposnd_i`, `_u`, `_n`; `decont_*` of a `multidimref_*` reference (`read_i`, `_u`, `_n`) | returned 0, exit 0 | the same |
| `atposnd_s`, `read_s`; `atposnd_o` | returned a null string; a null; exit 0 | the same |
| `atpos2d_*`, `atpos3d_*`, `bindpos2d_*`, `bindpos3d_*` (20) | "A dynamic array can only be indexed with a single dimension", exit 0 | the same |
| `bindposnd_*` (5), `assign_*` to a reference (`write_*`, 4) | exit 139 | "AddressSanitizer: SEGV", a WRITE in `memset` under `vmarray/storage.zig` `setSizeWith`; exit 66 |
| MultiDimArray type object (two dimensions, three for the three-index ops): all 38 | exit 139 | "AddressSanitizer: SEGV", a READ in `indices_to_flat_index` (MultiDimArray.c) from `at_pos_multidim` or `bind_pos_multidim`, from reprconv.c's helper of the op; exit 66 |
| the `_i` and `_o` forms, `read_i`, `write_i` 1000 times (28; po-r-prnt) | VMArray: `atposnd_i`, `read_i` 1000 times returned 0, `atposnd_o` 1000 times a null, the two- and three-index forms 1000 times the text about one dimension, `bindposnd_i`, `bindposnd_o`, `write_i` exit 139; MultiDimArray: all 14 exit 139 | not run before the fix |
| `concrete` (control: for each REPR and each pair of a storing and a reading op, an array that exists; the store, then the read) | works (VMArray answers the two- and three-index ops with its text about one dimension) | the same |

**The fix** (`f95602a80`, one commit): the six helpers take the op's name and do `CHECK_CONCRETE(obj,
op_name)` before the indices are read (reprconv.c 203, 241, 278, 370, 404, 437); each of the thirty functions
passes its op's name. The REPRs, NativeRef.c and interp.c are unchanged; reprconv.c is C in every build, so no
Zig code has the fixed lines.

| OB | Commit | Row (before → after) | Comparison (po-r-prnt = `1a1e9d7b2`, po-r-base = `f95602a80`) |
|---|---|---|---|
| 223 | `f95602a80` | unit rows in `reprconv_test.zig`, each case in a forked child, the type object in the nursery with a list right after it. "the multi-index positional functions refuse a type object with the op's text": the thirty functions on a type object of the integer array type (VMArray) and of a one-dimensional MultiDimArray type "Grid". "a read or a write through a reference to an element of an array type object is refused": `MVM_nativeref_read_*_i` and `MVM_nativeref_write_*_i` of a positional and of a multi-dimensional reference into both type objects, and into arrays that exist. On `1a1e9d7b2` (`ob223-before`): 60 of 60 functions fail (VMArray: `atposnd_i` returned, `bindposnd_i` SEGV, the other eight one-index-list forms "MVMArray: atpos I64 expected int register" / "bindpos ...", the twenty others the text about one dimension; Grid: the ten `nd` forms SEGV, the twenty others "Cannot access 1 dimension array with 2 indices" / "3 indices"), and the four multi-dimensional reference cases (VMArray: "read 0", a SEGV on the write; Grid: two SEGVs); the positional reference cases pass (OB23). With the three read helpers' check only (`ob223-before-bind`): the thirty bind forms and the two writes through a multi-dimensional reference fail, the rest pass. With all six (`ob223-after`): every case refused with "<op> requires a concrete object (got a BOOTIntArray type object instead)" / "... Grid ...", the arrays' cases read 41 and write 7; default and `-Dzig-reprs=false`: 388 of 400 tests pass, 12 skipped | diff.sh `--programs=all` exit 0 (identical); diff.sh `--programs=p6opaque`, the four settings, exit 0 (identical, census included), all 171 output and census files of the fix's side with the sha256 of Task 3's baseline (`ob223/diff-p6opaque-against-baseline.txt`); KB2 rows, KB2 part 2, KB3, spesh and nospesh: 0 differing lines each against po-r-prnt, and 0 each against po-b-base (`0db6c385c`; `ob223/cref-rows/`); nqp `make test` under po-r-base PASS (150 files, 13746 tests) |

**No case of any comparison changed**: every output of both sides is identical, so no differential program,
KB row or nqp test gives a multi-index op, or a multi-dimensional reference, a type object; the cases that now
refuse are the probes'.

**The probe on the fix** (`P6O-OB223/out-t2-ob223`, po-r-base and po-r-asan built at `f95602a80`, both
settings): each of the 76 cases on a type object is refused with its op's text, "atposnd_i requires a concrete
object (got a  type object instead)" ... "bindpos3d_o requires ..." (the types have no name); `read_*` gives
`atposnd_*`'s text and `write_*` `bindposnd_*`'s; the 28 cases of 1000 times are refused 1000 times with the
same one text each; every case exits 0 with the list after the type object as made (3 elements, 7 8 9) before
and after two collections; no AddressSanitizer report in any of the 420 runs. `concrete` gives the same 77
lines as before the fix on both prefixes and both settings.

**OB222's probe on the fix** (`P6O-OB222/out-t2-ob223` against `out-t2-ob222`): the two cases that were
OB223's change, on both prefixes and both settings, and nothing else: in `plain`, `atposnd_i` of the VMArray
type object and `decont_i` of a multi-dimensional reference to it are refused with "atposnd_i requires a
concrete object (got a  type object instead)" (they returned 0); `nd-store` (`bindposnd_i`) is refused with
"bindposnd_i requires ...", exit 0, the list after the type object with its 3 elements (it was exit 139, and
the SEGV under AddressSanitizer). No AddressSanitizer report is left in that probe, and every case exits 0.

Notes:

- The 1-minute load was 0.2 to 2.1 before every build and run (`builds.tsv`, `ob223/verify.log`, the unit
  logs, the probes' `load.log`); builds with `PB_BUILD_MAX_LOAD=12`, no timing compared.
- `P6O-OB223/out` holds the first run of the probe (77 cases a prefix and setting); the 28 cases of 1000 times
  were added after it, and `out-t2-ob223-prnt` is the whole probe on the parent's build (no AddressSanitizer
  build of the parent was left by then: po-r-asan had been rebuilt at the fix).
- The C reference is still section 4's (`4af5a87b0`); the Step 6 rerun the rulings ask for comes after this
  fix and is not in this section (no spectest was run here).
