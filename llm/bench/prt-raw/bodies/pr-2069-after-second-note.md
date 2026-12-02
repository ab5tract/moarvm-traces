**Update, 2026-12-01:** rebased onto `main` at 19fc0d8d9. No change other than the rebase: the one commit is the same patch (`git range-diff` reports it unchanged), a27bfbd80 before and b119fed1d now. CI on the head before the rebase failed in one job, `MVM_gcc_libffi`. Azure no longer has that run's first log, so the cause is not known; a later re-run of the job stopped at nqp's version check, because nqp's `main` had moved past the merge commit the re-run used. Pushed again unchanged on 2026-12-01 to start CI once more: the first run after the rebase failed in `Mac_MVM` (a network error fetching a submodule) and in `A_Win_MVM` (`t/concurrency/02-lock.t`, which also fails on `main`), for reasons outside this change. On the new base, nqp's and Rakudo's test suites pass locally on Linux with gcc in two configurations (`--has-libffi`, and `--no-jit`).

Split out of #2064, as asked there. Independent of the other PRs from that set.

`MVM_gc_root_add_instance_roots_to_worklist` marks `instance->subscriptions.GCEvent` twice. The second call, labelled "VM Event SpeshOverviewEvent type", passes `GCEvent` again: a copy-paste slip from 204eb28f0. `subscriptions.SpeshOverviewEvent` (set by `nqp::vmeventsubscribe`, used by the spesh worker to allocate overview packets) is never marked, so the instance's copy goes stale when a nursery type object moves or is collected.

Types deserialized from precompiled code live in gen2 and never move, which is why this has not been seen in practice. There is no reproduction; the fix is one identifier in `src/gc/roots.c`.

Found while porting `src/gc` to Zig statement by statement.

🤖 Generated with [Claude Code](https://claude.com/claude-code)



