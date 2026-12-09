#!/bin/zsh
# unit-before.sh OUT_LOG COMMIT [ZIG_BUILD_OPTION...]: the "before" of Task 5's
# unit tests. Exports MoarVM COMMIT (and its 3rdparty submodules, as
# kb-spesh-raw/ob56/build-export.sh does) into a mktemp -d directory, copies
# the working tree's new and changed test files into it
# (src/zig/6model/repr_test.zig, test/reprconv_test.zig, test/p6opaque_test.zig;
# from the last, the test of MVM_p6opaque_box_keeps_value is cut, since that
# function does not exist before OB29's commit and the root would not
# compile), and runs `zig build unit-test --summary all` there under
# MemoryMax=10G. The working tree is not touched; the export is removed.
moarvm_dir=${0:A:h:h:h:h:h:h}
out_log=${1:A}; commit=$2; shift 2
export_root=$(mktemp -d /tmp/claude-1000/kbj-unit.XXXXXX) || exit 1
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
test_dir=src/zig/6model
command cp -f $moarvm_dir/$test_dir/repr_test.zig $export_dir/$test_dir/
command cp -f $moarvm_dir/$test_dir/test/reprconv_test.zig $export_dir/$test_dir/test/
python3 - $moarvm_dir/$test_dir/test/p6opaque_test.zig $export_dir/$test_dir/test/p6opaque_test.zig <<'PY'
import sys
s = open(sys.argv[1]).read()
start = s.index('// ---- whether a box keeps every value')
end = s.index('// ---- attrinited')
open(sys.argv[2], 'w').write(s[:start] + s[end:])
PY
{ echo "commit $commit, options: $*"; echo "test files from the working tree at $(git -C $moarvm_dir rev-parse --short HEAD) (box_keeps_value test cut)"; } > $out_log
( cd $export_dir && systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all --cache-dir $export_root/zig-cache "$@" ) >> $out_log 2>&1
echo "exit $?" >> $out_log
rm -rf $export_root
tail -3 $out_log
