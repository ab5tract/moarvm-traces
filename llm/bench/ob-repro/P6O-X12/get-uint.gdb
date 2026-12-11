set pagination off
set breakpoint pending on
break P6bigint.c:get_uint
commands
silent
printf "P6bigint get_uint: smallint flag %x value %d\n", ((MVMP6bigintBody *)data)->u.smallint.flag, ((MVMP6bigintBody *)data)->u.smallint.value
bt 3
continue
end
run
quit
