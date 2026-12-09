# The review's tight loop (2026-12-09): elems of a concrete array, an Int
# unbox, and a P6int/P6num/P6str box then unbox (the P6 family's lowering),
# 2,000,000 rounds, for perf stat before and after the last wave.
use nqp;
sub raw-elems(\list) { nqp::elems(nqp::getattr(list, List, '$!reified')) }
sub p6-round(int $value) {
    nqp::unbox_i(nqp::box_i($value, int))
      + nqp::unbox_n(nqp::box_n(1e0, num)).Int
      + nqp::chars(nqp::unbox_s(nqp::box_s("ab", str)))
}
sub p6-unbox(\boxed) { nqp::unbox_i(boxed) }
my @array = 1..10;
my $boxed = nqp::box_i(3, int);
my int $sum = 0;
my int $round = 0;
my int $rounds = (%*ENV<KBREV_ROUNDS> // 2000000).Int;
while $round < $rounds {
    $sum = $sum + raw-elems(@array) + nqp::unbox_i($round) + p6-round($round) + p6-unbox($boxed);
    $round = $round + 1;
}
say $sum;
