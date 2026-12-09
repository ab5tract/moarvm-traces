#!/bin/zsh
# build-export.sh NAME [ZIG_BUILD_OPTION...]: exports MoarVM 240095695 (and
# its 3rdparty submodules at their recorded commits, as kb-ob61-raw's
# export.sh does) into a mktemp -d directory, instruments the export with
# ob56-instrument.py beside this file, and runs zig build install into
# <MoarVM>/.superpowers/pb/NAME (the way pb-base-raw/build.sh does: load
# under PB_BUILD_MAX_LOAD or 2.0 first, src/gen/config.* absent, MemoryMax=10G
# scope). The working tree is not touched. The export is removed afterwards;
# the prefix stays until removed by hand. One row goes to builds.tsv beside
# this file.
moarvm_dir=${0:A:h:h:h:h:h:h}
commit=240095695
name=$1; shift
export_root=$(mktemp -d /tmp/claude-1000/kbt-export.XXXXXX) || exit 1
export_dir=$export_root/MoarVM
mkdir -p $export_dir
git -C $moarvm_dir archive $commit | tar -x -C $export_dir || exit 1
git -C $moarvm_dir ls-tree -r $commit | awk '$2 == "commit" { print $3, $4 }' | while read -r sub_hash sub_path; do
  case $sub_path in 3rdparty/*) ;; *) continue ;; esac
  mkdir -p $export_dir/$sub_path
  git -C $moarvm_dir/$sub_path archive $sub_hash | tar -x -C $export_dir/$sub_path || exit 1
done
git -C $moarvm_dir describe --tags --match='20*' $commit > $export_dir/VERSION
command cp -a $moarvm_dir/zig-pkg $export_dir/zig-pkg
python3 ${0:A:h}/ob56-instrument.py $export_dir || exit 1
until awk -v max_load="${PB_BUILD_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
start_seconds=$(date +%s)
prefix=$moarvm_dir/.superpowers/pb/$name
( cd $export_dir && systemd-run --user --scope -q -p MemoryMax=10G zig build install --prefix $prefix --cache-dir $export_root/zig-cache "$@" ) > $export_root/build.out 2>&1
exit_status=$?
tail -5 $export_root/build.out
printf '%s\t%s\texit %s\t%ss\tload %s\topts %s\t%s\n' "$(date '+%F %T %Z')" $name $exit_status $(( $(date +%s) - start_seconds )) $load_before "$*" "$($prefix/bin/moar --version 2>&1 | head -1)" >> ${0:A:h}/builds.tsv
rm -rf $export_root
exit $exit_status
