#!/bin/sh
# p6 campaign (P6int, P6num, P6str in Zig): build prefixes one at a time from
# the checked-out commit (va-prefixes-raw/build.sh with this campaign's
# destination and list). Without arguments it builds the four base prefixes
# of Task 1; arguments replace the list:
#   build.sh "<name> <zig build options>" ...
# <name> is a directory under <MoarVM>/.superpowers/p6/, or an absolute path.
# Before each build: the 1-minute load must be under 2.0 (polled every 60 s,
# the waits go to builds.log) and src/gen/config.* is removed. Each build
# runs under MemoryMax=10G. One row per build is appended to builds.tsv:
#   completion time, name, exit status, seconds, load before, options, moar --version
# Stops at the first build that fails.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/p6
log_dir=$prefix_root/builds; mkdir -p "$log_dir"
cd $moarvm_dir || exit 1
list() {
  if [ $# -gt 0 ]; then for line in "$@"; do echo "$line"; done; else cat <<LIST
b-zz-base
b-zz-orcl -Dgc-debug=1
b-cc-base -Dzig-gc=false
b-cc-orcl -Dzig-gc=false -Dgc-debug=1
LIST
  fi
}
list "$@" | while read -r name build_options; do
  case $name in /*) prefix=$name; name=$(basename "$name") ;; *) prefix=$prefix_root/$name ;; esac
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do echo "$name: load $(cut -d' ' -f1 /proc/loadavg), waiting" >> "$log_dir/builds.log"; sleep 60; done
  load_before=$(cut -d' ' -f1 /proc/loadavg)
  rm -f src/gen/config.h src/gen/config.c src/gen/config.o
  start_seconds=$(date +%s)
  # shellcheck disable=SC2086
  systemd-run --user --scope -q -p MemoryMax=10G zig build install --prefix "$prefix" $build_options > "$log_dir/$name.out" 2>&1
  exit_status=$?
  elapsed_seconds=$(( $(date +%s) - start_seconds ))
  moar_version=$("$prefix/bin/moar" --version 2>&1)
  printf '%s\t%s\texit %s\t%ss\tload %s\topts %s\t%s\n' "$(date '+%F %T %Z')" "$name" $exit_status $elapsed_seconds "$load_before" "$build_options" "$moar_version" | tee -a "$log_dir/builds.tsv"
  [ $exit_status = 0 ] || exit 1
done
