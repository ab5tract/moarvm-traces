#!/bin/sh
# P6opaque campaign, Task 2's fix wave, item 4: does the nursery unit row
# of X3 ("a delegate auto-vivified in a collection keeps the object, the
# value and the key") see a root that get_delegate misses? Each mutation
# takes one root out of get_delegate in the working tree, runs
# unit-options.sh (default selection) and puts P6opaque.c back; the file
# must equal HEAD before and after (exit 1 otherwise). Never committed.
#   [X3_MUTATIONS="..."] x3-mutations.sh   (default: root value key)
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
script_dir=$moarvm_dir/traces/llm/bench/po-raw/t2
source_file=$moarvm_dir/src/6model/reprs/P6opaque.c
git -C "$moarvm_dir" diff --quiet -- src/6model/reprs/P6opaque.c || { echo "P6opaque.c differs from HEAD before"; exit 1; }
for mutation in ${X3_MUTATIONS:-root value key}; do
    case $mutation in
        root)  original='MVMROOT2(tc, auto_viv_value, root) {'; mutated='MVMROOT(tc, auto_viv_value) {' ;;
        value) original='        if (value && (kind == MVM_reg_obj || kind == MVM_reg_str)) {'; mutated='        if (0 /* value not rooted */) {' ;;
        key)   original='        if (key) {'; mutated='        if (0 /* key not rooted */) {' ;;
    esac
    ORIGINAL=$original MUTATED=$mutated python3 -I -c '
import os, sys
path = sys.argv[1]
text = open(path).read()
assert text.count(os.environ["ORIGINAL"]) == 1
open(path, "w").write(text.replace(os.environ["ORIGINAL"], os.environ["MUTATED"]))
' "$source_file" || exit 1
    git -C "$moarvm_dir" diff -- src/6model/reprs/P6opaque.c > "$script_dir/x3gc/mutation-$mutation.diff"
    sh "$script_dir/unit-options.sh" x3gc "mutation-$mutation"
    ORIGINAL=$mutated MUTATED=$original python3 -I -c '
import os, sys
path = sys.argv[1]
text = open(path).read()
assert text.count(os.environ["ORIGINAL"]) == 1
open(path, "w").write(text.replace(os.environ["ORIGINAL"], os.environ["MUTATED"]))
' "$source_file" || exit 1
    git -C "$moarvm_dir" diff --quiet -- src/6model/reprs/P6opaque.c || { echo "P6opaque.c differs from HEAD after $mutation"; exit 1; }
done
echo "mutations done"
