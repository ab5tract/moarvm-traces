# kbv-settings.sh: sourced by kbv-build.sh, kbv-nqp.sh and kbv-run.sh (record:
# kb-valgrind.md). Each setting can be given in the environment.
#
#   KBV_MOARVM_DIR  the MoarVM checkout whose commits are exported (default:
#                   the checkout this directory is in, four levels up from
#                   $script_dir, which the sourcing script sets)
#   KBV_ROOT        where exports, caches, prefixes and logs live; mounted
#                   in the container at the same path, so a prefix's path
#                   (baked into libmoar and into nqp's runners) is the same
#                   on both sides
#   KBV_IMAGE       the container image (Containerfile.kbv-ubuntu2404)
#   KBV_MEMORY      the container's memory limit
#   KBV_ZIG_EXE, KBV_ZIG_LIB
#                   the host's zig executable (statically linked) and its
#                   library directory, mounted read-only at /usr/bin/zig and
#                   /usr/lib/zig
moarvm_dir=${KBV_MOARVM_DIR:-$(cd "$script_dir/../../../.." && pwd)}
kbv_root=${KBV_ROOT:-$moarvm_dir/.superpowers/kbv}
container_image=${KBV_IMAGE:-localhost/kbv-ubuntu2404}
container_memory=${KBV_MEMORY:-8g}
zig_executable=${KBV_ZIG_EXE:-/usr/bin/zig}
zig_library_dir=${KBV_ZIG_LIB:-/usr/lib/zig}

# One heavy job at a time on the machine: wait until the 1-minute load is
# under 2.0 (KBV_MAX_LOAD), polling every 60 s.
wait_for_load() {
    until awk -v max_load="${KBV_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do
        timeout 60 tail -f /dev/null
    done
}

# in_container [PODMAN_OPTION...] -- COMMAND...: COMMAND in a container that
# is removed afterwards, without network, with KBV_ROOT and zig mounted and
# zig's caches under KBV_ROOT. podman's warnings about other images'
# layers ("storage may be corrupted") are kept out of the output.
in_container() {
    podman_options=()
    while [ $# -gt 0 ] && [ "$1" != -- ]; do podman_options+=("$1"); shift; done
    shift
    podman --log-level=error run --rm --network=none --memory="$container_memory" \
        -v "$kbv_root:$kbv_root" \
        -v "$zig_executable:/usr/bin/zig:ro" -v "$zig_library_dir:/usr/lib/zig:ro" \
        -e ZIG_GLOBAL_CACHE_DIR="$kbv_root/zig-global-cache" \
        -e ZIG_LOCAL_CACHE_DIR="$kbv_root/zig-cache" \
        "${podman_options[@]}" "$container_image" "$@"
}
