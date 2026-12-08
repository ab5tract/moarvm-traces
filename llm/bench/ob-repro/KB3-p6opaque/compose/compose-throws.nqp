# KB3, row 5 of the P6opaque table: compose allocates the REPR data and its
# arrays, then reads the attribute protocol. On the throws it makes itself
# it frees them first. A throw made by something it calls (the read of a
# list element, of a hash key, of a name's string) leaves them allocated
# and referenced by nothing.
# The type is composed by hand, KB3_COMPOSE_ROUNDS times (1 unless given),
# each time a new type and each compose caught:
#   control              a sound protocol; the compose succeeds
#   own-duplicate        two box targets of one kind: compose's own throw
#   own-missing-name     an attribute without a name: compose's own throw
#   name-not-a-string    an attribute whose name is a list
#   attribute-not-a-hash an attribute that is a list, not a hash
#   class-entry-short    a class entry of one element (no attribute list):
#                        thrown in the first pass, which counts; the REPR
#                        data's own block is allocated by then
#   later-entry-short    a sound class entry, then a base class entry that
#                        is a list of integers: thrown in the first pass too
# With AddressSanitizer's leak detection on, the blocks left are reported
# when the process ends; KB3_COMPOSE_ROUNDS=1000 makes the sum visible.
class KBComposeKey { }
class KBComposeBase { }
class KBComposeHow { }
my %environment := nqp::getenvhash();
my $which := nqp::atkey(%environment, 'KB3_COMPOSE');
my $rounds := nqp::existskey(%environment, 'KB3_COMPOSE_ROUNDS') ?? +nqp::atkey(%environment, 'KB3_COMPOSE_ROUNDS') !! 1;
sub protocol() {
    my @sound := nqp::list(nqp::hash('name', '$!first'), nqp::hash('name', '$!second'));
    if $which eq 'control' {
        nqp::list(nqp::list(KBComposeKey, @sound, nqp::list()))
    }
    elsif $which eq 'own-duplicate' {
        nqp::list(nqp::list(KBComposeKey, nqp::list(
            nqp::hash('name', '$!first', 'type', int, 'box_target', 1),
            nqp::hash('name', '$!second', 'type', int, 'box_target', 1)), nqp::list()))
    }
    elsif $which eq 'own-missing-name' {
        nqp::list(nqp::list(KBComposeKey, nqp::list(nqp::hash('name', '$!first'), nqp::hash()), nqp::list()))
    }
    elsif $which eq 'name-not-a-string' {
        nqp::list(nqp::list(KBComposeKey, nqp::list(nqp::hash('name', '$!first'), nqp::hash('name', nqp::list())), nqp::list()))
    }
    elsif $which eq 'attribute-not-a-hash' {
        nqp::list(nqp::list(KBComposeKey, nqp::list(nqp::hash('name', '$!first'), nqp::list()), nqp::list()))
    }
    elsif $which eq 'class-entry-short' {
        nqp::list(nqp::list(KBComposeKey))
    }
    elsif $which eq 'later-entry-short' {
        nqp::list(nqp::list(KBComposeKey, @sound, nqp::list(KBComposeBase)), nqp::list_i(1, 2, 3))
    }
}
my $composed := 0;
my $refused := 0;
my $message := '';
my $round := 0;
while $round < $rounds {
    my $type := nqp::newtype(KBComposeHow, 'P6opaque');
    nqp::setdebugtypename($type, 'KBComposed');
    try {
        nqp::composetype($type, nqp::hash('attribute', protocol()));
        $composed++;
        CATCH { $refused++; $message := nqp::getmessage($!); }
    }
    $round++;
}
say($which ~ ': ' ~ $composed ~ ' composed, ' ~ $refused ~ ' refused' ~ ($refused ?? ': ' ~ $message !! ''));
say('end');
