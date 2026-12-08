# KB2 part 2, OB53 and the row the re-review of Task 2 asked for (m3): a
# program that catches the failure of a load and goes on. A box of KBP2A's
# integer type is made; KBP2LoadLoaded.moarvm is loaded, which is
# KBP2LoadB.moarvm (the control), a copy whose repossessed row is damaged
# (throw/damage-row.py: repr-data makes P6int throw its own exception
# inside MVM_serialization_deserialize; who makes the reader refuse the row
# through fail_deserialize), or KBP2LoadB.moarvm compiled against another
# width of the type (the layout conflict, through fail_deserialize). The
# exception is caught. Then: the thread's state (kbp2-state.nqp); the type
# and the box; another unit is loaded and used; a collection.
# With KB2_DEMAND=1, last of all, every object slot of the context whose
# load failed is asked for (its handle is in KB2_SC_HANDLE; print-handle.nqp
# prints it): a slot the load did not fill has to be read by the reader.
use KBP2A;
#include kbp2-state.nqp
my $box := nqp::box_i(7, kbp2_int);
kbp2_state('before');
try {
    nqp::loadbytecode('KBP2LoadLoaded.moarvm');
    say('loaded without an exception');
    CATCH { say('caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
kbp2_state('after ');
say('after:  width ' ~ nqp::objprimbits(kbp2_int) ~ ', box=' ~ nqp::unbox_i($box) ~ ', a new box: ' ~ nqp::unbox_i(nqp::box_i(9, kbp2_int)));
nqp::loadbytecode('KBP2GoodB.moarvm');
say('another unit: ' ~ nqp::atkey(KBP2Registry.WHO, 'good').thing);
nqp::force_gc();
say('survived gc');
if nqp::existskey(nqp::getenvhash(), 'KB2_DEMAND') {
    my $context := nqp::createsc(nqp::atkey(nqp::getenvhash(), 'KB2_SC_HANDLE'));
    my int $slots := nqp::scobjcount($context);
    my int $slot := 0;
    my int $classes := 0;
    my int $named := 0;
    my $names := '';
    while $slot < $slots {
        my $object := nqp::scgetobj($context, $slot);
        if nqp::isconcrete($object) && nqp::reprname($object) eq 'P6opaque'
                && nqp::how_nd($object).name($object) eq 'NQPClassHOW' {
            $classes := $classes + 1;
            my $name := nqp::getattr($object, nqp::what($object), '$!name');
            unless nqp::isnull($name) { $named := $named + 1; $names := $names ~ ' ' ~ $name; }
        }
        $slot := $slot + 1;
    }
    say('the context of the failed load: ' ~ $slots ~ ' object slots asked for, ' ~ $classes ~ ' class meta-objects, '
        ~ $named ~ ' of them read:' ~ $names);
}
say('end');
