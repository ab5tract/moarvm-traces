# Review of the E wave, a neighbour found on the way (not this wave's):
# MVM_sc_disclaim walks root_objects and writes into the header of each
# without testing for null. A context with a hole among its objects (slot 0
# empty, slot 1 filled; every context whose load failed has holes) makes
# nqp::scdisclaim dereference null.
my $context := nqp::createsc('kbe-review-disclaim-object-hole');
nqp::scsetobj($context, 1, nqp::list());
nqp::scdisclaim($context);
say('end');
