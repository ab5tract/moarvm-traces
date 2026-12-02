Split out of #2064, as asked there. Independent of the other PRs from that set.

`MVM_gc_root_add_instance_roots_to_worklist` marks `instance->subscriptions.GCEvent` twice. The second call, labelled "VM Event SpeshOverviewEvent type", passes `GCEvent` again: a copy-paste slip from 204eb28f0. `subscriptions.SpeshOverviewEvent` (set by `nqp::vmeventsubscribe`, used by the spesh worker to allocate overview packets) is never marked, so the instance's copy goes stale when a nursery type object moves or is collected.

Types deserialized from precompiled code live in gen2 and never move, which is why this has not been seen in practice. There is no reproduction; the fix is one identifier in `src/gc/roots.c`.

Found while porting `src/gc` to Zig statement by statement.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

