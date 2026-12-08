#!/bin/sh
# run-probe.sh PREFIX [RUNNER]: the review of Task 2's second part
# (kb-reviews.md), a row run-part2.sh does not have: the reader's own refusal
# (fail_deserialize) inside a lazy demand, with the context's mutex held.
# run-part2.sh's "demand" case with the P6int row's first byte damaged
# (damage-own-how.py) instead of its REPR data. Prints use-lazy.nqp's
# output; the run ends in the segmentation fault of N1/Q1 at "thing".
# RUNNER defaults to run.sh's; for an AddressSanitizer prefix give
# <MoarVM>/.superpowers/pb/kba-zz/bin/nqp-m and set ASAN_OPTIONS.
here=$(cd "$(dirname "$0")" && pwd); part2=$here/../part2
moarvm_dir=$(cd "$here/../../../../../.." && pwd)
lib=$moarvm_dir/.superpowers/pb/$1/lib
nqp=${2:-/tmp/claude-1000/tune-zig-prefix/bin/nqp-m}
work=$(mktemp -d) || exit 64
cp "$part2"/KBP2A.nqp "$part2"/KBP2LazyB.nqp "$part2"/KBP2GoodB.nqp "$work/"
sed -e '/^#include kbp2-state.nqp$/{r '"$part2"'/kbp2-state.nqp' -e 'd}' "$part2/use-lazy.nqp" > "$work/use-lazy.nqp"
cd "$work" || exit 64
for unit in KBP2A KBP2LazyB KBP2GoodB; do
    env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" "$nqp" --target=mbc --output=$unit.moarvm $unit.nqp || exit 1
done
cp KBP2LazyB.moarvm KBP2LazyLoaded.moarvm
python3 -I "$here/damage-own-how.py" KBP2LazyLoaded.moarvm P6int
ulimit -c 0
env -u LD_PRELOAD LD_LIBRARY_PATH="$lib" timeout -k 5 60 "$nqp" use-lazy.nqp 2>&1
echo "exit $?"
cd / && rm -rf "$work"
