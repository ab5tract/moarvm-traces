#!/bin/sh
# Compiles the five C files OB238 changed with gcc (the Perl build) in a copy of the source,
# under libatomic_ops and under C11 atomics. Arguments: the copy, the output directory.
ulimit -c 0
source_copy=$1
out_dir=$2
scratch=$(dirname "$source_copy")
changed_objects="src/6model/reprs/P6bigint.o src/math/bigintops.o src/core/interp.o src/6model/reprs/P6opaque.o src/debug/debugserver.o"
mkdir -p "$out_dir"
: > "$out_dir/summary.txt"
cd "$source_copy" || exit 1
for arm_name in libatomic_ops c11; do
    case $arm_name in
        libatomic_ops) configure_options="--no-c11-atomics --no-mimalloc" ;;
        c11) configure_options="" ;;
    esac
    perl Configure.pl $configure_options --prefix="$scratch/src-gcc-prefix" > "$scratch/src-gcc-configure-$arm_name.log" 2>&1
    configure_status=$?
    rm -f $changed_objects
    systemd-run --user --scope -q -p MemoryMax=10G make $changed_objects > "$out_dir/make-$arm_name.log" 2>&1
    make_status=$?
    {
        echo "arm $arm_name: perl Configure.pl $configure_options (exit $configure_status); make of the five changed C files: exit $make_status; warnings $(grep -c warning "$out_dir/make-$arm_name.log")"
        echo "  config.h: $(grep -B1 'define MVM_USE_C11_ATOMICS\|define MVM_USE_MIMALLOC' src/gen/config.h | grep -v '^--' | tr '\n' ' ')"
    } >> "$out_dir/summary.txt"
    objdump -d --no-show-raw-insn src/6model/reprs/P6bigint.o | awk '/<set_int>:/,/ret/' > "$out_dir/set_int-$arm_name.s"
done
gcc --version | head -1 >> "$out_dir/summary.txt"
echo "Neither copy was linked or run." >> "$out_dir/summary.txt"
