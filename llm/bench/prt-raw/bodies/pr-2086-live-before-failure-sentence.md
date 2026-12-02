**Update, 2026-12-01:** rebased onto `main` at 19fc0d8d9. No change other than the rebase: `git range-diff` reports both commits unchanged (edc33817c is now da712a118, 830eb45e2 is now b2f75de67). On the new base, nqp's and Rakudo's test suites pass locally on Linux with gcc in two configurations (`--has-libffi`, and `--no-mimalloc`).

Three places in the deserializer allocate a collectable and then hold it only in a C local while calling `MVM_serialization_read_ref`: read_array_var (a BOOTArray), read_hash_str_var (a BOOTHash, and also the key it just read) and deserialize_context (the heap frame for a closure's outer context). This roots them across that call, as read_param_intern already roots its array and create_context_only its frame. I found this by reading. I have not reproduced it.

Why it matters, although nothing can move there: every path into these functions runs with gen2 as the allocation default (`MVM_serialization_deserialize` and the demand functions set it), so the objects are in gen2 and this thread's own allocations cannot start a collection. But `read_ref` can block. Resolving an object or code reference calls `MVM_sc_get_object` / `MVM_sc_get_code`, which go to `MVM_serialization_demand_object` / `demand_code` when the target's SC has not stubbed it yet or is still being deserialized, and those take that SC's reentrant mutex. When another thread holds it, `MVM_reentrantmutex_lock` marks this thread blocked while it waits. Another thread can then run a collection with this thread's work stolen. A full collection frees every unmarked gen2 object of the threads it processed, and these objects are unmarked: the next bind_pos, bind_key or `MVM_ASSIGN_REF` into them writes into freed memory. The key cannot be freed (the reader's string heap or the compilation unit's string table holds it), but a key from a string heap list given at runtime can be a nursery string, which such a collection moves.

To hit it you need two threads lazily deserializing SCs that refer to each other (an array, hash or closure context in one SC whose elements are in another that the other thread is deserializing right then) and a full collection in that window. I don't have a program that does that reliably.

I checked the other helpers in the file for the same shape. read_array_int holds its array only across read_int. read_array_str and the VM_STR case of read_ref hold theirs across read_str, which does not block. The parameter loop in read_param_intern is already rooted. deserialize_closure puts its clone into the codes list before it calls anything. Outside this file, MVMHash's deserialize (MVMHash.c) holds the key it just read across `read_ref` in the same way; that is not changed here. `make test` of nqp and Rakudo gives the same per-file results as before.

Found by reading while porting the VMArray REPR to Zig.

🤖 Generated with [Claude Code](https://claude.com/claude-code)


