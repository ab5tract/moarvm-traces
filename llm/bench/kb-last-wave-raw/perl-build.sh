#!/bin/sh
# The last wave (OB188), a copy of kb-task7-raw/perl-build.sh with its own
# root (.superpowers/pb/kbw2-perl): the Perl build path (Configure.pl + make) of a commit,
# from a `git archive` export, never the working tree.
#   perl-build.sh NAME COMMIT [Configure.pl option ...]
# 1. `git archive COMMIT` and every submodule under 3rdparty/ at the commit
#    COMMIT records for it go to $root/src/NAME/MoarVM (removed first); the
#    export has no .git, so Configure.pl reads VERSION, which is given what
#    `git describe --tags --match=20* COMMIT` prints; the checkout's zig-pkg/
#    (the translate_c package, for --zig) is copied in.
# 2. After the 1-minute load is under ${KB7_MAX_LOAD:-2.0}, under
#    MemoryMax=10G: perl Configure.pl --prefix=$root/NAME <options>, then
#    make -j12, then make install. The output: $root/builds/NAME.out; a row
#    in $root/builds/builds.tsv: time, name, exit, seconds, load, commit,
#    options, moar --version.
set -u
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
root=$moarvm_dir/.superpowers/pb/kbw2-perl
[ $# -ge 2 ] || { echo "usage: perl-build.sh NAME COMMIT [option ...]" >&2; exit 64; }
name=$1; commit_name=$2; shift 2
commit_hash=$(git -C "$moarvm_dir" rev-parse --verify --quiet "$commit_name^{commit}") || exit 64
version_text=$(git -C "$moarvm_dir" describe --tags --match='20*' "$commit_hash") || exit 64
export_dir=$root/src/$name/MoarVM
prefix_dir=$root/$name
build_log=$root/builds/$name.out
mkdir -p "$root/builds" || exit 1
rm -rf "$root/src/$name" "$prefix_dir"
mkdir -p "$export_dir" || exit 1
git -C "$moarvm_dir" archive "$commit_hash" | tar -x -C "$export_dir" || exit 1
git -C "$moarvm_dir" ls-tree -r "$commit_hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r submodule_hash submodule_path; do
    case $submodule_path in 3rdparty/*) ;; *) echo "left out: $submodule_path"; continue ;; esac
    mkdir -p "$export_dir/$submodule_path"
    git -C "$moarvm_dir/$submodule_path" archive "$submodule_hash" | tar -x -C "$export_dir/$submodule_path" || exit 1
    echo "exported: $submodule_path $submodule_hash"
done > "$build_log" 2>&1 || { cat "$build_log" >&2; exit 1; }
echo "$version_text" > "$export_dir/VERSION"
command cp -a "$moarvm_dir/zig-pkg" "$export_dir/zig-pkg" || exit 1
until awk -v max_load="${KB7_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
{
    echo "commit:  $commit_hash ($version_text)"
    echo "options: --prefix=$prefix_dir $*"
    echo "load:    $load_before $(date '+%F %T')"
} >> "$build_log"
start_seconds=$(date +%s)
cd "$export_dir" || exit 1
systemd-run --user --scope -q -p MemoryMax=10G \
    sh -c 'perl Configure.pl "$@" && make -j12 && make install' configure --prefix="$prefix_dir" "$@" >> "$build_log" 2>&1 < /dev/null
exit_status=$?
elapsed_seconds=$(( $(date +%s) - start_seconds ))
echo "exit $exit_status $(date '+%T')" >> "$build_log"
moar_version=$("$prefix_dir/bin/moar" --version 2>&1 | head -1)
printf '%s\t%s\texit %s\t%ss\tload %s\t%s\topts %s\t%s\n' "$(date '+%F %T %Z')" "$name" "$exit_status" "$elapsed_seconds" \
    "$load_before" "$(git -C "$moarvm_dir" rev-parse --short "$commit_hash")" "$*" "$moar_version" | tee -a "$root/builds/builds.tsv"
exit "$exit_status"
