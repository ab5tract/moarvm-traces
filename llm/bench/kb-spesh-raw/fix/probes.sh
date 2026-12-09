#!/bin/zsh
# probes.sh OUT_FILE PREFIX...: the review's and the revision's probes of
# Step 0 of Task 5 (ob-repro/KB5-spesh/review, revision) on each prefix, with
# their own runners: run-review.sh (nqp; six settings) for
# d9-jit-fastbox-u-ic.nqp, ob29-bool-path.nqp and revision/atkey-u-typeobj.nqp;
# revision/run-goto.sh; run-raku-review.sh (Raku; spesh and nospesh) for
# ob111-sibling-return-u.raku, ob56-await-migrates.raku,
# revision/ob56-rethrow-backtrace.raku and revision/box-u-into-int.raku.
# Home replaced by <home> in OUT_FILE.
kb5=${0:A:h:h:h}/ob-repro/KB5-spesh
out_file=${1:A}; shift
: > $out_file
for program in review/d9-jit-fastbox-u-ic.nqp review/ob29-bool-path.nqp revision/atkey-u-typeobj.nqp; do
    echo "## $program" >> $out_file
    $kb5/review/run-review.sh $kb5/$program "$@" >> $out_file 2>&1
done
echo "## revision/ob56-goto-then-rethrow.nqp" >> $out_file
$kb5/revision/run-goto.sh "$@" >> $out_file 2>&1
for program in review/ob111-sibling-return-u.raku review/ob56-await-migrates.raku revision/ob56-rethrow-backtrace.raku revision/box-u-into-int.raku; do
    echo "## $program" >> $out_file
    $kb5/review/run-raku-review.sh $kb5/$program "$@" >> $out_file 2>&1
done
sed -i "s|$HOME|<home>|g" $out_file
