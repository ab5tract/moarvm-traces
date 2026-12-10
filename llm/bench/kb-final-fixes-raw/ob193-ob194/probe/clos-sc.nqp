# OB194 probe: two serialization contexts made and read by nqp::serialize and
# nqp::deserialize, as nqp's t/serialization/03-closures.t makes them, across
# two runs of this file (a precompiled NQP unit cannot hold a closure taken at
# compile time).
#   ROB_STEP=write  context A: static code refs 0 (rob_make_closure) and 1
#                   (the sub it returns), object 0 a type, object 1 a hash
#                   whose 'do' is a closure of code ref 1 with an outer
#                   context ($x = 7) and a code object (an instance of the
#                   type, object 2); context B: object 0 a hash whose 'do' is
#                   the same closure, so that B refers to it by its index in
#                   A's list of code objects. Writes a.ser, a.heap, b.ser,
#                   b.heap in the current directory.
#   ROB_STEP=read   (after damage-closure.py has damaged a.ser, or not, for
#                   the control) reads A and asks for its object 1: the first
#                   demand, which reads the closure. Then reads B and asks for
#                   its object 0: B's reader looks the closure up in A by its
#                   index, the second demand. Then the closure (if B returned
#                   it) is called, its code object looked at, two nursery
#                   collections run (nqp::force_gc), and it is called again.
# Not full collections: with ob78-review/full-gc.nqp's rob_full_gc after the
# demand of A's object 1, the undamaged control panics ("invalid thread ID
# ... in GC work pass") on every prefix tried (kbp-c4, kbp-zz, kbt-zz, kbq-d4),
# before and after the fix; see kb-final-fixes.md, "OB193 and OB194".
sub rob_make_closure($x) {
    my $closure := sub () { $x };
    $closure
}
my $raw_sub   := nqp::getstaticcode(&rob_make_closure);
my $raw_inner := nqp::getstaticcode($raw_sub(0));
sub write_heap($path, $heap) {
    my @lines;
    for $heap { nqp::push(@lines, nqp::isnull_s($_) ?? '<<NULL>>' !! $_) }
    spurt($path, nqp::join("\n", @lines));
}
sub read_heap($path) {
    my $heap := nqp::list_s();
    for nqp::split("\n", slurp($path)) { nqp::push_s($heap, $_ eq '<<NULL>>' ?? nqp::null_s() !! $_) }
    $heap
}
my $step := nqp::atkey(nqp::getenvhash(), 'ROB_STEP');
if $step eq 'write' {
    my $sc_a := nqp::createsc('ROB194_A');
    nqp::scsetcode($sc_a, 0, $raw_sub);
    nqp::markcodestatic($raw_sub);
    nqp::scsetcode($sc_a, 1, $raw_inner);
    nqp::markcodestatic($raw_inner);
    my $type := nqp::knowhow().new_type(:name('ROB194CodeObject'), :repr('P6opaque'));
    $type.HOW.compose($type);
    nqp::scsetobj($sc_a, 0, $type);
    nqp::setobjsc($type, $sc_a);
    my $closure := $raw_sub(7);
    nqp::setcodeobj($closure, nqp::create($type));
    my $holder_a := nqp::hash('do', $closure);
    nqp::scsetobj($sc_a, 1, $holder_a);
    nqp::setobjsc($holder_a, $sc_a);
    my $heap_a := nqp::list_s();
    spurt('a.ser', nqp::serialize($sc_a, $heap_a));
    write_heap('a.heap', $heap_a);

    my $sc_b := nqp::createsc('ROB194_B');
    my $holder_b := nqp::hash('do', $closure);
    nqp::scsetobj($sc_b, 0, $holder_b);
    nqp::setobjsc($holder_b, $sc_b);
    my $heap_b := nqp::list_s();
    spurt('b.ser', nqp::serialize($sc_b, $heap_b));
    write_heap('b.heap', $heap_b);
    say('written: A has ' ~ nqp::scobjcount($sc_a) ~ ' objects, B ' ~ nqp::scobjcount($sc_b));
}
else {
    my $sc_a := nqp::createsc('ROB194_A');
    nqp::scsetdesc($sc_a, 'ROB194_A');
    try {
        nqp::deserialize(slurp('a.ser'), $sc_a, read_heap('a.heap'), nqp::list($raw_sub, $raw_inner), nqp::null());
        say('A read');
        say('A first: ' ~ nqp::atkey(nqp::scgetobj($sc_a, 1), 'do')());
        CATCH { say('A first: caught: ' ~ nqp::substr(~$!, 0, 130)); }
    }
    my $held;
    try {
        my $sc_b := nqp::createsc('ROB194_B');
        nqp::scsetdesc($sc_b, 'ROB194_B');
        nqp::deserialize(slurp('b.ser'), $sc_b, read_heap('b.heap'), nqp::list(), nqp::null());
        $held := nqp::atkey(nqp::scgetobj($sc_b, 0), 'do');
        say('B second: the closure returned');
        CATCH { say('B second: caught: ' ~ nqp::substr(~$!, 0, 150)); }
    }
    if nqp::isconcrete($held) {
        try {
            say('call: ' ~ $held());
            CATCH { say('call: caught: ' ~ nqp::substr(~$!, 0, 130)); }
        }
        try {
            my $code_object := nqp::getcodeobj($held);
            say('code object: ' ~ (nqp::isnull($code_object) ?? 'null' !! nqp::isconcrete($code_object) ?? 'concrete' !! 'a type object'));
            CATCH { say('code object: caught: ' ~ nqp::substr(~$!, 0, 130)); }
        }
    }
    nqp::force_gc();
    nqp::force_gc();
    say('collected');
    if nqp::isconcrete($held) {
        try {
            say('call after the collections: ' ~ $held());
            CATCH { say('call after the collections: caught: ' ~ nqp::substr(~$!, 0, 130)); }
        }
    }
    say('done');
}
