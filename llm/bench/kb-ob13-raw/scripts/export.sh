#!/bin/bash
# export.sh NAME COMMIT: git archive COMMIT (and its 3rdparty submodules at
# their recorded commits) into .superpowers/ob13/src/NAME/MoarVM, as
# kbv-build.sh does, without building.
set -u
moarvm_dir=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
root=$moarvm_dir/.superpowers/ob13
name=$1; commit=$2
hash=$(git -C "$moarvm_dir" rev-parse --verify "$commit^{commit}") || exit 64
export_dir=$root/src/$name/MoarVM
rm -rf "$root/src/$name"; mkdir -p "$export_dir"
git -C "$moarvm_dir" archive "$hash" | tar -x -C "$export_dir" || exit 1
git -C "$moarvm_dir" ls-tree -r "$hash" | awk '$2 == "commit" { print $3, $4 }' | while read -r sub_hash sub_path; do
  case $sub_path in 3rdparty/*) ;; *) continue ;; esac
  mkdir -p "$export_dir/$sub_path"
  git -C "$moarvm_dir/$sub_path" archive "$sub_hash" | tar -x -C "$export_dir/$sub_path" || exit 1
done
git -C "$moarvm_dir" describe --tags --match='20*' "$hash" > "$export_dir/VERSION"
command cp -a "$moarvm_dir/zig-pkg" "$export_dir/zig-pkg"
echo "exported $hash to $export_dir"
