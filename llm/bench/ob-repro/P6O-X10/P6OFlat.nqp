# P6O-X10, P6O-L: a unit with a class with a flattened attribute and two
# P6opaque classes of distinct attribute counts, one declared before it
# (so its STable is read, with its REPR data, before the holder's) and one
# after (so its STable has no REPR data yet when the holder's row is read).
#   P6OFlatEarly   5 attributes
#   P6OFlatHolder  2 attributes: int $!a (flattened, slot 0), $!b
#   P6OFlatLate    6 attributes
class P6OFlatEarly { has $!e1; has $!e2; has $!e3; has $!e4; has $!e5; }
class P6OFlatHolder { has int $!a; has $!b; method a() { $!a } }
class P6OFlatLate { has $!l1; has $!l2; has $!l3; has $!l4; has $!l5; has $!l6; }
nqp::bindhllsym('nqp', 'P6OFlatHolder', P6OFlatHolder);
