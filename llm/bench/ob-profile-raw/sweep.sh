#!/bin/sh
# ob-profile-raw/sweep.sh -o OUTDIR [-s STEP] [-c "CASE..."] PREFIX_NAME...: with address
# randomisation off (setarch -R), run one-case.nqp once per stack offset:
# an environment variable PAD of 0, STEP, 2*STEP, ... below 4096 bytes
# (default STEP 64) moves the main thread's stack down by its length, so the
# sweep covers every position of the stack within a page while heap and
# library addresses stay fixed. Prefixes alternate within each offset.
# Environment otherwise as stat.sh. Writes OUTDIR/sweep.tsv: prefix, case,
# pad, seconds, instructions:u, cycles:u, ls_bad_status2.stli_other:u,
# ls_stlf:u.
O=; STEP=64; CASES="int.pushpop8 obj.pushpop8"
while getopts o:s:c: f; do case $f in o) O=$OPTARG ;; s) STEP=$OPTARG ;; c) CASES=$OPTARG ;; *) exit 64 ;; esac; done
shift $((OPTIND - 1))
[ -n "$O" ] && [ $# -gt 0 ] || { echo "usage: sweep.sh -o OUTDIR [-s STEP] [-c CASES] PREFIX_NAME..." >&2; exit 64; }
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
CASE=$M/traces/llm/bench/ob-profile-raw/one-case.nqp; NQP=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
E=instructions:u,cycles:u,ls_bad_status2.stli_other:u,ls_stlf:u
mkdir -p "$O"; T=$(mktemp)
scrub="-u LD_LIBRARY_PATH -u LD_PRELOAD -u PAD"
for v in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\)=.*/\1/p'); do scrub="$scrub -u $v"; done
printf 'prefix\tcase\tpad\tseconds\t%s\n' "$(echo "$E" | tr , '\t')" > "$O/sweep.tsv"
ulimit -c 0
for c in $CASES; do
  pad=0
  while [ $pad -lt 4096 ]; do
    padding=$(head -c $pad /dev/zero | tr '\0' x)
    for p in "$@"; do
      until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 30; done
      # shellcheck disable=SC2086
      s=$(env $scrub PAD=$padding MVM_SPESH_BLOCKING=1 LD_LIBRARY_PATH=/tmp/claude-1000/$p/lib timeout -k 5 300 \
            setarch -R perf stat -x, -o "$T" -e "$E" $NQP "$CASE" "$c" 2>&1 | awk '{print $2}')
      printf '%s\t%s\t%s\t%s\t%s\n' "$p" "$c" "$pad" "$s" "$(grep -v '^#' "$T" | awk -F, 'NF>2{printf "%s%s", sep, $1; sep="\t"}')" >> "$O/sweep.tsv"
    done
    pad=$((pad + STEP))
  done
done
rm -f "$T"
