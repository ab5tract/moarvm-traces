# P6O-X5, P6O-OB116, P6O-X4: a unit whose classes box through a box target
# that the row of a crafted copy of the unit moves to the other kind's slot.
#   P6OBigBox   one attribute, a P6bigint box target: compose makes it the
#               int box target (P6opaque.c 863-867); P6O-row.py
#               int-box-to-uint makes it the uint box target, which compose
#               never does (869-873 take BP_UINT64 only)
#   P6OUintBox  two attributes, a uint box target and an object: compose
#               makes the first the uint box target; uint-box-to-int makes
#               it the int box target
# The subs box and unbox with the class as a constant of the code, so that
# the specialiser knows the type (the box_u arm, 2342-2376; the
# unbox_u/decont_u arm, 2510-2565). They are bound as HLL symbols, as the
# classes are.
class P6OBigStore is repr('P6bigint') { }
class P6OBigBox { has P6OBigStore $!value is box_target; }
class P6OUintBox { has uint $!value is box_target; has $!pad; }
sub p6o_box_u_big(uint $value) { nqp::box_u($value, P6OBigBox) }
sub p6o_unbox_u_big($object) { nqp::unbox_u($object) }
sub p6o_box_i_uint(int $value) { nqp::box_i($value, P6OUintBox) }
sub p6o_unbox_i_uint($object) { nqp::unbox_i($object) }
nqp::bindhllsym('nqp', 'P6OBigBox', P6OBigBox);
nqp::bindhllsym('nqp', 'P6OUintBox', P6OUintBox);
nqp::bindhllsym('nqp', 'p6o_box_u_big', &p6o_box_u_big);
nqp::bindhllsym('nqp', 'p6o_unbox_u_big', &p6o_unbox_u_big);
nqp::bindhllsym('nqp', 'p6o_box_i_uint', &p6o_box_i_uint);
nqp::bindhllsym('nqp', 'p6o_unbox_i_uint', &p6o_unbox_i_uint);
