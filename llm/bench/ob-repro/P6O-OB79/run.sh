#!/bin/sh
# P6O-OB79/run.sh: OB79, a class key read as NULL in the middle of a
# P6opaque row (P6opaque.c deserialize_repr_data 1463-1471 stores it; the
# name-map walkers stop at the first NULL key).
#
# The crafted file: P6OMap.moarvm compiled by the prefix's runner, copied
# to P6OMapLoaded.moarvm, and the row of P6OMapTop (3 attributes; name map:
# NQPMu-like entry 0 without names, P6OMapBase, P6OMapMid, P6OMapTop) edited
# by P6O-row.py: the class key of entry 2 (P6OMapMid) becomes a null
# reference, and the entry's count of names is written again in as many
# more bytes as the reference had, so the file keeps its length (P6O-row.py
# null-class-key 2). Cases: the unedited copy (control) and the edited one;
# each binds and reads $!base, $!mid and $!top through their classes.
# Expected while OB79 is open: the edited file loads; $!base is found,
# $!mid and $!top are not ("no such attribute"), as the map ends at entry 2.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_SETTINGS=${P6O_SETTINGS:-default}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_compile P6OMap
    for edit in none null-class-key; do
        command cp -f "$work_dir/P6OMap.moarvm" "$work_dir/P6OMapLoaded.moarvm"
        [ $edit = none ] || p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OMapLoaded.moarvm" 3 null-class-key 2 2>&1)"
        p6o_run "ob79 $edit" use-map.nqp P6O_TYPE=P6OMapTop P6O_ATTRIBUTES=P6OMapBase:\$!base,P6OMapMid:\$!mid,P6OMapTop:\$!top
    done
}
p6o_run_all
