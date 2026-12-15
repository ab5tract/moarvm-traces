# As box-then-decont.nqp, with a box type that the specialiser does not
# know (po-spesh.md section 11): each routine reads its type from an outer
# lexical that alternates between two container types of one kind, so the
# log gives the lexical no stable type, the routine gets no guard on it and
# the box instruction's type operand has no facts.
#
# box_keeps_value (optimize.c) since f398ebefa's fix reads the type the
# facts know and says no when it has a container spec. A type that is not
# known cannot be asked: for int, uint and num the answer is then no (as it
# was since OB29), and for str it is still yes, the shortcut that a string
# box keeps its string. So at f398ebefa the decont_s of a box_s into a
# container type that is not known was still turned into a set of the
# boxed string (out-f398ebefa/box-then-decont/). Since 01f6c438a
# try_eliminate_box_unbox_pair removes a decont_X user only when the
# box's type is known, and the decont_s stays (the author's ruling of
# 2026-12-15, "decont needs known type"; po-spesh.md section 11, the
# addendum).
class ContHOW { }
sub container_type($repr, $compose, $fetch) {
    my $type := nqp::newtype(ContHOW, $repr);
    nqp::composetype($type, $compose);
    nqp::setcontspec($type, 'code_pair', nqp::hash('fetch', $fetch, 'store', -> $cont, $value { nqp::die('store is not used here') }));
    $type
}
my $int_type_one := container_type('P6int', nqp::hash(), -> $cont { 99 });
my $int_type_two := container_type('P6int', nqp::hash(), -> $cont { 99 });
my $uint_type_one := container_type('P6int', nqp::hash('integer', nqp::hash('unsigned', 1, 'bits', 64)), -> $cont { 99 });
my $uint_type_two := container_type('P6int', nqp::hash('integer', nqp::hash('unsigned', 1, 'bits', 64)), -> $cont { 99 });
my $num_type_one := container_type('P6num', nqp::hash(), -> $cont { 99.5 });
my $num_type_two := container_type('P6num', nqp::hash(), -> $cont { 99.5 });
my $str_type_one := container_type('P6str', nqp::hash(), -> $cont { 'held' });
my $str_type_two := container_type('P6str', nqp::hash(), -> $cont { 'held' });
my $current_int_type := $int_type_one;
my $current_uint_type := $uint_type_one;
my $current_num_type := $num_type_one;
my $current_str_type := $str_type_one;

sub box_decont_i() { nqp::decont_i(nqp::box_i(7, $current_int_type)) }
sub box_decont_u() { nqp::decont_u(nqp::box_u(7, $current_uint_type)) }
sub box_decont_n() { nqp::decont_n(nqp::box_n(7.5, $current_num_type)) }
sub box_decont_s() { nqp::decont_s(nqp::box_s('own', $current_str_type)) }

sub which($read, $own, $held) { $read eq $own ?? 'own' !! $read eq $held ?? 'held' !! "neither ($read)" }
for 1, 2 -> $round {
    my $first_i := which(~box_decont_i(), '7', '99');
    my $first_u := which(~box_decont_u(), '7', '99');
    my $first_n := which(~box_decont_n(), '7.5', '99.5');
    my $first_s := which(~box_decont_s(), 'own', 'held');
    my int $i := 0;
    my $last_i;
    my $last_u;
    my $last_n;
    my $last_s;
    while $i < 200000 {
        $current_int_type := $i % 2 ?? $int_type_one !! $int_type_two;
        $current_uint_type := $i % 2 ?? $uint_type_one !! $uint_type_two;
        $current_num_type := $i % 2 ?? $num_type_one !! $num_type_two;
        $current_str_type := $i % 2 ?? $str_type_one !! $str_type_two;
        $last_i := box_decont_i();
        $last_u := box_decont_u();
        $last_n := box_decont_n();
        $last_s := box_decont_s();
        $i++;
    }
    say("round $round, decont_i of a box_i into one of two P6int container types: first call $first_i, after 200000 calls " ~ which(~$last_i, '7', '99'));
    say("round $round, decont_u of a box_u into one of two unsigned P6int container types: first call $first_u, after 200000 calls " ~ which(~$last_u, '7', '99'));
    say("round $round, decont_n of a box_n into one of two P6num container types: first call $first_n, after 200000 calls " ~ which(~$last_n, '7.5', '99.5'));
    say("round $round, decont_s of a box_s into one of two P6str container types: first call $first_s, after 200000 calls " ~ which(~$last_s, 'own', 'held'));
}
