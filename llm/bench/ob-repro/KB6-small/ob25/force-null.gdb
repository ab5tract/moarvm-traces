# force-null.gdb: commands for gdb -batch -x, for the libmoar.so of kb5-zz
# and kb5-c4 (built from the tip 240095695 with mimalloc; the two builds
# compile MVM_unicode_string_to_codepoints to the same instructions).
#
# It plays a C library whose malloc(0) returns NULL (C17 7.22.3p1 allows
# it) for one request: the first allocation of
# MVM_unicode_string_to_codepoints, `MVM_malloc(result_alloc *
# sizeof(MVMCodepoint))` (normalize.c 172). MVM_malloc's mi_malloc is
# inlined there: a fast path that takes a block from the thread's free list
# (`test %r15,%r15` at +149) and a slow path, _mi_malloc_generic, whose
# result is tested at +1346. %r12 holds the size (num_graphs * 4, +88). When
# the size is 0, the block is replaced by NULL at both tests, so the code
# goes on as it would with malloc(0) == NULL. Nothing else is changed.
# The instructions are printed first, so a run on another build shows that
# the offsets do not fit.
set pagination off
set confirm off
set breakpoint pending on
set print address off
set style enabled off
break MVM_unicode_string_to_codepoints
commands
silent
printf "ENTERED MVM_unicode_string_to_codepoints\n"
x/i MVM_unicode_string_to_codepoints+88
x/i MVM_unicode_string_to_codepoints+149
x/i MVM_unicode_string_to_codepoints+1346
delete 1
break *(MVM_unicode_string_to_codepoints+149) if $r12 == 0
commands
silent
printf "FORCED the block of MVM_malloc(%lu) (fast path) to NULL\n", $r12
set $r15 = 0
continue
end
break *(MVM_unicode_string_to_codepoints+1346) if $r12 == 0
commands
silent
printf "FORCED the block of MVM_malloc(%lu) (slow path) to NULL\n", $r12
set $r15 = 0
continue
end
continue
end
run
