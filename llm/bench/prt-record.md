# prt: tending the open upstream pull requests

```
Started:   2026-12-01
Brief:     traces/llm/egm/upstream-pr-tending/concepts_brief.md (the working reference; its stages are used below)
Raw:       traces/llm/bench/prt-raw/ (CI timelines and logs, live PR bodies, the pipeline file, prt-build.sh)
Work dir:  MoarVM/.superpowers/prt-work/ (untracked; src/ = source clones, t/<name>/ = one CI-shaped tree per build)
Upstream:  origin/main 19fc0d8d9 (2026.11-22-g19fc0d8d9), CI 21 of 21 jobs passed (Azure build 2257)
nqp main:  d67f7b447 (2026-11-30), requires MoarVM 2026.11-22-g19fc0d8d9
rakudo:    6dae5d1b6 (2026-11-30), requires nqp 2026.11-14-gd67f7b447
Pushed:    all eight branches (see "Stages 5 and 6")
```

## Stage 0: facts

Numbered as in the brief's "Facts to establish first".

1. **What CI builds.** Azure build 2219 (#2069) has source `refs/pull/2069/merge` at `0d9032ca6`: CI builds the
   merge of the PR into main. It was queued 2026-11-16; its one failed job (`T MVM_gcc_libffi`) is attempt 2, run
   2026-11-24, and its "moar … is too old" message comes from that re-run against the merge commit of 2026-11-16.
   The first attempt's cause is not recorded anywhere that is still readable.
2. **The jobs.** main's `azure-pipelines.yml` (copy in `prt-raw/azure-pipelines-main-19fc0d8d9.yml`) defines 21
   matrix entries: `A_Win_MVM A_Win_MVM_reloc Mac_MVM Mac_MVM_reloc Mac_MVM_no_C11_atomics Lin_MVM Lin_MVM_reloc
   MVM_gcc_njit MVM_gcc MVM_clang_njit MVM_clang MVM_gcc_njit_libffi MVM_gcc_libffi MVM_clang_njit_libffi
   MVM_clang_libffi MVM_gcc_malloc MVM_clang_malloc MVM_gcc_no_c11_atomics MVM_clang_no_c11_atomics MVM_Ub_22_gcc
   MVM_Ub_22_clang`. GitHub shows 23 check runs for a commit (the 21 jobs and two aggregates). The port
   checkout's copy of the file differs from main's (image names), so main's copy is the reference. `pr:` names
   `main` and sets no `autoCancel`. The job timeout is 180 minutes.
3. **Why main was red.** See the signature table below. The three all-red commits (`da8a5b657`, `909e6b57b`,
   `eb4d3dd59`) failed every job at "Build NQP" with nqp's version check: nqp's `main` had already been bumped
   to require a newer MoarVM than the commit under test.
4. **#2072's commit in the stack.** `git patch-id --stable` gives `52ae330e58bd…` for both `a0d745e05` (the
   commit #2073 and #2074 carry) and `eb4d3dd59` (the squash on main). They are the same change, so dropping it
   in the rebase loses nothing.
5. **#2087 against #2085.** #2087 (`fbae51aca`) changed `src/io/procops.c` in `spawn_async_close`,
   `async_spawn_on_exit` and the `spawn_setup_error` label. #2085 changes `MVM_proc_spawn_async`, `get_pipe_fd`,
   `async_read`, `spawn_gc_mark`, `spawn_setup` and a struct. `git merge-tree` merges the two without a textual
   conflict. The semantic check (does #2087 add a path that reads a pipe?) is stage 1 work, not done.
6. **libffi jobs.** Of the 22 builds Azure still lists, the gcc libffi jobs failed for the version check (2244,
   2219 attempt 2) and for a 180-minute hang in "Test Rakudo" on main itself (2214, `MVM_gcc_njit_libffi`).
   No failure specific to libffi is on record.
7. **Approvals and cancellation.** main is a protected branch; the protection settings are not readable
   without admin rights, so whether a push dismisses an approval is unknown until the push to #2080. Whether a
   push cancels a run in progress is unknown; the rule "no push to a branch whose run is unfinished" avoids
   needing the answer.
8. **Live PR state** (2026-12-01; bodies saved in `prt-raw/bodies/pr-N.json`). All twelve are open and
   mergeable. Heads equal the local branches. Drafts: #2073, #2074, #2085, #2086. #2080 is approved. Every PR
   has "maintainers can modify" on, so a maintainer could push to these branches: pushes use
   `--force-with-lease` pinned to the heads below.
9. **What the GC stack changes.** #2071's commit (`415d79228`, carried by #2073 and #2074) changes
   `MVM_gc_enter_from_interrupt`, which runs whenever a thread is interrupted for a collection, in every job.
   The own commits of #2073 (`5847ca7d3`) and #2074 (`aa339d566`) change only `MVM_gc_global_destruction`, whose
   one caller is `src/moar.c:717`, reached under `--full-cleanup` (`src/main.c:310`). CI passes that flag in
   one step: `valgrind --leak-check=full raku --full-cleanup -e ''`, on the 14 ubuntu-24.04 entries.

Also checked: a trial merge (`git merge-tree`) of each of the eight branches into `19fc0d8d9` is clean.
`podman` and `docker` are installed; `valgrind` and `catchsegv` are not. The fork could not be listed over SSH
(no agent in this shell); heads were taken from GitHub's PR records instead.

### Failure signatures in upstream's own CI history

From the 22 builds Azure still lists (`prt-raw/azure-builds-list-2026-12-01.json`, timelines and logs in
`prt-raw/azure/`). These are the control group: none of these runs contains any of the eight branches' changes
except where noted.

| Build | Source | Failed jobs | Step | Signature |
|---|---|---|---|---|
| 2214 | main `3656569fa` (base of the GC branches) | `MVM_clang_malloc`, `MVM_gcc_njit_libffi` | Test Rakudo | job cancelled at the 180-minute limit; `MVM_clang_malloc` last printed `t/02-rakudo/15-gh_1202.t` "Failed test 'all runs completed'", `MVM_gcc_njit_libffi` stopped after `t/10-qast/00-misc.t` |
| 2225 | main `f112c3998` (base of the VMArray branches) | `MVM_clang_malloc` | Test Rakudo | `t/02-rakudo/rakudo-opt-env.t` exited 255, planned 7, ran 0 |
| 2244 | main `2041fa1b6` | `MVM_Ub_22_gcc`, `MVM_Ub_22_clang`, `MVM_gcc_njit_libffi` | Build NQP | version check: found `2026.11-10`, wanted `2026.11-11-g5249be7aa` |
| 2248 | main `7b533e510` | `A_Win_MVM` | Test NQP (Windows) | `t/concurrency/02-lock.t` exited 5 after 7 of 15 tests |
| 2249 | main `429d14f77` | `MVM_Ub_22_gcc`, `MVM_Ub_22_clang`, `MVM_gcc_no_c11_atomics` | Build NQP | version check: found `2026.11-17`, wanted `2026.11-20-geb4d3dd59` |
| 2251, 2252, 2253 | main `da8a5b657`, `909e6b57b`, `eb4d3dd59` | all 21 | Build NQP | version check (2253: found `2026.11-20`, wanted `2026.11-21-gfbae51aca`) |
| 2250 | PR #2088 | all 21 | Checkout script repo | checkout failed in every job |
| 2259 | PR #1967 | 6 (macOS, Windows, `Lin_MVM`) | Build MoarVM | another contributor's PR; compile failure |
| 2219 | PR #2069, attempt 2 | `MVM_gcc_libffi` | Build NQP | version check: found `2026.11-3`, wanted `2026.11-21-gfbae51aca` |

What this says about the classification table (brief, M7):

- The version check fails some or all jobs of a run whenever nqp's `main` is bumped while MoarVM jobs are
  queued or re-run. It is "downstream or base", never from a PR's change.
- main has hung in "Test Rakudo" to the job limit, and has had a Rakudo test file die without output, on
  commits that contain none of the eight changes. A hang or a single dead test file on a PR run is therefore
  not by itself evidence against the PR. For #2073, #2074 and anything carrying #2071's commit it still counts
  as from the change until the same signature is shown on base (brief, B1 item 5).
- Both bases the branches were made from (`3656569fa`, `f112c3998`) had a failed CI run of their own.

## Per-branch record

Heads at start, from GitHub, equal to the local branches. Backup refs in the durable checkout:
`refs/prt-backup/2026-12-01/<branch>`.

| PR | Branch | State at start | Old tip | Old base | Own commits | Carried commits | Terminal state |
|---|---|---|---|---|---|---|---|
| #2069 | gc-mark-spesh-overview-event-root | open | `a27bfbd80` | `3656569fa` | 1 | none | — |
| #2073 | gc-global-destruction-suspend-others | draft | `5847ca7d3` | `3656569fa` | 1 | `415d79228` (#2071), `a0d745e05` (#2072, merged) | — |
| #2074 | gc-global-destruction-wait | draft | `aa339d566` | `3656569fa` | 1 | #2073's three | — |
| #2085 | procops-buf-type | draft | `4bad6ad49` | `f112c3998` | 1 | none | — |
| #2086 | serialization-root-array-var | draft | `830eb45e2` | `f112c3998` | 2 | none | — |
| #2080 | vmarray-buf-bounds | open, approved | `f3ff57945` | `f112c3998` | 3 | none | — |
| #2081 | vmarray-recompose | open | `40b448381` | `f112c3998` | 1 | none | — |
| #2084 | encode-append-offset | open | `bf768a9cb` | `f112c3998` | 2 | none | — |

Read-only: #2071 `gc-park-without-debugserver` `415d79228` (backup ref kept); #2070, #2077, #2082 untouched.

## Stages 1 and 2: the branches as prepared (local, not pushed)

All of this is in the work clone `prt-work/src/MoarVM`, as branches `prt/<branch>`. Nothing in the durable
checkout or on the fork has changed.

**Rebased onto `19fc0d8d9`** (cherry-picks; `git range-diff` shows `=` for every commit, that is, identical
patches):

| PR | New tip | Commits now | Mapping |
|---|---|---|---|
| #2069 | `15554f250` | 1 | `a27bfbd80` → `15554f250` |
| #2073 | `e5cc24e5f` | 2 | `415d79228` (#2071's) → `fc729e19f`; `5847ca7d3` → `e5cc24e5f`; `a0d745e05` dropped (it is `eb4d3dd59` on main, same patch-id) |
| #2074 | `52682bc4e` | 3 | #2073's two, then `aa339d566` → `52682bc4e` |
| #2085 | `012627602` | 1 | `4bad6ad49` → `012627602` |
| #2086 | `b2f75de67` | 2 | `edc33817c` → `da712a118`; `830eb45e2` → `b2f75de67` |

#2085 against #2087, read: #2087 only changes how a bound stdin is closed (through `uv_close` on the owning
handle). It adds no path that reads a pipe and no config key, so #2085's key list (`merge_bytes`,
`stdout_bytes`, `stderr_bytes`, `pty`) still covers every reader. On current main the callers still pass
`buf_type`: rakudo `src/core.c/Proc/Async.rakumod:465`, nqp `src/core/testing.nqp:106` and
`t/nqp/111-spawnprocasync.t:54`. Not yet run.

**Amended, on their existing bases** (no rebase; `prt-merge/<branch>` is a local stand-in for the merge with
main that CI builds, never pushed):

| PR | New tip | Change | Check |
|---|---|---|---|
| #2080 | `c5ae2e338` | two commits added after `f3ff57945`: `3f018633e` "Grow VMArray write_buf by the elements a write covers", `c5ae2e338` "Name the num kinds in the VMArray read_buf and write_buf refusal" | the three approved commits are untouched (same SHAs); the two new commits together have the patch-id of the port's `48fd69052` |
| #2081 | `0cb423a59` | the one commit amended: `<anon>` for a type without a debug name, and one sentence added to the message | tree change equals the port's `02289298c` by patch-id. The message was reflowed and given a second co-author trailer after the builds (`d531eb970` → `0cb423a59`, same tree, so the build results stand) |
| #2084 | `aa5bd54fd` | one commit added after `bf768a9cb`: "Do not leak nqp::encode's buffer when growing the target throws" | patch-id equals the port's `2c7d1dfb9`. Not to be pushed until its cost is measured and the author decides |

The new commit messages were rewritten for upstream readers: no bug ids, no reference to the port's records,
and no claim that the spare bytes of a grown last element are zero (that holds on every growth path only with
a later fix that is not upstream).

A mistake caught here: the first attempt at #2080's commits used `git commit -a` in a clone whose submodules
were checked out at main's revisions, which put a `3rdparty/mimalloc` pointer change into the commit. Those
commits were discarded; the commits above stage one named file each and were checked with `git show --stat`.

## Stage 4: the global-destruction experiment (brief, B1)

Question: does upstream C, with or without #2073 and #2074, crash in global destruction the way the port
does in about 2 % of its stress runs (OB13)?

Method: `prt-raw/prt-cleanup.sh` runs the port's `blocked.nqp` (a background thread that sleeps and
allocates while the main thread returns) under `moar --full-cleanup`, 300 times per tree; a run is clean when
it exits 0 after printing `main returning`. Four layers, each built with `Configure.pl --cc=gcc --debug=3`:
main, main plus #2071's commit, #2073, #2074. Two settings: the default build with the plain program, and a
"stress" build (512 KiB nursery, `MVM_GC_DEBUG 1`, set by editing the two headers in the test tree, since
upstream defines both without `#ifndef`) with the port's longer loops. The four trees of one setting ran in
parallel. Per-run exit codes are in each tree's `logs/cleanup-*.tsv`.

| Layer | Default build, plain program | Stress build, stress program |
|---|---|---|
| main `19fc0d8d9` | 129 of 300 clean; 171 segfaults | 0 of 300 clean; 231 segfaults, 69 panics |
| main + #2071's commit `fc729e19f` | 113 of 300 clean; 187 segfaults | 0 of 300 clean; 234 segfaults, 66 panics |
| #2073 `e5cc24e5f` | 300 of 300 clean | 300 of 300 clean |
| #2074 `52682bc4e` | 300 of 300 clean | 300 of 300 clean |

Every failing run printed `main returning` first, so each failure is in global destruction. The panic is
`MoarVM panic: Collectable 0x… in a gen2 freelist accessed` (a `MVM_GC_DEBUG` check); the rest are segfaults.
No run hung (no exit code 124).

Reading:

- Upstream main fails this program in more than half of its runs on a default build and in every run on a
  stress build. That is the defect #2073 fixes, and it is on main today.
- #2071's commit alone neither fixes it nor makes it worse.
- With #2073, and with #2074 on top, no run failed: 0 of 300 in each of four cells. For one cell that
  excludes a failure rate of 1 % or more at 95 % confidence, on this machine, for this program. It does not
  show the rate is zero.
- The port's 2 % segfault is therefore not shown on upstream C with these two PRs. The port's own crash
  stays open (OB13); nothing here says where it comes from.
- The outcome in the brief's terms: "main alone crashes", with the addition that the PR trees do not. The
  descriptions of #2073 and #2074 can state these counts.

### Extension: the other compilers and the other two programs

`blocked.nqp`, default build, 300 runs, other configurations:

| Tree | Clean |
|---|---|
| main, clang | 120 of 300 (180 segfaults) |
| main, gcc `--no-c11-atomics` | 112 of 300 (188 segfaults) |
| main, gcc `--no-mimalloc` | 239 of 300 (61 segfaults) |
| #2073, clang | 300 of 300 |
| #2074, clang | 300 of 300 |
| #2074, gcc `--no-c11-atomics` | 300 of 300 |
| #2074, gcc `--no-mimalloc` | 300 of 300 |

`running.nqp` (a background thread that allocates without pause) and `three.nqp` (three such threads), 150
runs per cell unless noted. "abort" is exit 134, "segfault" 139, "panic" exit 1, "hang" the timeout:

| Layer | running, default | three, default | running, stress | three, stress |
|---|---|---|---|---|
| main | 0 clean (141 abort, 9 segfault) | 0 clean (137 abort, 13 segfault) | 0 clean (150 panic) | 0 clean (150 panic) |
| main + #2071's commit | 0 clean (142 abort, 8 segfault) | 0 clean (142 abort, 8 segfault) | 0 clean (149 panic, 1 hang) | 0 clean (148 panic, 2 segfault) |
| #2073 | 145 clean (5 abort) | 33 clean (110 abort, 7 segfault) | 4 clean of 62 (58 hang); stopped there | 1 clean of 30 (26 hang, 2 segfault, 1 panic), 10-second limit |
| #2074 | 150 clean | 150 clean | 150 clean | 150 clean |

Reading:

- #2074 is clean in every cell of the whole experiment: 9 cells, 2,100 runs, no failure.
- #2073 alone fixes the program whose thread is blocked, and is better than main but not clean when the
  other threads are running. Its live description says so already, with its own counts on the same three
  programs (17/20, 20/20, 4/20 without the wait; 20/20 three times with #2074) and the sentence "this change
  is necessary but not sufficient at release timing; the follow-up closes the gap". The counts here agree.
- New here: on the stress build #2073 alone mostly **hangs** where main panics. One hang under gdb
  (`prt-raw/gdb-hang-2073-running-stress.txt`): the background thread is in `MVM_gc_enter_from_allocator`
  (`src/gc/orchestrate.c:595`), having started a collection of its own, and waits on `cond_gc_start` for the
  main thread to join it; the main thread is past global destruction, in `MVM_vm_destroy_instance`
  (`src/moar.c:735`), inside `uv_cond_destroy(&instance->cond_gc_start)`, which does not return while a
  thread waits on that condition variable. This is the case the description names as not done in #2073 ("a
  thread that is mid-collection at that moment is not suspended", "does not wait for acknowledgement"); the
  description speaks of aborts, not of a hang.
- The fix for it exists and is #2074. Nothing needs to change inside #2073's own commit. What follows for
  the hand-off: #2073 should not be merged without #2074, and one sentence about the hang could be added to
  #2073's description (a statement about a failure, so its text goes to the author).
- CI cannot see any of this: its one `--full-cleanup` run has no other thread.

The first run of the stress `running` cell for #2073 stalled the experiment for about an hour (58 runs at 60
seconds each) before it was noticed and stopped by process id; the partial results are
`prt-raw/gcx-2073-running-stress-partial.tsv`. `prt-cleanup.sh` now takes `PRT_RUN_TIMEOUT`.

Not covered: macOS and Windows.

## Stage 2 checks: what each amendment changes

Two extra trees isolate the amendments: `p2080-gcc` and `p2084-gcc` are the un-amended PR branches merged
into main (`62e67b549`, `797ca3d87`), built like the amended `b2080-gcc` and `b2084-gcc`. Outputs are in
`prt-work/repro-out/` (untracked). The programs are the earlier campaigns' (`cfix-repro/`, `ob-repro/`).

**#2080** (un-amended against amended):

- `OB8-write-buf-growth.nqp` and `OB8-write-uint64.raku`: the element counts after a growing write change as
  the new commit message says. `buf16.new(1,2,3).write-uint64(1, 1)` leaves 5 elements where it left 9; an
  8-byte `writeint` into an empty int64 array leaves 1 where it left 8; `buf32.new(1).write-uint16(1, …)`
  leaves 2 where it left 3.
- `B-buf-grid.nqp` (4,401 cases): 474 lines differ. `prt-raw/grid-check-growth.py` checks every one against
  the new rule (grow to offset + ceil(size / element size)): 249 writes that grow and end with fewer
  elements, each a prefix of the old result whose extra elements were zero; 225 refused allocations whose
  element count in the message is smaller; 3,927 lines identical; 0 violations.
- The "Unable to allocate an array of N elements" numbers change in `B2-buf-offset-before-storage.nqp`,
  `B2-buf-offset-wrap.nqp` and `.raku` (for example 2305843009213693961 becomes 2305843009213693954). The
  PR description quotes such numbers, so it must be updated.
- The message commit changes "requires an integer type" to "requires an integer or num type" in
  `OB16-num-buf-message.nqp` and the three `B3-*` programs, and nothing else.
- #2080's own claims still hold on today's main: the original checker (`cfix-B-raw/grid-check.py`), main
  against the un-amended merge, reports 0 violations (366 reads now refused, 180 writes that now grow).

**#2081**: `OB12-anon-recompose.nqp` on the amended tree prints
`MVMArray: Type <anon> is already composed with another element kind` for a type without a debug name, and
the named control prints its name. `R-recompose-matrix.nqp` and `R1-recompose-object-type.nqp` show the PR's
own refusals against main, as before.

**#2084**: the added commit changes no output. `E1-encode-append-offset.nqp`, `E2-encode-append-rounding.nqp`,
`E-encode-state.nqp` (260 lines) and `E-fresh-partial.raku` are identical between the un-amended and the
amended tree. It has no reproducer of its own (the leak needs a resize that throws).

**The cost of #2084's added commit** (the open owner decision 6 of `ob-fixes.md`). A full rebuild of nqp
(`make clean; make` in the tree's nqp directory, all stages) under `perf stat -e instructions:u`, five rounds,
the two trees alternating (`prt-work/ob10-cost/perf.tsv`):

| Tree | Instructions, median | Min | Max |
|---|---|---|---|
| un-amended (`p2084-gcc`) | 133,364,687,862 | 133,174,766,149 | 133,647,621,453 |
| amended (`b2084-gcc`) | 133,176,040,747 | 132,496,041,244 | 133,370,964,497 |

The amended tree's median is 0.14 % lower, and the two ranges overlap; the spread within one tree is about
0.35 %. So no cost shows at this level: if there is one, it is below what a whole nqp build can resolve.
Wall times were taken while other builds ran and are not used. Not measured: a Rakudo build, and a count of
how often the append branch runs.

## Stage 3 checks: the rebased branches' own reproducers

- **#2085** on the new base (`b2085-gcc-njit-libffi` against `main-gcc-njit-libffi`):
  `O1-procasync-buf-type.nqp` now dies at the spawn with `spawnprocasync buf_type must be an array of uint8
  or int8`, where main reads 100 elements of garbage. `O-buf-type-cases.nqp`, all six modes: `valid` and
  `noread` are identical to main; `missing` and `pty-missing` refuse the spawn (`buf_type must be an array`)
  where main dies with "exception in event loop thread treated as oops: Cannot create an instance of null
  type"; `rebind` reads 48 … 10 where main reads garbage; `late` reports `buf_type was not given when the
  process was spawned` through the error callback. Every mode matches the "after" column of `cfix-O.md`, so
  upstream's #2087 did not change what the fix does. One run per mode; `late` is a race by design.
- **#2086** has no reproducer (found by reading, `cfix-D.md`); `D1-read-array-var-root.nqp` prints the same
  two lines on main and on the branch.
- **#2069** has no reproducer in the records.

## Stage 3 checks: AddressSanitizer

Trees built with `--asan --no-mimalloc --cc=gcc --debug=3` through the nqp step, `ASAN_OPTIONS=detect_leaks=0`
(outputs in `prt-work/repro-out/asan/`):

| Tree | Programs | Sanitizer reports |
|---|---|---|
| un-amended and amended #2080 | `B-buf-grid.nqp`, the six `B1`/`B2`/`B3` nqp programs, `OB8-write-buf-growth.nqp`, `OB16-num-buf-message.nqp` (18 runs) | 0 |
| un-amended and amended #2084 | `E1`, `E2`, `E-encode-state.nqp` | 0 |
| amended #2081 | `OB12-anon-recompose.nqp`, `R-recompose-matrix.nqp`, `R1-recompose-object-type.nqp` | 0 |
| rebased #2085 | `O-buf-type-cases.nqp` in all six modes, `O1-procasync-buf-type.nqp` | 0 |
| rebased #2086 | `D1-read-array-var-root.nqp` | 0 |

The sanitizer was shown to be live on the same day's ASAN build of main: `B1-read-buf-past-storage.nqp`,
`O1-procasync-buf-type.nqp` and `O-buf-type-cases.nqp rebind` each report a heap-buffer-overflow there.
Not run under ASAN: nqp's and Rakudo's test suites, and the Raku-level programs (no ASAN Rakudo was built).

## Stages 5 and 6: pushes

### Canary: #2069

Pre-push reading, 2026-12-01 about 22:00 CET: upstream main still `19fc0d8d9`, 23 of 23 check runs
successful; #2069 open, head `a27bfbd80`, no comments or reviews since the start; nqp `main` still
`d67f7b447`; rakudo `main` has moved to `558dd6f23` (the local checks used `6dae5d1b6`), so CI will build a
Rakudo the local checks did not.

Prediction, written before the push. The change is one identifier in `src/gc/roots.c` (which subscription
type is marked as a root). If it were wrong, the likely signs are a crash or a GC-debug panic in a test that
subscribes to spesh overview events, in several jobs at once and at the same test. A failure in one or two
jobs with a signature from the table of upstream's own history (nqp's version check, a "Test Rakudo" hang to
the time limit, `rakudo-opt-env.t` dying without output, Windows `t/concurrency/02-lock.t`) is not from this
change. A "Build MoarVM" failure cannot come from it: the identifier exists and all local builds compiled.

Push 1 of #2069's budget of three, 2026-12-01T20:49:42Z, reason: rebase (first push). `--force-with-lease`
pinned to `a27bfbd80`; the fork's `gc-mark-spesh-overview-event-root` went `a27bfbd80` → `15554f250` (tree
`git rev-parse 15554f250^{tree}` in the work clone). GitHub shows the new head and the PR as mergeable.

Description: one dated paragraph added at the top (rebased onto main at `19fc0d8d9`, no change other than the
rebase, old and new commit, what was re-run locally). It says nothing about the earlier CI failure; that
sentence waits for the author. Before, after and diff: `prt-raw/bodies/pr-2069-{before,after}.md`,
`pr-2069.diff`.

**Canary run: Azure build 2260**, source `refs/pull/2069/merge` at `056938268` ("Merge 15554f250… into
19fc0d8d9…"), queued 20:49:55Z, finished 21:39:27Z (50 minutes). Timeline and failed logs:
`prt-raw/azure/timeline-2260.json`, `log-2260-*.txt`. The jobs clone nqp `main` and rakudo `main` at job
start; the script prints no commit ids.

19 of 21 jobs passed, among them `MVM_gcc_libffi`, the job that failed on the old head. Two failed:

| Job | Step | Log excerpt | Class (brief, M7) | Evidence | Action |
|---|---|---|---|---|---|
| `Mac_MVM` | Build MoarVM, 63 seconds into the job | `fatal: unable to access 'https://github.com/MoarVM/libatomic_ops/': Recv failure: Connection reset by peer` … `ERROR: Git submodule update with --depth 1 failed` | Infrastructure | a network failure while Configure fetched a submodule, before anything was compiled; the other two macOS jobs passed | one retrigger |
| `A_Win_MVM` | Test NQP (Windows) | `t/concurrency/02-lock.t` "Dubious, test returned 5", planned 15, ran 7; the other 149 files passed | Flake on base | the same job, test file, exit code and test count failed on main's own build 2248 (`7b533e510`, which has none of this change); the job passed in the 7 other retained runs; `A_Win_MVM_reloc` passed here | counts as matched; recorded |

Neither can come from the change (one identifier in the root-marking code): the first failed before
compiling, the second has main's signature. Since one job is not matched to base, #2069 is not yet DONE: it
gets its one retrigger of an unchanged tree, together with the wave.

What the canary showed about the environment: CI builds the merge with main's current tip, so no version-check
failure; a run takes about 50 minutes; and roughly one job in ten failed for reasons outside the change, so
several PRs of the wave should be expected to show a red job.

### The wave

Predictions, written before the push:

- **#2073, #2074** (pair): their own commits run only under `--full-cleanup`; the carried #2071 commit
  changes `MVM_gc_enter_from_interrupt`, which every job runs. If the stack were broken: crashes or hangs in
  threaded tests (`nqp t/concurrency`, Rakudo's tests that start threads or `Proc::Async`) in several jobs
  at once, or the valgrind step failing on the ubuntu-24.04 entries. A segfault, abort, timeout or leak
  failure on these two counts as from the change until the same signature is shown on base; no retrigger.
- **#2085**: if broken, `t/nqp/111-spawnprocasync.t` or Rakudo's `Proc::Async` tests fail in every job.
- **#2086**: if broken, deserialization fails, so every job dies in "Build NQP" or at the first test.
- **#2081**: if broken, composing an array type is refused, so nqp or Rakudo fail to build in every job.
- For all: one or two red jobs with a signature from the tables above are not from the change.

Pre-push reading: upstream main still `19fc0d8d9`; nqp `main` still `d67f7b447`; all six PR heads equal to
their leases; every new commit has the same author and committer identity as the old ones.

One atomic push, 2026-12-01T21:43:25Z, `--force-with-lease` per branch:

| PR | Branch on the fork | Old → new | Push of budget | Reason |
|---|---|---|---|---|
| #2069 | gc-mark-spesh-overview-event-root | `15554f250` → `b119fed1d` | 2 of 3 | retrigger of an unchanged tree (its one allowed), after the macOS network failure |
| #2073 | gc-global-destruction-suspend-others | `5847ca7d3` → `e5cc24e5f` | 1 of 3 | rebase |
| #2074 | gc-global-destruction-wait | `aa339d566` → `52682bc4e` | 1 of 3 | rebase |
| #2085 | procops-buf-type | `4bad6ad49` → `012627602` | 1 of 3 | rebase |
| #2086 | serialization-root-array-var | `830eb45e2` → `b2f75de67` | 1 of 3 | rebase |
| #2081 | vmarray-recompose | `40b448381` → `0cb423a59` | 1 of 3 | amendment folded in (no rebase) |

Descriptions: a dated note at the top of each (what was rebased or amended, the commit mapping, what was
re-run locally); #2069's note now names `b119fed1d`. No note says anything about an earlier or a current CI
failure. Before, after and diff for each: `prt-raw/bodies/pr-N-{before,after}.md`, `pr-N.diff`
(#2069's second edit: `pr-2069-after2.md`, `pr-2069-2.diff`).

Not pushed: #2080 (waits for the author's approval of the comment and the OB16 decision) and #2084 (waits
for the OB10 decision).

### CI results of the wave

All six runs were queued at 21:43:36Z on merges with main `19fc0d8d9`; the last finished at 03:29Z (the pool
ran the 126 jobs a few at a time). Timelines: `prt-raw/azure/timeline-2261.json` … `2266`.

| PR | Build | Merge commit | Jobs | Result |
|---|---|---|---|---|
| #2086 | 2261 | `4306d718b` | 21 of 21 passed | green |
| #2085 | 2262 | `c54741af4` | 21 of 21 passed | green |
| #2073 | 2263 | `c5b10a963` | 21 of 21 passed | green |
| #2069 | 2264 | `cef2778d0` | 21 of 21 passed | green (its retrigger) |
| #2081 | 2266 | `fd613c9ce` | 21 of 21 passed | green |
| #2074 | 2265 | `be0608d7a` | 20 passed, 1 cancelled | `MVM_gcc_malloc` ran into the 180-minute limit in "Test Rakudo" |

No maintainer commented, reviewed, pushed or changed a state on any of the twelve PRs in that time. Upstream
main moved to `fcbdd7ab7` (#2090, the fast_float library again: `Configure.pl`, `src/core/coerce.c`,
`src/strings/parse_num.c`, a new header; green, 23 of 23). It touches no file any of the eight branches
touches, and nqp's `main` is unchanged, so nothing is re-checked for it; the recorded runs stand on the base
they ran against.

**#2074's one red job** (log `prt-raw/azure/log-2265-*.txt`). The job started "Test Rakudo" at 00:39Z; the
last test output is `t/10-qast/00-misc.t … ok` at 00:59Z; then nothing until the cancellation at 03:29Z. Of
Rakudo's 548 test files, 547 appear in the log. The one that never reported is
`t/02-rakudo/main-declarations.t`, which consists of eight `is-run` calls (each starts a child `raku`).

Classification, written before any re-push. Under the rule for #2073 and #2074 a timeout counts as from the
change until the same signature is shown on base.

| Evidence | What it says |
|---|---|
| Main's own build 2214 (`3656569fa`, none of these changes), job `MVM_gcc_njit_libffi` | the same step, the same last line (`t/10-qast/00-misc.t … ok`), cancelled at 180 minutes, 547 of 548 files reported; the missing one is `t/02-rakudo/global-package-var-cross-unit.t`, also built from `is-run`. A second job of that build hung in `t/02-rakudo/15-gh_1202.t`, which also starts child processes |
| Reading the code | #2074's own commit and #2073's change only `MVM_gc_global_destruction`, called from one place, under `--full-cleanup`. The carried #2071 commit adds code only inside the branch taken when a thread's status carries a suspend request, and the issuers of one are the debugserver and global destruction. No file in Rakudo's `t` or `lib` or nqp's `t` mentions `--full-cleanup` or `--debug-port` |
| The sibling | #2073, the same stack without the last commit, passed 21 of 21 in the same wave |
| Local rate (`prt-raw/hang-rate-main-declarations.tsv`) | `main-declarations.t` 300 times on the #2074 tree and 300 times on main, both `--cc=gcc --debug=3 --no-mimalloc`, two at a time per tree: 300 of 300 exit 0 on each, slowest run 2.6 s. So the hang is below 1 % per run here on both, and nothing separates the trees |

Class: flake on base. The signature (one `is-run` test of `t/02-rakudo` never reports, the job runs to the
limit) is in main's history on a commit without the change; the test file differs, which is the weak point
of the match. The changed code is not reached by the test run, by reading. It counts as matched, and since
the failure is classified as not from the change, #2074 gets its one retrigger of an unchanged tree.

What this does not establish: what hangs. Neither CI log shows the stuck process, and the hang did not
occur locally in 600 runs.

Push 2 of #2074's budget of three, 2026-12-02T08:22:06Z, reason: retrigger of an unchanged tree.
`52682bc4e` → `365a52c48` (same tree; its parent is still #2073's tip `e5cc24e5f`, so #2073 was not
re-pushed). The description's note now names `365a52c48` (`prt-raw/bodies/pr-2074-2.diff`). Its run merged
with main's new tip `fcbdd7ab7`: Azure build 2270, merge commit `a6abd445d`, queued 08:22:19Z, finished
09:20:19Z, 21 of 21 jobs passed (`prt-raw/azure/timeline-2270.json`).

### The two amended, held branches: #2080 and #2084

The author's answers, 2026-12-02: OB16 goes into #2080, OB10 goes into #2084, and the re-review comment's
text is approved as written (Text 1 above).

Pre-push reading: upstream main `fcbdd7ab7`, 23 of 23 checks successful, no change to `VMArray.c` or
`src/strings/ops.c` since `19fc0d8d9`; nqp's `main` now requires `2026.11-25-gfcbdd7ab7`, which a merge with
main satisfies; both PR heads as expected; both pushes are fast-forwards and both branches merge with main
without conflict. The local checks ran on merges with `19fc0d8d9`; by the rule adopted for a moved main they
were not repeated.

The description's own two programs were run again before the push: on the un-amended build they print
exactly the "After" blocks the description had; on the amended build the three "Unable to allocate" counts
and the refusal message differ, and the description's blocks were replaced with that output.

One atomic push, 2026-12-02T17:27:18Z, plain (no force):

| PR | Old → new | Push of budget | Reason |
|---|---|---|---|
| #2080 | `f3ff57945` → `c5ae2e338` | 1 of 3 | two commits added (`3f018633e`, `c5ae2e338`) |
| #2084 | `bf768a9cb` → `aa5bd54fd` | 1 of 3 | one commit added |

- #2080's description: an update note at the top, and five places in the body changed (the refusal
  message, the sentence on what a far write asks for, the three allocation counts, the three nqp output
  lines, the grid sentence). `prt-raw/bodies/pr-2080.diff`.
- The approved comment was posted on #2080 at 17:27:23Z, five seconds after the push
  (`prt-raw/bodies/pr-2080-comment.md`; issuecomment-7353321729).
- #2084's description: an update note at the top (what the added commit does, that it changes no result,
  its cost, that it has no reproducer, that it can be dropped). `prt-raw/bodies/pr-2084.diff`.
- Fact 7, now known: the push did not dismiss the approval. #2080 still shows "approved", by lizmat on
  `f3ff57945`. The comment is the only notice she has that the code changed.

CI did not start on either push. GitHub's status page reports an incident that began at 16:26Z, an hour
before the push ("Incident with Webhooks and Actions": webhooks delayed, notifications degraded), so Azure
had not received the push events at 17:32Z: no check runs and no check suites on either head, and no new
build in Azure's list. The notification of the #2080 comment is presumably delayed with them. Waiting for
the events to arrive; if they never do, each branch needs a retrigger push (its second of three), class
infrastructure.

The events arrived by themselves, 47 minutes late (both builds queued at 18:14Z); no retrigger push was
spent. GitHub showed check runs for #2084 at once and for #2080 only later; #2080's build 2273 waited in
Azure's queue behind #2084's and started at 18:52Z.

- **#2084**: build 2272 on `refs/pull/2084/merge` (merge commit `e787cbe24`, PR head `aa5bd54fd`), queued
  18:13:53Z, finished 19:11:43Z. 21 of 21 jobs succeeded (`prt-raw/azure/timeline-2272.json`).
- **#2080**: build 2273 on `refs/pull/2080/merge` (merge commit `48d9d71e9`, PR head `c5ae2e338`), queued
  18:14:17Z, started 18:52:13Z. At 20:05Z 20 of 21 jobs had succeeded and one, `MVM_Ub_22_gcc`, was still
  in its fourth step, "Install libzstd-dev and valgrind", which it entered at 19:34:12Z
  (`prt-raw/azure/timeline-2273-at-2005Z.json`). That step runs before any repository is checked out, and
  takes 16 to 96 seconds in the 32 other runs of it in builds 2270 and 2272. Classification, written before
  any re-push: **infrastructure** (the agent's package installation; no code of the PR, of main, of nqp or
  of Rakudo is on the machine yet). Not re-pushed: the job is still running and may finish or time out by
  itself; the branch has used one of its three pushes.
- **#2080, the end of build 2273**: the job was cancelled at 22:34:22Z, "ran longer than the maximum time
  of 180 minutes", still in that step; the build's result is "failed", 20 of 21 jobs succeeded
  (`prt-raw/azure/timeline-2273.json`). The step's log (`prt-raw/azure/log-2273-487.txt`) shows
  `apt-get update` stalling at 19:34:14Z on `http://azure.archive.ubuntu.com/ubuntu jammy-updates/main
  amd64 Packages` and no further line until the cancellation. The classification stands: infrastructure.
  The other Ubuntu 22 job of the same build, `MVM_Ub_22_clang`, succeeded. By the rules (table M7) the
  branch gets its one retrigger of an unchanged tree.
- **#2080, push 2 of 3**, 2026-12-02T22:37:42Z, reason: retrigger of an unchanged tree (its one allowed).
  `c5ae2e338` → `769301c78`: the tip commit amended with no change (same tree, same message, same author
  date; `git range-diff` shows it equal), force-pushed with the lease pinned to `c5ae2e338`. 23 check runs
  registered within a minute. The approval was not dismissed (still "approved").
  - The description named the tip's hash once; it was replaced by the new one
    (`prt-raw/bodies/pr-2080-live-before-retrigger-hash.md`, `pr-2080-after-retrigger-hash.md`,
    `pr-2080-retrigger-hash.diff`). Nothing else in the description changed.
  - The posted comment (issuecomment-7353321729) still names `c5ae2e338`, which is no longer on the
    branch, and ends "CI is running on the new head". Editing a comment is the author's to approve; not
    done. No sentence about this CI failure was added to the description, for the same reason.
  - CI result: build 2276 on `refs/pull/2080/merge` (merge commit `1af629ae1`, PR head `769301c78`), queued
    22:37:52Z, finished 23:38:37Z. 21 of 21 jobs succeeded, `MVM_Ub_22_gcc` among them
    (`prt-raw/azure/timeline-2276.json`). The PR is open, approved and mergeable.

### Failure sentences and drafts (author, 2026-12-02: "failure sentences approved, mark 2085 and 2086 ready")

- The sentence about the earlier CI failure (Text 2 above) was inserted into the update note of #2069,
  #2073, #2074, #2085 and #2086, before "On the new base". One wording change against the approved text:
  "the previous head" became "the head before the rebase", because #2069 and #2074 have since been pushed
  twice and "previous" would now point at the wrong head. Before, after and diff:
  `prt-raw/bodies/pr-N-live-before-failure-sentence.md`, `pr-N-after-failure-sentence.md`,
  `pr-N-failure-sentence.diff`.
- #2085 and #2086 were marked ready for review at about 17:31Z, each with 23 of 23 checks passing on its
  current head.
- Asked again, and answered "yes to both" the same day:
  - Text 3, the paragraph about the hang without #2074, was added to #2073's description after the
    sentence "So this change is necessary but not sufficient at release timing; the follow-up closes the
    gap."
  - A sentence saying why the branch was pushed a second time was added to the update notes of #2069
    ("… failed in `Mac_MVM` (a network error fetching a submodule) and in `A_Win_MVM`
    (`t/concurrency/02-lock.t`, which also fails on `main`), for reasons outside this change") and #2074
    ("… failed in `MVM_gcc_malloc` for a reason outside this change (a hang in "Test Rakudo" of a kind
    `main`'s own runs show)").
  - Before, after and diff: `prt-raw/bodies/pr-N-live-before-second-note.md`, `pr-N-after-second-note.md`,
    `pr-N-second-note.diff`.

### State of the eight branches, 2026-12-02

| PR | State | Evidence |
|---|---|---|
| #2069 | **DONE**: 21 of 21 on the retrigger (build 2264) | first run 19 of 21, both failures classified (network, flake on base) |
| #2073 | **DONE**: 21 of 21 (build 2263). Marked ready 2026-12-03 | one run; its own change is exercised by CI only in the valgrind step, see the experiment |
| #2085 | **DONE**: 21 of 21 (build 2262). Marked ready 2026-12-02 | includes `MVM_gcc_njit_libffi`, the job that failed before |
| #2086 | **DONE**: 21 of 21 (build 2261). Marked ready 2026-12-02 | includes `MVM_gcc_libffi`, the job that failed before |
| #2081 | **DONE**: 21 of 21 (build 2266) | amended commit |
| #2074 | **DONE**: 21 of 21 on the retrigger (build 2270). Marked ready 2026-12-03 | first run 20 of 21, the failure classified as a flake on base before the re-push |
| #2080 | **DONE**: 21 of 21 on the retrigger (build 2276), head `769301c78` | first run (build 2273) 20 of 21, `MVM_Ub_22_gcc` cancelled after 180 minutes in the agent's `apt-get update` (infrastructure), classified before the re-push; approved before the two added commits; comment posted, its hash updated 2026-12-03 |
| #2084 | **DONE**: 21 of 21 (build 2272), first push | one commit added; the run started 47 minutes late (GitHub webhook incident) |

All eight branches are green as of 2026-12-02T23:38Z. No fix was needed for any CI failure, so no
description changed an assumption. Three branches used their one retrigger (#2069, #2074, #2080); none used
a third push.

The author, 2026-12-03, on the four items then open ("1-4 approved"), all done at 07:56Z:

- The posted comment on #2080 (issuecomment-7353321729) was edited: `c5ae2e338` became `769301c78`,
  nothing else (`prt-raw/bodies/pr-2080-comment-live-before-hash.md`, `pr-2080-comment-after-hash.md`,
  `pr-2080-comment-hash.diff`).
- The sentence about the second push was appended to the last paragraph of #2080's update note: "The
  branch was pushed a second time with an unchanged tree because the first CI run lost `MVM_Ub_22_gcc` for
  a reason outside this change (the agent's package installation stalled until the job timed out)."
  (`pr-2080-live-before-second-note.md`, `pr-2080-after-second-note.md`, `pr-2080-second-note.diff`).
- #2073 and #2074 were marked ready for review, each with 23 of 23 checks passing on its head (`e5cc24e5f`,
  `365a52c48`). No draft is left.
- The traces repository and the port's `zig-hash-engine` were pushed to the fork (plain pushes).

Nothing of this effort is waiting for the author. Open questions of the brief that this effort did not
settle: fork CI (question 9) and OB5 on #2086 (question 10).

## For the author: decisions and texts (nothing here has been posted)

### Decisions

1. **OB16 in #2080?** The message change is its own commit (`c5ae2e338`), so it can be dropped without
   touching the growth commit (`3f018633e`).
2. **OB10 in #2084?** Its commit (`aa5bd54fd`) changes no reproducer output, raises no sanitizer report, and
   shows no cost on a full nqp rebuild (0.14 % fewer instructions at the median, inside a 0.35 % spread).
   It still has no reproducer of its own.
3. **#2073 without #2074.** See the hang above. Suggested: say in #2073 that it should not be merged
   without #2074, and keep both draft until they can go in together (and until #2071, whose commit they
   carry, is merged).
4. **Drafts.** #2073, #2074, #2085 and #2086 are drafts; marking them ready is the author's act, after their
   CI is green.

### Text 1: the re-review comment on #2080 (must be approved before #2080 is pushed)

> @lizmat this PR changed after your approval, so it needs another look.
>
> Two commits were added on top of the three you approved. Those three are untouched (same SHAs; f3ff57945
> is still the third).
>
> - 3f018633e "Grow VMArray write_buf by the elements a write covers". `write_buf`'s offset counts elements
>   and its count counts bytes, but a write that had to grow the array grew it to offset + count elements.
>   It now grows to offset + ceil(count / elem_size). This changes a successful result:
>   `buf16.new(1,2,3).write-uint64(1, 1)` leaves 5 elements where it left 9, and an 8-byte `writeint` into
>   an empty int64 array leaves 1 where it left 8. The elements it no longer adds were zeros.
> - c5ae2e338 "Name the num kinds in the VMArray read_buf and write_buf refusal". Message text only:
>   "requires an integer type" becomes "requires an integer or num type", because num32 and num64 arrays
>   are accepted.
>
> They are here and not in a later PR because the first one changes the growth line this PR rewrites. If you
> would rather review them separately, say so and I will move them to a PR of their own.
>
> The description is updated: the quoted message and the `Unable to allocate an array of N elements`
> numbers changed. CI is running on the new head.

(If OB16 is dropped: "Two commits were" becomes "One commit was", and the second bullet and "the quoted
message and" go.)

### Text 2: the sentence about the earlier CI failure, one per failed PR

For the top note of each description, after the rebase sentence:

- #2069: "CI on the previous head failed in one job, `MVM_gcc_libffi`. Azure no longer has that run's first
  log, so the cause is not known; a later re-run of the job stopped at nqp's version check, because nqp's
  `main` had moved past the merge commit the re-run used."
- #2073: "CI on the previous head failed in `Lin_MVM` and `Mac_MVM`. Azure no longer has those logs, so the
  cause is not known."
- #2074: the same with `Mac_MVM_no_C11_atomics`.
- #2085: the same with `MVM_gcc_njit_libffi`.
- #2086: the same with `MVM_gcc_libffi`.

Each followed by what passed locally on the new base (already in the mechanical note).

### Text 3: an addition to #2073's description

> Added 2026-12-01, on the rebased branches. `blocked.nqp`, 300 runs per build: `main` 129 clean (171
> segfaults); this change 300 clean; with the wait on top 300 clean. On a build with a 512 KiB nursery and
> `MVM_GC_DEBUG 1`, `running.nqp` with longer loops: `main` panics in 150 of 150 runs; this change without
> the wait hangs at exit in 58 of 62 (the background thread has started a collection and waits on
> `cond_gc_start` for the main thread, which is already in `MVM_vm_destroy_instance` destroying that
> condition variable); with the wait on top 150 of 150 are clean. So this PR should not be merged without
> the follow-up.

## Local builds

`prt-raw/prt-build.sh` runs CI's Linux steps (Build MoarVM, Build NQP, Build Rakudo, Test NQP, Test Rakudo) in
a tree laid out as CI's, with nqp and rakudo at the two commits in the header. Results are added here as the
builds finish.

| Tree | MoarVM | Options | Result |
|---|---|---|---|
| main-gcc | `19fc0d8d9` | `--cc=gcc --debug=3` (`MVM_gcc`) | passed: nqp 150 files, 13,746 tests; rakudo 548 files, 9,905 tests (276 s) |
| main-gcc-libffi | `19fc0d8d9` | `--has-libffi --cc=gcc --debug=3` (`MVM_gcc_libffi`) | passed: same counts (274 s) |

| main-gcc-njit-libffi | `19fc0d8d9` | `--has-libffi --no-jit --cc=gcc --debug=3` | passed, same counts |
| main-gcc-noatomics | `19fc0d8d9` | `--cc=gcc --debug=3 --no-c11-atomics` | passed, same counts |
| b2069-gcc-libffi | `15554f250` (#2069 rebased) | `MVM_gcc_libffi`, the job that failed in CI | passed, same counts |
| b2071copy-gcc | `fc729e19f` (main + #2071's commit) | `MVM_gcc` | passed, same counts |
| b2073-gcc | `e5cc24e5f` (#2073 rebased) | `MVM_gcc` (`Lin_MVM`, which failed in CI, differs only in not naming the compiler) | passed, same counts |
| b2074-gcc | `52682bc4e` (#2074 rebased) | `MVM_gcc` | passed, same counts |
| b2074-gcc-noatomics | `52682bc4e` | `--no-c11-atomics`, the Linux analogue of the macOS job that failed in CI | passed, same counts |
| b2085-gcc-njit-libffi | `012627602` (#2085 rebased) | `MVM_gcc_njit_libffi`, the job that failed in CI | passed, same counts |
| b2086-gcc-libffi | `b2f75de67` (#2086 rebased) | `MVM_gcc_libffi`, the job that failed in CI | passed, same counts |
| b2080-gcc | `c4bbc5a51` (merge of amended #2080 into main) | `MVM_gcc` | passed, same counts |
| b2081-gcc | `52fac3149` (merge of amended #2081 into main) | `MVM_gcc` | passed, same counts |
| b2084-gcc | `63cd204fa` (merge of amended #2084 into main) | `MVM_gcc` | passed, same counts |

| main-gcc-njit, main-clang, main-gcc-malloc | `19fc0d8d9` | `MVM_gcc_njit`, `MVM_clang`, `MVM_gcc_malloc` (controls for wave 2) | all passed, same counts |
| b2069-gcc-njit | `15554f250` | `MVM_gcc_njit` | passed, same counts |
| b2073-clang, b2074-clang | `e5cc24e5f`, `52682bc4e` | `MVM_clang` | both passed, same counts |
| b2074-gcc-malloc | `52682bc4e` | `MVM_gcc_malloc` | passed, same counts |
| b2086-gcc-malloc | `b2f75de67` | `MVM_gcc_malloc` | passed, same counts |
| b2085-gcc | `012627602` | `MVM_gcc` | passed, same counts |
| b2080-gcc-njit | `c4bbc5a51` | `MVM_gcc_njit` | passed, same counts |
| u24-main | `19fc0d8d9` | `MVM_gcc`, in the Ubuntu 24.04 container (gcc 13.3.0, glibc 2.39, valgrind 3.22) | passed, same counts; CI's leak step 20 of 20 clean |
| u24-2073 | `e5cc24e5f` | same | passed, same counts; leak step 20 of 20 clean |
| u24-2074 | `52682bc4e` | same | passed, same counts; leak step 20 of 20 clean |
| u24-2084 | `63cd204fa` | same | passed, same counts; leak step 5 of 5 clean |

The leak step is CI's `valgrind --leak-check=full raku --full-cleanup -e ''` followed by the grep for
`in use at exit: 0 bytes in 0 blocks`, run through `prt-raw/prt-container.sh` (image from
`prt-raw/Containerfile.ubuntu2404`). It passes on main too: with an empty program no other thread is running
when the main thread returns, so this step does not reach the defect the experiment above shows.

"Same counts" is nqp 150 files and 13,746 tests, rakudo 548 files and 9,905 tests, `Result: PASS` on both.
Wave 1 ran four trees at a time (rakudo's tests took about 360 s against 275 s alone).

The local base passes, so stage 0's gate is met for these configurations. One run per tree: a failure that
occurs in a few percent of runs would most likely not show here. Host: Manjaro, not CI's
Ubuntu; results are analogues of CI's, not copies. One full chain takes about ten minutes.
