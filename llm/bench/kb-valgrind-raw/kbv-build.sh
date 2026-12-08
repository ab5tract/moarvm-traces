#!/bin/bash
# kbv-build.sh PREFIX_NAME COMMIT [ZIG_BUILD_OPTION...]: a prefix of the
# MoarVM Zig port for valgrind, built in the container from an export of
# COMMIT (record: kb-valgrind.md).
#
#   PREFIX_NAME       the prefix is $KBV_ROOT/PREFIX_NAME
#   COMMIT            a commit of the MoarVM checkout ($KBV_MOARVM_DIR)
#   ZIG_BUILD_OPTION  given to `zig build install` after
#                     -Dmimalloc=false -Dstrip=false, e.g. -Dzig-reprs=false
#
# Nothing is built in the checkout and its working tree is not read:
#   1. `git archive COMMIT` is unpacked into $KBV_ROOT/src/PREFIX_NAME/MoarVM
#      (removed first), and so is every submodule under 3rdparty/ at the
#      commit COMMIT records for it (`git ls-tree`; the traces submodule is
#      left out).
#   2. The export has no .git, so the build takes the version from the
#      VERSION file: it is given what `git describe --tags --match=20*
#      COMMIT` prints, and `moar --version` names the commit.
#   3. The translate_c package is not fetched: the checkout's zig-pkg/
#      (ignored by git, unpacked there by an earlier build) is copied into
#      the export. The container has no network; a package that is missing
#      makes the build fail.
#   4. With KBV_PATCHES="<file> ..." each file is applied to the export with
#      `patch -p1`, and the build's row says so.
#   5. `zig build install --prefix $KBV_ROOT/PREFIX_NAME` runs in the
#      container (kbv-settings.sh: image, memory limit, the host's zig
#      mounted read-only), with --cache-dir $KBV_ROOT/zig-cache and
#      ZIG_GLOBAL_CACHE_DIR=$KBV_ROOT/zig-global-cache (zig 0.17's `zig
#      build` has no --global-cache-dir option; the variable is set for
#      every container by kbv-settings.sh).
#
# -Dmimalloc=false: valgrind replaces the C library's malloc; mimalloc's
# heap would be a few large blocks to it. -Dstrip=false: symbols and debug
# info stay in libmoar (C and Zig), so a report names function, file and
# line.
#
# Before the build the 1-minute load must be under 2.0. The build's output
# goes to $KBV_ROOT/builds/PREFIX_NAME.out; one row is appended to
# $KBV_ROOT/builds/builds.tsv: completion time, prefix, exit status,
# seconds, load before, commit, options, patches, `moar --version` as the
# container prints it. Exit status: the build's; 64 on misuse.
set -u
script_dir=$(cd "$(dirname "$0")" && pwd)
. "$script_dir/kbv-settings.sh"
[ $# -ge 2 ] || { echo "usage: kbv-build.sh PREFIX_NAME COMMIT [ZIG_BUILD_OPTION...]" >&2; exit 64; }
prefix_name=$1; commit_name=$2; shift 2
case $prefix_name in */*|.*|src|builds|zig-cache|zig-global-cache|work) echo "kbv-build.sh: bad prefix name $prefix_name" >&2; exit 64 ;; esac
commit_hash=$(git -C "$moarvm_dir" rev-parse --verify --quiet "$commit_name^{commit}") \
    || { echo "kbv-build.sh: no commit $commit_name in $moarvm_dir" >&2; exit 64; }
version_text=$(git -C "$moarvm_dir" describe --tags --match='20*' "$commit_hash") \
    || { echo "kbv-build.sh: git describe failed for $commit_hash" >&2; exit 64; }
patch_files=${KBV_PATCHES:-}
for patch_file in $patch_files; do
    [ -f "$patch_file" ] || { echo "kbv-build.sh: no patch file $patch_file" >&2; exit 64; }
done

prefix_dir=$kbv_root/$prefix_name
export_dir=$kbv_root/src/$prefix_name/MoarVM
log_dir=$kbv_root/builds
build_log=$log_dir/$prefix_name.out
mkdir -p "$log_dir" "$kbv_root/zig-cache" "$kbv_root/zig-global-cache" || exit 1

# 1. the export
rm -rf "$kbv_root/src/$prefix_name"
mkdir -p "$export_dir" || exit 1
git -C "$moarvm_dir" archive "$commit_hash" | tar -x -C "$export_dir" || exit 1
git -C "$moarvm_dir" ls-tree -r "$commit_hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r submodule_hash submodule_path; do
    case $submodule_path in
        3rdparty/*) ;;
        *) echo "left out: $submodule_path" ; continue ;;
    esac
    mkdir -p "$export_dir/$submodule_path"
    git -C "$moarvm_dir/$submodule_path" archive "$submodule_hash" | tar -x -C "$export_dir/$submodule_path" \
        || { echo "kbv-build.sh: export of $submodule_path at $submodule_hash failed" >&2; exit 1; }
    echo "exported: $submodule_path $submodule_hash"
done > "$build_log" 2>&1 || { cat "$build_log" >&2; exit 1; }
# 2. the version
echo "$version_text" > "$export_dir/VERSION"
# 3. the package
if [ -d "$moarvm_dir/zig-pkg" ]; then
    command cp -a "$moarvm_dir/zig-pkg" "$export_dir/zig-pkg" || exit 1
else
    echo "no zig-pkg in $moarvm_dir: the build will want to fetch translate_c and has no network" >> "$build_log"
fi
# 4. the patches
patch_note=none
if [ -n "$patch_files" ]; then
    mkdir -p "$kbv_root/src/$prefix_name/patches"
    patch_note=
    for patch_file in $patch_files; do
        command cp -f "$patch_file" "$kbv_root/src/$prefix_name/patches/" || exit 1
        patch -p1 --batch -d "$export_dir" < "$patch_file" >> "$build_log" 2>&1 \
            || { echo "kbv-build.sh: patch $patch_file did not apply (see $build_log)" >&2; exit 1; }
        patch_note="$patch_note$(basename "$patch_file") "
    done
fi

# 5. the build
wait_for_load
load_before=$(cut -d' ' -f1 /proc/loadavg)
start_seconds=$(date +%s)
{
    echo "commit:  $commit_hash ($version_text)"
    echo "options: -Dmimalloc=false -Dstrip=false $*"
    echo "patches: $patch_note"
    echo "image:   $container_image"
} >> "$build_log"
rm -rf "$prefix_dir"
in_container -w "$export_dir" -- \
    zig build install --prefix "$prefix_dir" \
        --cache-dir "$kbv_root/zig-cache" \
        -Dmimalloc=false -Dstrip=false "$@" >> "$build_log" 2>&1
exit_status=$?
elapsed_seconds=$(( $(date +%s) - start_seconds ))
moar_version=$(in_container -- "$prefix_dir/bin/moar" --version 2>&1 | head -1)
printf '%s\t%s\texit %s\t%ss\tload %s\t%s\topts -Dmimalloc=false -Dstrip=false %s\tpatches %s\t%s\n' \
    "$(date '+%F %T %Z')" "$prefix_name" "$exit_status" "$elapsed_seconds" "$load_before" \
    "$(git -C "$moarvm_dir" rev-parse --short "$commit_hash")" "$*" "$patch_note" "$moar_version" | tee -a "$log_dir/builds.tsv"
exit "$exit_status"
