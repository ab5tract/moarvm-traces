#!/bin/sh
# P6O-OB81/run.sh: OB81 on the review's route, KB-final-review/ob78-review
# run-ob81.sh, run again on the prefixes of Task 1 (that script names an
# AddressSanitizer prefix by -a4; this copy by -asan, and writes its
# outputs under out/). KBWidthA (KB2-repossession/width) is compiled with
# int 16 / num 64 for KBWidthB, then with int 8 / num 32 for the process;
# its P6int row is damaged (KB2-repossession/part2/damage-own.py P6int
# row-start) after use-ob81.nqp is compiled; the program's bytecode is run
# with the prefix's moar and the libraries of the nqp that compiled it. Expected (the register's state row of OB81): the
# repossession is refused at the stub, which OB78's fix empties, so OB81's
# state does not arise on this route.
ulimit -c 0
probe_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
route_dir=$probe_dir/../KB-final-review/ob78-review
width_dir=$probe_dir/../KB2-repossession/width
out_dir=$probe_dir/out; mkdir -p "$out_dir"; : > "$out_dir/report.txt"
for prefix_name in ${P6O_PREFIXES:-po-r-base po-r-asan po-r-dbug}; do
    library_dir=$moarvm_dir/.superpowers/pb/$prefix_name/lib
    nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; sanitizer_environment=
    nqp_library_dir=/tmp/claude-1000/tune-zig-prefix/share/nqp/lib
    case $prefix_name in *-asan) nqp_bin=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m; nqp_library_dir=$moarvm_dir/.superpowers/pb/kba-zz/share/nqp/lib; sanitizer_environment=ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 ;; esac
    for setting in spesh nospesh; do
        setting_environment=MVM_SPESH_BLOCKING=1; [ $setting = nospesh ] && setting_environment=MVM_SPESH_DISABLE=1
        work_dir=$out_dir/work-$prefix_name-$setting; rm -rf "$work_dir"; mkdir -p "$work_dir"
        command cp -f "$width_dir/KBWidthA.nqp" "$width_dir/KBWidthB.nqp" "$route_dir/use-ob81.nqp" "$work_dir/"
        compile_step() { ( cd "$work_dir" && env -u LD_PRELOAD LD_LIBRARY_PATH="$library_dir" $sanitizer_environment "$@" ) >> "$work_dir/compile.txt" 2>&1 || echo "compile failed: $*" >> "$out_dir/report.txt"; }
        compile_step env KB2_INT_BITS=16 KB2_NUM_BITS=64 "$nqp_bin" --target=mbc --output=KBWidthA.moarvm KBWidthA.nqp
        compile_step "$nqp_bin" --target=mbc --output=KBWidthB.moarvm KBWidthB.nqp
        compile_step env KB2_INT_BITS=8 KB2_NUM_BITS=32 "$nqp_bin" --target=mbc --output=KBWidthA.moarvm KBWidthA.nqp
        compile_step "$nqp_bin" --target=mbc --output=use-ob81.moarvm use-ob81.nqp
        python3 "$probe_dir/../KB2-repossession/part2/damage-own.py" "$work_dir/KBWidthA.moarvm" P6int row-start > "$work_dir/damage.txt" 2>&1
        ( cd "$work_dir" && env -u LD_PRELOAD LD_LIBRARY_PATH="$library_dir" $setting_environment $sanitizer_environment \
            timeout -k 5 60 systemd-run --user --scope -q -p MemoryMax=4G "$moarvm_dir/.superpowers/pb/$prefix_name/bin/moar" \
            --libpath="$nqp_library_dir" --libpath=. use-ob81.moarvm ) > "$work_dir/out.txt" 2>&1
        exit_status=$?
        { echo "--- ob81 $prefix_name $setting: exit $exit_status"
          sed -e "s|$work_dir/||g" -e "s|$HOME|<home>|g" "$work_dir/damage.txt" "$work_dir/out.txt" | grep -E -v '^\s*$|^ *(at|from) ' | head -20; } >> "$out_dir/report.txt"
        rm -rf "$work_dir"
    done
done
