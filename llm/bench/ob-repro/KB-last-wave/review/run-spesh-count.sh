#!/bin/zsh
# run-spesh-count.sh PROGRAM PREFIX...: runs a Raku PROGRAM with the Rakudo
# checkout's rakudo-m, LD_LIBRARY_PATH at <MoarVM>/.superpowers/pb/PREFIX/lib,
# MVM_SPESH_BLOCKING=1 and a spesh log in a private temporary directory, and
# prints the output and counts of the rewritten instructions in the log's
# "After:" graphs (sp_get_*, sp_p6oget_*, "specialized from elems on VMArray",
# "<op> from a", and the elems/unbox_* left as they are). ulimit -c 0,
# ulimit -v 8 GB, timeout 120 s. KBREV_ROUTINES names the routines whose
# rewritten lines are listed. The log is removed afterwards.
script_dir=${0:A:h}
moarvm_dir=${script_dir:h:h:h:h:h:h}
rakudo_dir=${moarvm_dir:h:h}
program=${1:A}; shift
for prefix_name in "$@"; do
    work_dir=$(mktemp -d /tmp/kbrev-spesh.XXXXXX)
    output=$( cd $work_dir; ulimit -c 0; ulimit -v 8000000
        env -u LD_PRELOAD -u MVM_JIT_DISABLE -u MVM_SPESH_DISABLE -u RAKULIB -u PERL6LIB MVM_SPESH_BLOCKING=1 \
            MVM_SPESH_LOG=$work_dir/spesh.log LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
            timeout 120 $rakudo_dir/rakudo-m $program 2>&1 )
    print -r -- "== $prefix_name: ${output//$'\n'/ | }"
    awk '/^After:/ { after = 1; next } /^Before:/ { after = 0 } after' $work_dir/spesh.log > $work_dir/after.log
    for pattern in 'sp_get_i64 ' 'sp_get_[iun][0-9]* \|sp_get_s ' 'sp_p6oget_[ins] ' 'specialized from elems on VMArray' ' from a ' '^ *elems ' '^ *unbox_[insu] ' '^ *decont_[insu] '; do
        printf '    %-40s %s\n' "$pattern" "$(grep -c -- "$pattern" $work_dir/after.log)"
    done
    for routine in ${=KBREV_ROUTINES:-count-elems raw-elems unbox-int unbox-num unbox-str}; do
        awk -v header="Spesh of '$routine' " 'index($0, header) == 1 { collecting = 1; next }
            collecting && /^(========|Spesh of )/ { collecting = 0 }
            collecting && /sp_get_|sp_p6oget|elems|unbox|decont|from a/ { print "    " FILENAME ": " $0 }' $work_dir/after.log \
            | sed -e "s|$work_dir/after.log|$routine|" -e 's/(0x[0-9a-f]*)//' | sort | uniq -c | head -8
    done
    rm -rf $work_dir
done
