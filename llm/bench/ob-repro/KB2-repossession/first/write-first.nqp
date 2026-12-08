# KB2, P9 of Task 3 (kb-p6opaque.md): a repossession that gives a type its
# first layout. No compiled unit can hold the type this needs in the reading
# process, a P6opaque type that is in a serialization context and was never
# composed (the serializer refuses such a type), so both contexts are made
# by hand, with nqp::serialize and nqp::deserialize.
#
# This program writes the repossessing context. The type KBFirst, composed
# with three object attributes, is object 0 of the context
# 'kb2-first-layout-a', and serializing that context puts the type's STable
# into it. With the context 'kb2-first-layout-b' as the one being compiled,
# the type's type check cache is set: the STable is repossessed. That
# context is serialized, and its data and string heap are written to
# KBFirstB.serialized (the data on the first line, a string a line after
# it). Its one row holds the type's layout as this process has it.
# The type's meta-object and the class its attributes belong to are NQPMu
# and the type itself: what the row refers to is in the first context or in
# nqp's own.
my $context_a := nqp::createsc('kb2-first-layout-a');
my $type := nqp::newtype(NQPMu, 'P6opaque');
nqp::setdebugtypename($type, 'KBFirst');
nqp::composetype($type, nqp::hash('attribute', nqp::list(
    nqp::list($type, nqp::list(nqp::hash('name', '$!slot0'), nqp::hash('name', '$!slot1'), nqp::hash('name', '$!slot2')), nqp::list()))));
nqp::scsetobj($context_a, 0, $type);
nqp::setobjsc($type, $context_a);
nqp::serialize($context_a, nqp::list_s());

my $context_b := nqp::createsc('kb2-first-layout-b');
nqp::pushcompsc($context_b);
nqp::settypecache($type, nqp::list($type));
nqp::popcompsc();
my $heap_b := nqp::list_s();
my $serialized_b := nqp::serialize($context_b, $heap_b);
my $text := $serialized_b;
my int $index := 1;
while $index < nqp::elems($heap_b) {
    $text := $text ~ "\n" ~ nqp::atpos_s($heap_b, $index);
    $index := $index + 1;
}
spurt('KBFirstB.serialized', $text);
say('written: ' ~ (nqp::elems($heap_b) - 1) ~ ' strings');
