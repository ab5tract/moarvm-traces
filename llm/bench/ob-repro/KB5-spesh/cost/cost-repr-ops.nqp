# Cost program for OB23's fix (kb-spesh-proposal.md, P1): 2,000,000 rounds
# of the positional and associative ops whose JIT calls get a concreteness
# check, on targets taken from a list (two concrete objects of two types in
# turn, so that the JIT compiles the generic calls, the path the fix
# changes). Run with perf stat -e instructions:u; prints a checksum.
my $first_ints := nqp::list_i(1, 2, 3, 4);
my $own_int_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($own_int_type, nqp::hash('array', nqp::hash('type', int)));
my $second_ints := nqp::create($own_int_type);
my int $value := 1;
while $value <= 4 { nqp::push_i($second_ints, $value); $value++ }
my $int_holder := nqp::list($first_ints, $second_ints);
my $hash_holder := nqp::list(nqp::hash('a', 1), nqp::create(nqp::newtype(nqp::null(), 'VMHash')));
nqp::bindkey(nqp::atpos($hash_holder, 1), 'a', 1);
sub rounds(int $count) {
    my int $sum := 0;
    my int $round := 0;
    while $round < $count {
        my $ints := nqp::atpos($int_holder, nqp::bitand_i($round, 1));
        my $hash := nqp::atpos($hash_holder, nqp::bitand_i($round, 1));
        nqp::bindpos_i($ints, 0, $round);
        $sum := $sum + nqp::atpos_i($ints, 1) + nqp::elems($ints);
        nqp::push_i($ints, 5);
        $sum := $sum + nqp::pop_i($ints);
        nqp::bindkey($hash, 'b', $ints);
        $sum := $sum + nqp::existskey($hash, 'a');
        nqp::deletekey($hash, 'b');
        $round++;
    }
    $sum
}
say(rounds(2000000));
