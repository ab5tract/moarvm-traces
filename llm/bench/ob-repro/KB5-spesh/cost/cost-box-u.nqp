# Cost program for D9's fix (kb-spesh-proposal.md, P3): 5,000,000 box_u
# into BOOTInt through the interpreter's and the JIT's generic path
# (MVM_repr_box_uint; the box type is taken from a list, so the specialiser
# does not rewrite the box), values 0 to 31 in turn (half under 15, the
# int cache's range). Prints a checksum.
my $type_holder := nqp::list(nqp::bootint());
sub rounds(int $count) {
    my int $sum := 0;
    my int $round := 0;
    while $round < $count {
        my uint $value := nqp::bitand_i($round, 31);
        $sum := $sum + nqp::unbox_u(nqp::box_u($value, nqp::atpos($type_holder, 0)));
        $round++;
    }
    $sum
}
say(rounds(5000000));
