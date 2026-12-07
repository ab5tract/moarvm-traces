# KB2, row 6: a unit that mixes a role with four attributes into KBBodyA's
# kept object when it is compiled. The object is reblessed to the mixin
# type, which is this unit's, and repossessed by this unit.
use KBBodyA;
role KBBodyExtra {
    has $!x1; has $!x2; has $!x3; has $!x4;
    method fill_extra() { $!x1 := 'x1'; $!x2 := 'x2'; $!x3 := 'x3'; $!x4 := 'x4'; self }
    method show_extra() { 'x1=' ~ $!x1 ~ ' x4=' ~ $!x4 }
}
BEGIN {
    my $kept := nqp::atkey(KBBodyRegistry.WHO, '$kept');
    $kept.HOW.mixin($kept, KBBodyExtra);
    $kept.fill_extra;
}
