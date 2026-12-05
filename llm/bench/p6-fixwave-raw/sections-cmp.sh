#!/bin/sh
# sections-cmp.sh PREFIX_A PREFIX_B SCRATCH_DIR: the size and sha256 of each
# loaded section of the two libmoar.so, and for a section that differs the
# number of differing bytes and the text around each run of them.
prefix_root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/p6
scratch=$3
for section in .text .rodata .data.rel.ro .data .eh_frame .eh_frame_hdr .init .fini .plt .got .got.plt .init_array .fini_array .tdata .dynsym .dynstr; do
    for side in "$1" "$2"; do objcopy -O binary --only-section=$section "$prefix_root/$side/lib/libmoar.so" "$scratch/$side$section.bin"; done
    hash_a=$(sha256sum < "$scratch/$1$section.bin" | cut -c1-64); hash_b=$(sha256sum < "$scratch/$2$section.bin" | cut -c1-64)
    if [ "$hash_a" = "$hash_b" ]; then verdict=identical; else verdict="DIFFERENT: $(cmp -l "$scratch/$1$section.bin" "$scratch/$2$section.bin" | wc -l) bytes"; fi
    printf '%-14s %9s bytes  %s  %s  %s\n' "$section" "$(wc -c < "$scratch/$1$section.bin")" "$hash_a" "$hash_b" "$verdict"
done
