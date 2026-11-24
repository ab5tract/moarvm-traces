#!/bin/sh
# ob-profile-raw/build-unstripped.sh NAME COMMIT: an unstripped C-array
# build (-Dzig-reprs=false -Dstrip=false) of COMMIT into
# /tmp/claude-1000/NAME, from a `git archive COMMIT` copy under
# /tmp/claude-1000/NAME-src, as ob-repro/build-prefixes.sh builds ob-c
# (3rdparty submodules at the commits COMMIT records, P's zig-pkg copied,
# load below 2.0, MemoryMax=8G). One line in build/builds.tsv.
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
O=$M/traces/llm/bench/ob-profile-raw/build; mkdir -p "$O"
[ $# -eq 2 ] || { echo "usage: build-unstripped.sh NAME COMMIT" >&2; exit 64; }
name=$1; commit=$(git -C "$M" rev-parse --short "$2") || exit 1
case $name in prof-*) ;; *) echo "NAME must start with prof-" >&2; exit 64 ;; esac
cd "$M" || exit 1
src=/tmp/claude-1000/$name-src; prefix=/tmp/claude-1000/$name
rm -rf "${src:?}" "${prefix:?}"; mkdir -p "$src"
git archive "$commit" | tar -x -C "$src" || exit 1
for m in $(git ls-tree "$commit" 3rdparty/ | awk '$2=="commit"{print $4}'); do
  mkdir -p "$src/$m"; git -C "$m" archive "$(git ls-tree "$commit" "$m" | awk '{print $3}')" | tar -x -C "$src/$m" || exit 1
done
cp -a "$M/zig-pkg" "$src/zig-pkg" || exit 1
until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do sleep 60; done
l=$(cut -d' ' -f1 /proc/loadavg)
rm -f "$src/src/gen/config.h" "$src/src/gen/config.c" "$src/src/gen/config.o"
s=$(date +%s)
( cd "$src" && env -u LD_LIBRARY_PATH systemd-run --user --scope -q -p MemoryMax=8G zig build install --prefix "$prefix" -Dzig-reprs=false -Dstrip=false ) > "$O/$name.out" 2>&1
rc=$?
printf '%s\t%s\texit %s\t%ss\tload %s\tcommit %s\topts -Dzig-reprs=false -Dstrip=false\n' "$(date '+%F %T %Z')" "$name" $rc $(( $(date +%s) - s )) "$l" "$commit" | tee -a "$O/builds.tsv"
exit $rc
