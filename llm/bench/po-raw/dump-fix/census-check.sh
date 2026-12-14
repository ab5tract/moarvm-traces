#!/bin/sh
# census-check.sh RECORD_DIR DIFF_DIR_NAME [OLD_DIFF_DIR]: the censuses of one diff.sh run, head against
# base, and against the sha256.txt of an earlier record when one is given; then sha256.txt of the run.
R=$1; name=$2; old=$3
cd "$R/$name" || exit 1
echo "== $name: census files, head against base (cmp)"
for base_census in base-*.census; do
    head_census=head-${base_census#base-}
    if cmp -s "$base_census" "$head_census"; then echo "equal $(wc -l < "$base_census") lines  $base_census"; else echo "DIFFER  $base_census"; fi
done
echo "== $name: stderr files that are not empty: $(find . -name '*.err' -size +0 | wc -l)"
find . -type f ! -name sha256.txt | sort | xargs sha256sum > sha256.txt
if [ -n "$old" ]; then
    echo "== $name: census files against $old/sha256.txt"
    grep '\.census$' sha256.txt | while read -r sum file; do
        old_sum=$(grep " $file\$" "$old/sha256.txt" | cut -d' ' -f1)
        if [ "$sum" = "$old_sum" ]; then echo "same as before  $file"; else echo "NOT AS BEFORE  $file (before: ${old_sum:-none})"; fi
    done
    echo "== $name: first outputs (-1.out) against $old/sha256.txt"
    grep -- '-1\.out$' sha256.txt | while read -r sum file; do
        old_sum=$(grep " $file\$" "$old/sha256.txt" | cut -d' ' -f1)
        if [ "$sum" = "$old_sum" ]; then echo "same as before  $file"; else echo "NOT AS BEFORE  $file (before: ${old_sum:-none})"; fi
    done
fi
