# P6O-X8: attribute_as_atomic's check for an atomic integer (P6opaque.c
# 532-534: inlineable, BP_INT, bits / 8 == sizeof(AO_t)) also passes a
# P6bigint attribute (its storage spec is 64 bits of BP_INT, P6bigint.c
# 163-170). Its body is a tagged union (P6bigint.h): an atomic increment of
# a small value changes the tag, and the body then reads as a pointer.
# An int attribute reference type is made and registered by hand, as
# Rakudo registers its IntAttrRef. P6O_CASE: int (control, the attribute
# $!i) or big (the box target $!b).
class P6OBigStore is repr('P6bigint') { }
class P6OWithBig { has P6OBigStore $!b is box_target; has int $!i; }
class P6ORefHOW { }
my $int_attr_ref := nqp::newtype(P6ORefHOW, 'NativeRef');
nqp::composetype($int_attr_ref, nqp::hash('nativeref', nqp::hash('type', int, 'refkind', 'attribute')));
nqp::sethllconfig('nqp', nqp::hash('int_attr_ref', $int_attr_ref));
my $which := nqp::atkey(nqp::getenvhash(), 'P6O_CASE');
my $o := nqp::box_i(41, P6OWithBig);
say('before: ' ~ nqp::unbox_i($o));
my $r := 0;
try {
  my $ref := nqp::getattrref_i($o, P6OWithBig, $which eq 'int' ?? '$!i' !! '$!b');
  say('atomicinc returned ' ~ nqp::atomicinc_i($ref)); $r := 1;
  CATCH { say('refused: ' ~ nqp::getmessage($!)) }
}
say('after: ' ~ nqp::unbox_i($o)) if $r;
say('end');
