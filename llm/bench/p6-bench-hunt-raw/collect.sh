#!/bin/sh
# collect.sh: copy the hunt's raw files from the scratch directory
# <MoarVM>/.superpowers/p6/hunt into this directory's runs/. Per modes.py
# directory: runs.tsv, settings.log, load.log, every run's perf output
# (<side>-<run>.txt), any standard error that is not empty and
#   - the run's address map (<side>-<run>.maps): whole for the trials with
#     address randomisation off, where the maps are compared; for the others
#     only the lines that the scripts and the record use (the library's
#     mappings, the allocator's, the heap, the stack);
#   - what the kernel said about huge pages (.rollup, and .status where they
#     were turned off) for the survey and the huge-pages-off trials; every
#     runs.tsv has AnonHugePages for its runs anyway;
#   - for the profiles, the sample counts per address (.samples.tsv).
# Not copied: the programs' one-line outputs, the full smaps of the survey
# and the perf.data files of the profiles (13 MB; profile.py turned them
# into the .samples.tsv files).
# The tables made from them (runs-index.tsv, groups-*.tsv, profile-*.tsv,
# offsets-*.tsv, histogram-*.tsv, arena-*.tsv, thp.tsv, five-*.tsv,
# counters-table.md) and the builds' logs go beside runs/; what the scripts
# printed goes to modes-logs/.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
hunt_dir=$moarvm_dir/.superpowers/p6/hunt
raw_dir=$moarvm_dir/traces/llm/bench/p6-bench-hunt-raw
mkdir -p "$raw_dir/runs"
for run_dir in "$hunt_dir"/*/; do
    [ -f "$run_dir/runs.tsv" ] || continue
    name=$(basename "$run_dir")
    mkdir -p "$raw_dir/runs/$name"
    for file in "$run_dir"runs.tsv "$run_dir"settings.log "$run_dir"load.log "$run_dir"*.txt "$run_dir"*.samples.tsv; do
        [ -f "$file" ] && command cp -p "$file" "$raw_dir/runs/$name/"
    done
    for file in "$run_dir"*.maps; do
        [ -f "$file" ] || continue
        case $name in
            noaslr-*) command cp -p "$file" "$raw_dir/runs/$name/" ;;
            *) grep -E 'libmoar\.so|\[anon:mimalloc\]|\[heap\]|\[stack\]' "$file" > "$raw_dir/runs/$name/$(basename "$file")" ;;
        esac
    done
    case $name in a-*|thp-off-*) command cp -p "$run_dir"*.rollup "$raw_dir/runs/$name/" ;; esac
    case $name in thp-off-*) command cp -p "$run_dir"*.status "$raw_dir/runs/$name/" ;; esac
    for file in "$run_dir"*.err; do [ -s "$file" ] && command cp -p "$file" "$raw_dir/runs/$name/"; done
done
mkdir -p "$raw_dir/first-attempt"
command cp -p "$hunt_dir"/first-attempt/* "$raw_dir/first-attempt/"
for file in "$hunt_dir"/*.tsv "$hunt_dir"/*.md "$hunt_dir"/stage1-groups.log "$hunt_dir"/build-*.out; do
    [ -f "$file" ] && command cp -p "$file" "$raw_dir/"
done
mkdir -p "$raw_dir/modes-logs"
for file in "$hunt_dir"/*.out; do
    case $(basename "$file") in build-*) ;; *) [ -s "$file" ] && command cp -p "$file" "$raw_dir/modes-logs/" ;; esac
done
find "$raw_dir" -type f | wc -l
du -sh "$raw_dir" | cut -f1
