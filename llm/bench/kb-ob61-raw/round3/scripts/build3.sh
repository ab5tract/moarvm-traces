#!/bin/bash
# build.sh NAME [ZIG_BUILD_OPTION...]: zig build install in the export
# src/NAME/MoarVM into prefix .superpowers/ob61/NAME, after the load is (round 3: 4.0)
# under 2.0, under a 10G memory scope. Row appended to builds/builds.tsv.
set -u
export PB_BUILD_MAX_LOAD=12
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
root=$moarvm_dir/.superpowers/ob61
name=$1; shift
until awk '{ exit !($1 < 4.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
start=$(date +%s)
cd "$root/src/$name/MoarVM" || exit 1
rm -rf "$root/$name"
systemd-run --user --scope -q -p MemoryMax=10G \
  zig build install --prefix "$root/$name" --cache-dir "$root/zig-cache" "$@" > "$root/builds/$name.out" 2>&1
status=$?
printf '%s\t%s\texit %s\t%ss\tload %s\topts %s\t%s\n' "$(date '+%F %T')" "$name" "$status" "$(( $(date +%s) - start ))" "$load_before" "$*" "$("$root/$name/bin/moar" --version 2>&1 | head -1)" >> "$root/builds/builds.tsv"
exit $status
