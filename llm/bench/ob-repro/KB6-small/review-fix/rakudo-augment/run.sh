#!/bin/sh
# run.sh OUT_DIR PREFIX...: copies this directory to a temporary one (the
# modules' .precomp goes there, never into a checkout), then runs main.raku
# twice per prefix (precompile+load, then load), and KB6P alone with the Rakudo checkout's rakudo-m and
# LD_LIBRARY_PATH at <MoarVM>/.superpowers/pb/PREFIX/lib.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../../../.." && pwd)
rakudo=$(cd "$moarvm_dir/../.." && pwd)/rakudo-m
out_dir=$1; shift
mkdir -p "$out_dir" && out_dir=$(cd "$out_dir" && pwd) || exit 64
for prefix_name in "$@"; do
    work_dir=$(mktemp -d) || exit 64
    cp -r "$script_dir/lib" "$script_dir/main.raku" "$work_dir/"
    for run in first second; do
        ( cd "$work_dir" && ulimit -c 0 && env -u LD_PRELOAD \
            LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$prefix_name/lib" timeout -k 5 300 "$rakudo" main.raku ) \
            > "$out_dir/$prefix_name.$run.txt" 2>&1
        echo "exit $?" >> "$out_dir/$prefix_name.$run.txt"
    done
    ( cd "$work_dir" && ulimit -c 0 && env -u LD_PRELOAD \
        LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$prefix_name/lib" timeout -k 5 300 "$rakudo" -Ilib -e 'require KB6P; say "KB6P loaded"' ) \
        > "$out_dir/$prefix_name.kb6p.txt" 2>&1
    echo "exit $?" >> "$out_dir/$prefix_name.kb6p.txt"
    rm -rf "$work_dir"
done
