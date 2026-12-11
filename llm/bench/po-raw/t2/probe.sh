#!/bin/sh
# P6opaque campaign, Task 2: a P6O-* probe of Task 1 run on the prefixes of
# a fix and its parent, from a copy, so that Task 1's out/ stays as it was.
#   probe.sh <item> <name> [<prefix>...]
# <item> is the probe's directory name without P6O- (X1, OB79, ...); the
# prefixes default to po-r-prnt po-r-base. The copy (the probe, P6O-lib.sh,
# P6O-row.py) runs under <MoarVM>/.superpowers/pb/po-t2/probes/<name>/; its
# out/ is copied to ob-repro/P6O-<item>/out-t2-<name>/.
# The other entries of ob-repro/ are linked into the copy's directory.
# P6O_SETTINGS passes through to the probe.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
repro_dir=$moarvm_dir/traces/llm/bench/ob-repro
item=$1; name=$2; shift 2
prefixes=${*:-po-r-prnt po-r-base}
copy_root=$moarvm_dir/.superpowers/pb/po-t2/probes/$name
rm -rf "$copy_root"; mkdir -p "$copy_root" || exit 64
cp -r "$repro_dir/P6O-$item" "$copy_root/"
cp "$repro_dir/P6O-lib.sh" "$repro_dir/P6O-row.py" "$copy_root/"
rm -rf "$copy_root/P6O-$item"/out*
# What a probe reads beside it (another probe's programs, KB2's helpers) is
# linked, not copied: nothing is written there.
for sibling in "$repro_dir"/*; do
    [ -e "$copy_root/$(basename "$sibling")" ] || ln -s "$sibling" "$copy_root/$(basename "$sibling")"
done
P6O_PREFIXES="$prefixes" sh "$copy_root/P6O-$item/run.sh" > "$copy_root/run.log" 2>&1
echo "run.sh exit $?" >> "$copy_root/run.log"
rm -rf "$repro_dir/P6O-$item/out-t2-$name"
cp -r "$copy_root/P6O-$item/out" "$repro_dir/P6O-$item/out-t2-$name"
cp "$copy_root/run.log" "$repro_dir/P6O-$item/out-t2-$name/"
cut -f1-5 "$repro_dir/P6O-$item/out-t2-$name/summary.tsv"
