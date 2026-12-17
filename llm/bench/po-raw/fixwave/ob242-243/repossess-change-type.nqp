# OB241: an object repossession whose row names another STable than the
# object in the slot has, for an object whose REPR has no change_type.
#
# One case per process, named by OB241_CASE.
#
# How the two STables come to differ. A repossession row names its target by
# the handle of the context that owned it and an index. The reader takes
# whatever object the context of that handle holds at that index. The STable
# the object should have comes from the repossessing unit's own object table.
# So when the dependency was rebuilt under the same handle (a "mutated
# module"), the object at the index can be of another type than the one the
# repossessing unit was compiled against. This program makes that in one
# process (the types are all owned by this program's own context, so the
# STable a row names is the same STable in every blob):
#   1. context OWNER holds  slot 0: a Filler, slot 1: the target, an object
#      of the original type;
#   2. context TAKER is the compiling context while the target is modified,
#      so TAKER repossesses OWNER's slot 1; its object table says that the
#      object has the original type's STable;
#   3. a mutant of OWNER is serialized: slot 1 holds an object of the slot
#      type;
#   4. the mutant is read into the context of OWNER's handle, then TAKER's
#      blob is read. The row's target is now an object of the slot type, and
#      the STable the row gives it is the original type's.
#
# Cases (slot type's REPR, "to", original type's REPR):
#   rebless.guard         nqp::rebless of a VMArray object: the op tests the
#                         slot before it calls it
#   unmutated             steps 1 and 2, then OWNER's own blob and TAKER's: a
#                         VMArray object is repossessed, no type changes
#   vmarray.to.vmarray
#   vmhash.to.vmarray
#   p6int.to.vmarray      (P6int has no gc_free either)
#   p6bigint.to.vmarray
#   vmarray.to.p6opaque
#   p6opaque.to.vmarray   the control: P6opaque's change_type refuses
#   p6opaque.to.p6opaque  the control: P6opaque's change_type refuses a type
#                         that is not a mixin type

my class Filler { }
my class OriginalArray is repr('VMArray') { }
my class OriginalOpaque {
    has $!value;
    method set($value) { $!value := $value; }
    method get() { $!value; }
}

my class ArrayOne is repr('VMArray') { }
my class ArrayTwo is repr('VMArray') { }
my class HashOne is repr('VMHash') { }
my class IntOne is repr('P6int') { }
my class BigOne is repr('P6bigint') { }
my class OpaqueOne { has $!one; }

sub add_to_sc($sc, $idx, $obj) {
    nqp::scsetobj($sc, $idx, $obj);
    nqp::setobjsc($obj, $sc);
}

sub repossess_after_mutation($case_name, $original_type, $slot_type) {
    my $owner_handle := 'OB241_OWNER_' ~ $case_name;
    my $taker_handle := 'OB241_TAKER_' ~ $case_name;
    my $mutant_handle := 'OB241_MUTANT_' ~ $case_name;
    my $original_is_array := nqp::reprname($original_type) eq 'VMArray';

    # 1. The owner.
    my $owner_sc := nqp::createsc($owner_handle);
    my $owner_strings := nqp::list_s();
    my $target := nqp::create($original_type);
    if $original_is_array { nqp::push($target, 'before'); } else { $target.set('before'); }
    add_to_sc($owner_sc, 0, nqp::create(Filler));
    add_to_sc($owner_sc, 1, $target);
    my $owner_blob := nqp::serialize($owner_sc, $owner_strings);

    # 2. The taker repossesses the owner's slot 1.
    my $taker_sc := nqp::createsc($taker_handle);
    my $taker_strings := nqp::list_s();
    nqp::pushcompsc($taker_sc);
    if $original_is_array { nqp::push($target, 'after'); } else { $target.set('after'); }
    nqp::popcompsc();
    my $taker_blob := nqp::serialize($taker_sc, $taker_strings);
    say("taker repossessed the " ~ nqp::reprname($target) ~ " target: "
        ~ (nqp::eqaddr(nqp::getobjsc($target), $taker_sc) ?? "yes" !! "no"));

    my $reread_owner_sc := nqp::createsc($owner_handle);
    if nqp::isnull($slot_type) {
        # The owner as it was.
        nqp::deserialize($owner_blob, $reread_owner_sc, $owner_strings, nqp::list(), nqp::null());
    }
    else {
        # 3. The mutant of the owner, 4. read under the owner's handle.
        my $mutant_sc := nqp::createsc($mutant_handle);
        my $mutant_strings := nqp::list_s();
        add_to_sc($mutant_sc, 0, nqp::create(Filler));
        add_to_sc($mutant_sc, 1, nqp::create($slot_type));
        my $mutant_blob := nqp::serialize($mutant_sc, $mutant_strings);
        nqp::deserialize($mutant_blob, $reread_owner_sc, $mutant_strings, nqp::list(), nqp::null());
    }
    my $slot_object := nqp::scgetobj($reread_owner_sc, 1);
    say("owner slot 1 before the taker is read: REPR " ~ nqp::reprname($slot_object)
        ~ ", of the original type: " ~ (nqp::eqaddr($slot_object.WHAT, $original_type) ?? "yes" !! "no"));

    my $reread_taker_sc := nqp::createsc($taker_handle);
    my $conflicts := nqp::list();
    nqp::deserialize($taker_blob, $reread_taker_sc, $taker_strings, nqp::list(), $conflicts);
    say("taker read; slot object owned by the taker: "
        ~ (nqp::eqaddr(nqp::getobjsc($slot_object), $reread_taker_sc) ?? "yes" !! "no"));
    if nqp::isnull($slot_type) {
        say("elems " ~ nqp::elems($slot_object) ~ ", last " ~ nqp::atpos($slot_object, nqp::elems($slot_object) - 1));
    }
}

my $case_name := nqp::getenvhash()<OB241_CASE>;
if $case_name eq 'rebless.guard' {
    my $array := nqp::create(ArrayOne);
    nqp::rebless($array, ArrayTwo);
    say("rebless returned");
}
elsif $case_name eq 'unmutated'            { repossess_after_mutation($case_name, OriginalArray, nqp::null()); }
elsif $case_name eq 'vmarray.to.vmarray'   { repossess_after_mutation($case_name, OriginalArray, ArrayOne); }
elsif $case_name eq 'vmhash.to.vmarray'    { repossess_after_mutation($case_name, OriginalArray, HashOne); }
elsif $case_name eq 'p6int.to.vmarray'     { repossess_after_mutation($case_name, OriginalArray, IntOne); }
elsif $case_name eq 'p6bigint.to.vmarray'  { repossess_after_mutation($case_name, OriginalArray, BigOne); }
elsif $case_name eq 'vmarray.to.p6opaque'  { repossess_after_mutation($case_name, OriginalOpaque, ArrayOne); }
elsif $case_name eq 'p6opaque.to.vmarray'  { repossess_after_mutation($case_name, OriginalArray, OpaqueOne); }
elsif $case_name eq 'p6opaque.to.p6opaque' { repossess_after_mutation($case_name, OriginalOpaque, OpaqueOne); }
else {
    say("unknown case '$case_name'");
    nqp::exit(2);
}
say("done");
