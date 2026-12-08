# KB3, row 10 of the P6opaque table, the slot numbers: P6opaque keeps the
# slots that need another REPR to mark, initialize or clean them, and the
# box and delegate slots, as signed 16-bit numbers with -1 as the end mark
# or "none". A class with more than 32,767 attributes fits an object when
# they are narrow (32,768 attributes of 8 bits are 32 KiB), and a slot of
# 32,768 or more is then a negative number in those lists.
# The type is composed by hand: KB3_NARROW_SLOTS attributes of 8 bits, then
# a str attribute '$!text'. The str attribute holds a pointer that the
# collector has to mark through the list of slots to mark.
native kb_many_int8 is repr('P6int') { }
BEGIN { nqp::composetype(kb_many_int8, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 0))); }
class KBManyKey { }
class KBManyHow { }
my $narrow_slots := +nqp::atkey(nqp::getenvhash(), 'KB3_NARROW_SLOTS');
my @attributes;
my $slot := 0;
while $slot < $narrow_slots {
    nqp::push(@attributes, nqp::hash('name', '$!narrow' ~ $slot, 'type', kb_many_int8));
    $slot++;
}
nqp::push(@attributes, nqp::hash('name', '$!text', 'type', str));
my $type := nqp::newtype(KBManyHow, 'P6opaque');
nqp::setdebugtypename($type, 'KBManySlots');
my $composed := 0;
try {
    nqp::composetype($type, nqp::hash('attribute', nqp::list(nqp::list(KBManyKey, @attributes, nqp::list()))));
    $composed := 1;
    CATCH { say('compose refused: ' ~ nqp::getmessage($!)); }
}
if $composed {
    say('composed with ' ~ $narrow_slots ~ ' attributes of 8 bits and a str attribute in slot ' ~ $narrow_slots);
    my $object := nqp::create($type);
    nqp::bindattr_s($object, KBManyKey, '$!text', nqp::join('', nqp::list_s('a text made ', 'at run time')));
    say('before a collection: ' ~ nqp::getattr_s($object, KBManyKey, '$!text'));
    # Strings made now take the place the text had, should the collector
    # have left the attribute's pointer as it was.
    nqp::force_gc();
    my @filler;
    my $round := 0;
    while $round < 2000 { nqp::push(@filler, nqp::join('', nqp::list_s('filler ', ~$round))); $round++; }
    nqp::force_gc();
    my $text := nqp::getattr_s($object, KBManyKey, '$!text');
    say('after two collections: ' ~ ($text eq 'a text made at run time' ?? $text !! 'not the text any more'));
}
say('end');
