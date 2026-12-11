#!/bin/sh
# P6O-X11-deserialize/run.sh: X11 at deserialize (P6opaque.c 1638-1646),
# which reads repr_data->num_attributes unchecked. A source check: an
# object's body is read only for an STable whose row was read, and
# P6opaque's deserialize_repr_data always makes REPR data (zero attributes
# too); an STable whose row threw is emptied (OB78's fix) and its objects
# are refused ("the slot is empty and the context has no reader", seen in
# P6O-OB81/out/report.txt). Not reproduced. Writes out/source-check.txt.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
probe_dir=$(cd "$(dirname "$0")" && pwd)
out_dir=$probe_dir/out; mkdir -p "$out_dir"
excerpt() { echo "--- $1 $2-$3 (MoarVM $(git -C "$moarvm_dir" rev-parse --short HEAD))"; sed -n "$2,$3p" "$moarvm_dir/$1"; }
{
    excerpt src/6model/reprs/P6opaque.c 1638 1646
} > "$out_dir/source-check.txt"
