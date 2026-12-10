# OB78 review: a concrete P6opaque object of the unit's own class, held by
# a constant, so that a demand stubs it (and its class's STable) and the
# class's damaged STable row refuses the run.
use KBP2A;
class ROBObj {
    has $!x;
    method init() { $!x := 7; self }
    method x() { $!x }
}
my constant ROBInst := ROBObj.new.init;
nqp::bindkey(KBP2Registry.WHO, 'rob', sub () { ROBInst.x });
