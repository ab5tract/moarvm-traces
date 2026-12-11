# P6O-OB67: value_desc_cont reads the value and the descriptor at
# (char *)cont + offset (containers.c 208-216, read_container_value and
# read_container_descriptor, behind fetch, fetch_i/u/n/s, cas, atomic_load
# at 364), and its specialiser hook lowers decont to sp_get_o at the value
# offset (value_desc_cont_spesh, 332-347); none goes through
# MVM_p6opaque_real_data. A container reblessed to a mixin type keeps a
# stale inline body. Here: a hand-made P6opaque container type with
# $!value and $!descriptor and the value_desc_cont spec, a mixin type of it
# with one attribute more and the same spec; a container whose $!value is
# the container itself (nqp decontainerizes rebless's operands,
# QASTOperationsMAST.nqp 3584 :decont(0, 1), so the container must decont
# to itself), reblessed (the body is replaced), then 'new' bound to $!value
# (into the new body). A read is printed as "itself" when it is the
# container (the stale inline value), else as the str it is. decont_once is called 100,000 times so that the specialiser
# compiles it with the mixin as the argument's type.
class P6OContHOW { }
class P6OContAttrs { }
class P6OContExtra { }
sub store($cont, $value) { nqp::bindattr($cont, P6OContAttrs, '$!value', $value) }
sub cas($cont, $expected, $value) { nqp::die('cas is not used here') }
sub configure($type, $extra) {
    my @classes := nqp::list();
    nqp::push(@classes, nqp::list(P6OContExtra, nqp::list(nqp::hash('name', '$!extra')), nqp::list(P6OContAttrs))) if $extra;
    nqp::push(@classes, nqp::list(P6OContAttrs, nqp::list(nqp::hash('name', '$!value'), nqp::hash('name', '$!descriptor')), nqp::list()));
    nqp::composetype($type, nqp::hash('attribute', @classes));
    nqp::setcontspec($type, 'value_desc_cont', nqp::hash('store', &store, 'store_unchecked', &store,
        'cas', &cas, 'atomic_store', &store, 'attrs_class', P6OContAttrs,
        'value_attr', '$!value', 'descriptor_attr', '$!descriptor'));
    $type
}
my $base := configure(nqp::newtype(P6OContHOW, 'P6opaque'), 0);
my $mixin := configure(nqp::newmixintype(P6OContHOW, 'P6opaque'), 1);
sub decont_once($cont) { nqp::decont($cont) }
sub decont_loop($cont) { my $last; my int $i := 0; while $i < 100000 { $last := decont_once($cont); $i++ }; $last }
my $cont := nqp::create($base);
sub shown($read) { nqp::eqaddr($read, $cont) ?? 'itself' !! $read }
nqp::bindattr($cont, P6OContAttrs, '$!value', $cont);
say('before: decont ' ~ shown(nqp::decont($cont)));
nqp::rebless($cont, $mixin);
nqp::bindattr($cont, P6OContAttrs, '$!value', 'new');
say('after rebless and a bind of new: getattr ' ~ shown(nqp::getattr($cont, P6OContAttrs, '$!value'))
    ~ ', decont ' ~ shown(nqp::decont($cont)) ~ ', atomicload ' ~ shown(nqp::atomicload($cont)));
say('decont in a loop: ' ~ shown(decont_loop($cont)));
nqp::force_gc();
nqp::force_gc();
say('after two collections: decont ' ~ shown(nqp::decont($cont)));
say('end');
