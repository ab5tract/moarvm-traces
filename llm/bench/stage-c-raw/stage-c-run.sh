#!/bin/bash
# stage-c-run.sh: the control for OB13. Runs the port's exit-time stress
# programs (tools/bench/gc/cleanup.sh --stress: running, blocked, three)
# on two stress prefixes that differ only in the collector, in alternating
# chunks so that both cells see the same machine load over time.
#
# usage: stage-c-run.sh CHUNKS RUNS_PER_CHUNK
#   15 chunks of 20 runs = 300 runs per program per cell.
# Output: $STAGE_C_WORK/chunk-<cell>-<n>.out (cleanup.sh's table), and
# $STAGE_C_WORK/summary.tsv (chunk, cell, program, runs, passed, exit codes).
set -u
moar_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
work=${STAGE_C_WORK:-$moar_dir/.superpowers/stage-c}
nqp_lib=${STAGE_C_NQP_LIB:-$moar_dir/.superpowers/rebase-work/prefix-nqp-port/share/nqp/lib}
chunk_count=$1
runs_per_chunk=$2
: > "$work/summary.tsv"
chunk_index=1
while [ "$chunk_index" -le "$chunk_count" ]; do
    for cell in pz pc; do
        out_file=$work/chunk-$cell-$chunk_index.out
        TMPDIR=$work/tmp "$moar_dir/tools/bench/gc/cleanup.sh" --prefix="$work/$cell-stress" \
            --runs="$runs_per_chunk" --stress --nqp-lib="$nqp_lib" > "$out_file" 2>&1
        for program in running blocked three; do
            rows=$(grep "^| $program " "$out_file")
            run_count=$(printf '%s\n' "$rows" | grep -c .)
            passed_count=$(printf '%s\n' "$rows" | awk -F'|' '$4+0 == 0 && $5 ~ /yes/' | grep -c .)
            exit_codes=$(printf '%s\n' "$rows" | awk -F'|' '{gsub(/ /, "", $4); print $4}' | sort | uniq -c | awk '{printf "%sx%s ", $2, $1}')
            printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$chunk_index" "$cell" "$program" "$run_count" "$passed_count" "$exit_codes" >> "$work/summary.tsv"
        done
    done
    chunk_index=$((chunk_index + 1))
done
echo "done $(date -u +%H:%M:%SZ)"
awk -F'\t' '{runs[$2" "$3]+=$4; passed[$2" "$3]+=$5} END {for (k in runs) print k, passed[k] " of " runs[k]}' "$work/summary.tsv" | sort
