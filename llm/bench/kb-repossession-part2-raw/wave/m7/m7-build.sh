#!/bin/sh
# m7-build.sh OUT_DIR COMMIT...: review finding m7 of Task 2's second part.
# Each COMMIT is exported with git archive to
# <MoarVM>/.superpowers/kbw/src/<commit>/MoarVM (the 3rdparty submodules at
# the commits it records, the traces submodule left out, the checkout's
# zig-pkg/ copied so that nothing is fetched, VERSION from git describe) and
# built there on the host: zig build install --prefix
# <MoarVM>/.superpowers/kbw/<commit> --cache-dir <MoarVM>/.superpowers/kbw/zig-cache,
# under MemoryMax=10G. The build's output goes to OUT_DIR/<commit>.out, one
# row a build to OUT_DIR/builds.tsv.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
work_root=$moarvm_dir/.superpowers/kbw
out_dir=$1; shift
mkdir -p "$out_dir" "$work_root/zig-cache" || exit 1
for commit_name in "$@"; do
    commit_hash=$(git -C "$moarvm_dir" rev-parse --verify --quiet "$commit_name^{commit}") || exit 64
    short_hash=$(git -C "$moarvm_dir" rev-parse --short "$commit_hash")
    version_text=$(git -C "$moarvm_dir" describe --tags --match='20*' "$commit_hash") || exit 64
    export_dir=$work_root/src/$short_hash/MoarVM
    build_log=$out_dir/$short_hash.out
    rm -rf "$work_root/src/$short_hash" "$work_root/$short_hash"
    mkdir -p "$export_dir" || exit 1
    git -C "$moarvm_dir" archive "$commit_hash" | tar -x -C "$export_dir" || exit 1
    git -C "$moarvm_dir" ls-tree -r "$commit_hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r submodule_hash submodule_path; do
        case $submodule_path in
            3rdparty/*) ;;
            *) echo "left out: $submodule_path"; continue ;;
        esac
        mkdir -p "$export_dir/$submodule_path"
        git -C "$moarvm_dir/$submodule_path" archive "$submodule_hash" | tar -x -C "$export_dir/$submodule_path" \
            || { echo "export of $submodule_path at $submodule_hash failed"; exit 1; }
        echo "exported: $submodule_path $submodule_hash"
    done > "$build_log" 2>&1 || { cat "$build_log" >&2; exit 1; }
    echo "$version_text" > "$export_dir/VERSION"
    command cp -a "$moarvm_dir/zig-pkg" "$export_dir/zig-pkg" || exit 1
    echo "commit:  $commit_hash ($version_text)" >> "$build_log"
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    start_seconds=$(date +%s)
    ( cd "$export_dir" && systemd-run --user --scope -q -p MemoryMax=10G \
        zig build install --prefix "$work_root/$short_hash" --cache-dir "$work_root/zig-cache" ) >> "$build_log" 2>&1 < /dev/null
    exit_status=$?
    elapsed_seconds=$(( $(date +%s) - start_seconds ))
    moar_version=$("$work_root/$short_hash/bin/moar" --version 2>&1 | head -1)
    printf '%s\t%s\texit %s\t%ss\tload %s\twarnings %s\t%s\n' "$(date '+%F %T %Z')" "$short_hash" "$exit_status" \
        "$elapsed_seconds" "$load_before" "$(grep -ci 'warning' "$build_log")" "$moar_version" | tee -a "$out_dir/builds.tsv"
done
