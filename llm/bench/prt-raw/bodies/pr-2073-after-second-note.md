**Update, 2026-12-01:** rebased onto `main` at 19fc0d8d9. #2072 has merged, so its commit is gone from this branch (a0d745e05 here is eb4d3dd59 on `main`, the same patch). The branch now carries two commits: fc729e19f, which is #2071's commit unchanged (415d79228 before), and e5cc24e5f, this PR's own and the one to review (5847ca7d3 before). `git range-diff` reports both unchanged. So read "Stacked on #2071 and #2072" below as "stacked on #2071"; the branch needs one more rebase when #2071 merges. CI on the head before the rebase failed in `Lin_MVM` and `Mac_MVM`. Azure no longer has those logs, so the cause is not known. On the new base, nqp's and Rakudo's test suites pass locally on Linux with gcc and with clang, and CI's valgrind step passes 20 times out of 20 in an Ubuntu 24.04 container.

Split out of #2064, as asked there.

**Stacked on #2071 and #2072.** This branch carries their commits so that it builds and runs on its own; only the last commit, "Ask the other threads, not ourselves, to suspend in global destruction", is new here. #2071 is required (without it a thread asked to suspend without a debugserver dereferences NULL), and #2072 covers a state this change makes easier to reach. Once those two are merged the diff here shrinks to the one commit.

`MVM_gc_global_destruction` (77fc20282, "global destruction shall suspend other threads") loops over the other threads to ask each to suspend before the heap is freed. But its two `MVM_cas` calls and its `MVM_load` use `tc->gc_status`, the caller's own status. The first CAS flips the caller to `INTERRUPT | SUSPEND_REQUEST`; every later thread then hits the "already requested" check on the caller's own status. No other thread is ever asked, and they keep running while the heap is freed.

The loop now uses `cur_thread->body.tc`, and the function follows `request_all_threads_suspend` in src/debug/debugserver.c. Three judgement calls, open to change:

- **The requester marks itself blocked** around the `mutex_threads` section, like the debugserver does. Holding the lock, it runs C code with no safepoint, so a GC run another thread started in that window would otherwise wait for it forever. The old buggy CAS hid this by leaving the caller in `INTERRUPT | SUSPEND_REQUEST`, which `signal_one_thread` treats as already interrupted. Unblocking afterwards also waits for any GC run still in flight to finish before the heap is freed.
- **Threads with `body.tc == NULL` are skipped.** These are threads that have already been cleaned up but stay in `instance->threads`; the destroyed spesh worker is one in these runs. Before the redirect the NULL was harmless; after it, it would be dereferenced.
- **Threads in the middle of a GC run are left alone.** Only threads whose status is exactly `NONE` or `UNABLE` are asked, as the debugserver does. A thread in `INTERRUPT` or `STOLEN`, or already carrying a suspend bit, would only leave that state when its collection finishes, and the loop would spin on it with the lock held. Under `mutex_threads` nobody else can signal a thread, so the CAS loop converges for the threads it does ask. A thread seen in `NONE` may be a coordinator-elect waiting for the lock; #2072 makes it park after its collection.

Still not done here, as in the original design: global destruction does not wait for acknowledgement (it yields once and goes on), and a thread that is mid-collection at that moment is not suspended. The follow-up PR stacked on this one adds the wait.

ASAN results (`perl Configure.pl --debug --asan --no-mimalloc`; mimalloc off so ASAN sees every free), 20 runs per program per build, `moar --full-cleanup`:

| build | running.nqp | blocked.nqp | three.nqp |
|-------|-------------|-------------|-----------|
| main | 20/20 heap-use-after-free (exit 1) | 20/20 heap-use-after-free (exit 0) | 20/20 heap-use-after-free (exit 1) |
| with this change (no wait yet) | 20/20 exit 0, no ASAN report | 20/20 exit 0, no ASAN report | 20/20 exit 0, no ASAN report |

On `main` the background thread faults in `MVM_spesh_deopt_one` (deopt.c:267, called from JIT code) or at interp.c:3538, right after `nqp::sleep` returns, reading freed bytecode. Meanwhile the main thread is in `MVM_gc_collect_free_gen2_unmarked(..., global_destruction=1)`. With the fix, gdb after global destruction shows every background thread parked in `MVM_gc_enter_from_interrupt` (1 thread in running/blocked, 3 in three.nqp), each with `tc->gc_status == 0xe` (`UNABLE | SUSPENDED`).

Release builds (`perl Configure.pl --optimize`), clean exits out of 20 runs under `timeout 60`. The failures are SIGABRT or SIGSEGV with no MoarVM message, and there were no hangs:

| build | running.nqp | blocked.nqp | three.nqp |
|-------|-------------|-------------|-----------|
| main | 0/20 (20 SIGABRT) | 9/20 (11 SIGSEGV) | 0/20 (20 SIGABRT) |
| with this change (without the wait) | 17/20 (3 SIGABRT) | 20/20 | 4/20 (16 SIGABRT) |
| with the wait on top | 20/20 | 20/20 | 20/20 |

So this change is necessary but not sufficient at release timing; the follow-up closes the gap.

Added 2026-12-01, on the rebased branches. `blocked.nqp`, 300 runs per build: `main` 129 clean (171 segfaults); this change 300 clean; with the wait on top 300 clean. On a build with a 512 KiB nursery and `MVM_GC_DEBUG 1`, `running.nqp` with longer loops: `main` panics in 150 of 150 runs; this change without the wait hangs at exit in 58 of 62 (the background thread has started a collection and waits on `cond_gc_start` for the main thread, which is already in `MVM_vm_destroy_instance` destroying that condition variable); with the wait on top 150 of 150 are clean. So this PR should not be merged without the follow-up.

These numbers were measured on the #2064 branch, which also carried the two `src/gc/roots.c` fixes (#2069, #2070); `src/gc/orchestrate.c` here is identical to what was measured.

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



