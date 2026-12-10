# OB78 review: a boxed P6int of the unit's own type, held by a constant.
use KBP2A;
native ROBI is repr('P6int') { }
BEGIN { nqp::composetype(ROBI, nqp::hash('integer', nqp::hash('bits', 64))); }
my constant ROBInst := nqp::box_i(7, ROBI);
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { nqp::unbox_i(ROBInst) });
