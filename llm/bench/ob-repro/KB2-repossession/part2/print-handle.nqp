# KB2 part 2: prints the handle of the serialization context of
# KBP2LoadB.moarvm (the unit's body leaves it in the registry).
use KBP2A;
nqp::loadbytecode('KBP2LoadB.moarvm');
say(nqp::atkey(KBP2Registry.WHO, 'load-handle'));
