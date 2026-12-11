# po interlude: the records of the P6opaque campaign's interlude

```
Date:       2026-12-11
Plan:       traces/llm/plans/2026-12-11-zig-p6opaque-repr.md, Task 1 (records); Task 2 (fixes) appends below
Spec:       traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, section 1.1 (the candidate table)
MoarVM:     zig-p6opaque at 0db6c385c; prefixes po-r-base, po-r-asan, po-r-dbug (po-prefixes.md)
Probes:     traces/llm/bench/ob-repro/P6O-<item>/ (run.sh, the programs, out/); shared code P6O-lib.sh;
            crafted files by P6O-row.py
Register:   cfix-open-bugs.md OB201-OB216, state rows of OB67, OB79, OB80, OB81, OB116
Changed:    nothing in src/ (records only)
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
