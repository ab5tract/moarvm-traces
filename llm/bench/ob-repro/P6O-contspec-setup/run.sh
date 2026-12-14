#!/bin/sh
# P6O-contspec-setup/run.sh: OB226 and OB227, two defects of how a
# container spec is put on a type, seen while OB225's siblings were probed
# (po-spesh.md section 8, I3) and registered by the author's ruling of
# 2026-12-14 (po-spesh.md section 9). Both are in C that no Zig file
# ports (interp.c's setcontspec, containers.c's configurers).
#
# refused-configure.nqp (OB226): setcontspec sets the spec, then
# configures it. A value_desc_cont configuration that throws leaves the
# type a container with offsets of 0, and a second setcontspec is refused
# ("Cannot change a type's container specification").
#
# native-ref-on-a-box.nqp (OB227): native_ref is accepted on a type of any
# representation, and its fetch reads the type's REPR data as a
# NativeRef's.
#
# Each case is a process of its own: one that reads where it should not
# may end on a signal (the exit status says so).
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_PREFIXES=${P6O_PREFIXES:-po-f-base po-c-base po-o-base}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_run "refused value_desc_cont, P6opaque" refused-configure.nqp PROBE_CASE=p6opaque-missing-key
    p6o_run "refused value_desc_cont, P6str" refused-configure.nqp PROBE_CASE=p6str
    p6o_run "native_ref, P6int of 64 bits" native-ref-on-a-box.nqp PROBE_CASE=p6int-64
    p6o_run "native_ref, unsigned P6int of 1 bit" native-ref-on-a-box.nqp PROBE_CASE=p6int-1-unsigned
    p6o_run "native_ref, P6str" native-ref-on-a-box.nqp PROBE_CASE=p6str
}
p6o_run_all
