#!/bin/bash
# build.sh NAME [ZIG_BUILD_OPTION...]: zig build install in the export
# src/NAME/MoarVM into prefix .superpowers/ob13/NAME, after the load is
# under 2.0, under a 10G memory scope. Row appended to builds/builds.tsv.
set -u
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
root=$moarvm_dir/.superpowers/ob13
name=$1; shift
PB_BUILD_MAX_LOAD=${PB_BUILD_MAX_LOAD:-12}
until awk -v max_load="${PB_BUILD_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
start=$(date +%s)
cd "$root/src/$name/MoarVM" || exit 1
rm -rf "$root/$name"
systemd-run --user --scope -q -p MemoryMax=10G \
  zig build install --prefix "$root/$name" --cache-dir "$root/zig-cache" "$@" > "$root/builds/$name.out" 2>&1
status=$?
printf '%s\t%s\texit %s\t%ss\tload %s\topts %s\t%s\n' "$(date '+%F %T')" "$name" "$status" "$(( $(date +%s) - start ))" "$load_before" "$*" "$("$root/$name/bin/moar" --version 2>&1 | head -1)" >> "$root/builds/builds.tsv"
exit $status
