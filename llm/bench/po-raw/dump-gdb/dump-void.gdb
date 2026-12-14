# P6opaque campaign (po), Task 6: at every dump_here(tc, obj) of the harness,
# the dump of obj, the call cast to its return type: gdb takes the return
# type of a Zig function that returns nothing for unknown (Zig describes
# void as a DW_TAG_unspecified_type) and refuses the plain call. Run by
# run.sh with DUMP_GDB_SCRIPT=dump-void.gdb.
set pagination off
set confirm off
set debuginfod enabled off
break dump_here
commands
silent
call (void)MVM_dump_p6opaque(tc, obj)
continue
end
