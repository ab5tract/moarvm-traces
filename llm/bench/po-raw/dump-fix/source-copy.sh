#!/bin/sh
# P6opaque campaign (po), Task 6's fix wave: a copy of the MoarVM source to
# build with Perl's Configure.pl away from the checkout, so that neither
# the build nor its cleaning touches the checkout (a --zig Makefile's
# `make realclean` removes zig-out and .zig-cache of the directory it runs
# in).
#   source-copy.sh <destination directory, which must not exist> [<commit>]
# The copy is `git archive HEAD` of MoarVM and of each 3rdparty submodule,
# then every file of the working tree that differs from HEAD (the
# held-back line of build/sources.list; changes not yet committed), traces
# left out. With a commit it is `git archive <commit>` of MoarVM, the
# 3rdparty submodules as they are checked out, and nothing from the
# working tree. It has no .git: Configure.pl takes the version from
# VERSION. source-copy.txt in the copy says what it was made from.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
destination=${1:?usage: source-copy.sh <destination directory>}
[ -e "$destination" ] && { echo "$destination exists" >&2; exit 1; }
commit=${2:-}
mkdir -p "$destination" || exit 1
git -C "$moarvm_dir" archive "${commit:-HEAD}" | tar -x -C "$destination" || exit 1
git -C "$moarvm_dir" submodule status | awk '{print $2}' | grep '^3rdparty/' | while read -r submodule; do
    git -C "$moarvm_dir/$submodule" archive HEAD | tar -x -C "$destination/$submodule" || exit 1
done
if [ -n "$commit" ]; then
    echo "MoarVM $(git -C "$moarvm_dir" rev-parse --short "$commit"), nothing from the working tree" > "$destination/source-copy.txt"
else
    {
        echo "MoarVM $(git -C "$moarvm_dir" rev-parse --short HEAD), and from the working tree:"
        git -C "$moarvm_dir" diff --stat HEAD -- . ':!traces'
    } > "$destination/source-copy.txt"
    git -C "$moarvm_dir" diff --name-only HEAD -- . ':!traces' | while read -r changed_file; do
        command cp -f "$moarvm_dir/$changed_file" "$destination/$changed_file" || exit 1
    done
fi
cat "$destination/source-copy.txt"
