#!/bin/sh
# OB242, OB243: compiles the C file the fix changed with gcc (the Perl build's
# compiler) in a copy of the source, under libatomic_ops and under C11
# atomics (from ob241/gcc-compile.sh, elems-fix/gcc-compile.sh and
# po-raw/fixwave/gcc/gcc-compile.sh). The copy is the fix wave's (already
# holding 3rdparty and the generated files) with the checkout's src/ laid
# over it, so its C is the checked-out commit's.
# Arguments: the copy (made here if absent), the output directory. -Werror
# is put in front of the Makefile's -Wall -Wextra, so a warning stops the
# make. Nothing is linked.
ulimit -c 0
source_copy=$1
out_dir=$2
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
fix_wave_copy=/home/longwalker/.claude/jobs/141b3e12/tmp/fixwave-gcc/src
scratch=$(dirname "$source_copy")
changed_objects="src/6model/serialization.o"
mkdir -p "$out_dir"
: > "$out_dir/summary.txt"
overall_status=0
if [ ! -d "$source_copy" ]; then
    command cp -r "$fix_wave_copy" "$source_copy" || exit 1
fi
rsync -a --exclude 'gen/' "$moarvm_dir/src/" "$source_copy/src/" || exit 1
{
    echo "copy: $fix_wave_copy, then rsync -a --exclude gen/ of the checkout's src/ at $(git -C "$moarvm_dir" rev-parse --short HEAD)"
    echo "C and header files of src/ that differ between the checkout and the copy (gen/ apart): $(diff -rq -x gen -x '*.o' -x '*.zig' -x '*.tsv' "$moarvm_dir/src" "$source_copy/src" | wc -l)"
} >> "$out_dir/summary.txt"
cd "$source_copy" || exit 1
for arm_name in libatomic_ops c11; do
    case $arm_name in
        libatomic_ops) configure_options="--no-c11-atomics --no-mimalloc" ;;
        c11) configure_options="" ;;
    esac
    # shellcheck disable=SC2086
    perl Configure.pl $configure_options --prefix="$scratch/src-gcc-prefix" > "$scratch/src-gcc-configure-$arm_name.log" 2>&1
    configure_status=$?
    sed -i 's/^CFLAGS    = /CFLAGS    = -Werror /' Makefile
    rm -f $changed_objects
    # shellcheck disable=SC2086
    systemd-run --user --scope -q -p MemoryMax=10G make $changed_objects > "$out_dir/make-$arm_name.log" 2>&1
    make_status=$?
    warning_count=$(grep -c warning "$out_dir/make-$arm_name.log")
    [ $configure_status = 0 ] && [ $make_status = 0 ] && [ "$warning_count" = 0 ] && [ -s src/6model/serialization.o ] || overall_status=1
    {
        echo "arm $arm_name: perl Configure.pl $configure_options (exit $configure_status); make of $(echo $changed_objects | wc -w) object: exit $make_status; warnings $warning_count"
        echo "  config.h: $(grep -B1 'define MVM_USE_C11_ATOMICS\|define MVM_USE_MIMALLOC' src/gen/config.h | grep -v '^--' | tr '\n' ' ')"
        echo "  CFLAGS begin: $(grep '^CFLAGS    = ' Makefile | cut -c1-60); -W flags of the Makefile: $(grep -o '\-W[a-z=-]*' Makefile | sort -u | tr '\n' ' ')"
        echo "  the refusal in the object: $(strings src/6model/serialization.o | grep -c 'Object type conflict detected during deserialization') strings"
    } >> "$out_dir/summary.txt"
done
echo "objects: $changed_objects" >> "$out_dir/summary.txt"
gcc --version | head -1 >> "$out_dir/summary.txt"
echo "Neither arm was linked or run." >> "$out_dir/summary.txt"
exit $overall_status
