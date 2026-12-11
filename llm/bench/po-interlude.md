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
additions) to the last.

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
