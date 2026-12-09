# The review's split of tight-loop.raku (2026-12-09): one component per run,
# chosen by KBREV_PART (elems, int, p6round, p6unbox, empty), 2,000,000 rounds.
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
my $part = %*ENV<KBREV_PART>;
my int $sum = 0;
my int $round = 0;
if $part eq 'elems'   { while $round < 2000000 { $sum = $sum + raw-elems(@array); $round = $round + 1 } }
if $part eq 'int'     { while $round < 2000000 { $sum = $sum + nqp::unbox_i($round); $round = $round + 1 } }
if $part eq 'p6round' { while $round < 2000000 { $sum = $sum + p6-round($round); $round = $round + 1 } }
if $part eq 'p6unbox' { while $round < 2000000 { $sum = $sum + p6-unbox($boxed); $round = $round + 1 } }
if $part eq 'empty'   { while $round < 2000000 { $round = $round + 1 } }
say $sum;
