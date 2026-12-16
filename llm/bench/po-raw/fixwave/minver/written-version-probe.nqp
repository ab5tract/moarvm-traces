# What format version does this MoarVM write? Serializes one object into a
# fresh context and prints the first eight characters of the base64 text
# nqp::serialize returns: they hold the int32 version at the blob's start.
my $sc := nqp::createsc('written-version-probe');
my $string_heap := nqp::list_s();
my $object := nqp::list();
nqp::setobjsc($object, $sc);
nqp::scsetobj($sc, 0, $object);
my $serialized := nqp::serialize($sc, $string_heap);
say(nqp::substr($serialized, 0, 8));
