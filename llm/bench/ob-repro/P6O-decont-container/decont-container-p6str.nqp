# The sibling in the P6 family's hooks: a P6str type with the code_pair
# container spec, whose fetch gives 'held'; the box itself holds 'own'.
class ContHOW { }
my $type := nqp::newtype(ContHOW, 'P6str');
nqp::composetype($type, nqp::hash());
nqp::setcontspec($type, 'code_pair', nqp::hash('fetch', -> $cont { 'held' }, 'store', -> $cont, $value { nqp::die('store is not used here') }));
my $cont := nqp::box_s('own', $type);
sub decont_s_once($c) { nqp::decont_s($c) }
say('decont_s once: ' ~ decont_s_once($cont));
my int $i := 0;
my str $last_s;
while $i < 200000 { $last_s := decont_s_once($cont); $i++ }
say('decont_s after 200000 calls: ' ~ $last_s);
