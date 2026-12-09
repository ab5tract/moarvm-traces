#!/bin/bash
# cores.sh PREFIX CORE...: one row per core, from gdb batch:
# core, faulting thread's pc (and pc & 0xfff), whether the pc is in a mapped
# module, the faulting thread's tc->gc_status and thread_id (tc from r14, the
# JIT's TC register), the main thread's frames 0-5 (function names), and the
# exit label of the faulting thread's current frame's JIT code (to see if the
# pc lies in that code's page).
set -u
prefix=$1; shift
for core in "$@"; do
    out=$(timeout 120 gdb -q -batch -ex "set solib-search-path $prefix/lib" \
        -ex 'thread 1' \
        -ex 'printf "PC %#lx\n", $rip' \
        -ex 'info symbol $rip' \
        -ex 'printf "STATUS %ld\n", ((MVMThreadContext*)$r14)->gc_status' \
        -ex 'printf "TID %d\n", ((MVMThreadContext*)$r14)->thread_id' \
        -ex 'printf "EXIT %#lx\n", ((MVMThreadContext*)$r14)->cur_frame->spesh_cand->body.jitcode->exit_label' \
        -ex 'thread 2' -ex 'bt 6' \
        "$prefix/bin/moar" "$core" 2>&1)
    pc=$(echo "$out" | awk '/^PC /{print $2}')
    status=$(echo "$out" | awk '/^STATUS /{print $2}')
    tid=$(echo "$out" | awk '/^TID /{print $2}')
    exitl=$(echo "$out" | awk '/^EXIT /{print $2}')
    sym=$(echo "$out" | grep -q "No symbol matches" && echo none || echo "$out" | grep " in section " | head -1)
    samepage=no; [ -n "$pc" ] && [ -n "$exitl" ] && [ $(( pc >> 12 )) -eq $(( exitl >> 12 )) ] && samepage=yes
    main=$(echo "$out" | grep -E '^#[0-9]' | sed -E 's/^#[0-9]+ +(0x[0-9a-f]+ in )?([^ (]+).*/\2/' | tr '\n' ' ')
    printf '%s\tpc=%s\tpc&fff=%#x\tmodule=%s\tstatus=%s\ttid=%s\tjit_page_of_cur_frame=%s\tmain: %s\n' \
        "$(basename "$core")" "$pc" $(( pc & 0xfff )) "${sym:-?}" "$status" "$tid" "$samepage" "$main"
done
