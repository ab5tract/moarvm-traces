#!/bin/sh
# runs-by-hand.sh MUTATION PREFIX_NAME PROGRAM [ARGUMENT...]: PROGRAM (a file
# of tools/bench/repr run through nqp-m) three times with each spesh setting
# on the prefix .superpowers/p6/PREFIX_NAME, as diff.sh runs it (the same
# environment, MemoryMax=8G, timeout 900 unless RUN_TIMEOUT in the
# environment gives other seconds; exit 124 is the timeout), without
# diff.sh's stop at the first failed run. Prints, per run, the exit status and the last case the
# output reached, and whether the output equals OUTPUT_TO_EQUAL (environment;
# default: the control's first output of the same setting in
# .superpowers/p6/fix-diff-p6-2). The outputs go to OUT_DIR (environment;
# default .superpowers/p6/mut-hand-MUTATION).
mutation=$1; prefix_name=$2; program=$3; shift 3
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=${OUT_DIR:-$moarvm_dir/.superpowers/p6/mut-hand-$mutation}
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
program_name=$(basename "$program" .nqp)
case $program_name in p6int-diff) short=p6int ;; p6num-diff) short=p6num ;; p6str-diff) short=p6str ;; *) short=$program_name ;; esac
for setting in spesh nospesh; do
    if [ "$setting" = spesh ]; then spesh_env=MVM_SPESH_BLOCKING=1; else spesh_env=MVM_SPESH_DISABLE=1; fi
    expected=${OUTPUT_TO_EQUAL:-$moarvm_dir/.superpowers/p6/fix-diff-p6-2/base-$short-$setting-1.out}
    run_number=1
    while [ $run_number -le 3 ]; do
        until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 20; done
        stem=$out_dir/$program_name-$setting-$run_number
        # shellcheck disable=SC2086
        env $scrub LD_LIBRARY_PATH=$moarvm_dir/.superpowers/p6/$prefix_name/lib "$spesh_env" \
            systemd-run --user --scope -q -p MemoryMax=8G timeout "${RUN_TIMEOUT:-900}" \
            /tmp/claude-1000/tune-zig-prefix/bin/nqp-m "tools/bench/repr/$program" "$@" > "$stem.out" 2> "$stem.err"
        exit_status=$?
        if cmp -s "$stem.out" "$expected"; then verdict="equal to the control"; else verdict="DIFFERS from the control"; fi
        echo "$mutation $program_name $setting run $run_number: exit $exit_status, $(wc -l < "$stem.out" | tr -d ' ') lines, $verdict, last line: $(tail -1 "$stem.out" | cut -c1-70)"
        run_number=$((run_number + 1))
    done
done
