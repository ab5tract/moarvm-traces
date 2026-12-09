# The other known bugs, Task 5: the specialiser, the dispatcher, the interpreter and the JIT

Task 5 of "the other known bugs" (spec `traces/llm/specs/2026-12-07-known-bugs-design.md`), implemented
2026-12-09 on MoarVM branch `zig-known-bugs` from `01e2f2f7a` as ruled by the owner the same day
(`kb-spesh-proposal.md`, "The owner's answers (2026-12-09)": Q1 (b), Q2 (i), Q3 (i), Q4 (i), Q5 (ii), Q6 (i),
Q7 yes, Q8 yes, Q9 recorded), with the earlier ruling on OB63 (fixed in the JIT, the offsets and
`sp_fastcreate`'s size; P6opaque's limit of 65,528 bytes stays) and OB29, OB32, OB33, OB60 as the proposal
sets them. nqp `0a9a097f8`, Rakudo `96e42c25eb` (unchanged).

Every statement is marked **[ran]** (a program ran; output kept, path given) or **[read]**. Paths are
relative to `traces/llm/bench/`; outputs are under `kb-spesh-raw/fix/` (home directory as `<home>`), the
scripts there too, no new program under `ob-repro/` (the one written, an OB32 probe, was dropped: section 6.2).

Prefixes (`.superpowers/pb/`, `pb-base-raw/build.sh` with `PB_BUILD_MAX_LOAD=12`; `builds/builds.tsv`):

| prefix | options | commit | role |
|---|---|---|---|
| `kbj-c4` | `-Dzig-reprs=false` | `5faf1b3b6` (last C commit) | after, C control |
| `kbj-zz` | (default) | `5faf1b3b6` | after, default build |
| `kbj-a4` | `-Dzig-reprs=false -Dasan=true` | `5faf1b3b6` | after, AddressSanitizer (runners of `kba-zz`) |
| `kbj-d4` | `-Doptimize=debug -Dzig-reprs=false` | `5faf1b3b6` | after, OB56 |
| `kbj-dev` | `-Dzig-reprs=false` | the working tree before the commits (all the fixes, uncommitted) | development only; not evidence |
| `kbs-c4`, `kbs-zz`, `kbs-a4`, `kbs-d4` | as above | `bcf8e4a22` (Task 6's prefixes, run-only) | before |

`bcf8e4a22` and `01e2f2f7a` have the same `src/` (`01e2f2f7a` is a traces pointer commit).

## 1. Per item

In commit order. "Rows" are the KB5 rows (`ob-repro/KB5-spesh/run.sh`, `kb-spesh-raw/fix/run-raku.sh`) and
KB3's (`run.sh`, `run-raku.sh`), run by `kb-spesh-raw/fix/rows.sh` before (`kbs-*`, `fix/before/`) and after
(`kbj-*`, `fix/after/`) and compared by `fix/compare-rows.py` (`fix/compare-rows.txt`, every changed row with
its output before and after) **[ran]**. Probes are the review's and the revision's
(`fix/probes.sh`; `fix/probes-before.txt` on `kbs-c4`/`kbs-zz`, `fix/probes-after.txt` on `kbj-c4`/`kbj-zz`)
**[ran]**. Unit tests: section 3.

| item | commit | test, and whether it failed before | rows and probes changed (before -> after) |
|---|---|---|---|
| OB111, OB113 (Q6 (i)) | `8c0728fcd` | rows `ob111` (Raku, NativeCall) and the review's `ob111-sibling-return-u.raku`: **failed before** (-1 in a scalar for `--> ulong`, `ulonglong`, `uint64`; -1 for a `sub f(--> uint)` returning a native uint, interpreted) | `ob111` blocking, nospesh on c4, zz, a4: -1 -> 18446744073709551615 on every line. Sibling probe, "into a scalar": -1 -> 18446744073709551615 both settings; nospesh "after 200000 calls": -1 -> 18446744073709551615. Its "literal" case stays -1: OB180 (section 6) |
| OB33 | `6a87528d8` | row `ob33`: **failed before** (`captureposarg_u` threw on the uint argument) | `ob33` blocking, nospesh on c4, zz, a4: "captureposarg_u throws 'Capture argument is not an integer argument for captureposarg_u'" -> "captureposarg_u gives 5"; the int argument 6 as before |
| OB60 | `4132b9f5a` | none runnable here (valgrind, in podman: the evidence job, section 8) | none |
| OB46 (Q4 (i)) | `7f7bbaea8` | row `ob46`: **failed before** ("specialised ask: 1; direct: 10") | `ob46` blocking on c4, zz, a4: 1 -> 10 |
| OB31 (Q3 (i)) | `3d3e24aaf` | `p6opaque_test.zig`, the offset test's rows 9-12: row 9 (an 8-bit attribute, with the kind) **failed before** (`fix/unit-dev/before-none.log`: the text was not thrown); rows 8, 10, 11 pass before and after | `ob31` blocking, nospesh on c4, zz, a4: a value wider than the attribute (exit 0) -> "Cannot use dispatcher-track-attr on a native attribute narrower than 64 bits (attribute $!b is 8 bits)" (exit 1) |
| OB32 | `17873bb99` | row `ob32`: **failed before** (MoarVM oops, exit 1) | `ob32` blocking, nospesh on c4, zz, a4: the oops -> "the dispatch returned 5" |
| OB23, OB117 (Q5 (ii), Q8) | `b65a073ba` | `reprconv_test.zig` "refuse a type object": **failed before** (atpos_i's child did not throw the text; the loop stops at the first); "at_pos_o and at_key_o hand a type object back as null": passes before and after (a control). Row `ob23` and the probe `atkey-u-typeobj.nqp`: **failed before** | `ob23`, 13 ops x blocking and expr on c4, zz, a4 (the other rows are the same): bindpos_i, push_i, unshift_i, setelems exit 139 (a4: the AddressSanitizer report, exit 1) -> "died 3" with the interpreter's text; atpos_i, elems, existspos, splice, bindkey_o, existskey, deletekey no throw ("died 0") and pop_i, shift_i the REPR's text ("Can't pop from an empty array") -> "died 3" with the interpreter's text ("atpos_i requires a concrete object (got a BOOTIntArray type object instead)"); atpos_o, atkey_o unchanged. Probe `atkey-u-typeobj.nqp`: the REPR's text for atkey_u -> "atkey_u requires a concrete object (got a BOOTHash type object instead)", every setting |
| D9 (Q2 (i)) | `769c141bd` | `reprconv_test.zig` "box_uint shares the int cache's object": **failed before** (value 0: two objects). Rows `d9` (nqp, Raku), probe `d9-jit-fastbox-u-ic.nqp`: **failed before** | `d9` nqp box_u of 7, c4/zz/a4: blocking 199,326 -> 200,000, nojit 199,327 -> 200,000, nospesh 0 -> 200,000 (of 200,000); 20 stays 0. Raku `d9` uint array: 0 -> 200,000 both settings. Probe `d9-jit-fastbox-u-ic.nqp`: spesh, blocking, expr, nopea and nospesh 0 -> 10,000 (of 10,000); nojit 10,000 before and after |
| OB29 | `5ca80115c` | `p6opaque_test.zig` "box_keeps_value": new with the new function (no before). Rows `ob29` (nqp, Raku): **failed before** | nqp `ob29` blocking, nojit on c4, zz, a4: 128 / 65537 / 0.1 after 200,000 calls, "DIFFERENT" -> -128 / 1 / 0.10000000149011612, "same". Raku `ob29` blocking: 128 -> -128. Probe `ob29-bool-path.nqp`: 0 everywhere before and after |
| OB56 (Q1 (b)) | `a4c6e3718` | `run-ob56.sh` on the Debug build: **failed before** (`kbs-d4` exit 139 in 10 of 10; after 0 of 10; section 4). The probe `ob56-goto-then-rethrow.nqp` shows the ruled loss | probe: "goto then rethrow" 13 frames -> 1 (`origin_frame`), c4 and zz, both settings, as section 2.8 of the proposal foresaw; `ob56-rethrow-backtrace.raku` 14 and 14 frames before and after; `ob56-await-migrates.raku` 10 frames before and after |
| OB63 | `d35bbc898` | rows `ob63` and KB3's `big-4200`: **failed before** (exit 139, a wrong object, the AddressSanitizer report) | nqp `big-attr-4200` blocking, nopea: 139 -> 0, "all gave the bound string"; `big-alloc-4200` expr: 139 -> 0; Raku `big-new-4200` spesh: exit 1 ("Cannot resolve caller infix:<===>...") -> 0, blocking 139 -> 0; Raku `big-attr-4200` spesh 139 -> 0, blocking "some gave something else" -> "all gave the bound string"; `big-create-4200` nopea 1000 of 1000 wrong -> 0 (with OB110 below). KB3: `big-4200.nqp` and `.raku` spesh 139 -> 0; `big-8187.nqp` spesh "some gave something else" -> "all gave the bound string" (an object of 65,528 bytes, P6opaque's limit). 100-attribute rows unchanged |
| OB110 (Q7) | `5faf1b3b6` | rows `ob63` `big-pea-4200` and `big-create-4200`: **failed before** (the oops in the spesh thread) | `big-pea-4200` blocking, nojit and `big-create-4200` blocking: "MoarVM oops in spesh thread: P6opaque: slot offset not found" (exit 1) -> every round trip right (exit 0) |

Every other row of the six summary files is the same before and after (section 5).

## 2. What each commit changed, and the Zig twins

- **OB111, OB113** (`8c0728fcd`, args.c): `MVM_args_set_dispatch_result_uint` and `MVM_args_set_result_uint`
  box an object result with `autobox_uint`; the exit-handler value of the latter with `MVM_repr_box_uint`.
  OB115 (the num arm) and OB118 (the "from int" text) are not touched, as the proposal says.
- **OB33** (`6a87528d8`, MVMCapture.c): `captureposarg_u` accepts an argument flagged int or uint.
- **OB60** (`4132b9f5a`, inline.c): the two `MVM_realloc` calls of `merge_graph` run only when the new count
  is above 0.
- **OB46** (`7f7bbaea8`, optimize.c): `primspec_is_final`: a P6int type is folded only when
  `MVMP6intREPRData.composed` or `st->type_has_been_used`.
- **OB31** (`3d3e24aaf`, P6opaque.c): `narrow_tracked_attribute` throws the ruled text from
  `MVM_p6opaque_attr_offset_and_arg_type` for a P6int or P6num of a width other than 64.
- **OB32** (`17873bb99`, program.h, labels.h, program.c, spesh/disp.c): `MVMDispOpcodeResultValueUint`
  after `...Num` in the enum and in the label table; `process_recording`'s and `run_dispatch`'s switches,
  the run loop, the dump and the name; the specialiser accepts it and translates it (`box_u` with the HLL's
  int box type for `dispatch_o`, `set` for `_i`/`_u`, `coerce_un`, `coerce_us`).
- **OB23, OB117** (`b65a073ba`, reprconv.c, core_templates.expr, interp.c): `CHECK_CONCRETE(obj, "<op>")`
  as the first statement of the 39 functions; the templates' macro `^throw_if_type_obj` (markcodestatic's
  guard) in 35 templates; `elems` and `existskey` templates call `MVM_repr_elems` and
  `MVM_repr_exists_key` (see 6, unsure); `CHECK_CONC` in the interpreter's `atkey_u`.
- **D9** (`769c141bd`, reprconv.c, emit.dasc): `MVM_repr_box_uint` asks `MVM_intcache_get` for a value below
  15; the lego JIT's fastbox arm uses the cache for `sp_fastbox_u_ic` with `cmp TMP1, 14; ja >1`.
- **OB29** (`5ca80115c`, optimize.c, P6opaque.c/.h): `box_keeps_value` in optimize.c (P6bigint for int and
  uint; P6int, P6num of 64 bits whose width is final; P6opaque through the new
  `MVM_p6opaque_box_keeps_value`, which looks at the box target of the kind: `unbox_int_slot` for int, the
  uint slot or else the int slot for uint, as `set_uint`/`get_uint` do, `unbox_num_slot` for num); strings
  always. `try_eliminate_box_unbox_pair` takes the register kind and walks the users only when it says yes.
- **OB56** (`a4c6e3718`, exceptions.c): `run_handler(..., throw_set_origin)`; the origin walk only when it
  is true.
- **OB63** (`d35bbc898`, emit.dasc, oplist, ops.c): 13 reads in emit.dasc become `MVMuint16 ... lit_ui16`
  (and the fastcreate size read); 57 oplist lines declare the offset/size operands `uint16`; `ops.c`
  regenerated by `tools/update_ops.raku` (run with the Rakudo checkout's `rakudo-m`): only `ops.c` changed;
  the tool also rewrote the untracked `tools/lib/MAST/Ops.rakumod`, which was put back from a copy (not
  committed, as ruled).
- **OB110** (`5faf1b3b6`, pea.c): `attribute_offset_to_reg` takes `MVMuint16`; the callers read `lit_ui16`.

**Zig twins** [read]. No commit edits a Zig twin, and none needed one: the int cache is Zig in both builds
and is called as before; the Zig P6int and P6num REPR data that optimize.c and P6opaque.c now read
(`bits`, `composed`) have the layouts `p6/int.zig` and `p6/num.zig` assert; the Zig P6 family and VMArray
spesh hooks only write offsets and sizes into the operands (`@bitCast` from `u16`, `p6/shared.zig` 501,
`p6/int.zig` 629, `vmarray/spesh.zig` 47-65), and nothing of `src/zig` reads one. The Zig VMArray is now
behind the C check of `MVM_repr_*` (OB23). `MVM_p6opaque_box_keeps_value` needs a twin when P6opaque is
ported (the next campaign).

## 3. Unit tests

**[ran]** `pb-evidence-raw/task7/unit.sh kb-spesh-raw/fix/unit` at `5faf1b3b6`:

| selection | exit | tests | repr-test | shim-test |
|---|---|---|---|---|
| test-default | 0 | 358/370 passed (12 skipped) | 180/180 | 13/13 |
| test-vmarray (`-Dzig-reprs=VMArray`) | 0 | 358/370 (12 skipped) | 180/180 | 13/13 |
| test-none (`-Dzig-reprs=false`) | 0 | 358/370 (12 skipped) | 180/180 | 13/13 |

`zig fmt --check` exit 0. repr-test had 176 tests at `bcf8e4a22`; 4 new here (`reprconv_test.zig` 3,
`p6opaque_test.zig` 1), and 4 rows added to an existing test of `p6opaque_test.zig`.

**The "before"** **[ran]** (`fix/unit-before.sh`, `fix/unit-dev/before-none.log`): an export of `01e2f2f7a`
(the C of `bcf8e4a22`) with the new test files copied in (the `box_keeps_value` test cut, since its function
does not exist before), `zig build unit-test -Dzig-reprs=false`: repr-test 176 pass, 3 fail: the offset
test (row 9, OB31), "refuse a type object" (atpos_i, OB23), "box_uint shares" (value 0, D9). The new
"at_pos_o and at_key_o" control passed. A development run in the working tree with every fix
(`fix/unit-dev/after-default-dev.log`, default selection): repr-test 180/180.

## 4. OB56

**[ran]** `kb-spesh-raw/ob56/run-ob56.sh` (Rakudo's `t/02-rakudo/26-channel-closed-promise-race.t`, 10 runs
each) into `kb-spesh-raw/fix/ob56/` (`runs.tsv`, one output per run):

| prefix | runs | exit 0 | other exits | last test line | sanitizer summary |
|---|---|---|---|---|---|
| `kbs-d4` (before, Debug) | 10 | 0 | 10 x 139 | - | - |
| `kbj-d4` (after, Debug) | 10 | 10 | 0 | `ok 10 - ...` every run | - |
| `kbj-a4` (after, AddressSanitizer, runner of `kba-zz`) | 10 | 0 | 10 x 1 | `ok 10 - ...` every run | a leak, every run: 44 to 142 blocks (1,760 to 5,680 bytes) |

On `kbj-a4` no run faulted (no SEGV, no use after free); all ten tests pass in every run; the exit status 1
comes from LeakSanitizer only. Each report is one stack: `MVMFrameExtra` blocks allocated by
`MVM_frame_extra` from `run_handler`'s walk (`exceptions.c` 408), the walk that now runs only on the throw
that sets the origin, called from `MVM_exception_throwobj` on a worker thread (`start_thread`). For
comparison, the earlier runs on the unfixed AddressSanitizer build (`kb-spesh-raw/ob56/runs/runs.tsv`,
`kb5-a4`): 4 of 5 runs SEGV in `run_handler`; the one that did not leaked 2,326 blocks from the same walk.
This is OB181 (section 6.4); the Debug build shows no symptom.

## 5. The rows, in numbers

**[ran]** `fix/compare-rows.txt` (`compare-rows.py before after`):

| file | rows | same | changed |
|---|---|---|---|
| KB5 nqp (`kb5/summary.tsv`, c4 and zz) | 200 | 110 | 90 |
| KB5 Raku (`kb5/summary-raku.tsv`) | 36 | 18 | 18 |
| KB5 nqp, AddressSanitizer (`kb5-asan/summary.tsv`, a4) | 100 | 55 | 45 |
| KB5 Raku, AddressSanitizer | 18 | 9 | 9 |
| KB3 nqp (`kb3/summary.tsv`) | 258 | 254 | 4 |
| KB3 Raku | 26 | 24 | 2 |

Every changed row is one of section 1's, and every one changed toward the interpreter's result (or, for
OB31, the ruled refusal). After: the only non-zero exits of the KB5 rows are `ob31`'s (the refusal), on
c4, zz and a4; the AddressSanitizer outputs hold no sanitizer report (before: 27 lines of reports in the
nqp rows, 16 in the Raku rows); KB3's non-zero exits are the 8,188- and 8,200-attribute rows refused by
compose (65,528 bytes), as before. Changed KB3 rows: `big-4200` (nqp, Raku) and `big-8187` (nqp), spesh,
c4 and zz.

The Raku rows ran with `fix/run-raku.sh`, a copy of `ob-repro/KB5-spesh/run-raku.sh` whose runner reads a
private copy of NativeCall in the work directory (`-I<work>/lib`), so that no precompilation lands in the
Rakudo checkout's `lib/.precomp` (the original passes `-I<rakudo>/lib`).

## 6. Notes

### 6.1 What changed for Raku code

- A NativeCall sub returning an unsigned type (the rows: `--> ulong`, `ulonglong`, `uint64`) gives its
  value in a scalar, where values of 2**63 and more were negative (OB111). `sub f(--> uint)` returning a
  native uint into a scalar gives the unsigned value in the interpreter too (OB113; specialised code already
  did).
- Classes whose objects are 32,768 bytes or more (about 4,100 object attributes and up) work with the JIT:
  before they crashed or read another object once hot (OB63, OB110).
- Two reads of a small value (0 to 14) from a `my uint @` give one object (`.WHERE`, `=:=` on the values),
  as for `my int @` (D9).
- `use nqp` code only: box/unbox pairs into narrow native types keep the interpreter's value (OB29);
  `nqp::objprimspec` of a P6int type composed after specialisation (OB46); `captureposarg_u` (OB33);
  dispatchers tracking narrow attributes are refused (OB31) and uint value outcomes work (OB32); the raw
  positional/associative ops on a type object throw in JIT code as in the interpreter (OB23, OB117).
- A backtrace of an exception first thrown to a GOTO handler and later rethrown on the same thread stops at
  the origin frame once that frame has exited (OB56's ruled loss); nothing in Rakudo makes that pattern
  [read, the proposal's section 2.8].

### 6.2 Deviations from the proposal, and unsure points

- **The `elems` and `existskey` templates** (OB23): the proposal puts markcodestatic's guard before every
  templated call. These two templates return a value (`call`, not `callv`); a guard there needs the
  expression language's value sequence `do`, which only `unsafe.expr` uses ("hasn't been tested
  sufficiently"). They now call `MVM_repr_elems` and `MVM_repr_exists_key`, which check, as `existspos`
  already calls `MVM_repr_exists_pos`: one more call level in the expression JIT for these two ops
  (the lego JIT is unchanged). The `expr` rows of both pass. E3's `cost-repr-ops.nqp` measures it if it
  covers them.
- **OB29's rule for P6int and P6num** asks, besides 64 bits, that the width be final (composed or used), for
  the same reason as OB46: a box type not yet composed may still be composed narrower. For P6opaque it
  trusts the composed layout of the box target. Not asked by the proposal; it can only keep a pair that
  was removed before, never remove one more.
- **OB32 in an object, num or str context, and 2**63 or more**: not observed. The row gives 5. From nqp,
  a `BOOTInt` box holds the same bits either way, and the native-typed results in a probe written for it
  came out as nqp's object path (the probe was dropped, not kept). The translation of the new opcode for
  `dispatch_o`/`_n`/`_s` (`box_u`, `coerce_un`, `coerce_us`) is [read]; the row (`nqp::dispatch` into an object, 5) ran
  only the object case.
- **OB60**: no run (valgrind is the evidence job's, in podman).
- **OB56's remaining leak** (OB181): the fix's comment says the origin-setting throw runs on the thread
  that runs the whole chain while every frame is live. The leaked `MVMFrameExtra` blocks come from that walk
  on worker threads, so either an `extra` stored by the walk is later lost on some path (for example a frame
  whose `extra` is kept at return because `caller_deopt_idx` or `caller_jit_position` is set,
  `callstack.c` 607-616, and is then dropped with its record), or the chain does reach frames another
  thread uses (an awaited continuation resumed elsewhere). Not looked into; the comment may claim too
  much.
- **OB56**: the instrumented counts of E2 (walks on a throw that did not set the origin, frames walked
  while another thread left them) are not run here (the evidence job's, on an export).
- **OB23's callers**: a C caller that passes a type object now gets an op's text (`elems requires a
  concrete object ...`); `MVM_repr_populate_indices_array` (used by `setdimensions` and the multidim ops)
  calls `MVM_repr_elems` and `MVM_repr_at_pos_i` on the dimensions list, so a type object there now names
  `elems` [read].
- **`tools/update_ops.raku`**: the regenerated `ops.c` differs from the one before only in the 57
  operand-flag lines of the 57 ops (`git show d35bbc898 -- src/core/ops.c`).
- `kbj-dev` was built from the uncommitted tree; the intermediate commits were not built one by one (each
  was staged from the tested tree; the files a commit shares with another were staged hunk by hunk).

### 6.3 Register notes (for the controller; the register is not edited here)

- OB23, OB29, OB31, OB32, OB33, OB46, OB56, OB60, OB63, OB110, OB111, OB113, OB117, D9: fixed (commits in
  section 1). OB60's evidence is the valgrind run still to come.
- OB114: recorded for the next campaign (Q9); not touched.
- OB115, OB116, OB118: not touched, as the proposal says.
- OB56: fixed for the fault (0 of 10 on the Debug build, 10 of 10 before; no fault on the AddressSanitizer
  build); the leak of the walk remains (OB181).
- OB63: KB3's `big-8187` row (an object at the 65,528-byte limit) is now right with the JIT too.

### 6.4 New entries (from OB180)

- **OB180 (candidate). `sub f(--> uint) { <an Int of 2**63 or more> }` taken into a scalar gives a
  negative value.** **[ran]** on `kbj-zz` with `MVM_SPESH_DISABLE=1` (by hand, not kept):
  `sub lit(--> uint) { 18446744073709551615 }` gives 18446744073709551615 into a `my uint` and -1 into a
  scalar; so does a sub returning a `my Int` variable holding that value. The review's probe
  `ob111-sibling-return-u.raku` shows the same in its "literal" case, before and after OB113's fix, both
  settings (`fix/probes-*.txt`). The value returned from a native `my uint` variable is right after OB113.
  Where the sign comes from (Rakudo's code for a `--> uint` return of an object, or a MoarVM unbox) was not
  looked into. Reach: plain Raku.
- **OB181 (candidate). With OB56's fix, the AddressSanitizer build still exits 1 on the channel race test:
  `MVMFrameExtra` blocks allocated by `run_handler`'s origin walk leak.** **[ran]** section 4: 10 of 10 runs
  on `kbj-a4`, 44 to 142 blocks per run, one stack (`MVM_frame_extra` <- `run_handler` 408 <-
  `MVM_exception_throwobj` 822 <- `MVM_interp_run` <- `start_thread`); every test passes, no fault. Before the
  fix the same walk leaked 2,326 blocks in the one run of five that did not fault. Cause not looked into
  (section 6.2). Reach: Raku with threads throwing (Rakudo's `t/02-rakudo/26-channel-closed-promise-race.t`);
  a leak of 40 bytes per block, seen only under LeakSanitizer.

## 7. Suites

**[ran]** `pb-maketest-driver.sh kb-spesh-raw/fix/suites nqp:kbj-zz rakudo:kbj-zz` (the probes show
`kbj-zz`'s `libmoar.so` mapped):

| suite | exit | files, tests | result |
|---|---|---|---|
| nqp (CI's prove command), `kbj-zz` | 0 | 150 files, 13,746 tests | PASS (3 files skipped: `t/hll/02-modules.t`, `03-exports.t`, `04-import.t`) |
| Rakudo `make test`, `kbj-zz` | 2 | 600 files, 11,182 tests | FAIL: only `t/04-nativecall/02-simple-args.t` tests 17-18 (OB15a, the known one); TODO passed 71-72 in `xx-fixed-in-rakuast.rakutest` |

The `after.sh` step for the suites did not run (the driver has no execute bit; exit 126); it was run by hand
with `sh` afterwards. `rakudo/lib/.precomp` holds 67 files before and after; none was written by the OB56 runs (checked after
them); one `.repo-id` file of 40 bytes was rewritten at 12:23:54, during Rakudo's `make test`.

## 8. Runs for the evidence job

- **Rows**: `kb-spesh-raw/fix/rows.sh <abs-out> <c4> <zz> <a4>` on the evidence prefixes (KB5 nqp and Raku
  rows, ordinary and AddressSanitizer with the runners of `kba-zz`, then KB3's `run.sh` and `run-raku.sh`),
  compared with `kb-spesh-raw/fix/compare-rows.py <before> <after>`; the probes with
  `kb-spesh-raw/fix/probes.sh <abs-file> <prefix>...`. The default build's AddressSanitizer pair (`-az`) was
  not run here.
- **OB56 (E2)**: `kb-spesh-raw/ob56/run-ob56.sh <out> 10 <d4>`; the same on `<a4>` and an `-az` with
  `<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m` as fourth argument; the instrumented export
  (`kb-spesh-raw/ob56/build-export.sh` with `ob56-instrument.py` adapted to the new `run_handler`, plus the
  proposal's counter (1)), then `run-ob56.sh` and `review/ob56-await-migrates.raku`.
- **Cost (E3)**: `kb-spesh-raw/evidence-cost.sh kbs-c4 <fixed c4> <abs-out>/cost-c4.txt` and the same for
  `kbs-zz`/`<fixed zz>` (`kbs-*` are the C just before this task; the script's head names `kb5-c4`/`kb5-zz`, built at
  `240095695`, whose `src/` differs from `bcf8e4a22` in 36 files: earlier tasks' fixes).
- **OB60**: valgrind (in podman, `kb-valgrind-raw/kbv-*.sh`) on KB2's specialiser-on rows with the
  `merge_graph-realloc-of-zero-bytes` entry removed from `kb-valgrind-raw/kbv.supp`.
- **Differentials and the spectest**: nqp's and Rakudo's `make test` on the fixed `-c4` and `-d4` (`-zz` was
  run here, section 7), the spectest with the latest roast on `-c4`, `-zz`, `-d4`, as in earlier tasks.
- The unit tests in the safe build (`zig build unit-test -Doptimize=safe -Dstrip=false`).

## 9. Files

- MoarVM: `src/core/args.c`, `src/6model/reprs/MVMCapture.c`, `src/spesh/inline.c`, `src/spesh/optimize.c`,
  `src/6model/reprs/P6opaque.c`, `src/6model/reprs/P6opaque.h`, `src/disp/program.h`, `src/disp/labels.h`,
  `src/disp/program.c`, `src/spesh/disp.c`, `src/6model/reprconv.c`, `src/jit/core_templates.expr`,
  `src/core/interp.c`, `src/jit/x64/emit.dasc`, `src/core/exceptions.c`, `src/core/oplist`,
  `src/core/ops.c`, `src/spesh/pea.c`, `src/zig/6model/repr_test.zig`,
  `src/zig/6model/test/reprconv_test.zig` (new), `src/zig/6model/test/p6opaque_test.zig`.
- traces: this file; `kb-spesh-raw/fix/` (`rows.sh`, `run-raku.sh`, `probes.sh`, `compare-rows.py`,
  `compare-rows.txt`, `unit-before.sh`, `after.sh`, `before/`, `after/`, `probes-before.txt`,
  `probes-after.txt`, `unit/`, `unit-dev/`, `ob56/`, `suites/`).


## After the review (2026-12-09)

The review "Task 5, the fix, reviewed 2026-12-09" (`kb-reviews.md`), I1: OB56's fix still let two threads
throwing one exception object for the first time at once both set `origin` (no atomic) and both walk from
`body.origin` read again in `run_handler`, so one walked the other's chain, and two `MVM_frame_extra` calls on
one frame each allocated a block: OB181's leak. Fixed within Q1 (b) by `3b7c7aca3` (exceptions.c only).
Outputs: `kb-spesh-raw/followup/`.

- `run_handler` takes `MVMFrame *walk_from` in place of the flag and walks from it, never from
  `body.origin`. `MVM_exception_throwobj` sets the origin with `MVM_trycas(&ex->body.origin, NULL,
  cur_frame)` after the write barrier (`MVM_gc_write_barrier`, as `MVM_ASSIGN_REF` does, first); only when
  its swap wins does it set `throw_address` and pass its own `tc->cur_frame`. `MVM_exception_throw_adhoc_free_va`
  passes the origin of the exception it made (its current frame, or NULL); `throwcat` and `throwpayload`
  pass NULL. A rethrow passes NULL. The frame passed is not NULL only with an `ex_obj`, so `run_handler`
  allocates nothing (nothing moves) before the walk; the comment says so. The code comment that the throw
  "runs on the thread that runs the whole chain" now says that it holds because of the swap. A throw that
  loses the swap has run a barrier for a store it did not make: at most the exception sits in the
  remembered set once more.
- **OB181** **[ran]** (`ob-repro/KB5-spesh/review-fix/run-ob181-parts.sh`, LeakSanitizer on, the
  runner of `kba-zz`): `ob181-parts.raku fail-receive` on `kbj-a4` (before): exit 1 in 5 of 5 runs, 24 to 55
  blocks (960 to 2,200 bytes) (`followup/ob181-fail-receive-before.txt`); on `kbf-a4` (after): exit 0, "done
  fail-receive", 0 leak records, in 10 of 10 runs, and `fail-receive-1` once, clean
  (`followup/ob181-fail-receive-after.txt`).
- **OB56** **[ran]** (`kb-spesh-raw/ob56/run-ob56.sh`, `followup/ob56/runs.tsv`): `kbf-d4` (Debug) 10 of 10
  exit 0, `ok 10` each; `kbf-a4` with `kba-zz`'s `rakudo-m` 10 of 10 exit 0, `ok 10` each, no sanitizer report
  in any output, where `kbj-a4` leaked in 10 of 10 (section 4). So section 4's leak and OB181 (sections 6.2,
  6.4: "cause not looked into") have this cause, as the review found (its m4); those paragraphs are not
  rewritten here.
- The unit tests, the nqp suite and the other rows of the wave ran at `3b7c7aca3` and are in `kb-small.md`,
  "Follow-up after the reviews". Not run: Rakudo's suite, roast, valgrind, a test of two threads racing on
  the swap other than the Raku programs above.
- **K21, after the follow-up wave's review (m1, n1)** **[ran]**: the sentence above ("at most the exception
  sits in the remembered set once more") was wrong. Run before the swap, the barrier of an old exception and
  a young frame (`MVM_gc_write_barrier_hit_by`) also set `MVM_CF_REF_FROM_GEN2` on the loser's own frame,
  which the next nursery collection then promoted though nothing old referred to it (harmless: only in the
  race; freed by the next full collection). `b40c6b0e6` runs the barrier only after a won swap (no
  safepoint between the two, so no collection sees the store first) and keeps `MVM_ASSIGN_REF`'s
  `MVM_GC_DEBUG` checks (owner 0, `MVM_ASSERT_NOT_FROMSPACE`) before the swap; the code comment says so.
  Checked: `gcc -fsyntax-only` of exceptions.c with `MVM_GC_DEBUG` 0 and 1; on `kbo-a4` (`kba-zz`'s
  `rakudo-m`) `ob181-parts.raku fail-receive` 5 of 5 exit 0 with 0 leak records, `run-ob56.sh` 3 of 3
  `ok 10`, no sanitizer line; the unit tests and the suites with OB13's fix (`kb-ob13.md` section 10,
  outputs `kb-ob13-raw/fix/`). Not run: a `-Dgc-debug` build of this commit's prefixes beyond the ob13
  exports (`ob13-kbo*` are `-Dgc-debug=1`, so the checks compile there; whether their runs threw through
  `throwobj` was not looked at), a race test of the swap.
