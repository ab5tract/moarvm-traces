# OB197 (review of OB193/OB194): every MVMHash deserialize insert whose key is
# in the nursery (flags2 without MVM_CF_SECOND_GEN = 2), with the hash's and
# the value's flags and the nursery's bounds; then, at the panic, that entry's key
# header and the backtrace.
set pagination off
set breakpoint pending on
set print thread-events off
set debuginfod enabled off
break MVMHash.c:207 if (key->common.header.flags2 & 2) == 0
commands
silent
printf "insert: hash %p (flags2 %d) key %p (flags2 %d, owner %u) value %p (flags2 %d); nursery %p..%p; gen2 default %d\n", root, root->header.flags2, key, key->common.header.flags2, key->common.header.owner, value, value ? value->header.flags2 : -1, tc->nursery_tospace, tc->nursery_alloc_limit, tc->allocate_in_gen2
set $entry = entry
set $key = key
set $hash = root
continue
end
break MVM_panic
commands
silent
printf "panic\n"
printf "the hash %p (flags2 %d): its entry's key %p (the inserted key %p), owner %u, flags2 %d\n", $hash, $hash->header.flags2, $entry->hash_handle.key, $key, $entry->hash_handle.key->common.header.owner, $entry->hash_handle.key->common.header.flags2
bt 8
quit
end
run
