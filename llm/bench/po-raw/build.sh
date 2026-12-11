#!/bin/sh
# P6opaque campaign (po): build prefixes one at a time from the checked-out
# commit (pb-base-raw/build.sh; records under traces/llm/bench/po-raw/).
#   build.sh "<name> <zig build options>" ...
# <name> is a directory under <MoarVM>/.superpowers/pb/, or an absolute path.
# Without arguments: the three prefixes of the branch's start (plan, Global
# Constraints, "Prefixes").
# Before each build: the 1-minute load must be under 2.0, or under
# PB_BUILD_MAX_LOAD when that is set (for a development build beside an
# evidence job; never for a build whose timing is measured) (polled every 60 s,
# the waits go to builds.log) and src/gen/config.* is removed. Each build
# runs under MemoryMax=10G. One row per build is appended to builds.tsv:
#   completion time, name, exit status, seconds, load before, options, moar --version
# Stops at the first build that fails.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
log_dir=$moarvm_dir/traces/llm/bench/po-raw; mkdir -p "$log_dir"; mkdir -p "$prefix_root"
cd $moarvm_dir || exit 1
list() {
  if [ $# -gt 0 ]; then for line in "$@"; do echo "$line"; done; else cat <<LIST
pb0-c4 -Dzig-reprs=false
pb0-c3 -Dzig-reprs=VMArray
pb0-zz
LIST
  fi
}
list "$@" | while read -r name build_options; do
  case $name in /*) prefix=$name; name=$(basename "$name") ;; *) prefix=$prefix_root/$name ;; esac
  until awk -v max_load="${PB_BUILD_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do echo "$name: load $(cut -d' ' -f1 /proc/loadavg), waiting" >> "$log_dir/builds.log"; timeout 60 tail -f /dev/null; done
  load_before=$(cut -d' ' -f1 /proc/loadavg)
  rm -f src/gen/config.h src/gen/config.c src/gen/config.o
  start_seconds=$(date +%s)
  # shellcheck disable=SC2086
  systemd-run --user --scope -q -p MemoryMax=10G zig build install --prefix "$prefix" $build_options > "$log_dir/$name.out" 2>&1
  exit_status=$?
  elapsed_seconds=$(( $(date +%s) - start_seconds ))
  moar_version=$("$prefix/bin/moar" --version 2>&1)
  printf '%s\t%s\texit %s\t%ss\tload %s\topts %s\t%s\t%s\n' "$(date '+%F %T %Z')" "$name" $exit_status $elapsed_seconds "$load_before" "$build_options" "$moar_version" "$(git rev-parse --short HEAD)" | tee -a "$log_dir/builds.tsv"
  [ $exit_status = 0 ] || exit 1
done
