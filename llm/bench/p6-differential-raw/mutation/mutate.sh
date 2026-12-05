#!/bin/sh
# mutate.sh MUTATION PREFIX_NAME [ZIG BUILD OPTION...]: build a control-like
# prefix (-Dzig-reprs=VMArray plus the given options) from a P6str.c that
# carries one deliberate defect (apply-mutation.py), and restore the file.
#
# The file is restored with `git checkout` straight after the build, whether
# the build worked or not, and the script fails (exit 2) if `git status` then
# shows any change under src/. It refuses to start when src/ is not clean, so
# two mutations are never in the file together. The mutation as a diff is
# kept beside this script as <MUTATION>.diff. The build goes through
# p6-prefixes-raw/build.sh (load under 2.0, MemoryMax=10G, a row in
# .superpowers/p6/builds/builds.tsv).
mutation=$1; prefix_name=$2; shift 2
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
source_file=src/6model/reprs/P6str.c
raw_dir=$(cd "$(dirname "$0")" && pwd)
cd "$moarvm_dir" || exit 1
if [ -n "$(git status --short -- src/6model/reprs/ src/gc/ src/core/ src/spesh/)" ]; then
    echo "mutate.sh: the library sources are not clean; not starting" >&2
    git status --short -- src/ >&2
    exit 1
fi
if ! python3 "$raw_dir/apply-mutation.py" "$mutation" "$source_file"; then
    git checkout -- "$source_file"
    exit 1
fi
git diff -- "$source_file" > "$raw_dir/$mutation.diff"
sh traces/llm/bench/p6-prefixes-raw/build.sh "$prefix_name -Dzig-reprs=VMArray $*"
build_status=$?
git checkout -- "$source_file"
if [ -n "$(git status --short -- "$source_file")" ] || [ -n "$(git diff --stat -- "$source_file")" ]; then
    echo "mutate.sh: $source_file IS STILL MODIFIED" >&2
    exit 2
fi
echo "mutate.sh: $mutation built into $prefix_name (build exit $build_status); $source_file restored"
exit $build_status
