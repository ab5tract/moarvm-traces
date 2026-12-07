# KB2, OB38: an object of KBWinA's class is made, then a damaged copy of
# KBWinPlainB.moarvm is loaded (damage-row.py); the read of the repossessed
# STable's row throws after its REPR data was freed. The exception is
# caught and the class is used again. KB2_AFTER names what is done then:
#   attributes   read the object's attributes, make a new object
#   typecheck    ask nqp::istype against the class
#   collect      run a collection
use KBWinA;
my $o := KBWinBase.new.fill('one', 'two', 7);
say('before: ' ~ $o.show);
try {
    nqp::loadbytecode('KBWinDamaged.moarvm');
    say('loaded without an exception');
    CATCH { say('caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
my $after := nqp::atkey(nqp::getenvhash(), 'KB2_AFTER');
if $after eq 'attributes' {
    say('after:  ' ~ $o.show);
    say('a new object: ' ~ KBWinBase.new.fill('new one', 'new two', 8).show);
}
elsif $after eq 'typecheck' {
    say('istype: ' ~ nqp::istype($o, KBWinBase));
}
elsif $after eq 'collect' {
    nqp::force_gc();
    say('survived gc');
}
say('end');
