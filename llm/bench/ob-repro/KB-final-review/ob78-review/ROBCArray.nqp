# OB78 review: a concrete CArray of the unit's own type, held by a constant.
use KBP2A;
class ROBCA is repr('CArray') is array_type(int) { }
my constant ROBInst := -> { my $a := nqp::create(ROBCA); nqp::bindpos_i($a, 0, 7); $a }();
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { nqp::atpos_i(ROBInst, 0) });
