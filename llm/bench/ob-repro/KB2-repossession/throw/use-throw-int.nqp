# KB2, OB38: a box of KBWidthA's integer type is made, then a damaged copy
# of KBWidthB.moarvm is loaded (damage-row.py); the read of the repossessed
# type's row throws after the type's REPR data was freed. The exception is
# caught and the type is used again. KB2_AFTER names what is done then:
#   width     ask the type's width, read the box
#   collect   run a collection
use KBWidthA;
my $box := nqp::box_i(7, kb_int);
say('before: width ' ~ nqp::objprimbits(kb_int) ~ ', box=' ~ nqp::unbox_i($box));
try {
    nqp::loadbytecode('KBWidthDamaged.moarvm');
    say('loaded without an exception');
    CATCH { say('caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
my $after := nqp::atkey(nqp::getenvhash(), 'KB2_AFTER');
if $after eq 'width' {
    say('after:  width ' ~ nqp::objprimbits(kb_int));
    say('after:  box=' ~ nqp::unbox_i($box));
}
elsif $after eq 'collect' {
    nqp::force_gc();
    say('survived gc');
}
say('end');
