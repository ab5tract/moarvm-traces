# KB3, the limit beside row 10 of the P6opaque table that the review of
# the proposal added (m2): the classes of a type. serialize_repr_data
# counts the entries of the name map in 16 bits, so a type of 65,536 or
# more classes cannot be written (the loop that counts does not end), and
# the reader cut the count to 16 bits. Classes without attributes count.
# The type is composed by hand: one class with an object attribute '$!a',
# then KB3_CLASSES - 1 classes without attributes.
class KBClassKey { }
class KBHandMade { }
my $classes := +nqp::atkey(nqp::getenvhash(), 'KB3_CLASSES');
my @protocol;
nqp::push(@protocol, nqp::list(KBClassKey, nqp::list(nqp::hash('name', '$!a')), nqp::list()));
my @no_attributes;
my @no_parents;
my $class := 1;
while $class < $classes {
    nqp::push(@protocol, nqp::list(KBClassKey, @no_attributes, @no_parents));
    $class++;
}
my $type := nqp::newtype(KBHandMade, 'P6opaque');
nqp::setdebugtypename($type, 'KBManyClasses');
say('a type of ' ~ nqp::elems(@protocol) ~ ' classes');
my $composed := 0;
try {
    nqp::composetype($type, nqp::hash('attribute', @protocol));
    $composed := 1;
    CATCH { say('compose refused: ' ~ nqp::getmessage($!)); }
}
if $composed {
    say('composed');
    my $object := nqp::create($type);
    nqp::bindattr($object, KBClassKey, '$!a', 'value of a');
    say('a=' ~ nqp::getattr($object, KBClassKey, '$!a'));
}
say('end');
