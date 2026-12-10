# OB78 review: a concrete CStruct of the unit's own type, held by a constant.
use KBP2A;
class ROBCS is repr('CStruct') { has int $!a; }
my constant ROBInst := -> { my $s := nqp::create(ROBCS); nqp::bindattr_i($s, ROBCS, '$!a', 7); $s }();
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { nqp::getattr_i(ROBInst, ROBCS, '$!a') });
