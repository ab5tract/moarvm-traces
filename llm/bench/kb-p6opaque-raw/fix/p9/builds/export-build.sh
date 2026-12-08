#!/bin/sh
# export-build.sh OUT_DIR "NAME COMMIT [ZIG_BUILD_OPTION...]"...: a scratch
# prefix <MoarVM>/.superpowers/pb/NAME built from a git archive export of
# COMMIT (as m7-build.sh; the export under <MoarVM>/.superpowers/kbw/src/NAME,
# the cache under <MoarVM>/.superpowers/kbw/zig-cache), so that the working
# tree can change while it builds. One row a build to OUT_DIR/builds.tsv.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
work_root=$moarvm_dir/.superpowers/kbw
out_dir=$1; shift
mkdir -p "$out_dir" "$work_root/zig-cache" || exit 1
for line in "$@"; do
    # shellcheck disable=SC2086
    set -- $line
    prefix_name=$1; commit_name=$2; shift 2
    case $prefix_name in kbt-*) ;; *) echo "bad prefix name $prefix_name" >&2; exit 64 ;; esac
    commit_hash=$(git -C "$moarvm_dir" rev-parse --verify --quiet "$commit_name^{commit}") || exit 64
    short_hash=$(git -C "$moarvm_dir" rev-parse --short "$commit_hash")
    version_text=$(git -C "$moarvm_dir" describe --tags --match='20*' "$commit_hash") || exit 64
    export_dir=$work_root/src/$prefix_name/MoarVM
    build_log=$out_dir/$prefix_name.out
    rm -rf "$work_root/src/$prefix_name" "$moarvm_dir/.superpowers/pb/$prefix_name"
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
    echo "commit:  $commit_hash ($version_text); options: $*" >> "$build_log"
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    start_seconds=$(date +%s)
    ( cd "$export_dir" && systemd-run --user --scope -q -p MemoryMax=10G \
        zig build install --prefix "$moarvm_dir/.superpowers/pb/$prefix_name" --cache-dir "$work_root/zig-cache" "$@" ) >> "$build_log" 2>&1 < /dev/null
    exit_status=$?
    elapsed_seconds=$(( $(date +%s) - start_seconds ))
    moar_version=$("$moarvm_dir/.superpowers/pb/$prefix_name/bin/moar" --version 2>&1 | head -1)
    printf '%s\t%s\texit %s\t%ss\tload %s\t%s\topts %s\twarnings %s\t%s\n' "$(date '+%F %T %Z')" "$prefix_name" "$exit_status" \
        "$elapsed_seconds" "$load_before" "$short_hash" "$*" "$(grep -ci 'warning' "$build_log")" "$moar_version" | tee -a "$out_dir/builds.tsv"
    rm -rf "$work_root/src/$prefix_name"
done
