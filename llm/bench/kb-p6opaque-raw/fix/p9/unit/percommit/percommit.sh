#!/bin/sh
# percommit.sh OUT_DIR COMMIT...: the unit tests (zig build test, default
# selection) on an export of each COMMIT, one at a time, to show that each
# commit of the wave builds and passes on its own. Exports under
# <MoarVM>/.superpowers/kbw/src/percommit, as m7-build.sh makes them; logs
# to OUT_DIR/<commit>.log, one row each to OUT_DIR/percommit.tsv.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
work_root=$moarvm_dir/.superpowers/kbw
out_dir=$1; shift
mkdir -p "$out_dir" "$work_root/zig-cache" || exit 1
for commit_name in "$@"; do
    commit_hash=$(git -C "$moarvm_dir" rev-parse --verify --quiet "$commit_name^{commit}") || exit 64
    short_hash=$(git -C "$moarvm_dir" rev-parse --short "$commit_hash")
    export_dir=$work_root/src/percommit/MoarVM
    rm -rf "$work_root/src/percommit"; mkdir -p "$export_dir" || exit 1
    git -C "$moarvm_dir" archive "$commit_hash" | tar -x -C "$export_dir" || exit 1
    git -C "$moarvm_dir" ls-tree -r "$commit_hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r submodule_hash submodule_path; do
        case $submodule_path in 3rdparty/*) ;; *) continue ;; esac
        mkdir -p "$export_dir/$submodule_path"
        git -C "$moarvm_dir/$submodule_path" archive "$submodule_hash" | tar -x -C "$export_dir/$submodule_path" || exit 1
    done
    git -C "$moarvm_dir" describe --tags --match='20*' "$commit_hash" > "$export_dir/VERSION"
    command cp -a "$moarvm_dir/zig-pkg" "$export_dir/zig-pkg" || exit 1
    start_seconds=$(date +%s)
    ( cd "$export_dir" && systemd-run --user --scope -q -p MemoryMax=10G zig build test --summary all --cache-dir "$work_root/zig-cache" ) > "$out_dir/$short_hash.log" 2>&1 < /dev/null
    exit_status=$?
    printf '%s\texit %s\t%ss\t%s\t%s\twarnings %s\n' "$short_hash" "$exit_status" "$(( $(date +%s) - start_seconds ))" \
        "$(grep -m1 'Build Summary' "$out_dir/$short_hash.log")" \
        "$(grep -m1 'run test repr-test' "$out_dir/$short_hash.log" | sed 's/^[^r]*//')" \
        "$(grep -ci 'warning' "$out_dir/$short_hash.log")" | tee -a "$out_dir/percommit.tsv"
done
rm -rf "$work_root/src/percommit"
