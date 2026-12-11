# P6O-X2: attribute_as_atomic with MVM_reg_obj (P6opaque.c 539-541) returns
# the address of any attribute, a flattened one too; atomicbindattr and
# casattr (reprconv.c 915-934) then store an 8-byte object pointer there,
# which the collector never marks (the slot is not in gc_obj_mark_offsets).
# P6O_CASE:
#   narrow     three int8 attributes; atomicbindattr of a list into $!a,
#              then the three are read (b and c are bytes 2 and 3 of what
#              was stored)
#   str        a str attribute; atomicbindattr of a list into it, two
#              collections, then the str is read
#   cas        casattr on the int8 attribute $!a (expected 0, a list)
#   reference  control: atomicbindattr of a list into an object attribute
class P6ONarrow { has int8 $!a; has int8 $!b; has int8 $!c; method show() { 'a=' ~ $!a ~ ' b=' ~ $!b ~ ' c=' ~ $!c } }
class P6OWithStr { has str $!s; has $!o; method s() { $!s } }
my $which := nqp::atkey(nqp::getenvhash(), 'P6O_CASE');
my $stored := 0;
if $which eq 'narrow' || $which eq 'cas' {
    my $object := nqp::create(P6ONarrow);
    nqp::bindattr_i($object, P6ONarrow, '$!b', 7);
    nqp::bindattr_i($object, P6ONarrow, '$!c', 9);
    say('before: ' ~ $object.show);
    try {
        if $which eq 'narrow' { nqp::atomicbindattr($object, P6ONarrow, '$!a', nqp::list(1)) }
        else { nqp::casattr($object, P6ONarrow, '$!a', nqp::null(), nqp::list(1)) }
        $stored := 1;
        CATCH { say('refused: ' ~ nqp::getmessage($!)) }
    }
    say('after: ' ~ $object.show) if $stored;
}
elsif $which eq 'str' {
    my $object := nqp::create(P6OWithStr);
    nqp::bindattr_s($object, P6OWithStr, '$!s', 'hello');
    try { nqp::atomicbindattr($object, P6OWithStr, '$!s', nqp::list(1)); $stored := 1; CATCH { say('refused: ' ~ nqp::getmessage($!)) } }
    if $stored { nqp::force_gc(); nqp::force_gc(); say('stored; the str reads as "' ~ $object.s ~ '"'); }
}
elsif $which eq 'reference' {
    my $object := nqp::create(P6OWithStr);
    nqp::atomicbindattr($object, P6OWithStr, '$!o', nqp::list(1, 2));
    nqp::force_gc();
    say('stored; elems ' ~ nqp::elems(nqp::getattr($object, P6OWithStr, '$!o')));
}
say('end');
