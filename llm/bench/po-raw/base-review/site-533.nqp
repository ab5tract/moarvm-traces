# po-base.md 10.6: can a program still reach P6opaque.c 533, the "must
# compose ... before using get_attribute" of attribute_as_atomic? Its
# callers are the attribute atomics; each is tried on the type object of an
# uncomposed P6opaque type (the only "object" of such a type: allocate
# refuses to make another) and of a composed one. Before OB221's fix
# (27e61ceb1) casattr on the uncomposed type object printed 533's text.
#   <prefix>/bin/nqp-m site-533.nqp   (with MVM_SPESH_DISABLE=1, and without)
sub t($name, &code) {
    my $result;
    try { $result := code(); CATCH { $result := 'DIED ' ~ nqp::getmessage($!) } }
    say("$name: $result");
}
class RefHOW { method name($type) { 'IntAttrRef' } }
my $int_attr_ref := nqp::newtype(RefHOW, 'NativeRef');
nqp::composetype($int_attr_ref, nqp::hash('nativeref', nqp::hash('type', int, 'refkind', 'attribute')));
nqp::sethllconfig('nqp', nqp::hash('int_attr_ref', $int_attr_ref));
my $uncomposed := nqp::newtype(nqp::null(), 'P6opaque');
nqp::setdebugtypename($uncomposed, 'Uncomposed');
my $int_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($int_type, nqp::hash('integer', nqp::hash('bits', 64)));
my $composed := nqp::newtype(nqp::null(), 'P6opaque');
nqp::setdebugtypename($composed, 'Composed');
nqp::composetype($composed, nqp::hash('attribute', nqp::list(nqp::list($composed, nqp::list(
    nqp::hash('name', '$!object'), nqp::hash('name', '$!counter', 'type', $int_type)), nqp::list()))));
for nqp::list($uncomposed, $composed) -> $type {
    my str $name := nqp::eqaddr($type, $uncomposed) ?? 'uncomposed' !! 'composed';
    t("$name.casattr", { nqp::casattr($type, $type, '$!object', nqp::null(), nqp::list()); 'returned' });
    t("$name.atomicbindattr", { nqp::atomicbindattr($type, $type, '$!object', nqp::list()); 'stored' });
    t("$name.attrref", { nqp::getattrref_i($type, $type, '$!counter'); 'made' });
    t("$name.atomicload_i", { nqp::atomicload_i(nqp::getattrref_i($type, $type, '$!counter')) });
    t("$name.atomicinc_i", { nqp::atomicinc_i(nqp::getattrref_i($type, $type, '$!counter')) });
    t("$name.cas_i", { nqp::cas_i(nqp::getattrref_i($type, $type, '$!counter'), 0, 1) });
}
say('done: site-533');
