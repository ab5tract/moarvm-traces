# OB242: what a repossession that is refused leaves in the object it
# targets, and in an object an earlier row of the same load repossessed.
# The program catches the refusal and then reads the object
# (PROBE_USE=read) or just ends (PROBE_USE=exit; the runner passes
# --full-cleanup). (From ob241/after-clear-probe.nqp, which has the first
# two targets.)
#
# A context OWNER holds a filler and two targets of the P6opaque type
# OriginalOpaque; a context TAKER repossesses both; a mutant of OWNER is
# read under OWNER's handle; TAKER's blob is read.
#   PROBE_TARGET=holder     the mutant's slot 1 is a P6opaque object with a
#                           flattened P6bigint: refused by P6opaque's
#                           change_type (not a mixin type). The object read
#                           after the refusal is that one.
#   PROBE_TARGET=bigint     the mutant's slot 1 is a P6bigint object: refused
#                           by the OB241 test. The object read is that one.
#   PROBE_TARGET=later-row  TAKER's first target is of the type BigHolder
#                           and the mutant's slot 1 is a BigHolder too, so
#                           its row is taken; the mutant's slot 2 is a
#                           VMArray object, so the second row is refused
#                           (OB241). The object read is the first row's,
#                           which was cleared and never read back.
my class Filler { }
my class OriginalOpaque {
    has $!value;
    method set($value) { $!value := $value; }
}
my class BigAttribute is repr('P6bigint') { }
my class BigHolder {
    has BigAttribute $!value is box_target;
    has $!note;
    method set($note) { $!note := $note; }
}
my class ArrayOne is repr('VMArray') { }

sub add_to_sc($sc, $idx, $obj) {
    nqp::scsetobj($sc, $idx, $obj);
    nqp::setobjsc($obj, $sc);
}

my $big_text := '123456789012345678901234567890';
my $target_kind := nqp::getenvhash()<PROBE_TARGET>;

my $owner_sc := nqp::createsc('PROBE_OWNER');
my $owner_strings := nqp::list_s();
my $first_target := $target_kind eq 'later-row' ?? nqp::fromstr_I('5', BigHolder) !! nqp::create(OriginalOpaque);
my $second_target := nqp::create(OriginalOpaque);
$first_target.set('before');
$second_target.set('before');
add_to_sc($owner_sc, 0, nqp::create(Filler));
add_to_sc($owner_sc, 1, $first_target);
add_to_sc($owner_sc, 2, $second_target);
my $owner_blob := nqp::serialize($owner_sc, $owner_strings);

my $taker_sc := nqp::createsc('PROBE_TAKER');
my $taker_strings := nqp::list_s();
nqp::pushcompsc($taker_sc);
$first_target.set('after');
$second_target.set('after');
nqp::popcompsc();
my $taker_blob := nqp::serialize($taker_sc, $taker_strings);

my $mutant_sc := nqp::createsc('PROBE_MUTANT');
my $mutant_strings := nqp::list_s();
add_to_sc($mutant_sc, 0, nqp::create(Filler));
if $target_kind eq 'holder' {
    add_to_sc($mutant_sc, 1, nqp::fromstr_I($big_text, BigHolder));
    add_to_sc($mutant_sc, 2, nqp::create(OriginalOpaque));
}
elsif $target_kind eq 'bigint' {
    add_to_sc($mutant_sc, 1, nqp::fromstr_I($big_text, BigAttribute));
    add_to_sc($mutant_sc, 2, nqp::create(OriginalOpaque));
}
else {
    add_to_sc($mutant_sc, 1, nqp::fromstr_I($big_text, BigHolder));
    add_to_sc($mutant_sc, 2, nqp::create(ArrayOne));
}
my $mutant_blob := nqp::serialize($mutant_sc, $mutant_strings);
my $reread_owner_sc := nqp::createsc('PROBE_OWNER');
nqp::deserialize($mutant_blob, $reread_owner_sc, $mutant_strings, nqp::list(), nqp::null());
my $slot_object := nqp::scgetobj($reread_owner_sc, 1);
nqp::scgetobj($reread_owner_sc, 2);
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
