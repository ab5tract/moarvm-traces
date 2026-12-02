**Update, 2026-12-01:** rebased onto `main` at 19fc0d8d9, on top of the rebased #2073. #2072 has merged, so its commit is gone from this branch. The branch now carries three commits: fc729e19f (#2071's, unchanged; 415d79228 before), e5cc24e5f (#2073's, unchanged; 5847ca7d3 before) and 365a52c48, this PR's own and the one to review (aa339d566 before). `git range-diff` reports all three unchanged. CI on the head before the rebase failed in `Mac_MVM_no_C11_atomics`. Azure no longer has those logs, so the cause is not known. Pushed again unchanged on 2026-12-02 to start CI once more: the first run after the rebase failed in `MVM_gcc_malloc` for a reason outside this change (a hang in "Test Rakudo" of a kind `main`'s own runs show). On the new base, nqp's and Rakudo's test suites pass locally on Linux with gcc (also with `--no-c11-atomics` and with `--no-mimalloc`) and with clang, and CI's valgrind step passes 20 times out of 20 in an Ubuntu 24.04 container. The three programs below, run again on the rebased branch with gcc: running.nqp 150 of 150 clean, three.nqp 150 of 150, blocked.nqp 300 of 300; and the same counts on a build with a 512 KiB nursery and `MVM_GC_DEBUG 1`, with longer loops.

Split out of #2064, as asked there.

**Stacked on #2073** (which is itself stacked on #2071 and #2072). This branch carries those commits; only the last commit, "Wait for the other threads to honour the suspend request in global destruction", is new here. It rewrites the loop that #2073 corrects, so it cannot be offered against `main` alone.

After #2073, global destruction asks the other threads to suspend but does not wait. At release timing, a thread that has been asked but has not yet reached a safepoint, or one that was mid-collection and so not asked, keeps running while the heap and then the GC mutexes are freed. One release run of three.nqp under gdb without this commit: a background thread aborts in `uv_mutex_lock` in the spesh log queue's `push` (`send_log`) while the main thread is in `MVM_disp_program_destroy` under `MVM_gc_collect_free_gen2_unmarked`.

Global destruction now repeats passes over the threads list. `mutex_threads` is held only during a pass, never while waiting: a coordinator-elect needs that lock for `signal_all`. Each pass starts by reading `in_gc` under `mutex_gc_orchestrate`, with `mutex_threads` held. A run sets `in_gc` under `mutex_threads` and clears it only after destroying exiting threads' tcs, so while it is clear no tc can go away during the pass; while it is set, the pass only waits. For each other thread with a tc:

- `NONE`: CAS to `INTERRUPT | SUSPEND_REQUEST`; pending.
- `UNABLE`: CAS to `UNABLE | SUSPEND_REQUEST`; settled. It is blocked in C and parks when it unblocks.
- `UNABLE | SUSPEND_REQUEST`, `UNABLE | SUSPENDED`: settled.
- `INTERRUPT | SUSPEND_REQUEST` (asked, not yet at a safepoint), `INTERRUPT`, `STOLEN`, `STOLEN | any` (a run in flight): pending.

The loop stops at the first pass that starts with `in_gc` clear and finds nothing pending. From then on no new run can start: every other thread is parked or blocked with the request set, and the caller is the only thread that could start one. Passes are 1 ms apart, and **the wait is bounded at 2000 passes (about 2 s)**. A thread that never reaches a safepoint (for example spinning in native code) is given up on, and destruction falls back to the previous best-effort behaviour. A code comment says so. The bound covers only the wait for threads to park: the `MVM_gc_mark_thread_unblocked` that follows still waits for a run in flight to finish, as every unblock does, so a collection that never ends is not covered (it would hang the process anyway). The single yield after the old loop is gone.

Release builds (`perl Configure.pl --optimize`), clean exits out of 20 runs of `moar --full-cleanup` under `timeout 60`. The failures are SIGABRT or SIGSEGV with no MoarVM message, and there were no hangs:

| build | running.nqp | blocked.nqp | three.nqp |
|-------|-------------|-------------|-----------|
| main | 0/20 (20 SIGABRT) | 9/20 (11 SIGSEGV) | 0/20 (20 SIGABRT) |
| #2073 (without the wait) | 17/20 (3 SIGABRT) | 20/20 | 4/20 (16 SIGABRT) |
| with this change | 20/20 | 20/20 | 20/20 |

Other verification with the wait:
- A debug `--no-optimize` build: 20/20 clean on all three programs.
- Variants with 20 to 50 times the allocation per iteration: 20/20 clean on release and debug builds.
- The ASAN `--no-mimalloc` build: 20/20 clean with no reports on all three programs.

The Perl build cannot change the nursery size (`MVM_NURSERY_SIZE` is a plain `#define`), so the small-nursery case was checked in a tree where it is a build option: the same hunks with a 512 KB nursery and `MVM_GC_DEBUG` 1 pass the three programs and their heavier-allocating variants 20 runs each, with no hang. Without the wait that build hung in `pthread_cond_destroy` while a background thread was inside its own collection.

These numbers were measured on the #2064 branch, which also carried the two `src/gc/roots.c` fixes (#2069, #2070); `src/gc/orchestrate.c` here is identical to what was measured.

Unrelated and not addressed here: a Raku program that has used the thread pool still aborts under `--full-cleanup`. `uv_mutex_destroy` fails on a ConcBlockingQueue whose mutex a pool worker still holds, the same on `main` and with this change.

<details><summary>The three nqp programs</summary>

running.nqp:
```
# A background (app-lifetime) thread that keeps allocating, so it is in
# GC status NONE and hits GC safepoints, while the main thread returns.
my $t := nqp::newthread({
    while 1 {
        my @a := nqp::list();
        my $j := 0;
        while $j < 100 {
            nqp::push(@a, nqp::hash('k', ~$j));
            $j++;
        }
    }
}, 1);
nqp::threadrun($t);
nqp::sleep(0.2);
say("main returning");
```

blocked.nqp:
```
# A background (app-lifetime) thread that spends most of its time blocked
# in nqp::sleep (GC status UNABLE) and allocates a little between sleeps.
my $t := nqp::newthread({
    while 1 {
        nqp::sleep(0.001);
        my @a := nqp::list();
        my $j := 0;
        while $j < 10 {
            nqp::push(@a, nqp::hash('k', ~$j));
            $j++;
        }
    }
}, 1);
nqp::threadrun($t);
nqp::sleep(0.2);
say("main returning");
```

three.nqp:
```
# Three background (app-lifetime) threads: two allocate in loops, one mostly
# sleeps, so a GC run is likely in flight when the main thread returns.
sub alloc_loop() {
    while 1 {
        my @a := nqp::list();
        my $j := 0;
        while $j < 100 {
            nqp::push(@a, nqp::hash('k', ~$j));
            $j++;
        }
    }
}
my $t1 := nqp::newthread({ alloc_loop() }, 1);
my $t2 := nqp::newthread({ alloc_loop() }, 1);
my $t3 := nqp::newthread({
    while 1 {
        nqp::sleep(0.001);
        my @a := nqp::list();
        my $j := 0;
        while $j < 10 {
            nqp::push(@a, nqp::hash('k', ~$j));
            $j++;
        }
    }
}, 1);
nqp::threadrun($t1);
nqp::threadrun($t2);
nqp::threadrun($t3);
nqp::sleep(0.2);
say("main returning");
```

Run as `moar --full-cleanup --libpath=<nqp lib> <nqp lib>/nqp.moarvm running.nqp`, with `ASAN_OPTIONS=detect_leaks=0` on the ASAN build.

</details>

Found while porting `src/gc` to Zig statement by statement.

🤖 Generated with [Claude Code](https://claude.com/claude-code)




