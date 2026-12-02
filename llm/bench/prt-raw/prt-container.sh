#!/bin/bash
# prt-container.sh: run prt-build.sh inside the Ubuntu 24.04 image
# (Containerfile.ubuntu2404, tag prt-ubuntu2404), then CI's leak step, which
# needs valgrind (not installed on the host).
#
# usage: prt-container.sh TREE_NAME MOAR_REV 'MOAR_OPTIONS' [LEAK_RUNS]
#   LEAK_RUNS  how many times to run the leak step (default 1, as CI does)
#
# The work directory and prt-raw are mounted at their host paths, so the tree
# lands in $PRT_WORK/t/TREE_NAME like any other and prt-cleanup.sh can be run
# on it through the same image. Give container trees a name ending in -u24:
# their binaries are linked against the image's C library, not the host's.
#
# The leak step is CI's, from the rakudo directory:
#   valgrind --leak-check=full ../install/bin/raku --full-cleanup -e '' 2>valgrind.log
#   grep 'in use at exit: 0 bytes in 0 blocks' valgrind.log
# Each run's log is kept as logs/valgrind-N.log; logs/leak.tsv has one line
# per run: run, valgrind's exit code, whether the grep matched (yes/no).

set -u
PRT_WORK=${PRT_WORK:-/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/prt-work}
script_dir=$(cd "$(dirname "$0")" && pwd)
tree_name=$1
moar_rev=$2
moar_options=$3
leak_runs=${4:-1}

podman run --rm --memory=10g \
    -v "$PRT_WORK:$PRT_WORK" -v "$script_dir:$script_dir:ro" \
    -e PRT_WORK="$PRT_WORK" -e TREE_NAME="$tree_name" -e MOAR_REV="$moar_rev" \
    -e MOAR_OPTIONS="$moar_options" -e LEAK_RUNS="$leak_runs" -e SCRIPT_DIR="$script_dir" \
    prt-ubuntu2404 bash -c '
        git config --global --add safe.directory "*"
        "$SCRIPT_DIR/prt-build.sh" "$TREE_NAME" "$MOAR_REV" "$MOAR_OPTIONS" || exit 1
        tree_dir=$PRT_WORK/t/$TREE_NAME
        cd "$tree_dir/rakudo" || exit 2
        : > "$tree_dir/logs/leak.tsv"
        leak_failures=0
        run_index=1
        while [ "$run_index" -le "$LEAK_RUNS" ]; do
            valgrind_log=$tree_dir/logs/valgrind-$run_index.log
            valgrind --leak-check=full ../install/bin/raku --full-cleanup -e "" 2> "$valgrind_log"
            valgrind_exit=$?
            clean_at_exit=no
            grep -q "in use at exit: 0 bytes in 0 blocks" "$valgrind_log" && clean_at_exit=yes
            printf "%s\t%s\t%s\n" "$run_index" "$valgrind_exit" "$clean_at_exit" >> "$tree_dir/logs/leak.tsv"
            [ "$valgrind_exit" -eq 0 ] && [ "$clean_at_exit" = yes ] || leak_failures=$((leak_failures + 1))
            run_index=$((run_index + 1))
        done
        echo "leak step: $((LEAK_RUNS - leak_failures)) of $LEAK_RUNS clean" >> "$tree_dir/logs/result.txt"
        [ "$leak_failures" -eq 0 ]
    '
