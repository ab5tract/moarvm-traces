#!/bin/sh
# census-programs.sh LIBMOAR_DIR RAKUDO_DIR OUT_DIR: the Raku programs of
# census-programs/ (modules that augment or mix into core types and types
# of other modules, add a method through the meta-object, add a candidate
# to another module's role group) under the instrumented libmoar of
# LIBMOAR_DIR, with RAKUDO_DIR/rakudo-m (a Rakudo built under that library:
# the census's work copy). Each program runs twice in a copy of the
# directory under OUT_DIR/work (removed afterwards): the first run
# precompiles the modules, the second loads the precompiled files. Per run:
# OUT_DIR/<program>.<run>.tsv (the census log), .out (output and exit
# status). One job at a time; MemoryMax=8G.
library_dir=$1; rakudo_dir=$2; out_dir=$3
[ $# -eq 3 ] || { echo "usage: census-programs.sh LIBMOAR_DIR RAKUDO_DIR OUT_DIR" >&2; exit 64; }
script_dir=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u RAKULIB -u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|RAKUDO_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU_[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
work_dir=$out_dir/work
rm -rf "$work_dir"; mkdir -p "$work_dir"
command cp -a "$script_dir/census-programs/." "$work_dir/"
for program_file in "$work_dir"/*.raku; do
    program_name=$(basename "$program_file" .raku)
    for run in first second; do
        until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
        census_file=$out_dir/$program_name.$run.tsv; rm -f "$census_file"
        # shellcheck disable=SC2086
        ( cd "$work_dir" && env $scrub_options LD_LIBRARY_PATH="$library_dir" MVM_KB2_CENSUS="$census_file" \
            systemd-run --user --scope -q -p MemoryMax=8G timeout 300 "$rakudo_dir/rakudo-m" -I "$work_dir/lib" -I "$rakudo_dir/lib" "$program_file" ) > "$out_dir/$program_name.$run.out" 2>&1
        echo "exit: $?" >> "$out_dir/$program_name.$run.out"
        [ -f "$census_file" ] || : > "$census_file"
    done
done
rm -rf "$work_dir"
