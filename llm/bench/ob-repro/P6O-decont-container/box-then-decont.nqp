# The box/unbox elimination of the specialiser (optimize.c
# post_inline_visit_bb 2714-2725, try_eliminate_box_unbox_pair) on a decont
# of a box: a box_* whose result a decont_* of the same kind reads becomes
# a set of the boxed value whenever box_keeps_value (optimize.c 2599-2634)
# says the box keeps the value. Nothing there asks whether the type has a
# container spec, and for a decont of a container type the unspecialised
# op is the container's fetch (containers.c 934-970), not an unbox.
#
# The P6 family's types with the code_pair container spec: each box holds
# its "own" value, the fetch gives the "held" one. box_keeps_value says yes
# for a str box of any type, and for a 64-bit composed P6int (int, uint)
# or P6num (num) type. The type is an outer lexical, which the specialiser
# logs, so the box instruction's type operand has a known type.
class ContHOW { }
sub container_type($repr, $compose, $fetch) {
    my $type := nqp::newtype(ContHOW, $repr);
    nqp::composetype($type, $compose);
    nqp::setcontspec($type, 'code_pair', nqp::hash('fetch', $fetch, 'store', -> $cont, $value { nqp::die('store is not used here') }));
    $type
}
my $int_type := container_type('P6int', nqp::hash(), -> $cont { 99 });
my $uint_type := container_type('P6int', nqp::hash('integer', nqp::hash('unsigned', 1, 'bits', 64)), -> $cont { 99 });
my $num_type := container_type('P6num', nqp::hash(), -> $cont { 99.5 });
my $str_type := container_type('P6str', nqp::hash(), -> $cont { 'held' });

sub box_decont_i() { nqp::decont_i(nqp::box_i(7, $int_type)) }
sub box_decont_u() { nqp::decont_u(nqp::box_u(7, $uint_type)) }
sub box_decont_n() { nqp::decont_n(nqp::box_n(7.5, $num_type)) }
sub box_decont_s() { nqp::decont_s(nqp::box_s('own', $str_type)) }

sub which($read, $own, $held) { $read eq $own ?? 'own' !! $read eq $held ?? 'held' !! "neither ($read)" }
sub report($round, $name, &decont, $own, $held) {
    my $first := which(~&decont(), $own, $held);
    my int $i := 0;
    my $last;
    while $i < 200000 { $last := &decont(); $i++ }
    say("round $round, $name: first call $first, after 200000 calls " ~ which(~$last, $own, $held));
}
for 1, 2 -> $round {
    report($round, 'decont_i of a box_i into a P6int container type', &box_decont_i, '7', '99');
    report($round, 'decont_u of a box_u into an unsigned P6int container type', &box_decont_u, '7', '99');
    report($round, 'decont_n of a box_n into a P6num container type', &box_decont_n, '7.5', '99.5');
    report($round, 'decont_s of a box_s into a P6str container type', &box_decont_s, 'own', 'held');
}
