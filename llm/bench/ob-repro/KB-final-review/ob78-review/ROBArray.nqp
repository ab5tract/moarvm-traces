# OB78 review: a concrete VMArray of the unit's own type, held by a constant.
use KBP2A;
class ROBArr is repr('VMArray') { }
my constant ROBInst := -> { my $a := nqp::create(ROBArr); nqp::push($a, 7); $a }();
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { nqp::atpos(ROBInst, 0) });
