#!/bin/bash
# rate.sh TAG PREFIX RUNS [ENV=VALUE...]: OB13's crash-rate loop.
# Runs blocked.nqp with the stress loops (the file cleanup.sh --stress makes,
# kb-ob13-raw/blocked-stress.nqp) serially RUNS times as
#     timeout 60 PREFIX/bin/moar --full-cleanup --libpath=NQPLIB NQPLIB/nqp.moarvm blocked-stress.nqp
# with LD_LIBRARY_PATH=PREFIX/lib and the extra ENV=VALUE settings, core dumps
# allowed (ulimit -c unlimited for this loop only). A run is clean when it
# exits 0 and its last line is `main returning`. For each run that is not
# clean its output is kept and, when it dumped core, the core is fetched from
# systemd-coredump (coredumpctl, by the moar PID) into OUT/cores/.
# Rows: run, exit, clean, ms, pid -> OUT/runs.tsv. OUT is
# .superpowers/ob13/runs/TAG. The caller puts the loop under a memory scope.
set -u
ulimit -c unlimited
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw=$moarvm_dir/traces/llm/bench/kb-ob13-raw
nqp_lib=/tmp/claude-1000/tune-zig-prefix/share/nqp/lib
tag=$1; prefix=$2; runs=$3; shift 3
out=$moarvm_dir/.superpowers/ob13/runs/$tag
mkdir -p "$out/failing" "$out/cores"
: > "$out/runs.tsv"
{ date '+%F %T'; cat /proc/loadavg; echo "prefix $prefix"; echo "env $* program ${OB13_PROGRAM:-blocked-stress.nqp}"; "$prefix/bin/moar" --version; } > "$out/start.txt"
i=1
while [ "$i" -le "$runs" ]; do
    log=$out/failing/run-$i.out
    pidfile=$out/run.pid
    start_ns=$(date +%s%N)
    env LD_LIBRARY_PATH="$prefix/lib" "$@" timeout 60 bash -c 'echo $$ > "$0"; exec "$1" --full-cleanup --libpath="$2" "$2/nqp.moarvm" "$3"' \
        "$pidfile" "$prefix/bin/moar" "$nqp_lib" "$raw/${OB13_PROGRAM:-blocked-stress.nqp}" > "$log" 2>&1
    code=$?
    ms=$(( ($(date +%s%N) - start_ns) / 1000000 ))
    pid=$(cat "$pidfile")
    clean=no; [ "$(tail -n 1 "$log")" = "main returning" ] && clean=yes
    printf '%s\t%s\t%s\t%s\t%s\n' "$i" "$code" "$clean" "$ms" "$pid" >> "$out/runs.tsv"
    if [ "$code" -eq 0 ] && [ "$clean" = yes ]; then
        rm -f "$log"
    else
        # systemd-coredump writes the core asynchronously; give it time.
        for attempt in 1 2 3 4 5 6 7 8 9 10; do
            coredumpctl --no-pager info "$pid" > "$out/cores/info-$i-$pid.txt" 2>&1 && \
                grep -q 'Storage:.*present\|Storage: /' "$out/cores/info-$i-$pid.txt" && break
            timeout 2 tail -f /dev/null
        done
        coredumpctl --no-pager dump "$pid" -o "$out/cores/core-$i-$pid" > /dev/null 2>&1
    fi
    i=$((i + 1))
done
{ date '+%F %T'; cat /proc/loadavg; } > "$out/end.txt"
echo "exit codes: $(cut -f2 "$out/runs.tsv" | sort | uniq -c | awk '{printf "%s x%s ", $2, $1}')" >> "$out/end.txt"
