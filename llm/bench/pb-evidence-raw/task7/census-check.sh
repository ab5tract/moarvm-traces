#!/bin/sh
# census-check.sh WORK_DIR OUT_DIR: where the difference between the
# specialiser's census of p6int-diff.nqp at the campaign's tip (Task 5's
# kept head-p6int-spesh-<i>.census, build pb1-zz, the program as it was) and
# at Task 7's tip (build pb2-zz, the program with Task 7's two new cases)
# comes from: the program or the library.
#
#   old library, new program   pb1-zz runs the program of the working tree;
#                              its census is compared with Task 7's kept
#                              census of pb2-zz (task7/diff-c4, head, run 1)
#   new library, old program   pb2-zz runs the program as it was at the
#                              commit pb1-zz was built at (2b8dab957; the
#                              file did not change up to the campaign's
#                              tip), copied to WORK_DIR under its own name;
#                              its census is compared with Task 5's kept
#                              census of pb1-zz (task5/diff-c4, head, run 1)
#
# The runs are diff.sh's: the same runner, MVM_SPESH_BLOCKING=1, the
# specialiser's log to a file that is removed once the census is made, and
# tools/bench/repr/spesh-census.py. WORK_DIR is outside every repository;
# OUT_DIR gets the two censuses, the two programs' outputs and result.txt.
set -u
work_dir=$1 out_dir=$2
root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
kept=$root/.superpowers/pb
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
old_program_commit=2b8dab957
mkdir -p "$work_dir/old-program" "$out_dir"
cd "$root" || exit 1
git show "$old_program_commit:tools/bench/repr/p6int-diff.nqp" > "$work_dir/old-program/p6int-diff.nqp"
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')

# census_of NAME PREFIX PROGRAM_PATH
census_of() {
    name=$1 prefix=$2 program_path=$3
    spesh_log_file=$work_dir/$name.spesh.log
    status=0
    # shellcheck disable=SC2086
    env $scrub LD_LIBRARY_PATH="$prefix/lib" MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG="$spesh_log_file" \
        systemd-run --user --scope -q -p MemoryMax=8G timeout 900 "$nqp" "$program_path" \
        > "$out_dir/$name.out" 2> "$out_dir/$name.err" || status=$?
    python3 tools/bench/repr/spesh-census.py "$spesh_log_file" p6int-diff.nqp > "$out_dir/$name.census"
    rm -f "$spesh_log_file"
    echo "$name: exit $status, $(wc -l < "$out_dir/$name.out") lines, $(wc -c < "$out_dir/$name.err") bytes on stderr, census $(wc -l < "$out_dir/$name.census") lines"
}
{
    echo "MoarVM $(git rev-parse --short HEAD); the old program is $old_program_commit:tools/bench/repr/p6int-diff.nqp"
    census_of old-library-new-program "$kept/pb1-zz" tools/bench/repr/p6int-diff.nqp
    census_of new-library-old-program "$kept/pb2-zz" "$work_dir/old-program/p6int-diff.nqp"
    cmp "$out_dir/old-library-new-program.census" "$kept/task7/diff-c4/head-p6int-spesh-1.census"
    echo "old library, new program against Task 7's census of pb2-zz: cmp exit $?"
    cmp "$out_dir/new-library-old-program.census" "$kept/task5/diff-c4/head-p6int-spesh-1.census"
    echo "new library, old program against Task 5's census of pb1-zz: cmp exit $?"
    cmp "$out_dir/old-library-new-program.out" "$kept/task7/diff-c4/head-p6int-spesh-1.out" > /dev/null
    echo "old library, new program: the output against Task 7's of pb2-zz: cmp exit $? ($(diff "$out_dir/old-library-new-program.out" "$kept/task7/diff-c4/head-p6int-spesh-1.out" | grep -c '^<') lines differ)"
    cmp "$out_dir/new-library-old-program.out" "$kept/task5/diff-c4/head-p6int-spesh-1.out" > /dev/null
    echo "new library, old program: the output against Task 5's of pb1-zz: cmp exit $? ($(diff "$out_dir/new-library-old-program.out" "$kept/task5/diff-c4/head-p6int-spesh-1.out" | grep -c '^<') lines differ)"
} > "$out_dir/result.txt" 2>&1
cat "$out_dir/result.txt"
