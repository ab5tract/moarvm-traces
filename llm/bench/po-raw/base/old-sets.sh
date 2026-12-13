#!/bin/sh
# Task 3 Step 4 (plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md): the
# old program sets are unchanged by the new diff.sh and spesh-census.py.
# diff.sh --programs=all on po-r-base against itself, once with the scripts
# of the parent commit (tools/bench/repr of PARENT_COMMIT, extracted with
# git archive into a scratch tree, so that the old diff.sh runs the old
# spesh-census.py) and once with the working tree's; then every output file
# of the two runs is compared (load.log excepted: it holds the load before
# each run).
#   old-sets.sh PARENT_COMMIT SCRATCH_DIR RECORD_DIR
ulimit -c 0
parent_commit=$1 scratch_dir=$2 record_dir=$3
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix=$moarvm_dir/.superpowers/pb/po-r-base
[ -n "$record_dir" ] || { echo "usage: old-sets.sh PARENT_COMMIT SCRATCH_DIR RECORD_DIR" >&2; exit 64; }
mkdir -p "$scratch_dir/old-tree" "$record_dir"
git -C "$moarvm_dir" archive "$parent_commit" tools/bench/repr | tar -x -C "$scratch_dir/old-tree"
{
    echo "parent $(git -C "$moarvm_dir" rev-parse --short "$parent_commit"); prefix $prefix ($("$prefix/bin/moar" --version))"
    for script in diff.sh spesh-census.py; do
        echo "old $script $(sha256sum < "$scratch_dir/old-tree/tools/bench/repr/$script" | cut -c1-16); new $(sha256sum < "$moarvm_dir/tools/bench/repr/$script" | cut -c1-16)"
    done
    echo "the programs of the old tree against the working tree's:"
    for program in "$scratch_dir"/old-tree/tools/bench/repr/*; do
        name=$(basename "$program")
        case $name in diff.sh|spesh-census.py|README.md) continue ;; esac
        if cmp -s "$program" "$moarvm_dir/tools/bench/repr/$name"; then echo "  $name same"; else echo "  $name DIFFERS"; fi
    done
} > "$record_dir/old-sets.txt"
for side in old new; do
    if [ $side = old ]; then script=$scratch_dir/old-tree/tools/bench/repr/diff.sh; else script=$moarvm_dir/tools/bench/repr/diff.sh; fi
    echo "$side start $(date '+%F %T %Z') load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$record_dir/old-sets.txt"
    status=0
    P6_ALLOW_SAME_SIDE=1 systemd-run --user --scope -q -p MemoryMax=10G \
        sh "$script" --programs=all --base="$prefix" --head="$prefix" --out="$scratch_dir/$side" \
        > "$record_dir/old-sets-$side.log" 2>&1 || status=$?
    echo "$side exit $status end $(date '+%F %T %Z')" >> "$record_dir/old-sets.txt"
done
echo "files: old $(ls "$scratch_dir/old" | wc -l), new $(ls "$scratch_dir/new" | wc -l)" >> "$record_dir/old-sets.txt"
differing=0
for file in "$scratch_dir"/old/* "$scratch_dir"/new/*; do
    name=$(basename "$file")
    [ "$name" = load.log ] && continue
    other=$scratch_dir/old/$name; [ "$file" = "$other" ] && other=$scratch_dir/new/$name
    if ! cmp -s "$file" "$other"; then echo "DIFFERS: $name" >> "$record_dir/old-sets.txt"; differing=$((differing + 1)); fi
done
echo "files compared (load.log excepted), each from both directories: differing $differing" >> "$record_dir/old-sets.txt"
(cd "$scratch_dir/new" && sha256sum $(ls | grep -v '^load.log$')) > "$record_dir/old-sets-new.sha256"
