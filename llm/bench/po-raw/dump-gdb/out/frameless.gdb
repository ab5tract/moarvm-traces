Breakpoint 1 at 0x1fad: file /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/po-raw/dump-gdb/dump-harness.c, line 191.
[Thread debugging using libthread_db enabled]
Using host libthread_db library "/usr/lib/libthread_db.so.1".
[New Thread 0x7ffff6cd96c0 (LWP 3193220) (id 2)]

Thread 1 "dump-harness" received signal SIGSEGV, Segmentation fault.
dump_p6opaque (tc=0x476200c0400, obj=<optimized out>, nested=0) at src/6model/reprs/P6opaque.c:3026
3026	                                char *frame_name  = sf->body.name   ? MVM_string_utf8_maybe_encode_C_string(tc, sf->body.name)   : NULL;
The program being debugged was signaled while in a function called from GDB.
GDB remains in the frame where the signal was received.
To change this behavior use "set unwind-on-signal on".
Evaluation of the expression containing the function
(MVM_dump_p6opaque) will be abandoned.
When the function is done executing, GDB will silently stop.
