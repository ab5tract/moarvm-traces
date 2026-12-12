#!/bin/sh
# P6opaque campaign (po), Task 2 Step 6: build the comparison prefix
# po-b-base (default options) at the branch's start 0db6c385c from a
# `git archive` copy, so that nothing is checked out in the main checkout
# (ob-repro/build-prefixes.sh's recipe: the 3rdparty submodules at the
# commits the tree records, P's git-ignored zig-pkg/ copied in, the traces
# submodule left out). Otherwise as po-raw/build.sh: wait for the 1-minute
# load under 2.0 or PB_BUILD_MAX_LOAD, rm -f src/gen/config.{h,c,o} (in the
# copy), zig build install under MemoryMax=10G, one row in po-raw/builds.tsv
# (the last field is the commit built). Without .git the version comes from
# the VERSION file, so `moar --version` names no commit; the row does.
#   build-base.sh [COMMIT [NAME [OPTIONS]]]   default 0db6c385c po-b-base ""
#   COPY_ROOT (environment) is where the copy goes (default the job dir below).
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
log_dir=$moarvm_dir/traces/llm/bench/po-raw
commit=${1:-0db6c385c}; name=${2:-po-b-base}; build_options=${3:-}
copy_root=${COPY_ROOT:-/home/longwalker/.claude/jobs/141b3e12/tmp}
src=$copy_root/src-$name
prefix=$moarvm_dir/.superpowers/pb/$name
cd "$moarvm_dir" || exit 1
commit=$(git rev-parse --short "$commit^{commit}") || exit 1
rm -rf "${src:?}" "${prefix:?}"
mkdir -p "$src"
git archive "$commit" | tar -x -C "$src" || exit 1
for module in $(git ls-tree "$commit" 3rdparty/ | awk '$2=="commit"{print $4}'); do
  mkdir -p "$src/$module"
  git -C "$moarvm_dir/$module" archive "$(git ls-tree "$commit" "$module" | awk '{print $3}')" | tar -x -C "$src/$module" || exit 1
done
[ -d "$moarvm_dir/zig-pkg" ] || { echo "build-base.sh: $moarvm_dir/zig-pkg missing" >&2; exit 1; }
cp -a "$moarvm_dir/zig-pkg" "$src/zig-pkg" || exit 1
until awk -v max_load="${PB_BUILD_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do echo "$name: load $(cut -d' ' -f1 /proc/loadavg), waiting" >> "$log_dir/builds.log"; timeout 60 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
rm -f "$src/src/gen/config.h" "$src/src/gen/config.c" "$src/src/gen/config.o"
start_seconds=$(date +%s)
# shellcheck disable=SC2086
( cd "$src" && env -u LD_LIBRARY_PATH systemd-run --user --scope -q -p MemoryMax=10G zig build install --prefix "$prefix" $build_options ) > "$log_dir/$name.out" 2>&1
exit_status=$?
elapsed_seconds=$(( $(date +%s) - start_seconds ))
moar_version=$("$prefix/bin/moar" --version 2>&1)
printf '%s\t%s\texit %s\t%ss\tload %s\topts %s\t%s\t%s\n' "$(date '+%F %T %Z')" "$name" $exit_status $elapsed_seconds "$load_before" "$build_options" "$moar_version" "$commit (git archive copy)" | tee -a "$log_dir/builds.tsv"
[ $exit_status = 0 ] || exit 1
nm -D --defined-only "$prefix/lib/libmoar.so" | awk '{print $3}' | sort > "$log_dir/exports-$name.txt"
