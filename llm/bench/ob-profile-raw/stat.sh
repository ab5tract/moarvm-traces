#!/bin/sh
# ob-profile-raw/stat.sh [-n RUNS] [-e EVENTS] -o OUTDIR PREFIX_NAME...: perf stat
# (user-space counters) around one-case.nqp, per case and prefix, RUNS times
# (default 5), prefixes alternating within each round as run-bench.sh does.
# Same environment as run-bench.sh (MVM_SPESH_BLOCKING=1, nqp-m of
# tune-zig-prefix, LD_LIBRARY_PATH=<prefix>/lib, load below 2.0 before each
# run) but without the systemd-run scope, so that perf counts the process
# itself. Writes OUTDIR/stat.tsv: prefix, case, run, the case's seconds (0
# for 'none'), then one column per event; and OUTDIR/libs.txt (the libmoar
# each prefix maps).
N=5; O=; E=instructions:u,cycles:u,branches:u,branch-misses:u
while getopts n:o:e: f; do case $f in n) N=$OPTARG ;; o) O=$OPTARG ;; e) E=$OPTARG ;; *) exit 64 ;; esac; done
shift $((OPTIND - 1))
[ -n "$O" ] && [ $# -gt 0 ] || { echo "usage: stat.sh [-n RUNS] [-e EVENTS] -o OUTDIR PREFIX_NAME..." >&2; exit 64; }
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
CASE=$M/traces/llm/bench/ob-profile-raw/one-case.nqp; NQP=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
mkdir -p "$O"; T=$(mktemp)
scrub="-u LD_LIBRARY_PATH -u LD_PRELOAD"
for v in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\)=.*/\1/p'); do scrub="$scrub -u $v"; done
probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
: > "$O/libs.txt"
# shellcheck disable=SC2086
for p in "$@"; do echo "$p $(env $scrub LD_LIBRARY_PATH=/tmp/claude-1000/$p/lib $NQP -e "$probe" 2>&1)" >> "$O/libs.txt"; done
printf 'prefix\tcase\trun\tseconds\t%s\n' "$(echo "$E" | tr , '\t')" > "$O/stat.tsv"
ulimit -c 0
for c in none int.push10m obj.push10m int.pushpop8 obj.pushpop8; do
  k=1
  while [ $k -le "$N" ]; do
    for p in "$@"; do
      until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 30; done
      # shellcheck disable=SC2086
      s=$(env $scrub MVM_SPESH_BLOCKING=1 LD_LIBRARY_PATH=/tmp/claude-1000/$p/lib timeout -k 5 300 \
            perf stat -x, -o "$T" -e "$E" $NQP "$CASE" "$c" 2>&1 | awk '{print $2}')
      printf '%s\t%s\t%s\t%s\t%s\n' "$p" "$c" "$k" "$s" "$(grep -v '^#' "$T" | awk -F, 'NF>2{printf "%s%s", sep, $1; sep="\t"}')" >> "$O/stat.tsv"
    done
    k=$((k + 1))
  done
done
rm -f "$T"
