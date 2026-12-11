# po prefixes: the runner and the builds of the P6opaque campaign (Task 1)

```
Date:       2026-12-11 (CET)
Plan:       traces/llm/plans/2026-12-11-zig-p6opaque-repr.md, Task 1 Steps 2-3
MoarVM:     branch zig-p6opaque at 0db6c385c ("traces: register after OB141"), the tree clean but for the
            untracked .superpowers/ and tools/lib/MAST/Ops.rakumod (never committed)
Memory:     every build under systemd-run --user --scope -q -p MemoryMax=10G (build.sh)
Where:      <MoarVM>/.superpowers/pb/po-*/; logs and builds.tsv in po-raw/
Script:     po-raw/build.sh (pb-base-raw/build.sh with the record destination changed to po-raw/; sh -n clean)
```

## The runner (Step 2)

| What | Commit | Note |
|---|---|---|
| nqp | `aedc16465` (branch zig-hash-strategies) | `nqp --version` of the installed runner reports `2026.11-19-g0a9a097f8` (the runner was built before the checkout's later commits) |
| rakudo | `96e42c25eb` (branch zig-build-spec) | |
| roast (`<rakudo>/t/spec`) | `9d4a9873c` | detached at origin/master as left by the last campaign, not fetched here (no spectest in this task); its unstaged changes are not this task's |
| runner moar | `2026.11-420-g41a4d2b3d` | `/tmp/claude-1000/tune-zig-prefix` is a symlink to `.superpowers/p6/runner` (`p6-prefixes.md`) |

`/tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)'` and `<rakudo>/rakudo-m -e 'say 42'` both print 42; no
rebuild was needed.

The probes run the runner's `nqp-m` with `LD_LIBRARY_PATH` at a prefix's `lib/` (the runner's RUNPATH gives
way to it). The AddressSanitizer prefix needs an nqp-m linked with the sanitizer's runtime: the one installed
in `.superpowers/pb/kba-zz` (`kb-asan.md`), whose own nqp libraries it uses.

## The builds (Step 3)

One at a time; `PB_BUILD_MAX_LOAD=12` (development builds). `builds.tsv`:

| Prefix | Options | Exit | Time | 1-min load before | `moar --version` |
|---|---|---|---|---|---|
| `po-r-base` | (default) | 0 | 45 s | 0.07 | 2026.11-663-g0db6c385c, JIT |
| `po-r-asan` | `-Dasan=true` | 0 | 108 s | 0.61 | the same |
| `po-r-dbug` | `-Doptimize=debug` | 0 | 7 s | 1.00 | the same |
| `po-f-base` | `-Dzig-reprs=false` | 0 | 38 s | 1.08 | the same |

`po-r-dbug`'s 7 s is the Zig cache: its `libmoar.so` has debug info and is not stripped (checked with `file`).
Each prefix boots nqp (`say(42)`; the ASan one through the `kba-zz` nqp-m).

**Exports of `po-r-base`:** 3047 (`nm -D --defined-only lib/libmoar.so | awk '{print $3}' | sort`, in
`po-raw/exports-po-r-base.txt`).
