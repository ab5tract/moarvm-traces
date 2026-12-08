#!/bin/bash
# kbv-run.sh PREFIX_NAME COMMAND [ARGUMENT...]: COMMAND under valgrind in the
# container, against the prefix $KBV_ROOT/PREFIX_NAME that kbv-build.sh and
# kbv-nqp.sh made (record: kb-valgrind.md).
#
#   kbv-run.sh kbv-zz nqp-m -e 'say(1)'
#   KBV_ENV="MVM_SPESH_DISABLE=1" KBV_MOUNTS=/path/of/programs kbv-run.sh kbv-zz nqp-m /path/of/programs/p.nqp
#
# In the container the prefix's bin directory is first in PATH, so COMMAND
# can be moar, nqp-m, nqp (and rakudo-m, raku when Rakudo is installed);
# these runners are executables, not scripts, so valgrind runs the VM
# itself and --trace-children is not needed for them.
#
# The valgrind command line is
#   valgrind --error-exitcode=99 --num-callers=40 --smc-check=all-non-file \
#       --partial-loads-ok=no --suppressions=<this directory>/kbv.supp \
#       $KBV_VALGRIND_EXTRA COMMAND ...
#   --error-exitcode=99       an exit status no nqp or Rakudo program gives by itself
#   --num-callers=40          a stack from the interpreter down through the
#                             collector is deeper than the default 12
#   --smc-check=all-non-file  the JIT writes machine code into anonymous memory
#   --partial-loads-ok=no     a load of 8 bytes of which only the first 4 are
#                             inside a block is an error; by default
#                             valgrind lets it pass and only marks the other
#                             bytes undefined (two rows of the reproductions
#                             are such loads)
#   --suppressions            the reports listed and explained in kbv.supp
#                             (left out when that file does not exist)
# Leak checking stays at valgrind's default (a summary; no leak is an
# error): moar ends without freeing its heap. For a leak check give the
# runner --full-cleanup and KBV_VALGRIND_EXTRA="--leak-check=full".
#
# Settings, in the environment:
#   KBV_VALGRIND_EXTRA  more valgrind options, e.g. "-q", "--track-origins=yes",
#                       "--exit-on-first-error=yes" (stop at the first report: a
#                       wild write otherwise goes on until valgrind's own heap
#                       breaks), "--log-file=$KBV_ROOT/work/vg.%p.log",
#                       "--trace-children=yes"
#   KBV_VALGRIND        replaces the whole valgrind command line above
#   KBV_PLAIN=1         COMMAND runs without valgrind; the valgrind command
#                       line is in its environment as KBV_VALGRIND_COMMAND,
#                       for a driver script that starts valgrind itself
#   KBV_ENV             assignments for COMMAND's environment, separated by
#                       spaces: "MVM_SPESH_DISABLE=1 MVM_JIT_DISABLE=1"
#   KBV_WORK_DIR        the working directory, under KBV_ROOT or a mount
#                       (default $KBV_ROOT/work, created)
#   KBV_MOUNTS          host directories mounted read-only at the same path,
#                       separated by spaces (programs, test files)
#   KBV_TIMEOUT         seconds before COMMAND is stopped (default 3600; exit 124)
#   and those of kbv-settings.sh (KBV_ROOT, KBV_IMAGE, KBV_MEMORY, ...)
#
# The container has no network, is removed afterwards, has core dumps off
# and none of the caller's environment except KBV_ENV. Nothing waits for
# the load here: a caller that starts a long run does (wait_for_load of
# kbv-settings.sh). Exit status: COMMAND's; 99 when valgrind reported an
# error; 64 on misuse.
set -u
script_dir=$(cd "$(dirname "$0")" && pwd)
. "$script_dir/kbv-settings.sh"
[ $# -ge 2 ] || { echo "usage: kbv-run.sh PREFIX_NAME COMMAND [ARGUMENT...]" >&2; exit 64; }
prefix_name=$1; shift
prefix_dir=$kbv_root/$prefix_name
[ -x "$prefix_dir/bin/moar" ] || { echo "kbv-run.sh: no $prefix_dir/bin/moar (kbv-build.sh makes it)" >&2; exit 64; }
work_dir=${KBV_WORK_DIR:-$kbv_root/work}
mkdir -p "$work_dir" || exit 64

suppression_option=
[ -f "$script_dir/kbv.supp" ] && suppression_option="--suppressions=$script_dir/kbv.supp"
valgrind_command=${KBV_VALGRIND:-valgrind --error-exitcode=99 --num-callers=40 --smc-check=all-non-file --partial-loads-ok=no $suppression_option ${KBV_VALGRIND_EXTRA:-}}

podman_options=(-w "$work_dir" -v "$script_dir:$script_dir:ro"
    -e PATH="$prefix_dir/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
    -e KBV_PREFIX="$prefix_dir" -e KBV_VALGRIND_COMMAND="$valgrind_command")
for mount_dir in ${KBV_MOUNTS:-}; do
    [ -d "$mount_dir" ] || { echo "kbv-run.sh: no directory $mount_dir" >&2; exit 64; }
    podman_options+=(-v "$mount_dir:$mount_dir:ro")
done
for assignment in ${KBV_ENV:-}; do
    case $assignment in *=*) podman_options+=(-e "$assignment") ;; *) echo "kbv-run.sh: KBV_ENV: $assignment is not an assignment" >&2; exit 64 ;; esac
done
command_prefix=$valgrind_command
[ -n "${KBV_PLAIN:-}" ] && command_prefix=

# shellcheck disable=SC2016
in_container "${podman_options[@]}" -- \
    bash -c 'ulimit -c 0; command_prefix=$1; time_limit=$2; shift 2; exec timeout -k 10 "$time_limit" $command_prefix "$@"' \
    kbv-run "$command_prefix" "${KBV_TIMEOUT:-3600}" "$@"
