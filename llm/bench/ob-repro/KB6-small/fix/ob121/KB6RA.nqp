# KB6 OB121: the unit whose object and STable the later units repossess.
#   KB6RBox       a class; an instance of it (the box) is in this unit's
#                 serialization context, reached through KB6RRegistry
#   KB6RRegistry  a registry (nqp::loadbytecode does not bring a unit's
#                 names to the program that loads it)
# The unit's body also binds the class and the registry as HLL symbols, so
# that a unit that loads this one at BEGIN time only (KB6RSB) finds them.
class KB6RBox {
    has $!value;
    method value() { $!value }
}
class KB6RRegistry { }
BEGIN { nqp::bindkey(KB6RRegistry.WHO, 'box', KB6RBox.new) }
nqp::bindhllsym('kb6r', 'KB6RBox', KB6RBox);
nqp::bindhllsym('kb6r', 'KB6RRegistry', KB6RRegistry);
