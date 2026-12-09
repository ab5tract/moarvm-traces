# Revision probe (KB5 Step 0, after the review; found while reading the box_u
# sites for I1): P6opaque's spesh rewrite of box_u into a type whose unbox
# slot is a P6bigint (Rakudo's Int) emits sp_fastbox_bi[_ic] (P6opaque.c
# 2320-2350), which reads the value as signed (interp.c 6363-6377, the
# _ic form's cache test -1 to 14, emit.dasc 2440-2480). The interpreter's
# box_u goes through MVM_repr_box_uint and P6bigint's set_uint.
use nqp;
sub via-nqp(uint $value) { nqp::box_u($value, Int) }
sub via-scalar(uint $value) { my $scalar = $value; $scalar }
my uint $largest = 18446744073709551615;
my uint $high = 9223372036854775808;
for 'via nqp::box_u', &via-nqp, 'via a scalar', &via-scalar -> $name, &code {
    my ($first-largest, $first-high) = code($largest), code($high);
    my ($last-largest, $last-high);
    for ^200000 { $last-largest = code($largest); $last-high = code($high) }
    say "$name: first $first-largest, $first-high; after 200000 calls $last-largest, $last-high";
}
