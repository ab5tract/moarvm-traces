#!/bin/zsh
# run-ob181-parts.sh OUT_FILE PREFIX RAKUDO_BIN PART...: ob181-parts.raku once
# per part, as run-ob181.sh runs a program.
moarvm_dir=${0:A:h:h:h:h:h:h:h}
out_file=${1:A}; prefix_name=$2; rakudo_bin=$3; shift 3
program=${0:A:h}/ob181-parts.raku
for part in "$@"; do
    tmp=$(mktemp)
    { ( cd /tmp && ulimit -c 0 && env -u MVM_SPESH_DISABLE -u MVM_JIT_DISABLE LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
        timeout -k 5 300 $rakudo_bin $program $part ) > $tmp 2>&1 } 2>/dev/null
    exit_status=$?
    {
        print "== $prefix_name $part exit=$exit_status"
        grep -v '^ *#\|^$\|^=\+$\|ERROR: LeakSanitizer\|leak of' $tmp | head -3
        grep -c 'Direct leak' $tmp | sed 's/^/direct leak records: /'
        grep -A6 'Direct leak' $tmp | grep '#[2-5] ' | sed -e "s|$HOME|<home>|g" -e 's/0x[0-9a-f]*//' | sort | uniq -c | sort -rn | head -12
    } >> $out_file
    rm -f $tmp
done
