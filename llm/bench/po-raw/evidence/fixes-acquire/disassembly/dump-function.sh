#!/bin/sh
# dump-function.sh <libmoar.so> <exported function> : objdump of one exported function,
# from its address to the next defined dynamic symbol's address.
library=$1
function_name=$2
start_address=$(nm -D --defined-only "$library" | awk -v name="$function_name" '$3 == name {print $1}')
stop_address=$(nm -D --defined-only "$library" | sort | awk -v start="$start_address" '$1 > start && $2 ~ /[Tt]/ {print $1; exit}')
objdump -d --no-show-raw-insn --start-address=0x$start_address --stop-address=0x$stop_address "$library"
