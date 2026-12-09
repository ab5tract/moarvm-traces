# OB188: uses the CStruct type of KBStructA after struct-row.py's
# inlined-array-string damage made its string member $!c an inlined array
# member whose type is the str type (a P6str). KBW_WHAT=get reads $!c (an
# inlined get: MVM_nativecall_inlined_get); KBW_WHAT=bind binds a boxed
# str of that type to it (an inlined bind: the value has the member type's
# REPR and STable, so the bind's checks pass and it reaches the struct
# branch, whose native_struct_parts of the value returns 0), then reads $!a.
use KBStructA;
my str $what := nqp::atkey(nqp::getenvhash(), 'KBW_WHAT');
try {
    my $type := nqp::atkey(KBStructHolder.WHO, 'KBStruct');
    my $object := nqp::create($type);
    nqp::bindattr_i($object, $type, '$!a', 7);
    if $what eq 'get' {
        my $member := nqp::getattr($object, $type, '$!c');
        say('get: returned a ' ~ nqp::reprname($member));
    }
    else {
        nqp::bindattr($object, $type, '$!c', nqp::box_s('x', str));
        say('bind: returned; a=' ~ nqp::getattr_i($object, $type, '$!a'));
    }
    CATCH { say("$what refused: " ~ ~$!) }
}
