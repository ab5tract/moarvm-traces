#!/bin/sh
# Task 8 fix wave: compiles the C files the fix wave changed with gcc (the
# Perl build's compiler) in a copy of the source, under libatomic_ops and
# under C11 atomics (from po-raw/evidence/fixes-fast-arms/gcc/gcc-compile.sh).
# Arguments: the copy, the output directory. -Werror is put in front of the
# Makefile's -Wall -Wextra, so a warning stops the make. Nothing is linked.
ulimit -c 0
source_copy=$1
out_dir=$2
scratch=$(dirname "$source_copy")
changed_objects="src/6model/serialization.o src/6model/reprs/P6opaque.o src/6model/reprs/CPointer.o src/6model/reprs/P6bigint.o"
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
    rm -f $changed_objects
    systemd-run --user --scope -q -p MemoryMax=10G make $changed_objects > "$out_dir/make-$arm_name.log" 2>&1
    make_status=$?
    warning_count=$(grep -c warning "$out_dir/make-$arm_name.log")
    [ $configure_status = 0 ] && [ $make_status = 0 ] && [ "$warning_count" = 0 ] || overall_status=1
    {
        echo "arm $arm_name: perl Configure.pl $configure_options (exit $configure_status); make of $(echo $changed_objects | wc -w) objects: exit $make_status; warnings $warning_count"
        echo "  config.h: $(grep -B1 'define MVM_USE_C11_ATOMICS\|define MVM_USE_MIMALLOC' src/gen/config.h | grep -v '^--' | tr '\n' ' ')"
        echo "  CFLAGS begin: $(grep '^CFLAGS    = ' Makefile | cut -c1-60); -W flags of the Makefile: $(grep -o '\-W[a-z=-]*' Makefile | sort -u | tr '\n' ' ')"
    } >> "$out_dir/summary.txt"
done
echo "objects: $changed_objects" >> "$out_dir/summary.txt"
gcc --version | head -1 >> "$out_dir/summary.txt"
echo "Neither copy was linked or run." >> "$out_dir/summary.txt"
exit $overall_status
