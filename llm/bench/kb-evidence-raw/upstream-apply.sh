#!/bin/sh
# upstream-apply.sh OUT_FILE: for each commit of zig-known-bugs (8ca3f7528..518e404b5,
# oldest first) that changes C outside src/zig, whether its diff of those files
# applies to upstream's tree (origin/main as the port was rebased on, fcbdd7ab7):
#   alone    git apply --cached --check on an index of fcbdd7ab7
#   stacked  the same on an index of fcbdd7ab7 with every earlier listed
#            commit that applied stacked already applied (git apply --cached)
# Only temporary index files are written (GIT_INDEX_FILE); no working tree, no
# ref, no object database write but what git apply --cached stores as blobs.
# Rows: commit, alone, stacked, C files changed, subject.
out_file=$1
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
cd "$moarvm_dir" || exit 1
temporary=$(mktemp -d) || exit 1
trap 'rm -rf "$temporary"' EXIT
GIT_INDEX_FILE=$temporary/stacked git read-tree fcbdd7ab7
printf 'commit\talone\tstacked\tfiles\tsubject\n' > "$out_file"
git rev-list --reverse --no-merges 8ca3f7528..518e404b5 -- src ':!src/zig' | while read -r commit; do
  git diff "$commit^" "$commit" -- src ':!src/zig' > "$temporary/patch"
  GIT_INDEX_FILE=$temporary/alone git read-tree fcbdd7ab7
  if GIT_INDEX_FILE=$temporary/alone git apply --cached --check "$temporary/patch" 2> /dev/null; then alone=yes; else alone=no; fi
  if GIT_INDEX_FILE=$temporary/stacked git apply --cached "$temporary/patch" 2> /dev/null; then stacked=yes; else stacked=no; fi
  files=$(git diff --name-only "$commit^" "$commit" -- src ':!src/zig' | sed 's|^src/||' | paste -sd' ')
  printf '%s\t%s\t%s\t%s\t%s\n' "$(git rev-parse --short=9 "$commit")" "$alone" "$stacked" "$files" "$(git log -1 --format=%s "$commit")" >> "$out_file"
done
