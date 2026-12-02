#!/bin/bash
# prt-cleanup.sh: run one full-cleanup program many times on one tree built by
# prt-build.sh (through the nqp step at least), and count the runs that do not
# end cleanly.
#
# usage: prt-cleanup.sh TREE_NAME RUNS [PROGRAM] [stress]
#   TREE_NAME  directory under $PRT_WORK/t/ with install/bin/moar and nqp
#   RUNS       number of runs
#   PROGRAM    blocked (default) | running | three: the programs of the port's
#              tools/bench/gc/cleanup/, copied to prt-raw/cleanup-programs/
#   stress     use the longer loops of the port's `cleanup.sh --stress`
#              ($j < 10 becomes $j < 200, $j < 100 becomes $j < 2000)
#
# A run is clean when moar exits 0 and its last output line is
# "main returning". Every run's exit code goes to
# logs/cleanup-PROGRAM[-stress].tsv (run, exit code, last line clean yes/no,
# seconds); the output of a run that is not clean is kept beside it. Exit code
# 124 is the timeout (60 seconds, or $PRT_RUN_TIMEOUT), that is, a hang.
#
# The command is the one of the port's tools/bench/gc/cleanup.sh:
#   moar --full-cleanup --libpath=<nqp lib> <nqp lib>/nqp.moarvm PROGRAM.nqp

set -u
ulimit -c 0   # failing runs are counted, their core dumps are not wanted
PRT_WORK=${PRT_WORK:-/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/prt-work}
script_dir=$(cd "$(dirname "$0")" && pwd)
tree_name=$1
run_count=$2
program_name=${3:-blocked}
stress_flag=${4:-}

tree_dir=$PRT_WORK/t/$tree_name
moar_binary=$tree_dir/install/bin/moar
nqp_lib_dir=$tree_dir/install/share/nqp/lib
[ -x "$moar_binary" ] || { echo "prt-cleanup.sh: $moar_binary is not executable" >&2; exit 64; }
[ -e "$nqp_lib_dir/nqp.moarvm" ] || { echo "prt-cleanup.sh: $nqp_lib_dir/nqp.moarvm missing" >&2; exit 64; }

label=$program_name${stress_flag:+-stress}
out_dir=$tree_dir/logs/cleanup-$label
mkdir -p "$out_dir"
program_file=$out_dir/$program_name.nqp
if [ -n "$stress_flag" ]; then
    sed 's/\$j < 100 /$j < 2000 /; s/\$j < 10 /$j < 200 /' \
        "$script_dir/cleanup-programs/$program_name.nqp" > "$program_file"
else
    cp "$script_dir/cleanup-programs/$program_name.nqp" "$program_file"
fi

results_file=$tree_dir/logs/cleanup-$label.tsv
: > "$results_file"
clean_count=0
run_index=1
while [ "$run_index" -le "$run_count" ]; do
    run_log=$out_dir/run-$run_index.out
    start_ns=$(date +%s%N)
    timeout "${PRT_RUN_TIMEOUT:-60}" "$moar_binary" --full-cleanup --libpath="$nqp_lib_dir" \
        "$nqp_lib_dir/nqp.moarvm" "$program_file" > "$run_log" 2>&1
    exit_code=$?
    elapsed_ms=$(( ($(date +%s%N) - start_ns) / 1000000 ))
    last_line_clean=no
    [ "$(tail -n 1 "$run_log")" = "main returning" ] && last_line_clean=yes
    printf '%s\t%s\t%s\t%s\n' "$run_index" "$exit_code" "$last_line_clean" "$elapsed_ms" >> "$results_file"
    if [ "$exit_code" -eq 0 ] && [ "$last_line_clean" = yes ]; then
        clean_count=$((clean_count + 1))
        rm -f "$run_log"
    fi
    run_index=$((run_index + 1))
done

echo "$tree_name $label: clean $clean_count of $run_count; exit codes: $(cut -f2 "$results_file" | sort | uniq -c | awk '{printf "%s x%s ", $2, $1}')"
