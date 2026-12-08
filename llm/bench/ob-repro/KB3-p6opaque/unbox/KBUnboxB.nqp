# KB3, row 2: a later unit that changes the STable of KBUnboxA's class (its
# type check cache), so that it repossesses it and writes the class's REPR
# data again, from what its own process read out of KBUnboxA.moarvm.
use KBUnboxA;
BEGIN {
    nqp::settypecache(KBBoxedInt, [KBBoxedInt, NQPMu]);
}
