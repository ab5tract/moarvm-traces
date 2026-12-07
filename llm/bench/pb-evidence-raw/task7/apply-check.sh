#!/bin/sh
# apply-check.sh SCRATCH_DIR: whether the C parts of Task 7's two C commits
# apply to upstream main's tree on top of the stack they belong to, in a
# temporary index (no working tree and no ref is touched, nothing is
# fetched). It is pb-evidence-raw/upstream/apply-check.sh with the two
# commits added:
#   cb2293623  P6int, P6num: the text for a type that was never composed
#              and is in use (PR 4 of pb-upstream-candidates.md)
#   ef863ae07  VMArray: the text for a first compose of a type in use (PR 5)
scratch_dir=$1
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM || exit 1
GIT_INDEX_FILE=$scratch_dir/index; export GIT_INDEX_FILE
c_files="src/6model/6model.h src/6model/reprs/P6int.c src/6model/reprs/P6int.h src/6model/reprs/P6num.c src/6model/reprs/P6num.h src/6model/reprs/P6str.c src/6model/reprs/P6opaque.c src/6model/reprs/VMArray.c src/spesh/args.c"
apply_c_part() {
    label=$1; commit=$2
    # shellcheck disable=SC2086
    git diff "$commit^" "$commit" -- $c_files > "$scratch_dir/$commit.patch"
    if git apply --cached --check "$scratch_dir/$commit.patch" 2> "$scratch_dir/$commit.err"; then
        git apply --cached "$scratch_dir/$commit.patch"
        echo "$label $commit: applies ($(grep -c '^@@' "$scratch_dir/$commit.patch") hunks in $(grep -c '^diff --git' "$scratch_dir/$commit.patch") files)"
    else
        echo "$label $commit: DOES NOT APPLY: $(head -3 "$scratch_dir/$commit.err" | tr '\n' ' ')"
    fi
}
echo "base: origin/main $(git rev-parse --short origin/main)"
echo "-- PR 1 and PR 4 with Task 7's commit last:"
git read-tree origin/main
for commit in 06da51ea0 d9d291a3b 43a7c6fa0 58f1ce770 cb2293623; do apply_c_part "on origin/main:" $commit; done
echo "-- on top of that, #2081's change (the port's 6745ffde3 and 607f68f2d) and PR 5 with Task 7's commit last:"
for commit in 6745ffde3 607f68f2d 74d00ce0b d437a4618 de0fa8faa 2b8dab957 ef863ae07; do apply_c_part "after #2081:" $commit; done
echo "-- Task 7's commits without the refusals they reword:"
git read-tree origin/main
for commit in 06da51ea0 d9d291a3b 43a7c6fa0 cb2293623; do apply_c_part "without 58f1ce770:" $commit; done
for commit in 6745ffde3 607f68f2d 74d00ce0b ef863ae07; do apply_c_part "without d437a4618:" $commit; done
