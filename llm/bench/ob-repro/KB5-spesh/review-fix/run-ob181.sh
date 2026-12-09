#!/bin/zsh
# run-ob181.sh OUT_FILE PREFIX RAKUDO_BIN PROGRAM...: each program once with
# LD_LIBRARY_PATH at <MoarVM>/.superpowers/pb/PREFIX/lib, core dumps off,
# timeout 300 s, from /tmp, no -I (the programs use no module); prints exit status,
# the last output line and the LeakSanitizer SUMMARY, and the distinct
# allocation stacks (frames #2-#5) of the leak report.
moarvm_dir=${0:A:h:h:h:h:h:h:h}
rakudo_dir=${moarvm_dir:h:h}
out_file=${1:A}; prefix_name=$2; rakudo_bin=$3; shift 3
for program in "$@"; do
    program=${program:A}
    tmp=$(mktemp)
    { ( cd /tmp && ulimit -c 0 && env -u MVM_SPESH_DISABLE -u MVM_JIT_DISABLE LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
        timeout -k 5 300 $rakudo_bin $program ) > $tmp 2>&1 } 2>/dev/null
    exit_status=$?
    {
        print "== $prefix_name ${program:t} exit=$exit_status"
        grep -v '^ *#\|^$\|^=\+$\|ERROR: LeakSanitizer\|leak of' $tmp | head -3
        grep -c 'Direct leak' $tmp | sed 's/^/direct leak records: /'
        grep -A6 'Direct leak' $tmp | grep '#[2-5] ' | sed -e "s|$HOME|<home>|g" -e 's/0x[0-9a-f]*//' | sort | uniq -c | sort -rn | head -12
    } >> $out_file
    rm -f $tmp
done
