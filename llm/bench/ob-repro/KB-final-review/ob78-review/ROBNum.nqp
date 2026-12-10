# OB78 review: a boxed P6num of the unit's own type, held by a constant.
use KBP2A;
native ROBN is repr('P6num') { }
BEGIN { nqp::composetype(ROBN, nqp::hash('float', nqp::hash('bits', 64))); }
my constant ROBInst := nqp::box_n(7.5e0, ROBN);
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { nqp::unbox_n(ROBInst) });
