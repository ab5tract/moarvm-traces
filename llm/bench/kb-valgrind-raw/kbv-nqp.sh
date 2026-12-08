#!/bin/bash
# kbv-nqp.sh PREFIX_NAME [NQP_COMMIT]: nqp built and installed in the
# container against the prefix $KBV_ROOT/PREFIX_NAME that kbv-build.sh
# made (record: kb-valgrind.md). With KBV_RAKUDO=<a commit of the Rakudo
# checkout> Rakudo is built and installed after it.
#
#   NQP_COMMIT  a commit of the nqp checkout (default HEAD)
#
# A runner built on the host is linked against the host's C library and
# does not start in the container, so nqp is built there: bin/nqp and
# bin/nqp-m of the prefix are the container's, linked by `zig cc` (the
# `cc` of the prefix's nqp::backendconfig) against the prefix's libmoar.
#
# The nqp and Rakudo checkouts are not built in and their working trees are
# not read: `git archive` of the commit, and of the nqp-configure submodule
# at the commit it records, is unpacked into $KBV_ROOT/src/PREFIX_NAME/nqp
# (and .../rakudo). An export has no .git, so its VERSION file is given
# what `git describe --tags` prints for the commit (Rakudo's Configure.pl
# compares nqp's version with the one it wants). Rakudo's export has no
# t/spec (roast is a checkout of its own, not a submodule).
#
# In the container, without network, with MemoryMax of kbv-settings.sh:
#   perl Configure.pl --backends=moar --with-moar=<prefix>/bin/moar --prefix=<prefix>
#   make && make install
# and for Rakudo
#   perl Configure.pl --backends=moar --with-nqp=<prefix>/bin/nqp --prefix=<prefix>
#   make && make install
# Output: $KBV_ROOT/builds/PREFIX_NAME.nqp.out (.rakudo.out); one row per
# project is appended to $KBV_ROOT/builds/builds.tsv. Before each build the
# 1-minute load must be under 2.0. Exit status: the build's; 64 on misuse.
set -u
script_dir=$(cd "$(dirname "$0")" && pwd)
. "$script_dir/kbv-settings.sh"
[ $# -ge 1 ] || { echo "usage: kbv-nqp.sh PREFIX_NAME [NQP_COMMIT]" >&2; exit 64; }
prefix_name=$1
nqp_checkout=${KBV_NQP_DIR:-$(cd "$moarvm_dir/.." && pwd)}
rakudo_checkout=${KBV_RAKUDO_DIR:-$(cd "$moarvm_dir/../.." && pwd)}
prefix_dir=$kbv_root/$prefix_name
[ -x "$prefix_dir/bin/moar" ] || { echo "kbv-nqp.sh: no $prefix_dir/bin/moar (kbv-build.sh makes it)" >&2; exit 64; }
log_dir=$kbv_root/builds

# export_project CHECKOUT COMMIT EXPORT_DIR: the commit and its submodules
# under 3rdparty/, and the VERSION file. Prints the commit's short hash.
export_project() {
    checkout_dir=$1; commit_name=$2; export_dir=$3
    commit_hash=$(git -C "$checkout_dir" rev-parse --verify --quiet "$commit_name^{commit}") \
        || { echo "kbv-nqp.sh: no commit $commit_name in $checkout_dir" >&2; return 64; }
    rm -rf "$export_dir"; mkdir -p "$export_dir" || return 1
    git -C "$checkout_dir" archive "$commit_hash" | tar -x -C "$export_dir" || return 1
    git -C "$checkout_dir" ls-tree -r "$commit_hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r submodule_hash submodule_path; do
        case $submodule_path in 3rdparty/*) ;; *) continue ;; esac
        mkdir -p "$export_dir/$submodule_path"
        git -C "$checkout_dir/$submodule_path" archive "$submodule_hash" | tar -x -C "$export_dir/$submodule_path" || exit 1
    done || return 1
    git -C "$checkout_dir" describe --tags "$commit_hash" > "$export_dir/VERSION" || return 1
    git -C "$checkout_dir" rev-parse --short "$commit_hash"
}
# build_project NAME EXPORT_DIR SHORT_HASH CONFIGURE_OPTION...
build_project() {
    project_name=$1; export_dir=$2; short_hash=$3; shift 3
    build_log=$log_dir/$prefix_name.$project_name.out
    wait_for_load
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    start_seconds=$(date +%s)
    in_container -w "$export_dir" -- \
        sh -c 'perl Configure.pl --backends=moar "$@" && make && make install' configure "$@" > "$build_log" 2>&1
    exit_status=$?
    elapsed_seconds=$(( $(date +%s) - start_seconds ))
    printf '%s\t%s\texit %s\t%ss\tload %s\t%s %s\topts %s\n' "$(date '+%F %T %Z')" "$prefix_name" "$exit_status" \
        "$elapsed_seconds" "$load_before" "$project_name" "$short_hash" "$*" | tee -a "$log_dir/builds.tsv"
    return "$exit_status"
}

nqp_export=$kbv_root/src/$prefix_name/nqp
nqp_hash=$(export_project "$nqp_checkout" "${2:-HEAD}" "$nqp_export") || exit $?
build_project nqp "$nqp_export" "$nqp_hash" --with-moar="$prefix_dir/bin/moar" --prefix="$prefix_dir" || exit $?
if [ -n "${KBV_RAKUDO:-}" ]; then
    rakudo_export=$kbv_root/src/$prefix_name/rakudo
    rakudo_hash=$(export_project "$rakudo_checkout" "$KBV_RAKUDO" "$rakudo_export") || exit $?
    build_project rakudo "$rakudo_export" "$rakudo_hash" --with-nqp="$prefix_dir/bin/nqp" --prefix="$prefix_dir" || exit $?
fi
