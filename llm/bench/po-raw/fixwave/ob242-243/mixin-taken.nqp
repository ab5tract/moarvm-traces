# OB242: a repossession row that is taken and changes the object's type to a
# larger mixin type, with flattened P6bigint attributes in the object's type
# and in what the mixin adds. The same result is expected before and after
# change_type moved in front of the body clear. (t/serialization/04-repossession.t
# of nqp has the case without the big integers.)
my class BigAttribute is repr('P6bigint') { }
my class Foo {
    has BigAttribute $!value is box_target;
    has int $!int;
    has $!note;
    method set($int, $note) {
        $!int := $int;
        $!note := $note;
    }
    method show() { nqp::tostr_I(self) ~ ' ' ~ $!int ~ ' ' ~ $!note }
}
my class Bar is mixin is Foo {
    has num $!num;
    has BigAttribute $!more;
    method set_more($num, $more) {
        $!num := $num;
        nqp::bindattr(self, Bar, '$!more', nqp::fromstr_I($more, BigAttribute));
    }
    method show_more() { $!num ~ ' ' ~ nqp::tostr_I(nqp::getattr(self, Bar, '$!more')) }
}

sub add_to_sc($sc, $idx, $obj) {
    nqp::scsetobj($sc, $idx, $obj);
    nqp::setobjsc($obj, $sc);
}

my $owner_sc := nqp::createsc('MIXIN_OWNER');
my $owner_strings := nqp::list_s();
my $target := nqp::fromstr_I('123456789012345678901234567890', Foo);
$target.set(123, 'before');
add_to_sc($owner_sc, 0, $target);
my $owner_blob := nqp::serialize($owner_sc, $owner_strings);

my $taker_sc := nqp::createsc('MIXIN_TAKER');
my $taker_strings := nqp::list_s();
nqp::pushcompsc($taker_sc);
nqp::rebless($target, Bar);
nqp::popcompsc();
$target.set(246, 'after');
$target.set_more(2.5, '555555555555555555555555555555');
my $taker_blob := nqp::serialize($taker_sc, $taker_strings);

my $reread_owner_sc := nqp::createsc('MIXIN_OWNER');
nqp::deserialize($owner_blob, $reread_owner_sc, $owner_strings, nqp::list(), nqp::null());
my $slot_object := nqp::scgetobj($reread_owner_sc, 0);
say("before the taker is read: " ~ $slot_object.show ~ "; a Bar: " ~ (nqp::istype($slot_object, Bar) ?? "yes" !! "no"));

my $reread_taker_sc := nqp::createsc('MIXIN_TAKER');
nqp::deserialize($taker_blob, $reread_taker_sc, $taker_strings, nqp::list(), nqp::list());
say("after: " ~ $slot_object.show ~ "; a Bar: " ~ (nqp::istype($slot_object, Bar) ?? "yes" !! "no")
    ~ "; " ~ $slot_object.show_more
    ~ "; owned by the taker: " ~ (nqp::eqaddr(nqp::getobjsc($slot_object), $reread_taker_sc) ?? "yes" !! "no"));
say("done");
