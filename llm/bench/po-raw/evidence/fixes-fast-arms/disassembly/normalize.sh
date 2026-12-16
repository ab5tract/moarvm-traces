#!/bin/sh
# normalize.sh <objdump -d output>: the instructions without their own addresses, with
# jump and call targets and rip-relative displacements masked, for a comparison of two builds
# whose functions lie at different addresses.
sed -E 's/^ *[0-9a-f]+:\t//; s/[0-9a-f]{3,} <[^>]*>/<target>/g; s/0x[0-9a-f]+\(%rip\)/<rip>(%rip)/g; s/# *[0-9a-f]+ <[^>]*>//; s/[ \t]+$//' "$1"
