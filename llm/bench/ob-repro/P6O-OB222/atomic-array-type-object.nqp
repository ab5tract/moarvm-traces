# P6O-OB222: the integer atomics of a positional or multi-dimensional
# reference to an array type object. atomicload_i, atomicstore_i, cas_i,
# atomicinc_i, atomicdec_i and atomicadd_i reach
# MVM_nativeref_as_atomic_positional_i and MVM_nativeref_as_atomic_multidim_i
# (NativeRef.c) through native_ref_as_atomic_i (containers.c); both pass
# OBJECT_BODY of the referenced array to the REPR's pos_as_atomic or
# pos_as_atomic_multidim with no look at whether it is concrete, and posref
# and multidimref make a reference to a type object without asking. A type
# object has no body (it is sizeof(MVMObject), 24 bytes): VMArray's
# function reads the element count, the start and the slots pointer from
# the memory after it, MultiDimArray's the dimensions and the slots
# pointer. A read through a positional reference (decont_i) refuses the
# type object: "atpos_i requires a concrete object".
# P6O_CASE:
#   pos-vmarray   atposref_i of an int array type's type object (VMArray),
#                 then atomicload_i, cas_i and atomicinc_i through it
#   pos-multidim  the same for a one-dimensional MultiDimArray type
#   nd-vmarray    multidimref_i (one index) of the VMArray type object
#   nd-multidim   multidimref_i (two indices) of a two-dimensional
#                 MultiDimArray type's type object
#   plain         control: what the reads and writes that are no atomics
#                 do with the same type objects (atpos_i, bindpos_i,
#                 decont_i and assign_i through a positional reference;
#                 atposnd_i and decont_i through a multi-dimensional one)
#   concrete      control: the atomics through both kinds of reference to
#                 arrays that exist
#   nd-store      not OB222 (OB223, the multi-dimensional reads and writes
#                 ask no more than the atomics did): bindposnd_i into the
#                 VMArray type object, then the list after it is read
# Each type object is made at run time with a list of integers allocated
# right after it, so that what lies after it is known.
class P6ORefHOW { }
class P6OArrayHOW { }
sub make_ref_type($ref_kind) {
    my $ref_type := nqp::newtype(P6ORefHOW, 'NativeRef');
    nqp::composetype($ref_type, nqp::hash('nativeref', nqp::hash('type', int, 'refkind', $ref_kind)));
    nqp::setcontspec($ref_type, 'native_ref', nqp::null());
    $ref_type
}
nqp::sethllconfig('nqp', nqp::hash('int_pos_ref', make_ref_type('positional'), 'int_multidim_ref', make_ref_type('multidim')));
my $which := nqp::atkey(nqp::getenvhash(), 'P6O_CASE');
sub attempt($label, $code) {
    my $result;
    try {
        $result := 'returned ' ~ $code();
        CATCH { $result := 'refused: ' ~ nqp::getmessage($!) }
    }
    say($label ~ ': ' ~ $result);
}
sub atomics($ref) {
    attempt('atomicload_i', { nqp::atomicload_i($ref) });
    attempt('cas_i', { nqp::cas_i($ref, 0, 5) });
    attempt('atomicinc_i', { nqp::atomicinc_i($ref) });
}
# The array types; each type object is followed by a list of its own.
my $vmarray_type := nqp::newtype(P6OArrayHOW, 'VMArray');
my $after_vmarray := nqp::list_i(7, 8, 9);
nqp::composetype($vmarray_type, nqp::hash('array', nqp::hash('type', int)));
my $multidim_1d_type := nqp::newtype(P6OArrayHOW, 'MultiDimArray');
my $after_1d := nqp::list_i(7, 8, 9);
nqp::composetype($multidim_1d_type, nqp::hash('array', nqp::hash('type', int, 'dimensions', 1)));
my $multidim_2d_type := nqp::newtype(P6OArrayHOW, 'MultiDimArray');
my $after_2d := nqp::list_i(7, 8, 9);
nqp::composetype($multidim_2d_type, nqp::hash('array', nqp::hash('type', int, 'dimensions', 2)));
if $which eq 'pos-vmarray' {
    my $ref;
    attempt('atposref_i', { $ref := nqp::atposref_i($vmarray_type, 0); 'a reference' });
    atomics($ref);
}
elsif $which eq 'pos-multidim' {
    my $ref;
    attempt('atposref_i', { $ref := nqp::atposref_i($multidim_1d_type, 0); 'a reference' });
    atomics($ref);
}
elsif $which eq 'nd-vmarray' {
    my $ref;
    attempt('multidimref_i', { $ref := nqp::multidimref_i($vmarray_type, nqp::list_i(0)); 'a reference' });
    atomics($ref);
}
elsif $which eq 'nd-multidim' {
    my $ref;
    attempt('multidimref_i', { $ref := nqp::multidimref_i($multidim_2d_type, nqp::list_i(0, 0)); 'a reference' });
    atomics($ref);
}
elsif $which eq 'plain' {
    attempt('atpos_i of the VMArray type object', { nqp::atpos_i($vmarray_type, 0) });
    attempt('bindpos_i of the VMArray type object', { nqp::bindpos_i($vmarray_type, 0, 4); 'stored' });
    attempt('decont_i of a positional reference to it', { nqp::decont_i(nqp::atposref_i($vmarray_type, 0)) });
    attempt('assign_i to a positional reference to it', { nqp::assign_i(nqp::atposref_i($vmarray_type, 0), 4); 'stored' });
    attempt('decont_i of a positional reference to the MultiDimArray type object', { nqp::decont_i(nqp::atposref_i($multidim_1d_type, 0)) });
    attempt('atposnd_i of the VMArray type object', { nqp::atposnd_i($vmarray_type, nqp::list_i(0)) });
    attempt('decont_i of a multi-dimensional reference to it', { nqp::decont_i(nqp::multidimref_i($vmarray_type, nqp::list_i(0))) });
}
elsif $which eq 'concrete' {
    my $array := nqp::create($vmarray_type);
    nqp::bindpos_i($array, 0, 0);
    nqp::bindpos_i($array, 1, 41);
    my $ref := nqp::atposref_i($array, 0);
    atomics($ref);
    say('VMArray, positional: ' ~ nqp::atpos_i($array, 0) ~ ' ' ~ nqp::atpos_i($array, 1));
    $ref := nqp::multidimref_i($array, nqp::list_i(1));
    attempt('atomicinc_i', { nqp::atomicinc_i($ref) });
    say('VMArray, multi-dimensional: ' ~ nqp::atpos_i($array, 0) ~ ' ' ~ nqp::atpos_i($array, 1));
    my $grid := nqp::create($multidim_2d_type);
    nqp::setdimensions($grid, nqp::list_i(2, 2));
    $ref := nqp::multidimref_i($grid, nqp::list_i(1, 1));
    atomics($ref);
    say('MultiDimArray, multi-dimensional: ' ~ nqp::atposnd_i($grid, nqp::list_i(1, 1)) ~ ' ' ~ nqp::atposnd_i($grid, nqp::list_i(0, 0)));
    my $row := nqp::create($multidim_1d_type);
    nqp::setdimensions($row, nqp::list_i(3));
    $ref := nqp::atposref_i($row, 2);
    atomics($ref);
    say('MultiDimArray, positional: ' ~ nqp::atpos_i($row, 2));
}
elsif $which eq 'nd-store' {
    attempt('bindposnd_i of the VMArray type object', { nqp::bindposnd_i($vmarray_type, nqp::list_i(0), 4); 'stored' });
    attempt('elems of the list after it', { nqp::elems($after_vmarray) });
}
nqp::force_gc(); nqp::force_gc();
say('after two collections: ' ~ nqp::elems($after_vmarray) ~ ' ' ~ nqp::elems($after_1d) ~ ' ' ~ nqp::elems($after_2d));
say('end');
