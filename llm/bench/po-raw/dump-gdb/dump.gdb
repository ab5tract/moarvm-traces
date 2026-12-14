# P6opaque campaign (po), Task 6: at every dump_here(tc, obj) of the harness,
# the C's dump of obj. Run by run.sh.
set pagination off
set confirm off
set debuginfod enabled off
break dump_here
commands
silent
call MVM_dump_p6opaque(tc, obj)
continue
end
