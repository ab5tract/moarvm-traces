# P6O-OB221: the attribute atomics on a type object. casattr_o and
# atomicbindattr_o (interp.c) call MVM_repr_casattr_o and
# MVM_repr_atomic_bind_attr_o (reprconv.c), and the integer atomics of an
# attribute reference call MVM_nativeref_as_atomic_attribute_i
# (NativeRef.c), each with no look at whether the object is concrete.
# P6opaque's attribute_as_atomic is then given OBJECT_BODY of a type
# object, which has none (a type object is sizeof(MVMObject), 24 bytes):
# MVM_p6opaque_real_data reads the word after it as the body's replaced
# pointer, and the address returned is past the type object (or wherever
# that word points). getattr, bindattr and attrinited refuse a type object.
# P6O_CASE:
#   cas-uncomposed  casattr on the type object of a type that was never
#                   composed (the read past it, then the uncomposed text)
#   bind-class      atomicbindattr of a list into $!x of the class's own
#                   type object, two collections after it
#   cas-class       casattr (expected null) on the same
#   bind-neighbour  a type made at run time with a list allocated right
#                   after it; atomicbindattr into the type object, then the
#                   list is read and two collections run
#   int-ref         getattrref_i of $!i of the type object, then atomicload_i,
#                   cas_i and atomicinc_i through the reference
#   plain           control: getattr, bindattr and attrinited of the type
#                   object, and a read and a write through an attribute
#                   reference to it (refused already)
#   concrete        control: the three atomics on an object
class P6OHandMadeHOW { }
class P6OHolder {
    has $!x;
    has int $!i;
    method x() { $!x }
    method i() { $!i }
}
class P6ORefHOW { }
my $int_attr_ref := nqp::newtype(P6ORefHOW, 'NativeRef');
nqp::composetype($int_attr_ref, nqp::hash('nativeref', nqp::hash('type', int, 'refkind', 'attribute')));
nqp::setcontspec($int_attr_ref, 'native_ref', nqp::null());
nqp::sethllconfig('nqp', nqp::hash('int_attr_ref', $int_attr_ref));
my $which := nqp::atkey(nqp::getenvhash(), 'P6O_CASE');
sub attempt($label, $code) {
    my $result;
    try {
        $result := 'returned ' ~ $code();
        CATCH { $result := 'refused: ' ~ nqp::getmessage($!) }
    }
    say($label ~ ': ' ~ $result);
}
if $which eq 'cas-uncomposed' {
    my $type := nqp::newtype(P6OHandMadeHOW, 'P6opaque');
    attempt('casattr', { nqp::isnull(nqp::casattr($type, $type, '$!x', nqp::null(), nqp::list(1))) ?? 'null' !! 'an object' });
}
elsif $which eq 'bind-class' {
    attempt('atomicbindattr', { nqp::atomicbindattr(P6OHolder, P6OHolder, '$!x', nqp::list(1, 2)); 'stored' });
    nqp::force_gc(); nqp::force_gc();
    say('after two collections');
}
elsif $which eq 'cas-class' {
    attempt('casattr', { nqp::isnull(nqp::casattr(P6OHolder, P6OHolder, '$!x', nqp::null(), nqp::list(1, 2))) ?? 'null' !! 'not null' });
    nqp::force_gc(); nqp::force_gc();
    say('after two collections');
}
elsif $which eq 'bind-neighbour' {
    my $value := nqp::list(1, 2);
    my $type := nqp::newtype(P6OHandMadeHOW, 'P6opaque');
    my $neighbour := nqp::list('a', 'b', 'c');
    nqp::composetype($type, nqp::hash('attribute', nqp::list(nqp::list($type, nqp::list(nqp::hash('name', '$!x')), nqp::list()))));
    say('neighbour before: ' ~ nqp::elems($neighbour) ~ ' elements');
    attempt('atomicbindattr', { nqp::atomicbindattr($type, $type, '$!x', $value); 'stored' });
    say('neighbour after: ' ~ nqp::elems($neighbour) ~ ' elements');
    nqp::force_gc(); nqp::force_gc();
    say('neighbour after two collections: ' ~ nqp::elems($neighbour) ~ ' elements, the first ' ~ nqp::atpos($neighbour, 0));
}
elsif $which eq 'int-ref' {
    my $ref;
    attempt('getattrref_i', { $ref := nqp::getattrref_i(P6OHolder, P6OHolder, '$!i'); 'a reference' });
    attempt('atomicload_i', { nqp::atomicload_i($ref) });
    attempt('cas_i', { nqp::cas_i($ref, 0, 5) });
    attempt('atomicinc_i', { nqp::atomicinc_i($ref) });
    nqp::force_gc(); nqp::force_gc();
    say('after two collections');
}
elsif $which eq 'plain' {
    attempt('getattr', { nqp::getattr(P6OHolder, P6OHolder, '$!x'); 'a value' });
    attempt('bindattr', { nqp::bindattr(P6OHolder, P6OHolder, '$!x', nqp::list(1)); 'stored' });
    attempt('attrinited', { nqp::attrinited(P6OHolder, P6OHolder, '$!x') });
    attempt('decont_i of a reference', { nqp::decont_i(nqp::getattrref_i(P6OHolder, P6OHolder, '$!i')) });
    attempt('assign_i to a reference', { nqp::assign_i(nqp::getattrref_i(P6OHolder, P6OHolder, '$!i'), 4); 'stored' });
}
elsif $which eq 'concrete' {
    my $object := nqp::create(P6OHolder);
    attempt('atomicbindattr', { nqp::atomicbindattr($object, P6OHolder, '$!x', nqp::list(1, 2)); 'stored, ' ~ nqp::elems($object.x) ~ ' elements' });
    my $first := $object.x;
    attempt('casattr', { nqp::eqaddr(nqp::casattr($object, P6OHolder, '$!x', $first, nqp::list(1, 2, 3)), $first) ?? 'the expected value, now ' ~ nqp::elems($object.x) ~ ' elements' !! 'another value' });
    my $ref := nqp::getattrref_i($object, P6OHolder, '$!i');
    attempt('atomicinc_i', { nqp::atomicinc_i($ref) });
    attempt('cas_i', { nqp::cas_i($ref, 1, 5) ~ ', now ' ~ $object.i });
    attempt('atomicload_i', { nqp::atomicload_i($ref) });
}
say('end');
