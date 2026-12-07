# KB2: objects of the class are made with the attributes it has in this
# process, then KBLayoutB.moarvm is loaded, whose repossession stores the
# attributes its compilation saw; the STable keeps its size.
use KBLayoutA;
my $type := nqp::atkey(KBLayoutHolder.WHO, 'KBLayout');
my $slots := +nqp::atkey(nqp::getenvhash(), 'KB2_SLOTS');
sub slots_of($object) {
    my $out := '';
    my $slot := 0;
    while $slot < 4 {
        try {
            my $value := nqp::getattr($object, $type, '$!slot' ~ $slot);
            $out := $out ~ ' slot' ~ $slot ~ '=' ~ (nqp::isnull($value) ?? 'null' !! nqp::isstr($value) ?? $value !! 'something else');
            CATCH { $out := $out ~ ' slot' ~ $slot ~ '=no such attribute' }
        }
        $slot++;
    }
    $out
}
my $first  := nqp::create($type);
my $second := nqp::create($type);
my $slot := 0;
while $slot < $slots {
    nqp::bindattr($first,  $type, '$!slot' ~ $slot, 'first' ~ $slot);
    nqp::bindattr($second, $type, '$!slot' ~ $slot, 'second' ~ $slot);
    $slot++;
}
say('before: first:' ~ slots_of($first) ~ '; second:' ~ slots_of($second));
nqp::loadbytecode('KBLayoutB.moarvm');
say('after:  first:' ~ slots_of($first));
say('after:  second:' ~ slots_of($second));
# With more attributes in the repossession than the objects have room for,
# this bind writes behind the first object: the second one's header is there.
try { nqp::bindattr($first, $type, '$!slot3', 'bound after'); say('bound slot3 of the first object'); CATCH { say('slot3 of the first object: no such attribute') } }
say('after the bind: second:' ~ slots_of($second));
nqp::force_gc();
say('survived gc');
