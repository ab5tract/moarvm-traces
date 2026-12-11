# P6O-OB79, P6O-OB80: a unit with a class of three classes in its name map
# that each have attributes, and a class with two attributes of its own.
#   P6OMapTop is P6OMapMid is P6OMapBase: one object attribute each, so the
#             top class has 3 attributes; its name map holds the entries
#             NQPMu?, P6OMapBase, P6OMapMid, P6OMapTop (P6O-row.py show)
#   P6OPairChild is P6OPair: P6OPair has '$!first' and '$!second', the
#             child '$!third'; the child has 4 attributes with $!fourth;
#             P6OPair's method second reads $!second, for a specialised read
class P6OMapBase { has $!base; }
class P6OMapMid is P6OMapBase { has $!mid; }
class P6OMapTop is P6OMapMid { has $!top; }
class P6OPair { has $!first; has $!second; method second() { $!second } }
class P6OPairChild is P6OPair { has $!third; has $!fourth; }
nqp::bindhllsym('nqp', 'P6OMapBase', P6OMapBase);
nqp::bindhllsym('nqp', 'P6OMapMid', P6OMapMid);
nqp::bindhllsym('nqp', 'P6OMapTop', P6OMapTop);
nqp::bindhllsym('nqp', 'P6OPair', P6OPair);
nqp::bindhllsym('nqp', 'P6OPairChild', P6OPairChild);
