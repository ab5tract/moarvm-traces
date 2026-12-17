# OB243: an object repossession whose target is a type object. repossess
# ran the REPR's gc_free on whatever the slot held, and a type object has no
# body: the function reads past it.
#
# One case per process, named by OB243_CASE. A context OWNER holds a filler
# and, in slots 1 to 6, objects of the original type; a context TAKER
# repossesses the one in slot 1; a mutant of OWNER is read under OWNER's
# handle, with a type object in each of the slots 1 to 6 (six, read one
# after the other, so that what lies behind the first in memory is likely
# another of them); TAKER's blob is read.
#   typeobject.vmarray           the type object of the original VMArray type
#   typeobject.vmhash            the type object of the original VMHash type
#   typeobject.p6opaque          the type object of the original P6opaque type
#   typeobject.other.vmarray     the type object of another VMArray type
#   typeobject.other.p6opaque    the type object of another P6opaque type
my class Filler { }
my class OriginalArray is repr('VMArray') { }
my class OriginalHash is repr('VMHash') { }
my class OriginalOpaque {
    has $!value;
    method set($value) { $!value := $value; }
}
my class ArrayOne is repr('VMArray') { }
my class OpaqueOne { has $!one; }

sub add_to_sc($sc, $idx, $obj) {
    nqp::scsetobj($sc, $idx, $obj);
    nqp::setobjsc($obj, $sc);
}

sub repossess_over_type_object($case_name, $original_type, $slot_type) {
    my $owner_handle := 'OB243_OWNER_' ~ $case_name;
    my $taker_handle := 'OB243_TAKER_' ~ $case_name;
    my $mutant_handle := 'OB243_MUTANT_' ~ $case_name;
    my $original_repr := nqp::reprname($original_type);

    my $owner_sc := nqp::createsc($owner_handle);
    my $owner_strings := nqp::list_s();
    add_to_sc($owner_sc, 0, nqp::create(Filler));
    my $target := nqp::create($original_type);
    add_to_sc($owner_sc, 1, $target);
    my $slot_index := 2;
    while $slot_index <= 6 {
        add_to_sc($owner_sc, $slot_index, nqp::create($original_type));
        $slot_index := $slot_index + 1;
    }
    my $owner_blob := nqp::serialize($owner_sc, $owner_strings);

    my $taker_sc := nqp::createsc($taker_handle);
    my $taker_strings := nqp::list_s();
    nqp::pushcompsc($taker_sc);
    if $original_repr eq 'VMArray' { nqp::push($target, 'after'); }
    elsif $original_repr eq 'VMHash' { nqp::bindkey($target, 'key', 'after'); }
    else { $target.set('after'); }
    nqp::popcompsc();
    my $taker_blob := nqp::serialize($taker_sc, $taker_strings);
    say("taker repossessed the " ~ $original_repr ~ " target: "
        ~ (nqp::eqaddr(nqp::getobjsc($target), $taker_sc) ?? "yes" !! "no"));

    my $mutant_sc := nqp::createsc($mutant_handle);
    my $mutant_strings := nqp::list_s();
    add_to_sc($mutant_sc, 0, nqp::create(Filler));
    $slot_index := 1;
    while $slot_index <= 6 {
        add_to_sc($mutant_sc, $slot_index, $slot_type);
        $slot_index := $slot_index + 1;
    }
    my $mutant_blob := nqp::serialize($mutant_sc, $mutant_strings);
    my $reread_owner_sc := nqp::createsc($owner_handle);
    nqp::deserialize($mutant_blob, $reread_owner_sc, $mutant_strings, nqp::list(), nqp::null());
    my $slot_object := nqp::scgetobj($reread_owner_sc, 1);
    $slot_index := 2;
    while $slot_index <= 6 {
        nqp::scgetobj($reread_owner_sc, $slot_index);
        $slot_index := $slot_index + 1;
    }
    say("owner slot 1 before the taker is read: REPR " ~ nqp::reprname($slot_object)
        ~ ", concrete: " ~ (nqp::isconcrete($slot_object) ?? "yes" !! "no")
        ~ ", of the original type: " ~ (nqp::eqaddr(nqp::what($slot_object), $original_type) ?? "yes" !! "no"));

    my $reread_taker_sc := nqp::createsc($taker_handle);
    nqp::deserialize($taker_blob, $reread_taker_sc, $taker_strings, nqp::list(), nqp::list());
    say("taker read; slot object owned by the taker: "
        ~ (nqp::eqaddr(nqp::getobjsc($slot_object), $reread_taker_sc) ?? "yes" !! "no")
        ~ ", concrete: " ~ (nqp::isconcrete($slot_object) ?? "yes" !! "no"));
}

my $case_name := nqp::getenvhash()<OB243_CASE>;
if    $case_name eq 'typeobject.vmarray'        { repossess_over_type_object($case_name, OriginalArray, OriginalArray); }
elsif $case_name eq 'typeobject.vmhash'         { repossess_over_type_object($case_name, OriginalHash, OriginalHash); }
elsif $case_name eq 'typeobject.p6opaque'       { repossess_over_type_object($case_name, OriginalOpaque, OriginalOpaque); }
elsif $case_name eq 'typeobject.other.vmarray'  { repossess_over_type_object($case_name, OriginalArray, ArrayOne); }
elsif $case_name eq 'typeobject.other.p6opaque' { repossess_over_type_object($case_name, OriginalOpaque, OpaqueOne); }
else {
    say("unknown case '$case_name'");
    nqp::exit(2);
}
say("done");
