# P6O-OB79 and P6O-OB80: loads P6OMapLoaded.moarvm at run time (a copy of
# P6OMap.moarvm, which run.sh may have edited with P6O-row.py) and catches
# what the load throws. Then, for P6O_TYPE (P6OMapTop or P6OPairChild),
# binds and reads each attribute of an object of it through its class
# (P6O_ATTRIBUTES: class:name,...), each in a try of its own, then two
# collections, then the reads once more. With P6O_METHOD=<name> the method
# of that name is called 100,000 times on the object, in a try.
my $loaded := 0;
try {
    nqp::loadbytecode('P6OMapLoaded.moarvm');
    $loaded := 1;
    say('loaded without an exception');
    CATCH { say('load: caught: ' ~ nqp::substr(nqp::getmessage($!), 0, 120)); }
}
if $loaded {
    my $type := nqp::gethllsym('nqp', nqp::atkey(nqp::getenvhash(), 'P6O_TYPE'));
    my $object := nqp::create($type);
    my @pairs := nqp::split(',', nqp::atkey(nqp::getenvhash(), 'P6O_ATTRIBUTES'));
    for @pairs -> $pair {
        my @parts := nqp::split(':', $pair);
        my $class := nqp::gethllsym('nqp', @parts[0]);
        try {
            nqp::bindattr($object, $class, @parts[1], 'value of ' ~ @parts[1]);
            say('bind ' ~ $pair ~ ': ok');
            CATCH { say('bind ' ~ $pair ~ ': caught: ' ~ nqp::substr(nqp::getmessage($!), 0, 120)); }
        }
    }
    nqp::force_gc();
    nqp::force_gc();
    for @pairs -> $pair {
        my @parts := nqp::split(':', $pair);
        my $class := nqp::gethllsym('nqp', @parts[0]);
        try {
            say('read ' ~ $pair ~ ': ' ~ nqp::getattr($object, $class, @parts[1]));
            CATCH { say('read ' ~ $pair ~ ': caught: ' ~ nqp::substr(nqp::getmessage($!), 0, 120)); }
        }
    }
    my $method_name := nqp::atkey(nqp::getenvhash(), 'P6O_METHOD');
    if $method_name {
        my $calls := 0;
        my $last;
        try {
            while $calls < 100000 { $last := nqp::callmethod($object, $method_name); $calls++ }
            say('method ' ~ $method_name ~ ': 100000 calls, last ' ~ $last);
            CATCH { say('method ' ~ $method_name ~ ': caught after ' ~ $calls ~ ' calls: ' ~ nqp::substr(nqp::getmessage($!), 0, 120)); }
        }
    }
}
say('end');
