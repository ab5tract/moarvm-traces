#!/bin/zsh
# run-ob56.sh OUT_DIR RUNS PREFIX [RAKUDO_BIN]: Rakudo's
# t/02-rakudo/26-channel-closed-promise-race.t on its own, RUNS times, one
# run at a time, with LD_LIBRARY_PATH at <MoarVM>/.superpowers/pb/PREFIX/lib
# and the Rakudo checkout's rakudo-m (or RAKUDO_BIN: the rakudo-m of kba-zz
# for an AddressSanitizer prefix), from the Rakudo checkout with -Ilib.
# Core dumps off, timeout 300 s, no systemd-run scope. Per run:
# OUT_DIR/<PREFIX>.<n>.txt (stdout and stderr, home replaced) and a row of
# OUT_DIR/runs.tsv: prefix, run, exit status, the last "ok"/"not ok" line,
# the number of "OB56:" lines and the totals line of the instrumented build
# (kbt-ob56; see ob56-instrument.py), or of an AddressSanitizer report the
# SUMMARY line.
moarvm_dir=${0:A:h:h:h:h:h:h}
rakudo_dir=${moarvm_dir:h:h}
out_dir=${1:A}; runs=$2; prefix_name=$3
rakudo_bin=${4:-$rakudo_dir/rakudo-m}
mkdir -p $out_dir
[[ -e $out_dir/runs.tsv ]] || printf 'prefix\trun\texit\tlast test line\tOB56 lines\ttotals or summary\n' > $out_dir/runs.tsv
for run_number in {1..$runs}; do
    output_file=$out_dir/$prefix_name.$run_number.txt
    { ( cd $rakudo_dir && ulimit -c 0 && env -u MVM_SPESH_DISABLE -u MVM_JIT_DISABLE LD_LIBRARY_PATH=$moarvm_dir/.superpowers/pb/$prefix_name/lib \
        timeout -k 5 300 $rakudo_bin -Ilib t/02-rakudo/26-channel-closed-promise-race.t ) > $output_file 2>&1 } 2>/dev/null
    exit_status=$?
    sed -i -e "s|$HOME|<home>|g" $output_file
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' $prefix_name $run_number $exit_status \
        "$(grep '^\(not \)\?ok ' $output_file | tail -1)" "$(grep -c '^OB56:' $output_file)" \
        "$(grep -h '^OB56: totals\|^SUMMARY: AddressSanitizer' $output_file | sed 's/^OB56: totals: //' | tr '\n' ' ')" >> $out_dir/runs.tsv
done
