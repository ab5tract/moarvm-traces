#!/bin/sh
# Stands in for nqp-m: the probe (-e) runs the real one; a program run that
# has a spesh log writes a line to it and fails.
case "$1" in -e) exec /tmp/claude-1000/tune-zig-prefix/bin/nqp-m "$@" ;; esac
if [ -n "$MVM_SPESH_LOG" ]; then echo "a line of a log" > "$MVM_SPESH_LOG"; exit 3; fi
exec /tmp/claude-1000/tune-zig-prefix/bin/nqp-m "$@"
