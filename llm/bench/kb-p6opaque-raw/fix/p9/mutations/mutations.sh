#!/bin/sh
# mutations.sh OUT_DIR COMMIT: the unit tests (default selection) on an
# export of COMMIT with one change of P6opaque.c taken out or bent at a time
# (mutate.py NAME), to show which test notices. One export under
# <MoarVM>/.superpowers/kbw/src/mutation, restored from git archive before
# each; logs to OUT_DIR/<name>.log, one row each to OUT_DIR/mutations.tsv.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
work_root=$moarvm_dir/.superpowers/kbw
script_dir=$(cd "$(dirname "$0")" && pwd)
out_dir=$1; commit_name=$2
mkdir -p "$out_dir" "$work_root/zig-cache" || exit 1
commit_hash=$(git -C "$moarvm_dir" rev-parse --verify --quiet "$commit_name^{commit}") || exit 64
export_dir=$work_root/src/mutation/MoarVM
rm -rf "$work_root/src/mutation"; mkdir -p "$export_dir" || exit 1
git -C "$moarvm_dir" archive "$commit_hash" | tar -x -C "$export_dir" || exit 1
git -C "$moarvm_dir" ls-tree -r "$commit_hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r submodule_hash submodule_path; do
    case $submodule_path in 3rdparty/*) ;; *) continue ;; esac
    mkdir -p "$export_dir/$submodule_path"
    git -C "$moarvm_dir/$submodule_path" archive "$submodule_hash" | tar -x -C "$export_dir/$submodule_path" || exit 1
done
git -C "$moarvm_dir" describe --tags --match='20*' "$commit_hash" > "$export_dir/VERSION"
command cp -a "$moarvm_dir/zig-pkg" "$export_dir/zig-pkg" || exit 1
for mutation_name in none name-check second-initialize short-object alignment size-check first-layout; do
    git -C "$moarvm_dir" show "$commit_hash:src/6model/reprs/P6opaque.c" > "$export_dir/src/6model/reprs/P6opaque.c"
    git -C "$moarvm_dir" show "$commit_hash:src/6model/serialization.c" > "$export_dir/src/6model/serialization.c"
    python3 -I "$script_dir/mutate.py" "$mutation_name" "$export_dir" > "$out_dir/$mutation_name.log" 2>&1 || { echo "$mutation_name: mutate.py failed"; continue; }
    start_seconds=$(date +%s)
    ( cd "$export_dir" && systemd-run --user --scope -q -p MemoryMax=10G zig build test --summary all --cache-dir "$work_root/zig-cache" ) >> "$out_dir/$mutation_name.log" 2>&1 < /dev/null
    exit_status=$?
    printf '%s\texit %s\t%ss\t%s\t%s\n' "$mutation_name" "$exit_status" "$(( $(date +%s) - start_seconds ))" \
        "$(grep -m1 'run test repr-test' "$out_dir/$mutation_name.log" | sed 's/^[^r]*//')" \
        "$(grep "^error: 'test" "$out_dir/$mutation_name.log" | sed "s/^error: 'test\.p6opaque_test\.test\.//; s/' failed.*//" | tr '\n' ';')" | tee -a "$out_dir/mutations.tsv"
done
rm -rf "$work_root/src/mutation"
