# summarise-census.awk: reads the output of zero-size-census.py and prints,
# per request kind and asking site (the first frame that is not mimalloc or
# an alloc.h wrapper), how many requests there were, most first.
function flush() {
    if (kind != "") counts[kind "\t" site]++
    kind = ""; site = ""
}
/^ZERO / { flush(); kind = substr($0, 6); sub(/\(.*/, "", kind); next }
/^  #[0-9]+ / {
    if (kind == "" || site != "") next
    function_name = $2
    if (function_name ~ /^(mi_|_mi_|MVM_malloc|MVM_calloc|MVM_realloc|MVM_recalloc)/) next
    location = $3; sub(/^\.\//, "", location)
    site = function_name " " location
    next
}
END { flush(); for (key in counts) printf "%d\t%s\n", counts[key], key }
