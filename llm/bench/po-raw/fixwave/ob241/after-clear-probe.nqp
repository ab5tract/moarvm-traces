# Beside OB241: what a repossession that is refused after the body clear
# leaves behind. The target (in the mutant of the owner) is a P6opaque object
# with a flattened P6bigint attribute (or a P6bigint object); the row's type
# is a P6opaque type that is not a mixin type (or a VMArray type), so the load
# is refused after repossess has run gc_free and zeroed the body. The program
# catches the refusal and then reads the object (PROBE_USE=read) or just ends
# (PROBE_USE=exit; the runner passes --full-cleanup).
#   PROBE_TARGET=holder  P6opaque with a flattened P6bigint, refused by P6opaque's change_type
#   PROBE_TARGET=bigint  a P6bigint object, refused by the OB241 test (after the fix)
my class Filler { }
my class OriginalOpaque {
    has $!value;
    method set($value) { $!value := $value; }
}
my class BigAttribute is repr('P6bigint') { }
my class BigHolder { has BigAttribute $!value is box_target; }

sub add_to_sc($sc, $idx, $obj) {
    nqp::scsetobj($sc, $idx, $obj);
    nqp::setobjsc($obj, $sc);
}

my $target_kind := nqp::getenvhash()<PROBE_TARGET>;
my $slot_type := $target_kind eq 'holder' ?? BigHolder !! BigAttribute;

my $owner_sc := nqp::createsc('PROBE_OWNER');
my $owner_strings := nqp::list_s();
my $target := nqp::create(OriginalOpaque);
$target.set('before');
add_to_sc($owner_sc, 0, nqp::create(Filler));
add_to_sc($owner_sc, 1, $target);
my $owner_blob := nqp::serialize($owner_sc, $owner_strings);

my $taker_sc := nqp::createsc('PROBE_TAKER');
my $taker_strings := nqp::list_s();
nqp::pushcompsc($taker_sc);
$target.set('after');
nqp::popcompsc();
my $taker_blob := nqp::serialize($taker_sc, $taker_strings);

my $mutant_sc := nqp::createsc('PROBE_MUTANT');
my $mutant_strings := nqp::list_s();
add_to_sc($mutant_sc, 0, nqp::create(Filler));
add_to_sc($mutant_sc, 1, nqp::fromstr_I('123456789012345678901234567890', $slot_type));
my $mutant_blob := nqp::serialize($mutant_sc, $mutant_strings);
my $reread_owner_sc := nqp::createsc('PROBE_OWNER');
nqp::deserialize($mutant_blob, $reread_owner_sc, $mutant_strings, nqp::list(), nqp::null());
my $slot_object := nqp::scgetobj($reread_owner_sc, 1);
say("slot object before the taker is read: " ~ nqp::tostr_I($slot_object));

my $reread_taker_sc := nqp::createsc('PROBE_TAKER');
try {
    nqp::deserialize($taker_blob, $reread_taker_sc, $taker_strings, nqp::list(), nqp::list());
    say("taker read");
    CATCH { say("refused: " ~ nqp::getmessage($!)); }
}
if nqp::getenvhash()<PROBE_USE> eq 'read' {
    say("slot object after the refusal: " ~ nqp::tostr_I($slot_object));
}
say("done");
