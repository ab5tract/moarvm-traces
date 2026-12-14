# As box-then-decont.nqp, on P6opaque types with the code_pair container
# spec and a box target of their own: one type per kind, each with one
# native attribute marked box_target (int, num or str). box_X puts the
# "own" value into the box target; decont_X of the box is the container's
# fetch, the "held" value. box_keeps_value (optimize.c 2599-2634) says yes
# for any str box, and for int, uint and num asks
# MVM_p6opaque_box_keeps_value (P6opaque.c 2907-2945; Zig
# p6opaque/box.zig boxKeepsValue on po-o-base): yes when the box target
# is a 64-bit P6int (int, uint) or P6num (num). Neither asks for a
# container spec.
class ContHOW { }
class ContAttrs { }
sub container_type($attr_type, $fetch) {
    my $type := nqp::newtype(ContHOW, 'P6opaque');
    nqp::composetype($type, nqp::hash('attribute', nqp::list(
        nqp::list(ContAttrs, nqp::list(nqp::hash('name', '$!own', 'type', $attr_type, 'box_target', 1)), nqp::list()))));
    nqp::setcontspec($type, 'code_pair', nqp::hash('fetch', $fetch, 'store', -> $cont, $value { nqp::die('store is not used here') }));
    $type
}
my $int_type := container_type(int, -> $cont { 99 });
my $num_type := container_type(num, -> $cont { 99.5 });
my $str_type := container_type(str, -> $cont { 'held' });

sub box_decont_i() { nqp::decont_i(nqp::box_i(7, $int_type)) }
sub box_decont_u() { nqp::decont_u(nqp::box_u(7, $int_type)) }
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
    report($round, 'decont_i of a box_i into a P6opaque container type (int box target)', &box_decont_i, '7', '99');
    report($round, 'decont_u of a box_u into a P6opaque container type (int box target)', &box_decont_u, '7', '99');
    report($round, 'decont_n of a box_n into a P6opaque container type (num box target)', &box_decont_n, '7.5', '99.5');
    report($round, 'decont_s of a box_s into a P6opaque container type (str box target)', &box_decont_s, 'own', 'held');
}
