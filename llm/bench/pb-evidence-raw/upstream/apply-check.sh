#!/bin/sh
# apply-check.sh SCRATCH_DIR: whether the C parts of the ported-bugs
# interlude's C commits apply, in order, to upstream main's tree, in a
# temporary index (no working tree and no ref is touched).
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
git read-tree origin/main
for commit in 06da51ea0 d9d291a3b 43a7c6fa0 58f1ce770 344b517a2 bacb2bd5e 3431d45ce; do apply_c_part "on origin/main:" $commit; done
command cp -f "$scratch_dir/index" "$scratch_dir/index-before-array"
echo "-- the array's commits directly after those (without #2081):"
for commit in 74d00ce0b d437a4618 de0fa8faa; do apply_c_part "without #2081:" $commit; done
command cp -f "$scratch_dir/index-before-array" "$scratch_dir/index"
echo "-- with #2081's change first (the port's 6745ffde3 and 607f68f2d, VMArray.c):"
for commit in 6745ffde3 607f68f2d 74d00ce0b d437a4618 de0fa8faa 2b8dab957; do apply_c_part "after #2081:" $commit; done
echo "-- each independent group alone on origin/main:"
for group in "344b517a2" "bacb2bd5e 3431d45ce" "06da51ea0 d9d291a3b" ; do
    git read-tree origin/main
    for commit in $group; do apply_c_part "alone:" $commit; done
done
echo "-- the refusal of P6int and P6num without the width fix (43a7c6fa0, 58f1ce770 on origin/main):"
git read-tree origin/main
for commit in 43a7c6fa0 58f1ce770; do apply_c_part "without 06da51ea0:" $commit; done
