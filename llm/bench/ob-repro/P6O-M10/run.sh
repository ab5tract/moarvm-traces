#!/bin/sh
# P6O-M10/run.sh: M10 (replaced-body-bigint.nqp, cases nonmixin and
# mixin). Expected while M10 is open: nonmixin is refused ("is not a mixin
# type"); mixin's getattr_i and tostr_I read 0; bool_I in the loop reads 1
# with the specialiser (the stale 5 of the inline body) and 0 without;
# add_I reads 0 on both (not lowered for a mixin, no intcache index).
# Settings: spesh and nospesh.
probe_dir=$(cd "$(dirname "$0")" && pwd)
. "$probe_dir/../P6O-lib.sh"
probe_cases() { for case_name in nonmixin mixin; do p6o_run "m10 $case_name" replaced-body-bigint.nqp P6O_CASE=$case_name; done; }
p6o_run_all
