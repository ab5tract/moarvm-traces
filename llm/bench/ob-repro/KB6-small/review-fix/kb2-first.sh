#!/bin/sh
# kb2-first.sh OUT_DIR PREFIX...: the review of Task 6's fix runs KB2's
# `first` P6opaque case (../../KB2-repossession/first/) on each prefix
# <MoarVM>/.superpowers/pb/PREFIX, twice: with the program as amended by
# traces c0882cb (two nqp::force_gc() before the second context) and with
# the program before the amendment (git show c0882cb^:...), each with
# KB2_SLOTS=none and KB2_SLOTS=3. A prefix ending in -a4 runs under
# kba-zz's nqp-m with ASAN_OPTIONS=detect_leaks=0. Writes
# OUT_DIR/<prefix>.<version>.<slots>.txt. Review 2026-12-09.
script_dir=$(cd "$(dirname "$0")" && pwd)
first_dir=$(cd "$script_dir/../../KB2-repossession/first" && pwd)
traces_dir=$(cd "$script_dir/../../../../.." && pwd)
moarvm_dir=$(cd "$traces_dir/.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
out_dir=$1; shift
mkdir -p "$out_dir" && out_dir=$(cd "$out_dir" && pwd) || exit 64
work_dir=$(mktemp -d) || exit 64
trap 'rm -rf "$work_dir"' EXIT
cp "$first_dir/write-first.nqp" "$first_dir/use-first.nqp" "$work_dir/"
git -C "$traces_dir" show c0882cb^:llm/bench/ob-repro/KB2-repossession/first/use-first.nqp > "$work_dir/use-first-before-amendment.nqp"
for prefix_name in "$@"; do
    case $prefix_name in
        *-a4) runner=$prefix_root/kba-zz/bin/nqp-m; asan=ASAN_OPTIONS=detect_leaks=0 ;;
        *) runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; asan=ASAN_OPTIONS= ;;
    esac
    library_dir=$prefix_root/$prefix_name/lib
    ( cd "$work_dir" && ulimit -c 0 && env -u LD_PRELOAD $asan LD_LIBRARY_PATH="$library_dir" "$runner" write-first.nqp ) \
        > "$out_dir/$prefix_name.write.txt" 2>&1
    for version in amended before-amendment; do
        program=use-first.nqp
        [ "$version" = amended ] || program=use-first-before-amendment.nqp
        for slots in none 3; do
            ( cd "$work_dir" && ulimit -c 0 && env -u LD_PRELOAD $asan KB2_SLOTS=$slots LD_LIBRARY_PATH="$library_dir" \
                timeout -k 5 120 "$runner" "$program" ) > "$out_dir/$prefix_name.$version.$slots.txt" 2>&1
            echo "exit $?" >> "$out_dir/$prefix_name.$version.$slots.txt"
        done
    done
done
