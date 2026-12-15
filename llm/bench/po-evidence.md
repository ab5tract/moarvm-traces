# P6opaque in Zig: the gate (Task 7)

```
Date:      2026-12-15 (CET)
Campaign:  P6opaque in Zig, Task 7 "The gate" (plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md;
           spec traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, sections 4.1-4.3)
MoarVM:    zig-p6opaque at cfff11084 + the held-back line (R11): `git diff --stat` shows build/sources.list
           1 + and nothing else of the library. The library's source is the C reference's, d82d6761b
           (po-interlude.md section 4, fourth run): `git diff --stat d82d6761b cfff11084 -- . ':!traces'` is
           empty; the two commits after it change the traces pointer only.
Sides:     control  -Dzig-reprs=VMArray,P6int,P6num,P6str            (P6opaque in C)
           head     -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque   (P6opaque in Zig)
           the same tree; no default prefix is built before Step 6 (with the held-back line in the tree the
           default makes P6opaque Zig)
Runner:    /tmp/claude-1000/tune-zig-prefix/bin/nqp-m (a link to .superpowers/p6/runner), <rakudo>/rakudo-m;
           nqp aedc16465, Rakudo 96e42c25eb (the checkouts' HEADs, as in po-prefixes.md)
Scripts:   po-raw/evidence/stage.sh (one stage of the gate at a time; master.log), po-raw/oracle-driver.sh,
           po-raw/spectest-driver.sh (PO_SPECTEST_ORDER added for six runs), po-raw/maketest-driver.sh,
           po-raw/unit.sh, po-raw/evidence/valgrind.sh, po-raw/evidence/marker.py, po-raw/cost/
Raw:       po-raw/evidence/<stage>/, po-raw/cost/
```

The gate's rows (spec 4.1) are run one at a time, each written here when it completes. The outcome table
is section 2; the rows' records follow it.

## 1. The prefixes (Step 1)

`stage.sh builds`, 15:41:09-15:48:24 (`po-raw/evidence/builds/`; po-prefixes.md, "Task 7"): the eight prefixes
of the plan, one at a time through `po-raw/build.sh`, each exit 0, each `moar --version`
"2026.11-762-gcfff11084", each boots nqp (`boot.txt`). The library's marker `MVM_zig_repr_ops` read from each
(`exports/marker.txt`): `po-c-base` and `po-c-orcl` have VMArray, P6int, P6num, P6str in Zig and P6opaque in C;
`po-o-base`, `-orcl`, `-safe`, `-dbgh` all five in Zig; `po-f-base` none. So each side is what it is named.

| Prefix | Options | Time | Load before |
|---|---|---|---|
| `po-c-base` | control: `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 50 s | 0.08 |
| `po-c-orcl` | control, `-Dgc-debug=1` | 48 s | 0.60 |
| `po-c-asan` | control, `-Dasan=true` | 109 s | 0.86 |
| `po-o-base` | head: `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 40 s | 1.55 |
| `po-o-orcl` | head, `-Dgc-debug=1` | 41 s | 1.28 |
| `po-o-safe` | head, `-Doptimize=safe -Dstrip=false` | 69 s | 1.30 |
| `po-o-dbgh` | head, `-Ddebug-helpers=true` | 39 s | 1.48 |
| `po-f-base` | `-Dzig-reprs=false` | 38 s | 1.37 |

Beyond the plan's eight, made for single rows and named in them: `po-p-perl` (the Perl `Configure.pl --zig`
build, its row), `po-c-nsml` and `po-o-nsml` (`-Dnursery-size=524288`, the cost row's small nursery), the
sixteen layouts of the cost row, and two prefixes built in the container for valgrind (its row).

## 2. The outcome

(written at the end, Step 5)

## 3. The rows

### 3.1 The export set (spec 3.6)

`stage.sh exports` (`po-raw/evidence/exports/`: one sorted list of `nm -D --defined-only` names per prefix,
`exports.txt`):

| Pair | Result |
|---|---|
| `po-o-base` against `po-c-base` | **equal**, 3050 names each |
| `po-o-orcl` against `po-c-orcl` | equal, 3052 each (the gc-debug builds add `MVM_gc_debug_find_region`, `MVM_gc_debug_log_collection`) |
| `po-o-safe` against `po-c-base` | equal, 3050 |
| `po-f-base` against `po-c-base` | equal, 3050 |
| `po-o-dbgh` against `po-o-base` | `po-o-base` plus `MVM_dump_p6opaque`, nothing less (3051) |
| `po-c-base`, `po-o-base`, `po-o-dbgh`, `po-f-base` against `po-raw/cstr-d82d6761b/` (the last record at this library source) | each equal |

`po-c-asan` has 2476 (an AddressSanitizer build without LTO exports other names: 597 of the base's are not
there, 23 are new); it has no head of its own and is not part of the row. **Pass condition: equal. Pass.**
