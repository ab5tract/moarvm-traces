# OB78 review: a concrete MVMHash of the unit's own type, held by a constant.
use KBP2A;
class ROBH is repr('VMHash') { }
my constant ROBInst := -> { my $h := nqp::create(ROBH); nqp::bindkey($h, 'k', 7); $h }();
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { nqp::atkey(ROBInst, 'k') });
