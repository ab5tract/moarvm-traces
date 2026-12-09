# Cost program for OB29's fix (kb-spesh-proposal.md, P2): 5,000,000
# box/unbox pairs in one routine into a 64-bit type (the pair is still
# eliminated after the fix) and into an 8-bit type (no longer eliminated).
# KB5_COST_BITS is 64 or 8. Prints a checksum.
my int $bits := +nqp::atkey(nqp::getenvhash(), 'KB5_COST_BITS');
my $box_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($box_type, nqp::hash('integer', nqp::hash('bits', $bits)));
sub round_trip(int $value, $type) { nqp::unbox_i(nqp::box_i($value, $type)) }
my int $sum := 0;
my int $round := 0;
while $round < 5000000 { $sum := $sum + round_trip(nqp::bitand_i($round, 63), $box_type); $round++ }
say($sum);
