#!/bin/sh
# planted.sh: diff.sh --compare-only on copies of a control run directory with planted differences.
m=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
src=$m/.superpowers/p6/$1
work=$m/.superpowers/p6/${2:-planted}
mkdir -p "$work"
check() {
    name=$1; expected=$2
    sh $m/tools/bench/repr/diff.sh --compare-only --programs=p6 --out="$work/$name" > "$work/$name.log" 2>&1
    status=$?
    echo "== $name: exit $status (expected $expected)"
    head -4 "$work/$name.log" | cut -c1-330
}
cp -r "$src" "$work/unchanged"; check unchanged 0
cp -r "$src" "$work/census-differs"
for i in 1 2 3; do sed -i '0,/sp_fastbox_i_ic/s/sp_fastbox_i_ic/sp_fastbox_i/' "$work/census-differs/head-p6int-spesh-$i.census"; done
check census-differs 1
cp -r "$src" "$work/census-slot-differs"
for i in 1 2 3; do sed -i 's/^\(census_bootint_box_i #1: sp_fastbox_i_ic .*\), liti16(0) #/\1, liti16(1) #/' "$work/census-slot-differs/head-p6int-spesh-$i.census"; done
check census-slot-differs 1
cp -r "$src" "$work/census-not-repeatable"
sed -i '0,/sp_get_n/s/sp_get_n/sp_get_x/' "$work/census-not-repeatable/base-p6num-spesh-2.census"
check census-not-repeatable 2
cp -r "$src" "$work/settings-differ"
for side in base head; do for i in 1 2 3; do sed -i 's/^\(loop\.n64: .*\)$/\1 planted/' "$work/settings-differ/$side-p6num-nospesh-$i.out"; done; done
check settings-differ 1
cp -r "$src" "$work/census-missing"
mv "$work/census-missing/head-p6str-spesh-3.census" "$work/census-missing/kept-aside"
check census-missing 64
echo "== same side without the opt-in"
for set in p6 vmarray all; do
    sh $m/tools/bench/repr/diff.sh --programs=$set --base=$m/.superpowers/p6/p6-c-base --head=$m/.superpowers/p6/p6-c-base --out="$work/same-side-$set" > "$work/same-side-$set.log" 2>&1
    echo "$set: exit $?"; cut -c1-330 "$work/same-side-$set.log"
done
