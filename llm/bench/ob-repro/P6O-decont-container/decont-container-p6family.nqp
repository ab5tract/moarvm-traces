# The siblings of OB225 in the P6 family's hooks (P6int.c 348-397, P6num.c
# 266-284, P6str.c 102-120; Zig p6/shared.zig lowerToDirectRead): decont_i,
# decont_u, decont_n and decont_s of a concrete object of a P6int, P6num or
# P6str type that has a container spec. Unspecialised, each is the
# container's fetch (containers.c 934-970); the hooks lower each to a read
# of the box's own value (sp_get_*).
#
# The only container spec that can usefully sit on such a type is
# code_pair (value_desc_cont asks for P6opaque attributes, native_ref reads
# a NativeRef's REPR data and body). Its fetch calls code, so the
# statistics never give a type for an ARGUMENT of that type
# (spesh/stats.c incomplete_type_tuple: a concrete container without a
# logged decont type). The object's type has to become known another way:
# here each decont's operand is read from an outer lexical, comes back from
# a call, or is read from a list, all of which the specialiser logs.
#
# Each box holds its "own" value; the fetch gives the "held" one. A line
# says which of the two a decont read, on the first call of a round and
# after 200,000 more.
class ContHOW { }
sub container_type($repr, $compose, $fetch) {
    my $type := nqp::newtype(ContHOW, $repr);
    nqp::composetype($type, $compose);
    nqp::setcontspec($type, 'code_pair', nqp::hash('fetch', $fetch, 'store', -> $cont, $value { nqp::die('store is not used here') }));
    $type
}
my $int_cont := nqp::box_i(7, container_type('P6int', nqp::hash(), -> $cont { 99 }));
my $uint_cont := nqp::box_u(7, container_type('P6int', nqp::hash('integer', nqp::hash('unsigned', 1, 'bits', 64)), -> $cont { 99 }));
my $num_cont := nqp::box_n(7.5, container_type('P6num', nqp::hash(), -> $cont { 99.5 }));
my $str_cont := nqp::box_s('own', container_type('P6str', nqp::hash(), -> $cont { 'held' }));
my @conts := nqp::list($int_cont, $uint_cont, $num_cont, $str_cont);

sub lexical_i() { nqp::decont_i($int_cont) }
sub lexical_u() { nqp::decont_u($uint_cont) }
sub lexical_n() { nqp::decont_n($num_cont) }
sub lexical_s() { nqp::decont_s($str_cont) }
sub give($index) { nqp::atpos(@conts, $index) }
sub called_i() { nqp::decont_i(give(0)) }
sub called_u() { nqp::decont_u(give(1)) }
sub called_n() { nqp::decont_n(give(2)) }
sub called_s() { nqp::decont_s(give(3)) }
sub listed_i() { nqp::decont_i(nqp::atpos(@conts, 0)) }
sub listed_u() { nqp::decont_u(nqp::atpos(@conts, 1)) }
sub listed_n() { nqp::decont_n(nqp::atpos(@conts, 2)) }
sub listed_s() { nqp::decont_s(nqp::atpos(@conts, 3)) }

sub which($read, $own, $held) { $read eq $own ?? 'own' !! $read eq $held ?? 'held' !! "neither ($read)" }
sub report($round, $name, &decont, $own, $held) {
    my $first := which(~&decont(), $own, $held);
    my int $i := 0;
    my $last;
    while $i < 200000 { $last := &decont(); $i++ }
    say("round $round, $name: first call $first, after 200000 calls " ~ which(~$last, $own, $held));
}
# Two rounds: a routine may be specialised only after its first round's
# loop has ended (the call and list shapes are), so the second round says
# what the specialised code reads.
for 1, 2 -> $round {
    report($round, 'decont_i of a P6int container from a lexical', &lexical_i, '7', '99');
    report($round, 'decont_i of a P6int container from a call', &called_i, '7', '99');
    report($round, 'decont_i of a P6int container from a list', &listed_i, '7', '99');
    report($round, 'decont_u of an unsigned P6int container from a lexical', &lexical_u, '7', '99');
    report($round, 'decont_u of an unsigned P6int container from a call', &called_u, '7', '99');
    report($round, 'decont_u of an unsigned P6int container from a list', &listed_u, '7', '99');
    report($round, 'decont_n of a P6num container from a lexical', &lexical_n, '7.5', '99.5');
    report($round, 'decont_n of a P6num container from a call', &called_n, '7.5', '99.5');
    report($round, 'decont_n of a P6num container from a list', &listed_n, '7.5', '99.5');
    report($round, 'decont_s of a P6str container from a lexical', &lexical_s, 'own', 'held');
    report($round, 'decont_s of a P6str container from a call', &called_s, 'own', 'held');
    report($round, 'decont_s of a P6str container from a list', &listed_s, 'own', 'held');
}
