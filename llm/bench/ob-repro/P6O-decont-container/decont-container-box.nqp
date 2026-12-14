# A P6opaque type that is a container (value_desc_cont) and has a str box
# target and a num box target of its own. decont_s (decont_n) of a concrete
# container is the container spec's fetch_s (fetch_n), containers.c
# MVM_6model_container_decont_s: the str (num) of the value it holds. The
# specialiser hands decont_s to the REPR's hook without asking for a
# container spec (optimize.c post_inline_visit_bb, "possible decont that
# would be an unbox"), and P6opaque's hook lowers it to sp_p6oget_s, a read
# of the type's own str box target.
class ContHOW { }
class ContAttrs { }
class StrBox { has str $!v is box_target; }
class NumBox { has num $!v is box_target; }
sub store($cont, $value) { nqp::bindattr($cont, ContAttrs, '$!value', $value) }
sub cas($cont, $expected, $value) { nqp::die('cas is not used here') }
my $type := nqp::newtype(ContHOW, 'P6opaque');
nqp::composetype($type, nqp::hash('attribute', nqp::list(
    nqp::list(ContAttrs, nqp::list(nqp::hash('name', '$!value'), nqp::hash('name', '$!descriptor'),
        nqp::hash('name', '$!own_s', 'type', str, 'box_target', 1),
        nqp::hash('name', '$!own_n', 'type', num, 'box_target', 1)), nqp::list()))));
nqp::setcontspec($type, 'value_desc_cont', nqp::hash('store', &store, 'store_unchecked', &store,
    'cas', &cas, 'atomic_store', &store, 'attrs_class', ContAttrs,
    'value_attr', '$!value', 'descriptor_attr', '$!descriptor'));
my $str_cont := nqp::create($type);
nqp::bindattr($str_cont, ContAttrs, '$!value', nqp::box_s('held', StrBox));
nqp::bindattr_s($str_cont, ContAttrs, '$!own_s', 'own');
my $num_cont := nqp::create($type);
nqp::bindattr($num_cont, ContAttrs, '$!value', nqp::box_n(99.5, NumBox));
nqp::bindattr_n($num_cont, ContAttrs, '$!own_n', 7.5);
sub decont_s_once($c) { nqp::decont_s($c) }
sub decont_n_once($c) { nqp::decont_n($c) }
say('decont_s once: ' ~ decont_s_once($str_cont));
say('decont_n once: ' ~ decont_n_once($num_cont));
my int $i := 0;
my str $last_s;
my num $last_n;
while $i < 200000 { $last_s := decont_s_once($str_cont); $last_n := decont_n_once($num_cont); $i++ }
say('decont_s after 200000 calls: ' ~ $last_s);
say('decont_n after 200000 calls: ' ~ $last_n);
