#!/bin/sh
# rakudo-tests.sh OUT_DIR PREFIX TEST...: copies the Rakudo checkout's t/
# files named (paths relative to its t/), t/packages and lib/ (without
# its .precomp; the tests run with -Ilib, as make test does) into a temporary
# directory (any .precomp is made there, never in the checkout) and runs
# each with the checkout's rakudo-m, LD_LIBRARY_PATH at
# <MoarVM>/.superpowers/pb/PREFIX/lib. Writes OUT_DIR/PREFIX.<name>.txt
# and prints, per test, the exit status, the count of "not ok" lines and of
# lines naming "old generation" (OB121's refusal texts).
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
out_dir=$1; prefix_name=$2; shift 2
mkdir -p "$out_dir" && out_dir=$(cd "$out_dir" && pwd) || exit 64
work_dir=$(mktemp -d) || exit 64
trap 'rm -rf "$work_dir"' EXIT
mkdir -p "$work_dir/t" && cp -r "$rakudo_dir/t/packages" "$work_dir/t/" \
    && mkdir "$work_dir/lib" && ( cd "$rakudo_dir/lib" && tar --exclude=.precomp -cf - . ) | ( cd "$work_dir/lib" && tar -xf - )
for test_path in "$@"; do
    mkdir -p "$work_dir/t/$(dirname "$test_path")" && cp "$rakudo_dir/t/$test_path" "$work_dir/t/$test_path"
    name=$(echo "$test_path" | tr / _)
    ( cd "$work_dir" && ulimit -c 0 && env -u LD_PRELOAD LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$prefix_name/lib" \
        timeout -k 5 300 "$rakudo_dir/rakudo-m" -Ilib "t/$test_path" ) > "$out_dir/$prefix_name.$name.txt" 2>&1
    status=$?
    printf '%s\t%s\texit %s\tnot ok %s\told generation %s\n' "$prefix_name" "$test_path" "$status" \
        "$(grep -c '^ *not ok' "$out_dir/$prefix_name.$name.txt")" "$(grep -c 'old generation' "$out_dir/$prefix_name.$name.txt")"
done
