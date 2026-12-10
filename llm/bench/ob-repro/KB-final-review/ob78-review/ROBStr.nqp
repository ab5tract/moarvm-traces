# OB78 review: a boxed P6str of the unit's own type, held by a constant.
use KBP2A;
native ROBS is repr('P6str') { }
BEGIN { nqp::composetype(ROBS, nqp::hash()); }
my constant ROBInst := nqp::box_s('seven', ROBS);
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { nqp::unbox_s(ROBInst) });
