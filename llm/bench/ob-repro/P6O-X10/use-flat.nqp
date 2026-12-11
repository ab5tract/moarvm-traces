# P6O-X10, P6O-L: loads P6OFlatLoaded.moarvm (a copy of P6OFlat.moarvm that
# run.sh may have edited with P6O-row.py flattened-to), catches what the
# load throws, and on success binds and reads the holder's $!a.
my $loaded := 0;
try {
    nqp::loadbytecode('P6OFlatLoaded.moarvm');
    $loaded := 1;
    say('loaded without an exception');
    CATCH { say('load: caught: ' ~ nqp::substr(nqp::getmessage($!), 0, 160)); }
}
if $loaded {
    my $holder := nqp::gethllsym('nqp', 'P6OFlatHolder');
    my $object := nqp::create($holder);
    try {
        nqp::bindattr_i($object, $holder, '$!a', 7);
        say('a: ' ~ $object.a);
        CATCH { say('a: caught: ' ~ nqp::substr(nqp::getmessage($!), 0, 160)); }
    }
}
say('end');
