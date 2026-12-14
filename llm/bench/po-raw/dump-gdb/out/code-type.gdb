Breakpoint 1 at 0x1fad: file /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/po-raw/dump-gdb/dump-harness.c, line 191.
[Thread debugging using libthread_db enabled]
Using host libthread_db library "/usr/lib/libthread_db.so.1".
[New Thread 0x7ffff6cd96c0 (LWP 3193190) (id 2)]

Thread 1 "dump-harness" received signal SIGSEGV, Segmentation fault.
0x00007ffff7773faf in MVM_string_check_arg (tc=0x5d0100c0400, s=0xffffffff00000001, operation=0x7ffff78fc279 "chars") at src/strings/ops.h:38
38	    if (!s || !IS_CONCRETE(s))
The program being debugged was signaled while in a function called from GDB.
GDB remains in the frame where the signal was received.
To change this behavior use "set unwind-on-signal on".
Evaluation of the expression containing the function
(MVM_dump_p6opaque) will be abandoned.
When the function is done executing, GDB will silently stop.
