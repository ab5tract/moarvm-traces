#!/bin/sh
# Task 7, OB15b: nqp against a prefix of perl-build.sh, from a `git archive`
# export of the nqp checkout's HEAD (and its 3rdparty/ submodules at the
# commits HEAD records), never the nqp checkout.
#   nqp-build.sh NAME
# Export: $root/src/NAME/nqp (removed first). After the 1-minute load is
# under ${KB7_MAX_LOAD:-2.0}, under MemoryMax=10G:
#   perl Configure.pl --backends=moar --with-moar=$root/NAME/bin/moar --prefix=$root/NAME
#   make -j12 && make install && make test
# Output: $root/builds/NAME-nqp.out; a row in $root/builds/builds.tsv.
set -u
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
nqp_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
root=$moarvm_dir/.superpowers/pb/kb7-perl
[ $# -eq 1 ] || { echo "usage: nqp-build.sh NAME" >&2; exit 64; }
name=$1
prefix_dir=$root/$name
[ -x "$prefix_dir/bin/moar" ] || { echo "nqp-build.sh: no $prefix_dir/bin/moar" >&2; exit 64; }
commit_hash=$(git -C "$nqp_dir" rev-parse HEAD) || exit 1
version_text=$(git -C "$nqp_dir" describe --tags "$commit_hash") || exit 1
export_dir=$root/src/$name/nqp
build_log=$root/builds/$name-nqp.out
rm -rf "$export_dir"
mkdir -p "$export_dir" || exit 1
git -C "$nqp_dir" archive "$commit_hash" | tar -x -C "$export_dir" || exit 1
git -C "$nqp_dir" ls-tree -r "$commit_hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r submodule_hash submodule_path; do
    case $submodule_path in 3rdparty/*) ;; *) echo "left out: $submodule_path"; continue ;; esac
    mkdir -p "$export_dir/$submodule_path"
    git -C "$nqp_dir/$submodule_path" archive "$submodule_hash" | tar -x -C "$export_dir/$submodule_path" || exit 1
    echo "exported: $submodule_path $submodule_hash"
done > "$build_log" 2>&1 || { cat "$build_log" >&2; exit 1; }
echo "$version_text" > "$export_dir/VERSION"
until awk -v max_load="${KB7_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
echo "nqp commit: $commit_hash ($version_text); load $load_before $(date '+%F %T')" >> "$build_log"
start_seconds=$(date +%s)
cd "$export_dir" || exit 1
systemd-run --user --scope -q -p MemoryMax=10G \
    sh -c 'perl Configure.pl --backends=moar --with-moar="$1/bin/moar" --prefix="$1" && make -j12 && make install && make test' configure "$prefix_dir" >> "$build_log" 2>&1 < /dev/null
exit_status=$?
elapsed_seconds=$(( $(date +%s) - start_seconds ))
echo "exit $exit_status $(date '+%T')" >> "$build_log"
printf '%s\t%s-nqp\texit %s\t%ss\tload %s\tnqp %s\t%s\n' "$(date '+%F %T %Z')" "$name" "$exit_status" "$elapsed_seconds" \
    "$load_before" "$(git -C "$nqp_dir" rev-parse --short "$commit_hash")" "$(grep -m1 '^Result:' "$build_log")" | tee -a "$root/builds/builds.tsv"
exit "$exit_status"
