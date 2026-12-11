#!/bin/sh
# P6O-OB80/run.sh: OB80, an attribute name read as NULL (string-heap index
# 0) in a P6opaque row (P6opaque.c deserialize_repr_data 1476-1478 stores
# it; try_get_slot 66 compares it with MVM_string_equal).
#
# The crafted file: P6OMap.moarvm compiled by the prefix's runner, copied
# to P6OMapLoaded.moarvm, and the row of P6OPairChild (4 attributes; name
# map: entry 0 without names, P6OPair with $!first and $!second,
# P6OPairChild with $!third and $!fourth) edited by P6O-row.py: the
# string-heap index of name 0 of entry 1 ($!first) becomes 0, a null
# string, in the same two bytes (P6O-row.py null-name 1 0). Cases: the
# unedited copy (control) and the edited one; each binds and reads the four
# attributes through their classes (no hint: try_get_slot), then calls
# P6OPair's method second 100,000 times (a compiled $!second, whose hint
# the interpreter takes; the specialiser looks the name up with
# try_get_slot on its own thread, P6opaque.c 2035). Expected while OB80 is
# open: the edited file loads; every lookup through P6OPair throws (the null
# name is compared first), the child's own attributes are found; the method
# works without the specialiser, and with it the throw reaches the
# specialiser's thread (refresh synthesis B3: probably an oops).
# Settings: spesh and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    p6o_compile P6OMap
    for edit in none null-name; do
        command cp -f "$work_dir/P6OMap.moarvm" "$work_dir/P6OMapLoaded.moarvm"
        [ $edit = none ] || p6o_note "$(python3 "$probe_dir/../P6O-row.py" "$work_dir/P6OMapLoaded.moarvm" 4 null-name 1 0 2>&1)"
        p6o_run "ob80 $edit" use-map.nqp P6O_TYPE=P6OPairChild P6O_ATTRIBUTES=P6OPair:\$!first,P6OPair:\$!second,P6OPairChild:\$!third,P6OPairChild:\$!fourth P6O_METHOD=second
    done
}
p6o_run_all
