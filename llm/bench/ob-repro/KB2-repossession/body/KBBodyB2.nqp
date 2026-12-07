# KB2, row 6: a unit that binds an attribute of the kept object, which
# KBBodyB1 made a mixin, so that it repossesses the object again. Its type
# stays KBBodyB1's mixin type.
use KBBodyA;
use KBBodyB1;
BEGIN {
    my $kept := nqp::atkey(KBBodyRegistry.WHO, '$kept');
    $kept.fill('a of B2', 'b of B2');
}
