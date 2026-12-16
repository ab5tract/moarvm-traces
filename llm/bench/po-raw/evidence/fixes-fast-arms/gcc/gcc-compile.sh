#!/bin/sh
# Compiles the C files that OB238's fixes changed, or that include what they changed, with gcc
# (the Perl build's compiler) in a copy of the source, under libatomic_ops and under C11
# atomics, and keeps gcc's P6bigint.o and interp.o disassembled (C11 arm) for
# ../disassembly/compare.sh. Arguments: the copy, the output directory.
# The Makefile's CFLAGS have -Wall -Wextra, and gcc's -Wextra turns -Wclobbered on (the
# summary has gcc's own word for it); -Werror is put in front of them here, so a warning
# stops the make. src/jit/x64/emit.o is the x64 emitter (emit.c, made from emit.dasc by
# dynasm in the same make).
ulimit -c 0
source_copy=$1
out_dir=$2
scratch=$(dirname "$source_copy")
changed_objects="src/6model/reprs/P6bigint.o src/math/bigintops.o src/core/interp.o src/6model/reprs/P6opaque.o src/debug/debugserver.o src/jit/x64/emit.o"
mkdir -p "$out_dir"
: > "$out_dir/summary.txt"
overall_status=0
cd "$source_copy" || exit 1
for arm_name in libatomic_ops c11; do
    case $arm_name in
        libatomic_ops) configure_options="--no-c11-atomics --no-mimalloc" ;;
        c11) configure_options="" ;;
    esac
    perl Configure.pl $configure_options --prefix="$scratch/src-gcc-prefix" > "$scratch/src-gcc-configure-$arm_name.log" 2>&1
    configure_status=$?
    sed -i 's/^CFLAGS    = /CFLAGS    = -Werror /' Makefile
    rm -f $changed_objects src/jit/x64/emit.c
    systemd-run --user --scope -q -p MemoryMax=10G make $changed_objects > "$out_dir/make-$arm_name.log" 2>&1
    make_status=$?
    warning_count=$(grep -c warning "$out_dir/make-$arm_name.log")
    [ $configure_status = 0 ] && [ $make_status = 0 ] && [ "$warning_count" = 0 ] || overall_status=1
    {
        echo "arm $arm_name: perl Configure.pl $configure_options (exit $configure_status); make of $(echo $changed_objects | wc -w) objects: exit $make_status; warnings $warning_count"
        echo "  config.h: $(grep -B1 'define MVM_USE_C11_ATOMICS\|define MVM_USE_MIMALLOC' src/gen/config.h | grep -v '^--' | tr '\n' ' ')"
        echo "  CFLAGS begin: $(grep '^CFLAGS    = ' Makefile | cut -c1-60); -W flags of the Makefile: $(grep -o '\-W[a-z=-]*' Makefile | sort -u | tr '\n' ' ')"
        echo "  lock, mfence or xchg with memory in P6bigint.o, bigintops.o: $(objdump -d --no-show-raw-insn src/6model/reprs/P6bigint.o src/math/bigintops.o | grep -c 'lock \|mfence\|xchg .*(%')"
    } >> "$out_dir/summary.txt"
    objdump -d --no-show-raw-insn src/6model/reprs/P6bigint.o > "$out_dir/P6bigint-$arm_name.s"
    [ $arm_name = c11 ] && objdump -d --no-show-raw-insn src/core/interp.o > "$scratch/gcc-interp-c11.s"
done
echo "objects: $changed_objects" >> "$out_dir/summary.txt"
echo "gcc -Q --help=warnings -Wextra: $(gcc -Q --help=warnings -Wextra | grep clobbered | tr -s ' \t' ' ')" >> "$out_dir/summary.txt"
gcc --version | head -1 >> "$out_dir/summary.txt"
echo "Neither copy was linked or run." >> "$out_dir/summary.txt"
exit $overall_status
