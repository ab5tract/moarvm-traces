# OB197: the backtrace of the GC debug build's panic (kbt-gs: C collector).
set pagination off
set breakpoint pending on
set print thread-events off
set debuginfod enabled off
break MVM_panic
commands
silent
printf "panic\n"
bt 10
quit
end
run
