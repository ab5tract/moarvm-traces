# OB29 from Raku with `use nqp`: nqp::box_i into Raku's own int8 type (a
# P6int of 8 bits) and nqp::unbox_i of the result in the same routine. No
# Raku program without nqp:: ops boxes into a narrow native type: Rakudo
# boxes a native int into Int.
use nqp;
sub round-trip(int $value) { nqp::unbox_i(nqp::box_i($value, int8)) }
my $first = round-trip(128);
for ^200000 { round-trip(128) }
my $last = round-trip(128);
say "int8 unbox_i(box_i(128)): first call $first, after 200000 calls $last";
say $first == $last ?? 'same' !! 'DIFFERENT';
