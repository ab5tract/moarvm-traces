#!/bin/sh
# P6O-OB223/run.sh: OB223 (multi-index-type-object.nqp). The cases: each of
# the thirty ops atposnd_*, atpos2d_*, atpos3d_*, bindposnd_*, bindpos2d_*
# and bindpos3d_* (_i, _u, _n, _s, _o) and each read and write through a
# multi-dimensional reference (read_*, write_*: decont_* and assign_* of a
# multidimref_* reference; _i, _u, _n, _s) on a VMArray type object and on a
# MultiDimArray type object, each in a process of its own (76 cases); the
# _i and _o forms and read_i and write_i again 1000 times in one process
# ("hot", 28 cases: the op's block specialised); and the control "concrete"
# (the same ops on arrays that exist).
# Expected while OB223 is open: no case on a type object is refused for the
# type object's sake (an answer read from the memory after the type object,
# the REPR's text about the number of indices, or a crash). Expected once
# fixed: every case on a type object refused with the op's text ("atposnd_i
# requires a concrete object (got a ... type object instead)"; a read or a
# write through a reference gives atposnd_*'s or bindposnd_*'s), the list
# after the type object as it was; concrete unchanged. Settings spesh and
# nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_PREFIXES=${P6O_PREFIXES:-po-r-base po-r-asan}
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    for array_kind in vmarray multidim; do
        for family in atposnd atpos2d atpos3d bindposnd bindpos2d bindpos3d; do
            for kind in i u n s o; do
                p6o_run "ob223 ${family}_$kind $array_kind" multi-index-type-object.nqp P6O_OP=${family}_$kind P6O_ARRAY=$array_kind
            done
        done
        for access in read write; do
            for kind in i u n s; do
                p6o_run "ob223 ${access}_$kind $array_kind" multi-index-type-object.nqp P6O_OP=${access}_$kind P6O_ARRAY=$array_kind
            done
        done
    done
    for array_kind in vmarray multidim; do
        for op_name in atposnd_i atposnd_o atpos2d_i atpos2d_o atpos3d_i atpos3d_o bindposnd_i bindposnd_o bindpos2d_i bindpos2d_o bindpos3d_i bindpos3d_o read_i write_i; do
            p6o_run "ob223 hot $op_name $array_kind" multi-index-type-object.nqp P6O_OP=$op_name P6O_ARRAY=$array_kind P6O_ROUNDS=1000
        done
    done
    p6o_run "ob223 concrete" multi-index-type-object.nqp P6O_OP=all P6O_ARRAY=concrete
}
p6o_run_all
